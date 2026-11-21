#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
uint64_t a=p[0]+seed,b=p[1],c=p[2],r=seed;for(uint64_t i=0;i<n;++i){uint64_t x=p[i&31]+a;for(uint64_t j=0;j<4;++j){r=(r+x*3)^b^(c+j);x+=r>>7;}b+=i;}return r+a+b+c;
}
