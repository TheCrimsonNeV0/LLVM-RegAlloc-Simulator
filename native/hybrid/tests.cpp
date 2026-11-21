#include "search.h"
#include <iostream>
#include <stdexcept>
using namespace chesshybrid;
void check(bool b,const char*s){if(!b)throw std::runtime_error(s);}
Model fixture(){
 Model m;m.values.resize(3);m.edges={{0,1,1},{1,0,1},{1,1,0}};m.aliases={{1,0},{0,1}};
 for(int i=0;i<3;++i){auto &v=m.values[i];v.choices={{0,0,false},{1,1,true}};v.weight=i+1;v.spillCost=20*(i+1);v.canSpill=true;v.canSplit=true;v.splitCost=10*(i+1);v.priority=3-i;}
 return m;
}
State state(){State s;s.locations={Pending,Pending,Pending};s.queue={0,1,2};s.cascades.resize(3);s.evictions.resize(3);s.unresolved.resize(3);return s;}
int main(){try{
 for(bool sum:{true,false}){
  auto m=fixture();auto s=state();Ledger tiny,forced,large;Config c;c.sum=sum;c.global=1;c.decision=1;
  Search a(m,c,tiny);auto budget=a.select(s);check(tiny.counts["budget_fallbacks"]==1,"tiny budget did not fall back");
  c.forced=true;Search b(m,c,forced);auto complete=b.select(s);check(forced.counts["completed_searches"]==1 && forced.counts["budget_fallbacks"]==0,"forced tree did not complete");check(forced.work>1,"forced work counter stopped");
  c.forced=false;c.global=UINT64_MAX;c.decision=UINT64_MAX;Search d(m,c,large);auto same=d.select(s);
  check(same.physical==complete.physical && same.victims==complete.victims && large.counts["nodes"]==forced.counts["nodes"],"modes differ with unexhausted budget");
  check(s.locations==std::vector<int>({Pending,Pending,Pending}),"speculation mutated root");
  auto actions=d.actions(s,0);bool split=false,spill=false;for(auto x:actions){split|=x.physical==Split;spill|=x.physical==Spill;}
  check(split&&spill,"voluntary split/spill missing with free registers");check(d.freeChoice(s,0)==1,"LLVM hint preference ignored");
  s.locations={Pending,0,1};s.queue={0};m.values[0].weight=10;Ledger e;Search evict(m,c,e);
  auto legal=evict.actions(s,0);bool victims=false;for(auto x:legal)if(x.physical>=0){victims=true;auto child=evict.apply(s,x);check(child.queue.size()==1 && child.unresolved[x.victims[0]],"eviction not requeued");}
  check(victims && s.locations[1]==0,"eviction action missing or parent mutated");
  m.values[1].stage=5;m.values[2].stage=5;Search progress(m,c,e);check(progress.actions(s,0).size()==2,"spill product eviction bypassed termination guard");
 }
 {
  auto m=fixture();auto s=state();s.locations={Pending,0,Pending};s.queue={0,2};m.values[0].weight=10;
  Config c;Ledger l;Search a(m,c,l);auto moves=a.actions(s,0);bool free=false,evict=false;
  for(auto x:moves)if(x.physical>=0){free|=x.victims.empty();evict|=!x.victims.empty();}
  check(free&&evict,"free position lost meaningful voluntary eviction alternative");
  m.aliases={{1,1},{1,1}};Search alias(m,c,l);check(alias.freeChoice(s,0)<0,"distinct overlapping register colors treated as free");
  m.laneConflict=[](int,int,int,int){return false;};Search lanes(m,c,l);
  check(lanes.freeChoice(s,0)>=0,"exact nonoverlapping lane ranges falsely occupied");
 }
 std::cout<<"hybrid search tests passed: forced/budget parity, budget exhaustion, hints, voluntary actions, requeue, progress, isolation\n";
}catch(const std::exception&e){std::cerr<<e.what()<<'\n';return 1;}}
