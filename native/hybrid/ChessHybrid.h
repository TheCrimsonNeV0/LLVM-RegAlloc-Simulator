#pragma once
#include "ChessHybridSearch.h"
#include <map>
#include <set>
#include <string>
#include <vector>
namespace chesshybrid {
bool enabled();
struct DecisionRecord {
  unsigned reg=0,stage=0,products=0; int physical=-1;
  bool free=false,completed=false,budget=false;
  std::vector<unsigned> victims;
  std::vector<std::string> candidates;
  std::string action;
  double spillEstimate=0,splitEstimate=0;
};
struct Context {
  Ledger ledger;
  std::map<std::string,uint64_t> counts;
  std::map<unsigned,unsigned> evictionCounts;
  std::set<unsigned> seen;
  std::vector<DecisionRecord> decisions;
  unsigned originalVRegs=0;
  double snapshotSeconds=0,splitSeconds=0,spillSeconds=0;
};
}
