#include "policy.h"
#include <algorithm>
#include <cmath>
#include <tuple>
#include <limits>
#include <ostream>
#include <iomanip>
#include <chrono>

namespace chessra {
namespace {
std::uint64_t bits(std::uint64_t n) { std::uint64_t b=0; while(n) { ++b; n >>= 1; } return b; }
std::uint64_t sort_units(std::size_t n) { return n ? n * bits(n-1) : 0; }
}
const std::map<std::string,double> &coefficients() {
  static const std::map<std::string,double> c = {
    {"interval_spans", 1.0},
    {"use_entries", 1.0},
    {"spill_weight_calculations", 1.0},
    {"priority_calculations", 1.0},
    {"physical_register_creations", 1.0},
    {"bookkeeping_initializations", 1.0},
    {"heap_build_calls", 0.0},
    {"heap_build_items", 1.0},
    {"heap_pushes", 0.0},
    {"heap_push_units", 1.0},
    {"heap_pops", 0.0},
    {"heap_pop_units", 1.0},
    {"retry_checks", 1.0},
    {"retries", 0.0},
    {"attempt_marks", 1.0},
    {"free_register_probes", 0.0},
    {"conflict_queries", 1.0},
    {"neighbor_inspections", 1.0},
    {"conflicts_collected", 1.0},
    {"conflict_sort_units", 1.0},
    {"candidate_evaluations", 1.0},
    {"victim_weight_reads", 1.0},
    {"eviction_limit_checks", 1.0},
    {"candidate_records", 1.0},
    {"candidate_selection_comparisons", 1.0},
    {"eviction_decisions", 0.0},
    {"eviction_status_checks", 1.0},
    {"assignment_deletions", 1.0},
    {"eviction_count_updates", 1.0},
    {"assignment_status_checks", 1.0},
    {"physical_register_comparisons", 1.0},
    {"assignment_writes", 1.0},
    {"spill_penalty_features", 1.0},
    {"trigger_checks", 1.0},
    {"budget_checks", 1.0},
    {"state_clone_calls", 1.0},
    {"state_clone_entries", 2.0},
    {"search_expansions", 1.0},
    {"evaluation_features", 1.0},
    {"pruning_tests", 1.0},
    {"action_candidates", 1.0},
    {"move_order_features", 1.0},
    {"move_order_units", 1.0},
    {"beam_sort_units", 1.0},
    {"symmetry_entries", 1.0},
    {"symmetry_checks", 1.0},
    {"obligation_updates", 1.0},
    {"quiescence_checks", 1.0},
    {"quiescence_expansions", 0.0},
    {"commit_operations", 1.0},
    {"neighbor_order_units", 1.0},
    {"evaluation_order_units", 1.0},
  }; return c;
}
void Work::add(const std::string &op, std::uint64_t n) {
  double charge = coefficients().at(op)*n;
  if(active) {
    if(static_cast<long double>(search_spent+charge)>global_limit ||
       static_cast<long double>(decision_spent+charge)>decision_limit) throw BudgetExhausted{};
    search_spent += charge; decision_spent += charge;
  }
  counts[op] += n;
}
void Work::heap(const std::string &op, std::size_t n) {
  if(!n || (op!="push" && op!="pop")) throw std::invalid_argument("invalid heap charge");
  add(op=="push" ? "heap_pushes" : "heap_pops");
  add("heap_"+op+"_units", 1+bits(n-1));
}
void Work::begin(const Config &c) {
  add("budget_checks"); decision_spent=0;
  global_limit=c.global_work_budget; decision_limit=c.decision_work_budget;
  if(static_cast<long double>(search_spent)>=global_limit || !decision_limit) throw BudgetExhausted{};
  active=true;
}
// Expansion partials and final half-even correction follow CPython math.fsum.
// Compiler builds prohibit fast-math/contraction; intermediates are binary64.
double accurate_sum(const std::vector<double> &values) {
  std::vector<double> partials;
  for(double x:values) {
    std::size_t i=0;
    for(double y:partials) {
      if(std::abs(x)<std::abs(y)) std::swap(x,y);
      double hi=x+y;
      if(!std::isfinite(hi)) throw std::overflow_error("fsum intermediate overflow");
      double yr=hi-x, lo=y-yr;
      if(lo!=0) partials[i++]=lo;
      x=hi;
    }
    partials.resize(i);
    if(x!=0) partials.push_back(x);
  }
  if(partials.empty()) return 0;
  std::size_t n=partials.size(); double hi=partials[--n], lo=0;
  while(n) {
    double x=hi, y=partials[--n]; hi=x+y;
    double yr=hi-x; lo=y-yr;
    if(lo!=0) break;
  }
  if(n && ((lo<0 && partials[n-1]<0) || (lo>0 && partials[n-1]>0))) {
    double y=lo*2, x=hi+y, yr=x-hi;
    if(y==yr) hi=x;
  }
  return hi;
}
// Python >=3.12 float sum uses compensated summation (Neumaier).
double python_sum(const std::vector<double> &values) {
  double hi=0, lo=0;
  for(double x:values) {
    double t=hi+x;
    lo += std::abs(hi)>=std::abs(x) ? (hi-t)+x : (x-t)+hi;
    hi=t;
  }
  return lo && std::isfinite(lo) ? hi+lo : hi;
}
Engine::Engine(Problem p, bool prepare): problem(std::move(p)) {
  const auto &c=problem.config;
  if(!std::isfinite(problem.store) || !std::isfinite(problem.reload) || problem.store<0 || problem.reload<0)
    throw std::invalid_argument("invalid execution cost");
  if(problem.k<1 || problem.cap<0 || c.depth<1 || c.width<1 || c.quiescence_depth<0 ||
     (c.trigger!="all_decisions" && c.trigger!="conflict_triggered") || (c.risk!="sum" && c.risk!="max"))
    throw std::invalid_argument("invalid configuration");
  for(int i=0;i<problem.k;++i) historical_candidates.push_back(i);
  if(problem.target_aware) {
    if(problem.config.symmetry_reduction) throw std::invalid_argument("target equivalence is unproven; symmetry must be disabled");
    if(problem.aliases.size()!=std::size_t(problem.k)) throw std::invalid_argument("invalid alias matrix");
    for(const auto &row:problem.aliases) if(row.size()!=std::size_t(problem.k)) throw std::invalid_argument("invalid alias dimensions");
    for(int i=0;i<problem.k;++i) {
      if(problem.aliases[i].size()!=std::size_t(problem.k) || !problem.aliases[i][i]) throw std::invalid_argument("invalid aliases");
      for(int j=0;j<problem.k;++j) if(problem.aliases[i][j]!=problem.aliases[j][i]) throw std::invalid_argument("asymmetric aliases");
    }
    for(const auto &v:problem.values) {
      std::set<int> seen;
      for(int p:v.candidates) if(p<0 || p>=problem.k || !seen.insert(p).second) throw std::invalid_argument("invalid candidate");
    }
  }
  std::set<std::string> names;
  for(std::size_t i=0;i<problem.values.size();++i) {
    auto &v=problem.values[i];
    if(!names.insert(v.name).second || v.start<0 || v.end<v.start) throw std::invalid_argument("invalid value");
    std::set<int> unique;
    for(int n:v.neighbors) {
      if(n<0 || n>=int(problem.values.size()) || n==int(i) || !unique.insert(n).second)
        throw std::invalid_argument("invalid graph");
      const auto &other=problem.values[n].neighbors;
      if(std::find(other.begin(),other.end(),i)==other.end()) throw std::invalid_argument("asymmetric graph");
    }
    v.ordered_neighbors=v.neighbors;
    std::sort(v.ordered_neighbors.begin(),v.ordered_neighbors.end(),[&](int a,int b){return problem.values[a].name<problem.values[b].name;});
  }
  if(prepare) {
    std::set<int> defined;
    for(const auto &ins:problem.program) {
      work.add("spill_penalty_features",1+ins.sources.size());
      if(!std::isfinite(ins.frequency) || ins.frequency<0) throw std::invalid_argument("invalid frequency");
      if(ins.dest>=0) {
        if(ins.dest>=int(problem.values.size()) || !defined.insert(ins.dest).second) throw std::invalid_argument("invalid definition");
        problem.values[ins.dest].penalty=ins.frequency*problem.store;
      }
      std::set<int> sources(ins.sources.begin(),ins.sources.end());
      for(int s:sources) {
        if(!defined.count(s)) throw std::invalid_argument("use before definition");
        problem.values[s].penalty += ins.frequency*problem.reload;
      }
    }
    if(defined.size()!=problem.values.size()) throw std::invalid_argument("missing definitions");
    work.add("interval_spans",problem.values.size());
    for(auto &v:problem.values) {
      work.add("use_entries",v.uses.size()); work.add("spill_weight_calculations");
      std::set<int> unique(v.uses.begin(),v.uses.end());
      v.weight=double(1+unique.size())/(std::int64_t(v.end)-v.start+1);
      if(!std::isfinite(v.penalty) || v.penalty<0) throw std::invalid_argument("invalid penalty");
    }
    work.add("physical_register_creations",problem.k);
  }
  for(const auto &v:problem.values) work.add("neighbor_order_units",sort_units(v.neighbors.size()));
  for(const auto &name:{"search_invocations","speculative_nodes","speculative_evictions","speculative_retries",
      "quiescence_expansions","discarded_nodes","symmetry_reductions","budget_exhaustions","fallback_decisions"}) stats[name]=0;
}
const std::vector<int> &Engine::candidates(int r) const { return problem.target_aware ? problem.values[r].candidates : historical_candidates; }
bool Engine::overlap(int a,int b) const { return a>=0 && b>=0 && (problem.target_aware ? problem.aliases[a][b] : a==b); }
bool Engine::before(int a,int b) const {
  const auto &x=problem.values[a], &y=problem.values[b];
  std::int64_t lx=std::int64_t(x.end)-x.start+1, ly=std::int64_t(y.end)-y.start+1;
  int ax=problem.target_aware ? std::max(1,x.availability) : problem.k;
  int ay=problem.target_aware ? std::max(1,y.availability) : problem.k;
  return std::make_tuple(lx>2LL*ax?0:1,lx>2LL*ax?-lx:x.start,x.name)<
         std::make_tuple(ly>2LL*ay?0:1,ly>2LL*ay?-ly:y.start,y.name);
}
int Engine::priority(int r) { work.add("priority_calculations"); return r; }
State Engine::initial() {
  State s; auto n=problem.values.size(); s.assignments.assign(n,-2); s.eviction_counts.assign(n,0);
  for(std::size_t r=0;r<n;++r) s.queue.push_back(priority(r));
  std::sort(s.queue.begin(),s.queue.end(),[&](int a,int b){return before(a,b);});
  work.add("heap_build_calls"); work.add("heap_build_items",n); work.add("bookkeeping_initializations",n);
  return s;
}
std::vector<int> Engine::conflicts(const State &s,int r,int p) {
  work.add("conflict_queries"); std::vector<int> out;
  for(int n:problem.values[r].neighbors) {
    work.add("neighbor_inspections");
    if(overlap(s.assignments[n],p)) { work.add("conflicts_collected"); out.push_back(n); }
  }
  work.add("conflict_sort_units",sort_units(out.size()));
  std::sort(out.begin(),out.end(),[&](int a,int b){return problem.values[a].name<problem.values[b].name;});
  return out;
}
void Engine::physical_check(int r,int p) {
  for(int i:candidates(r)) { work.add("physical_register_comparisons"); if(i==p) return; }
  throw std::invalid_argument("unknown physical register");
}
void Engine::assign(State &s,int r,int p) {
  work.add("assignment_status_checks");
  if(s.assignments[r]!=-2) throw std::invalid_argument("already processed");
  physical_check(r,p);
  if(!conflicts(s,r,p).empty()) throw std::invalid_argument("illegal assignment");
  work.add("assignment_writes"); s.assignments[r]=p; s.insertion_order.push_back(r);
}
void Engine::spill(State &s,int r) {
  work.add("assignment_status_checks");
  if(s.assignments[r]!=-2) throw std::invalid_argument("already processed");
  work.add("assignment_writes"); s.assignments[r]=-1; s.insertion_order.push_back(r);
}
void Engine::evict(State &s,int r) {
  work.add("eviction_status_checks");
  if(s.assignments[r]<0) throw std::invalid_argument("not allocated");
  work.add("assignment_deletions"); s.assignments[r]=-2;
  s.insertion_order.erase(std::find(s.insertion_order.begin(),s.insertion_order.end(),r));
}
std::pair<bool,double> Engine::eligible(const State &s,int r,const std::vector<int> &victims) {
  work.add("candidate_evaluations"); std::vector<double> ws;
  for(int v:victims) { work.add("victim_weight_reads"); ws.push_back(problem.values[v].weight); }
  double cost=python_sum(ws);
  if(problem.values[r].weight<=cost) return {false,cost};
  for(int v:victims) { work.add("eviction_limit_checks"); if(s.eviction_counts[v]>=problem.cap) return {false,cost}; }
  return {true,cost};
}
int Engine::free_register(const State &s,int r) {
  for(int p:this->candidates(r)) { work.add("free_register_probes"); if(conflicts(s,r,p).empty()) return p; }
  return -1;
}
std::vector<Move> Engine::actions(const State &s,int r,bool symmetry) {
  std::set<int> occupied;
  if(symmetry && problem.config.symmetry_reduction) for(int a:s.insertion_order) {
    work.add("symmetry_entries"); if(s.assignments[a]>=0) occupied.insert(s.assignments[a]);
  }
  bool used_empty=false; std::vector<Move> moves;
  for(int p:this->candidates(r)) {
    work.add("action_candidates"); auto victims=conflicts(s,r,p);
    if(!victims.empty()) { if(!eligible(s,r,victims).first) continue; }
    else if(symmetry && problem.config.symmetry_reduction) {
      work.add("symmetry_checks");
      if(!occupied.count(p)) {
        if(used_empty) { ++stats["symmetry_reductions"]; continue; }
        used_empty=true;
      }
    }
    moves.push_back({p,victims});
  }
  work.add("action_candidates"); moves.push_back({-1,{}});
  if(observer) observer({"actions",s,moves,{},{}});
  return moves;
}
double Engine::displacement(const State &s,int r,const Move &m) {
  std::vector<double> risks; std::set<int> removed(m.victims.begin(),m.victims.end());
  work.add("evaluation_features",m.victims.size());
  for(int v:m.victims) {
    bool recoverable=false;
    for(int p:candidates(v)) {
      work.add("conflict_queries"); bool blocked=false;
      for(int n:problem.values[v].ordered_neighbors) {
        work.add("neighbor_inspections");
        int a=n==r ? m.physical : removed.count(n) ? -1 : s.assignments[n];
        if(overlap(a,p)) { blocked=true; break; }
      }
      if(!blocked) { recoverable=true; break; }
    }
    if(!recoverable) risks.push_back(problem.values[v].penalty);
  }
  return accurate_sum(risks);
}
double Engine::evaluate(const State &s) {
  std::vector<double> committed, risks;
  for(int r:s.insertion_order) {
    work.add("evaluation_features"); if(s.assignments[r]==-1) committed.push_back(problem.values[r].penalty);
  }
  work.add("evaluation_order_units",sort_units(s.queue.size()));
  for(int r:s.queue) {
    work.add("evaluation_features");
    if(free_register(s,r)>=0) { risks.push_back(0); continue; }
    double risk=problem.values[r].penalty;
    for(const auto &m:actions(s,r,false)) if(m.physical>=0) risk=std::min(risk,displacement(s,r,m));
    risks.push_back(risk);
  }
  double score=accurate_sum(committed)+(problem.config.risk=="sum" ? accurate_sum(risks) : risks.empty()?0:*std::max_element(risks.begin(),risks.end()));
  if(observer) observer({"evaluate",s,{}, {score},{}});
  return score;
}
std::vector<Move> Engine::ordered_moves(const State &s) {
  int r=s.queue.at(0); std::vector<std::pair<double,Move>> ranked;
  for(const auto &m:actions(s,r)) {
    work.add("move_order_features");
    double cost=m.physical<0 ? problem.values[r].penalty : displacement(s,r,m)-problem.values[r].penalty;
    ranked.push_back({cost,m});
  }
  work.add("move_order_units",sort_units(ranked.size()));
  std::stable_sort(ranked.begin(),ranked.end(),[](const auto &a,const auto &b){return a.first<b.first;});
  std::vector<Move> moves; for(auto &e:ranked) moves.push_back(e.second);
  if(observer) observer({"ordered",s,moves,{},{}});
  return moves;
}
void Engine::push(State &s,int r) {
  s.queue.insert(std::lower_bound(s.queue.begin(),s.queue.end(),r,[&](int a,int b){return before(a,b);}),r);
}
State Engine::transaction(const State &parent,const Move &m,bool speculative) {
  int r=parent.queue.at(0);
  if(m.physical<0) { if(m.physical!=-1 || !m.victims.empty()) throw std::invalid_argument("spill cannot evict"); }
  else {
    physical_check(r,m.physical); auto victims=conflicts(parent,r,m.physical);
    if(victims!=m.victims || (!victims.empty() && !eligible(parent,r,victims).first))
      throw std::invalid_argument("stale or illegal transaction");
  }
  work.add("state_clone_calls");
  work.add("state_clone_entries",parent.insertion_order.size()+parent.queue.size()+parent.eviction_counts.size()+parent.attempted.size()+parent.unresolved.size()+8);
  State child=parent;
  work.heap("pop",child.queue.size()); child.queue.erase(child.queue.begin()); ++child.allocation_attempts;
  work.add("retry_checks");
  if(child.attempted.count(r)) {
    ++child.retries; work.add("retries"); if(speculative) ++stats["speculative_retries"];
  }
  work.add("attempt_marks"); child.attempted.insert(r);
  work.add("obligation_updates"); child.unresolved.erase(r);
  if(m.physical<0) spill(child,r);
  else {
    if(!m.victims.empty()) work.add("eviction_decisions");
    for(int v:m.victims) {
      evict(child,v); work.add("eviction_count_updates"); ++child.eviction_counts[v]; ++child.evictions;
      if(speculative) ++stats["speculative_evictions"];
      int item=priority(v); work.heap("push",child.queue.size()+1); push(child,item);
      work.add("obligation_updates"); child.unresolved.insert(v);
    }
    assign(child,r,m.physical);
  }
  if(speculative) ++stats["speculative_nodes"];
  if(observer) observer({"transaction",child,{m},{},{}});
  return child;
}
Move Engine::greedy_move(const State &s) {
  int r=s.queue.at(0), free=free_register(s,r);
  if(free>=0) return {free,{}};
  std::vector<std::pair<double,Move>> candidates;
  for(int p:this->candidates(r)) {
    auto victims=conflicts(s,r,p); auto e=eligible(s,r,victims);
    if(e.first) { work.add("candidate_records"); candidates.push_back({e.second,{p,victims}}); }
  }
  if(candidates.empty()) return {-1,{}};
  work.add("candidate_selection_comparisons",candidates.size()-1);
  return std::min_element(candidates.begin(),candidates.end(),[](const auto &a,const auto &b){return a.first<b.first;})->second;
}
std::pair<State,Move> Engine::select(const State &s) {
  ++stats["search_invocations"];
  struct Entry { double score=0; std::uint64_t serial=0; State leaf,root; Move move; bool has_root=false; };
  try {
    work.begin(problem.config); std::uint64_t serial=0;
    std::vector<Entry> beam(1); beam[0].leaf=s;
    auto retain=[&](std::vector<Entry> entries) {
      auto n=entries.size(); work.add("beam_sort_units",sort_units(n)); work.add("pruning_tests",n);
      std::sort(entries.begin(),entries.end(),[](const auto &a,const auto &b){return std::tie(a.score,a.serial)<std::tie(b.score,b.serial);});
      if(n>std::size_t(problem.config.width)) {
        stats["discarded_nodes"]+=n-problem.config.width; entries.resize(problem.config.width);
      }
      if(observer) {
        Event event; event.kind="retain";
        for(const auto &e:entries) { event.scores.push_back(e.score); event.serials.push_back(e.serial); event.moves.push_back(e.move); }
        observer(event);
      }
      return entries;
    };
    auto expand=[&](const Entry &entry,bool quiescence,std::vector<Entry> &children) {
      work.add("budget_checks"); work.add("search_expansions");
      if(quiescence) { work.add("quiescence_expansions"); ++stats["quiescence_expansions"]; }
      for(const auto &m:ordered_moves(entry.leaf)) {
        State child=transaction(entry.leaf,m,true); double score=evaluate(child); ++serial;
        Entry e; e.score=score; e.serial=serial; e.leaf=child;
        e.root=entry.has_root ? entry.root : child; e.move=entry.has_root ? entry.move : m; e.has_root=true;
        children.push_back(std::move(e));
      }
    };
    for(int d=0;d<problem.config.depth;++d) {
      std::vector<Entry> children;
      for(const auto &e:beam) { if(e.leaf.queue.empty()) children.push_back(e); else expand(e,false,children); }
      beam=retain(std::move(children));
    }
    for(int d=0;d<problem.config.quiescence_depth;++d) {
      std::vector<Entry> children; bool active=false;
      for(const auto &e:beam) {
        work.add("quiescence_checks");
        if(!e.leaf.queue.empty() && e.leaf.unresolved.count(e.leaf.queue[0])) { active=true; expand(e,true,children); }
        else children.push_back(e);
      }
      if(!active) break;
      beam=retain(std::move(children));
    }
    work.add("candidate_selection_comparisons",beam.size()-1);
    auto best=std::min_element(beam.begin(),beam.end(),[](const auto &a,const auto &b){return std::tie(a.score,a.serial)<std::tie(b.score,b.serial);});
    work.active=false;
    if(observer) observer({"select",best->root,{best->move},{},{}});
    return {best->root,best->move};
  } catch(const BudgetExhausted &) { ++stats["budget_exhaustions"]; work.active=false; }
  catch(...) { work.active=false; throw; }
  ++stats["fallback_decisions"]; auto m=greedy_move(s); auto child=transaction(s,m);
  if(observer) observer({"select",child,{m},{},{}});
  return {child,m};
}
Result Engine::run() {
  State s=initial(); std::vector<Decision> trace;
  if(problem.target_aware) for(const auto &key:{"free_decisions","direct_assignments","search_with_free","voluntary_spills_free","evictions_free"}) stats[key]=0;
  while(!s.queue.empty()) {
    int r=s.queue[0]; bool retry=s.attempted.count(r); work.add("trigger_checks");
    int available=(problem.target_aware || problem.config.trigger=="conflict_triggered") ? free_register(s,r) : -1;
    if(problem.target_aware && available>=0) ++stats["free_decisions"];
    int free=problem.config.trigger=="conflict_triggered" ? available : -1;
    std::pair<State,Move> selected;
    if(free>=0) { Move m{free,{}}; selected={transaction(s,m),m}; }
    else {
      if(problem.target_aware && available>=0) ++stats["search_with_free"];
      auto started=problem.target_aware ? std::chrono::steady_clock::now() : std::chrono::steady_clock::time_point();
      selected=select(s);
      if(problem.target_aware) search_seconds+=std::chrono::duration<double>(std::chrono::steady_clock::now()-started).count();
    }
    if(problem.target_aware) {
      if(free>=0) ++stats["direct_assignments"];
      if(available>=0 && selected.second.physical<0) ++stats["voluntary_spills_free"];
      if(available>=0 && !selected.second.victims.empty()) ++stats["evictions_free"];
    }
    work.add("commit_operations");
    if(retry) trace.push_back({"retry",r,{-1,{}}});
    auto &m=selected.second;
    trace.push_back({m.physical<0?"spill":m.victims.empty()?"assign":"evict_assign",r,m});
    s=std::move(selected.first);
  }
  for(std::size_t r=0;r<problem.values.size();++r) {
    if(s.assignments[r]==-2) throw std::logic_error("incomplete result");
    for(int n:problem.values[r].neighbors)
      if(s.assignments[r]>=0 && overlap(s.assignments[r],s.assignments[n])) throw std::logic_error("interference violation");
  }
  return {s,trace,stats,work,search_seconds};
}
}

namespace chessra {
void write_problem(std::ostream &out,const Problem &p,const std::string &operation) {
  const auto &c=p.config;
  out<<std::setprecision(17)<<"CHESSRA1 "<<operation<<'\n'<<p.values.size()<<' '<<p.k<<' '<<p.cap<<' '
     <<c.trigger<<' '<<c.risk<<' '<<c.depth<<' '<<c.width<<' '<<c.quiescence_depth<<' '
     <<c.global_work_budget<<' '<<c.decision_work_budget<<' '<<int(c.symmetry_reduction)<<'\n';
  auto vector=[&](const std::vector<int> &values){out<<values.size(); for(int v:values) out<<' '<<v;};
  for(const auto &v:p.values) {
    out<<std::quoted(v.name)<<' '<<v.start<<' '<<v.end<<' '; vector(v.uses); out<<' '; vector(v.neighbors);
    out<<' '<<v.weight<<' '<<v.penalty<<'\n';
  }
  out<<p.store<<' '<<p.reload<<' '<<p.program.size()<<'\n';
  for(const auto &i:p.program) {out<<i.dest<<' '<<i.frequency<<' '; vector(i.sources); out<<'\n';}
}
}
