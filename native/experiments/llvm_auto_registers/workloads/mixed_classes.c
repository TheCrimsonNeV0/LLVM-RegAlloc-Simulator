#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
double x=(double)(p[0]&1023);uint64_t r=seed;for(uint64_t i=0;i<n;++i){x=x*1.0009765625+(double)(p[i&31]&1023)*0.125;r=(r<<1)^(r>>9)^p[(i+3)&31];}return ((uint64_t)x)^r;
}
