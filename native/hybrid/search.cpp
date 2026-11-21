#include "search.h"
#include <algorithm>
#include <chrono>
#include <cmath>
#include <limits>
#include <stdexcept>
#include <tuple>
using namespace chesshybrid;
void Search::charge(uint64_t n) {
  if(active) {
    if(!cfg.forced && (log.work+n>cfg.global || log.decisionWork+n>cfg.decision)) throw Exhausted{};
    log.work+=n;log.decisionWork+=n;
  }
}
bool Search::clash(int a,int p,int b,int q) const {
  return q>=0 && m.edges[a][b] && m.aliases[p][q] && (!m.laneConflict || m.laneConflict(a,p,b,q));
}
std::vector<int> Search::conflicts(const State &s,int r,int p) {
  charge();std::vector<int> v;
  for(unsigned n=0;n<m.values.size();++n) {
    charge();if(clash(r,p,n,s.locations[n]))v.push_back(n);
  }
  return v;
}
bool Search::eligible(const State &s,int r,const std::vector<int> &victims) {
  double cost=0;unsigned cascade=s.cascades[r];
  if(!cascade) {for(auto c:s.cascades)cascade=std::max(cascade,c);++cascade;}
  for(int v:victims) {
    charge();
    if(m.values[v].stage>=5 || s.evictions[v]>=2) return false; // RS_Done; branch and committed caps.
    if(s.cascades[v]>=cascade) return false;
    cost+=m.values[v].weight;
  }
  return victims.empty() || m.values[r].urgent || m.values[r].weight>cost;
}
int Search::freeChoice(const State &s,int r) {
  int best=-1;double cost=std::numeric_limits<double>::infinity();bool hint=false;
  for(const auto &c:m.values[r].choices) {
    charge();if(!conflicts(s,r,c.physical).empty())continue;
    if(best<0 || (c.hint && !hint) || (c.hint==hint && c.cost<cost)) {best=c.physical;cost=c.cost;hint=c.hint;}
  }
  return best;
}
std::vector<Action> Search::actions(const State &s,int r) {
  std::vector<Action> out;
  for(auto c:m.values[r].choices) {
    charge();++log.counts["candidate_evaluations"];
    auto victims=conflicts(s,r,c.physical);
    if(eligible(s,r,victims))out.push_back({c.physical,std::move(victims),c.cost});
  }
  if(m.values[r].canSplit)out.push_back({Split,{},m.values[r].splitCost});
  if(m.values[r].canSpill)out.push_back({Spill,{},m.values[r].spillCost});
  return out;
}
State Search::apply(const State &parent,const Action &a) {
  charge(parent.locations.size()*4+parent.queue.size()+1);
  State child=parent;int r=child.queue.front();child.queue.erase(child.queue.begin());child.unresolved[r]=0;
  child.cost+=a.cost;child.locations[r]=a.physical;
  if(!a.victims.empty()) {
    unsigned cascade=child.cascades[r];
    if(!cascade) {for(auto c:child.cascades)cascade=std::max(cascade,c);++cascade;child.cascades[r]=cascade;}
    for(int v:a.victims) {
      child.locations[v]=Pending;child.cascades[v]=cascade;++child.evictions[v];child.unresolved[v]=1;
      child.queue.push_back(v);++log.counts["speculative_evictions"];
    }
    std::stable_sort(child.queue.begin(),child.queue.end(),[&](int a,int b){return m.values[a].priority!=m.values[b].priority?m.values[a].priority>m.values[b].priority:m.values[a].number<m.values[b].number;});
  }
  ++log.counts["nodes"];
  return child;
}
double Search::displacement(const State &s,int r,const Action &a) {
  if(a.victims.empty())return 0;
  State hypothetical=s;hypothetical.locations[r]=a.physical;
  for(int v:a.victims)hypothetical.locations[v]=Pending;
  double risk=0;
  for(int v:a.victims) {
    charge();if(freeChoice(hypothetical,v)<0)risk+=std::min(m.values[v].spillCost,m.values[v].canSplit?m.values[v].splitCost:std::numeric_limits<double>::infinity());
  }
  return risk;
}
double Search::evaluate(const State &s) {
  double total=0;
  for(int r:s.queue) {
    charge();double risk=std::numeric_limits<double>::infinity();
    if(m.values[r].canSpill)risk=m.values[r].spillCost;
    if(m.values[r].canSplit)risk=std::min(risk,m.values[r].splitCost);
    // Free registers contribute their actual hint/CSR estimate, not an artificial zero.
    for(auto c:m.values[r].choices) {
      charge();auto victims=conflicts(s,r,c.physical);
      if(victims.empty()) {risk=std::min(risk,c.cost);if(risk==0)break;}
      else if(eligible(s,r,victims))risk=std::min(risk,c.cost+displacement(s,r,{c.physical,std::move(victims),c.cost}));
    }
    total=cfg.sum?total+risk:std::max(total,risk);
  }
  return s.cost+total;
}
Action Search::fallback(const State &s) {
  int r=s.queue.front();int free=freeChoice(s,r);
  if(free>=0) {for(auto c:m.values[r].choices)if(c.physical==free)return {free,{},c.cost};}
  auto candidates=actions(s,r);double best=std::numeric_limits<double>::infinity();Action result;bool found=false;
  for(const auto &a:candidates) {
    double score=a.physical>=0?0:a.cost;
    for(int v:a.victims)score+=m.values[v].weight;
    if(!found || score<best){found=true;best=score;result=a;}
  }
  if(!found)throw std::runtime_error("no legal hybrid action (including progress constraints)");
  return result;
}
Action Search::select(const State &s) {
  ++log.counts["searches"];auto started=std::chrono::steady_clock::now();log.decisionWork=0;active=true;
  struct Entry {State state;Action root;double score=0;uint64_t serial=0;bool hasRoot=false;};
  try {
    if(!cfg.forced && (log.work>=cfg.global || !cfg.decision))throw Exhausted{};
    std::vector<Entry> beam{{s,{},0,0,false}};uint64_t serial=0;
    auto retain=[&](std::vector<Entry> v){
      charge(v.size()*(1+unsigned(std::log2(std::max(std::size_t(1),v.size())))));
      std::stable_sort(v.begin(),v.end(),[](const Entry&a,const Entry&b){return std::tie(a.score,a.serial)<std::tie(b.score,b.serial);});
      if(v.size()>cfg.width){log.counts["pruned"]+=v.size()-cfg.width;v.resize(cfg.width);}return v;
    };
    auto expand=[&](const Entry&e,std::vector<Entry>&next,bool q){
      if(e.state.queue.empty()){next.push_back(e);return;}
      int r=e.state.queue.front();auto moves=actions(e.state,r);
      if(moves.empty()){auto dead=e;dead.score=std::numeric_limits<double>::infinity();next.push_back(std::move(dead));return;}
      std::vector<std::pair<double,Action>> ranked;
      for(const auto&a:moves)ranked.push_back({a.physical>=0?a.cost+displacement(e.state,r,a)-m.values[r].spillCost:a.cost,a});
      std::stable_sort(ranked.begin(),ranked.end(),[](auto&a,auto&b){return a.first<b.first;});
      if(q)++log.counts["quiescence_expansions"];
      for(const auto &a:ranked) {
        auto child=apply(e.state,a.second);auto score=evaluate(child);next.push_back({std::move(child),e.hasRoot?e.root:a.second,score,++serial,true});
      }
    };
    for(unsigned d=0;d<cfg.depth;++d){std::vector<Entry> next;for(const auto&e:beam)expand(e,next,false);beam=retain(std::move(next));}
    for(unsigned d=0;d<cfg.quiescence;++d){
      std::vector<Entry> next;bool any=false;
      for(const auto&e:beam) {
        if(!e.state.queue.empty() && e.state.unresolved[e.state.queue.front()]){any=true;expand(e,next,true);}else next.push_back(e);
      }
      if(!any)break;
      beam=retain(std::move(next));
    }
    active=false;
    if(beam.empty() || !beam.front().hasRoot)throw std::runtime_error("no root hybrid action");
    ++log.counts["completed_searches"];log.searchSeconds+=std::chrono::duration<double>(std::chrono::steady_clock::now()-started).count();return beam.front().root;
  }catch(const Exhausted&){active=false;++log.counts["budget_exhaustions"];++log.counts["budget_fallbacks"];}
  auto result=fallback(s);log.searchSeconds+=std::chrono::duration<double>(std::chrono::steady_clock::now()-started).count();return result;
}
