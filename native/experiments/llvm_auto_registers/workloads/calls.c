#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
extern uint64_t helper(uint64_t);uint64_t a=p[0]+seed,b=p[1];for(uint64_t i=0;i<n;++i){uint64_t x=helper(a+i);a=(a+x)^b;b+=p[i&31];}return a+b;
}
