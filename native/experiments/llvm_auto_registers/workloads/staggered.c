#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
uint64_t r=seed; for(uint64_t i=0;i<n;++i){uint64_t a=p[i&31],b=p[(i+1)&31],c=p[(i+2)&31];r=(r+a*3)^b;r=(r<<3)+(r>>11)+c;}return r;
}
