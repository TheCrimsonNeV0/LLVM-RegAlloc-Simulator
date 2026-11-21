#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
uint64_t a0=p[0]+seed*9u;
uint64_t a1=p[1]+seed*17u;
uint64_t a2=p[2]+seed*9u;
uint64_t a3=p[3]+seed*3u;
uint64_t a4=p[4]+seed*17u;
uint64_t a5=p[5]+seed*17u;
uint64_t a6=p[6]+seed*17u;
uint64_t a7=p[7]+seed*17u;
uint64_t a8=p[8]+seed*5u;
uint64_t a9=p[9]+seed*3u;
uint64_t a10=p[10]+seed*3u;
uint64_t a11=p[11]+seed*9u;
uint64_t a12=p[12]+seed*3u;
uint64_t a13=p[13]+seed*17u;
atomic_thread_fence(memory_order_seq_cst);
for(uint64_t i=0;i<n;++i){
a0=((a0<<1)^(a0>>3))+a1+i;
a1=((a1<<2)^(a1>>4))+a2+i;
a2=((a2<<3)^(a2>>5))+a3+i;
a3=((a3<<4)^(a3>>6))+a4+i;
a4=((a4<<5)^(a4>>7))+a5+i;
a5=((a5<<1)^(a5>>8))+a6+i;
a6=((a6<<2)^(a6>>9))+a7+i;
a7=((a7<<3)^(a7>>3))+a8+i;
a8=((a8<<4)^(a8>>4))+a9+i;
a9=((a9<<5)^(a9>>5))+a10+i;
a10=((a10<<1)^(a10>>6))+a11+i;
a11=((a11<<2)^(a11>>7))+a12+i;
a12=((a12<<3)^(a12>>8))+a13+i;
a13=((a13<<4)^(a13>>9))+a0+i;
}
return (a0*3u) ^ (a1*5u) ^ (a2*7u) ^ (a3*9u) ^ (a4*11u) ^ (a5*13u) ^ (a6*15u) ^ (a7*17u) ^ (a8*19u) ^ (a9*21u) ^ (a10*23u) ^ (a11*25u) ^ (a12*27u) ^ (a13*29u);
}
