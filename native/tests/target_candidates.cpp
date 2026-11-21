#include "policy.h"
#include <iostream>
#include <stdexcept>
using namespace chessra;
void check(bool b,const char *s){if(!b)throw std::runtime_error(s);}
Problem fixture(){
  Problem p;p.target_aware=true;p.k=3;p.config.symmetry_reduction=false;p.config.depth=1;p.config.quiescence_depth=0;
  p.aliases={{true,true,false},{true,true,false},{false,false,true}};
  Value a;a.name="v10";a.start=0;a.end=1;a.weight=.5;a.penalty=3;a.neighbors={1};a.candidates={0,2};a.availability=2;
  Value b;b.name="v2";b.start=1;b.end=1;b.weight=1;b.penalty=5;b.neighbors={0};b.candidates={1,2};b.availability=2;
  p.values={a,b};return p;
}
int main(){try{
  for(auto risk:{"sum","max"}){
    auto p=fixture();p.config.risk=risk;Engine e(p,false);auto r=e.run();
    check(r.stats.at("search_invocations")==0,"conflict searched despite free candidate");
    check(r.stats.at("direct_assignments")==2,"conflict failed immediate assignments");
    check(r.state.assignments==std::vector<int>({0,2}),"per-value order/direct assignment");
    p.config.trigger="all_decisions";Engine all(p,false);auto ar=all.run();
    check(ar.stats.at("evictions_free")>0,"all decisions lost eviction with free color");
    check(ar.stats.at("search_with_free")>0,"all decisions skipped free-position search");
    check(ar.state.assignments==std::vector<int>({2,1}),"alias victim was not recovered");
    Engine voluntary(p,false);auto root=voluntary.initial();auto roots=voluntary.actions(root,0);
    check(roots.size()>1 && roots.back().physical==-1,"target mode lost voluntary spill with free candidates");
    auto voluntarilySpilled=voluntary.transaction(root,roots.back());
    check(voluntarilySpilled.assignments[0]==-1 && root.assignments[0]==-2,"voluntary spill changed speculative parent");
    Engine tx(p,false);auto parent=tx.initial();parent.assignments={0,-2};parent.insertion_order={0};parent.queue={1};parent.attempted={0};
    auto before=parent.assignments;auto actions=tx.actions(parent,1);
    check(actions[0].victims==std::vector<int>({0}),"aliases with distinct color numbers must conflict");
    auto child=tx.transaction(parent,actions[0]);check(parent.assignments==before,"speculative transaction changed parent");
    check(child.unresolved.count(0),"evicted alias lost retry obligation");
    bool rejected=false;try{tx.transaction(parent,Move{0,{0}});}catch(const std::invalid_argument&){rejected=true;}
    check(rejected && parent.assignments==before,"illegal class candidate committed");
    p.config.global_work_budget=0;Engine fallback(p,false);auto fr=fallback.run();check(fr.stats.at("budget_exhaustions")>0,"zero budget not exhausted");
    p=fixture();p.config.risk=risk;p.values[1].candidates.clear();Engine spill(p,false);auto sr=spill.run();check(sr.state.assignments[1]==-1,"empty whole-range legal set must permit spill");
  }
  auto p=fixture();p.values[0].end=8;p.values[0].availability=1;p.values[1].end=8;p.values[1].availability=16;
  Engine priority(p,false);check(priority.before(0,1),"priority used global union size instead of local capacity");
  p=fixture();p.values[0].candidates={0};p.values[1].candidates={2};Engine classes(p,false);auto cr=classes.run();check(cr.state.assignments==std::vector<int>({0,2}),"distinct classes incorrectly intersected");
  p=fixture();p.config.symmetry_reduction=true;bool rejected=false;
  try{Engine bad(p,false);}catch(const std::invalid_argument&){rejected=true;}check(rejected,"unproven target symmetry accepted");
  p=fixture();p.aliases={{true,false,true},{false,true,true},{true,true,true}};
  Value c;c.name="c";c.start=2;c.end=2;c.weight=1;c.penalty=10;c.candidates={2};c.availability=1;c.neighbors={0,1};
  p.values[0].name="a";p.values[0].neighbors={2};p.values[0].candidates={0};p.values[0].weight=.4;
  p.values[1].name="b";p.values[1].neighbors={2};p.values[1].candidates={1};p.values[1].weight=.5;p.values.push_back(c);
  Engine units(p,false);auto st=units.initial();st.assignments={0,1,-2};st.insertion_order={0,1};st.queue={2};
  auto moves=units.actions(st,2);check(moves[0].victims==std::vector<int>({0,1}),"overlapping super-register failed multi-victim conflict");
  units.problem.values[2].weight=.9;check(units.actions(st,2).size()==1,"alias eviction ignored strict combined density");
  std::cout<<"target candidates: aliases, class legality, direct triggers, free evictions, budgets, histories and priorities passed\n";
}catch(const std::exception&e){std::cerr<<e.what()<<'\n';return 1;}}
