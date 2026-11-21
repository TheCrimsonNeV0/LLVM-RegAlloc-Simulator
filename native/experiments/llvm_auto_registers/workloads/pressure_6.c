#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
uint64_t a0=p[0]+seed*3u;
uint64_t a1=p[1]+seed*5u;
uint64_t a2=p[2]+seed*17u;
uint64_t a3=p[3]+seed*9u;
uint64_t a4=p[4]+seed*9u;
uint64_t a5=p[5]+seed*5u;
atomic_thread_fence(memory_order_seq_cst);
for(uint64_t i=0;i<n;++i){
a0=((a0<<1)^(a0>>3))+a1+i;
a1=((a1<<2)^(a1>>4))+a2+i;
a2=((a2<<3)^(a2>>5))+a3+i;
a3=((a3<<4)^(a3>>6))+a4+i;
a4=((a4<<5)^(a4>>7))+a5+i;
a5=((a5<<1)^(a5>>8))+a0+i;
}
return (a0*3u) ^ (a1*5u) ^ (a2*7u) ^ (a3*9u) ^ (a4*11u) ^ (a5*13u);
}
