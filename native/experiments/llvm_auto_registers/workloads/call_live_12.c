#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
extern uint64_t helper(uint64_t);
uint64_t a0=p[0]+seed*3u;
uint64_t a1=p[1]+seed*5u;
uint64_t a2=p[2]+seed*7u;
uint64_t a3=p[3]+seed*9u;
uint64_t a4=p[4]+seed*11u;
uint64_t a5=p[5]+seed*13u;
uint64_t a6=p[6]+seed*15u;
uint64_t a7=p[7]+seed*17u;
uint64_t a8=p[8]+seed*19u;
uint64_t a9=p[9]+seed*21u;
uint64_t a10=p[10]+seed*23u;
uint64_t a11=p[11]+seed*25u;
uint64_t h=helper(seed+n);
return h ^ (a0*5u) ^ (a1*7u) ^ (a2*9u) ^ (a3*11u) ^ (a4*13u) ^ (a5*15u) ^ (a6*17u) ^ (a7*19u) ^ (a8*21u) ^ (a9*23u) ^ (a10*25u) ^ (a11*27u);
}
