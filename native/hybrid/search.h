#pragma once
#include <cstdint>
#include <functional>
#include <map>
#include <string>
#include <vector>
namespace chesshybrid {
constexpr int Pending=-1, Split=-2, Spill=-3;
struct Config { bool forced=false, sum=true; unsigned depth=2,width=3,quiescence=2; uint64_t global=100000,decision=10000; };
struct Choice { int physical; double cost=0; bool hint=false; };
struct Value {
  std::vector<Choice> choices;
  double weight=0,spillCost=0,splitCost=0;
  unsigned number=0,priority=0,cascade=0,stage=0;
  bool canSplit=false,canSpill=false,urgent=false;
};
struct Model {
  std::vector<Value> values;
  std::vector<std::vector<uint8_t>> edges,aliases;
  // Optional exact subrange check, called only after coarse graph/alias tests.
  std::function<bool(int,int,int,int)> laneConflict;
};
struct State {
  std::vector<int> locations,queue;
  std::vector<unsigned> cascades,evictions;
  std::vector<uint8_t> unresolved;
  double cost=0;
};
struct Action { int physical=Spill; std::vector<int> victims; double cost=0; };
struct Ledger {
  std::map<std::string,uint64_t> counts;
  uint64_t work=0,decisionWork=0;
  double searchSeconds=0;
};
class Search {
  const Model &m; Config cfg; Ledger &log;
  struct Exhausted {};
  bool active=false;
  void charge(uint64_t n=1);
  bool clash(int,int,int,int) const;
  double displacement(const State &,int,const Action &);
public:
  Search(const Model &m,Config c,Ledger &l):m(m),cfg(c),log(l){}
  std::vector<int> conflicts(const State &,int,int);
  bool eligible(const State &,int,const std::vector<int>&);
  std::vector<Action> actions(const State &,int);
  int freeChoice(const State &,int);
  State apply(const State &,const Action &);
  double evaluate(const State &);
  Action fallback(const State &);
  Action select(const State &);
};
}
