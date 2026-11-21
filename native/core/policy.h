// Native transcription of search_allocator.py at 516862d9f9610f2ea648452bdf049eb41c75ff68.
#pragma once
#include <cstdint>
#include <map>
#include <set>
#include <string>
#include <vector>
#include <stdexcept>
#include <utility>
#include <functional>
#include <iosfwd>

namespace chessra {
using Counts = std::map<std::string, std::uint64_t>;
struct Config {
  std::string trigger = "conflict_triggered", risk = "sum";
  int depth = 2, width = 3, quiescence_depth = 2;
  std::uint64_t global_work_budget = 100000, decision_work_budget = 10000;
  bool symmetry_reduction = true;
};
struct Value {
  std::string name;
  int start = 0, end = 0;
  std::vector<int> uses, neighbors, ordered_neighbors;
  double weight = 0, penalty = 0;
  std::vector<int> candidates; // Target mode: ordered per-value legal colors, possibly empty.
  int availability = 1; // Target-derived pairwise nonaliasing capacity for priority.
};
struct Instruction {
  int dest = -1;
  std::vector<int> sources;
  double frequency = 1;
};
struct Problem {
  std::vector<Value> values; // Original Python insertion order, never identifier order.
  std::vector<Instruction> program;
  int k = 2, cap = 2;
  double store = 1, reload = 1;
  Config config;
  bool target_aware = false;
  std::vector<std::vector<bool>> aliases; // Dense physical colors sharing register units.
};
struct BudgetExhausted {};
struct Work {
  Counts counts;
  double search_spent = 0, decision_spent = 0;
  bool active = false;
  std::uint64_t global_limit = 0, decision_limit = 0;
  void add(const std::string &op, std::uint64_t n = 1);
  void heap(const std::string &op, std::size_t size);
  void begin(const Config &config);
};
// -2: pending; -1: whole-range spill; nonnegative: physical-register index.
struct State {
  std::vector<int> assignments, insertion_order, queue, eviction_counts;
  std::set<int> attempted, unresolved;
  std::uint64_t allocation_attempts = 0, evictions = 0, retries = 0;
};
struct Move {
  int physical = -1;
  std::vector<int> victims;
  bool operator==(const Move &b) const { return physical == b.physical && victims == b.victims; }
};
struct Event {
  std::string kind;
  State state;
  std::vector<Move> moves;
  std::vector<double> scores;
  std::vector<std::uint64_t> serials;
};
struct Decision { std::string action; int reg; Move move; };
struct Result {
  State state;
  std::vector<Decision> trace;
  Counts stats;
  Work work;
  double search_seconds = 0;
};
class Engine {
public:
  Problem problem;
  Work work;
  Counts stats;
  std::function<void(const Event &)> observer; // Diagnostics only; never charged.
  double search_seconds = 0;
  const std::vector<int> &candidates(int reg) const;
  bool overlap(int a, int b) const;
  explicit Engine(Problem p, bool prepare = true);
  State initial();
  bool before(int a, int b) const;
  std::vector<int> conflicts(const State &, int reg, int physical);
  std::pair<bool, double> eligible(const State &, int reg, const std::vector<int> &);
  int free_register(const State &, int reg);
  std::vector<Move> actions(const State &, int reg, bool symmetry = true);
  double displacement(const State &, int reg, const Move &);
  double evaluate(const State &);
  std::vector<Move> ordered_moves(const State &);
  State transaction(const State &, const Move &, bool speculative = false);
  Move greedy_move(const State &);
  std::pair<State, Move> select(const State &);
  Result run();
private:
  int priority(int reg);
  void assign(State &, int reg, int physical);
  void spill(State &, int reg);
  void evict(State &, int reg);
  void physical_check(int reg, int physical);
  std::vector<int> historical_candidates;
  void push(State &, int reg);
};
// CPython math.fsum semantics for finite nonnegative costs and signed ordering costs.
double accurate_sum(const std::vector<double> &values);
double python_sum(const std::vector<double> &values);
const std::map<std::string, double> &coefficients();
void write_problem(std::ostream &, const Problem &, const std::string &operation = "run");
}
