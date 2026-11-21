#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
uint64_t a=p[0]+seed,b=p[1],r=0;for(uint64_t i=0;i<n;++i){if((i^seed)&1)r=(r+a*3)^b;else r=(r+b*5)+a;a+=p[i&31];b^=r>>3;}return r;
}
