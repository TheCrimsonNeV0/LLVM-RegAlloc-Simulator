#include "policy.h"
#include <iostream>
#include <iomanip>
#include <sstream>
#include <algorithm>
#include <cstdlib>
#include <cmath>
using namespace chessra;
namespace {
double number(std::istream &in) {
  std::string token; in>>token; char *end=nullptr; double value=std::strtod(token.c_str(),&end);
  if(token.empty() || *end || !std::isfinite(value)) throw std::invalid_argument("invalid finite number");
  return value;
}
void real(double value) {
  if(std::isinf(value)) std::cout<<(value<0?"-Infinity":"Infinity");
  else if(std::isnan(value)) std::cout<<"NaN";
  else std::cout<<value;
}
void ints(std::istream &in,std::vector<int> &v) { std::size_t n; in>>n; if(n>1000000) throw std::invalid_argument("oversized vector"); v.resize(n); for(int &x:v) in>>x; }
void outints(const std::vector<int> &v) { std::cout<<'['; bool first=true; for(int x:v) { if(!first) std::cout<<','; first=false; std::cout<<x; } std::cout<<']'; }
void counts(const Counts &c) { std::cout<<'{'; bool first=true; for(auto &e:c) { if(!first) std::cout<<','; first=false; std::cout<<std::quoted(e.first)<<':'<<e.second; } std::cout<<'}'; }
void move(const Move &m) { std::cout<<"{\"physical\":"<<m.physical<<",\"victims\":"; outints(m.victims); std::cout<<'}'; }
void state(const State &s) {
  std::cout<<"{\"assignments\":"; outints(s.assignments);
  std::cout<<",\"insertion_order\":"; outints(s.insertion_order);
  std::cout<<",\"queue\":"; outints(s.queue);
  std::cout<<",\"eviction_counts\":"; outints(s.eviction_counts);
  std::cout<<",\"attempted\":"; outints({s.attempted.begin(),s.attempted.end()});
  std::cout<<",\"unresolved\":"; outints({s.unresolved.begin(),s.unresolved.end()});
  std::cout<<",\"allocation_attempts\":"<<s.allocation_attempts<<",\"evictions\":"<<s.evictions<<",\"retries\":"<<s.retries<<'}';
}
void ledger(const Engine &e) {
  std::cout<<",\"work\":"; counts(e.work.counts);
  std::cout<<",\"stats\":"; counts(e.stats);
  std::cout<<",\"search_spent\":"<<e.work.search_spent<<",\"decision_spent\":"<<e.work.decision_spent;
}
}
int main() {
 try {
  std::cout<<std::setprecision(17);
  std::string magic,op; std::cin>>magic;
  if(magic=="CHESSRA_SUM") {
    std::size_t size; std::cin>>size; std::vector<double> values;
    while(size--) values.push_back(number(std::cin));
    std::cout<<"{\"fsum\":"<<accurate_sum(values)<<",\"sum\":"<<python_sum(values)<<"}\n";
    return 0;
  }
  std::cin>>op; if(magic!="CHESSRA1") throw std::invalid_argument("protocol version");
  Problem p; std::size_t n; int symmetry;
  std::cin>>n>>p.k>>p.cap>>p.config.trigger>>p.config.risk>>p.config.depth>>p.config.width>>p.config.quiescence_depth
          >>p.config.global_work_budget>>p.config.decision_work_budget>>symmetry;
  p.config.symmetry_reduction=symmetry; p.values.resize(n);
  for(auto &v:p.values) { std::cin>>std::quoted(v.name)>>v.start>>v.end; ints(std::cin,v.uses); ints(std::cin,v.neighbors); v.weight=number(std::cin); v.penalty=number(std::cin); }
  p.store=number(std::cin); p.reload=number(std::cin); std::cin>>n; p.program.resize(n);
  for(auto &i:p.program) { std::cin>>i.dest; i.frequency=number(std::cin); ints(std::cin,i.sources); }
  Engine e(p,op=="run" || op=="audit");
  std::vector<Event> events;
  if(op=="audit") e.observer=[&](const Event &event){events.push_back(event);};
  std::cout<<'{';
  if(op=="run" || op=="audit") {
    auto r=e.run(); std::cout<<"\"state\":"; state(r.state); std::cout<<",\"trace\":[";
    bool first=true; for(auto &d:r.trace) {
      if(!first) std::cout<<','; first=false;
      std::cout<<"{\"action\":"<<std::quoted(d.action)<<",\"reg\":"<<d.reg<<",\"move\":"; move(d.move); std::cout<<'}';
    }
    std::cout<<']';
  } else {
    State s; ints(std::cin,s.assignments); ints(std::cin,s.insertion_order); ints(std::cin,s.queue); ints(std::cin,s.eviction_counts);
    std::vector<int> temp; ints(std::cin,temp); s.attempted={temp.begin(),temp.end()}; ints(std::cin,temp); s.unresolved={temp.begin(),temp.end()};
    std::sort(s.queue.begin(),s.queue.end(),[&](int a,int b){return e.before(a,b);});
    std::cin>>s.allocation_attempts>>s.evictions>>s.retries;
    if(op=="evaluate") { std::cout<<"\"score\":"; real(e.evaluate(s)); }
    else if(op=="actions" || op=="ordered") {
      auto moves=op=="actions" ? e.actions(s,s.queue.at(0)) : e.ordered_moves(s);
      std::cout<<"\"moves\":["; bool first=true; for(auto &m:moves) { if(!first) std::cout<<','; first=false; move(m); } std::cout<<']';
    } else if(op=="select") {
      auto selected=e.select(s); std::cout<<"\"state\":"; state(selected.first); std::cout<<",\"move\":"; move(selected.second);
    } else if(op=="transaction") {
      Move m; int speculative,active; std::cin>>m.physical; ints(std::cin,m.victims); std::cin>>speculative>>active;
      try { if(active) e.work.begin(p.config); auto child=e.transaction(s,m,speculative); std::cout<<"\"state\":"; state(child); }
      catch(const BudgetExhausted &) { std::cout<<"\"budget_exhausted\":true"; }
      catch(const std::invalid_argument &) { std::cout<<"\"illegal\":true"; }
      e.work.active=false; std::cout<<",\"parent\":"; state(s);
    } else throw std::invalid_argument("unknown operation");
  }
  if(op=="audit") {
    std::cout<<",\"events\":["; bool first=true;
    for(const auto &ev:events) {
      if(!first) std::cout<<','; first=false;
      std::cout<<"{\"kind\":"<<std::quoted(ev.kind)<<",\"state\":"; state(ev.state);
      std::cout<<",\"moves\":["; bool mfirst=true;
      for(const auto &m:ev.moves) { if(!mfirst) std::cout<<','; mfirst=false; move(m); }
      std::cout<<"],\"scores\":[";
      for(std::size_t i=0;i<ev.scores.size();++i) { if(i) std::cout<<','; real(ev.scores[i]); }
      std::cout<<"],\"serials\":[";
      for(std::size_t i=0;i<ev.serials.size();++i) { if(i) std::cout<<','; std::cout<<ev.serials[i]; }
      std::cout<<"]}";
    }
    std::cout<<']';
  }
  ledger(e); std::cout<<"}\n";
  if(!std::cin) throw std::invalid_argument("truncated input");
 } catch(const std::exception &e) { std::cerr<<e.what()<<'\n'; return 1; }
}
