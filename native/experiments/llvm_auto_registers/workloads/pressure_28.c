#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
uint64_t a0=p[0]+seed*9u;
uint64_t a1=p[1]+seed*9u;
uint64_t a2=p[2]+seed*3u;
uint64_t a3=p[3]+seed*17u;
uint64_t a4=p[4]+seed*3u;
uint64_t a5=p[5]+seed*5u;
uint64_t a6=p[6]+seed*9u;
uint64_t a7=p[7]+seed*3u;
uint64_t a8=p[8]+seed*9u;
uint64_t a9=p[9]+seed*3u;
uint64_t a10=p[10]+seed*17u;
uint64_t a11=p[11]+seed*5u;
uint64_t a12=p[12]+seed*5u;
uint64_t a13=p[13]+seed*3u;
uint64_t a14=p[14]+seed*3u;
uint64_t a15=p[15]+seed*5u;
uint64_t a16=p[16]+seed*9u;
uint64_t a17=p[17]+seed*9u;
uint64_t a18=p[18]+seed*17u;
uint64_t a19=p[19]+seed*9u;
uint64_t a20=p[20]+seed*5u;
uint64_t a21=p[21]+seed*5u;
uint64_t a22=p[22]+seed*5u;
uint64_t a23=p[23]+seed*3u;
uint64_t a24=p[24]+seed*17u;
uint64_t a25=p[25]+seed*9u;
uint64_t a26=p[26]+seed*17u;
uint64_t a27=p[27]+seed*3u;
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
a13=((a13<<4)^(a13>>9))+a14+i;
a14=((a14<<5)^(a14>>3))+a15+i;
a15=((a15<<1)^(a15>>4))+a16+i;
a16=((a16<<2)^(a16>>5))+a17+i;
a17=((a17<<3)^(a17>>6))+a18+i;
a18=((a18<<4)^(a18>>7))+a19+i;
a19=((a19<<5)^(a19>>8))+a20+i;
a20=((a20<<1)^(a20>>9))+a21+i;
a21=((a21<<2)^(a21>>3))+a22+i;
a22=((a22<<3)^(a22>>4))+a23+i;
a23=((a23<<4)^(a23>>5))+a24+i;
a24=((a24<<5)^(a24>>6))+a25+i;
a25=((a25<<1)^(a25>>7))+a26+i;
a26=((a26<<2)^(a26>>8))+a27+i;
a27=((a27<<3)^(a27>>9))+a0+i;
}
return (a0*3u) ^ (a1*5u) ^ (a2*7u) ^ (a3*9u) ^ (a4*11u) ^ (a5*13u) ^ (a6*15u) ^ (a7*17u) ^ (a8*19u) ^ (a9*21u) ^ (a10*23u) ^ (a11*25u) ^ (a12*27u) ^ (a13*29u) ^ (a14*31u) ^ (a15*33u) ^ (a16*35u) ^ (a17*37u) ^ (a18*39u) ^ (a19*41u) ^ (a20*43u) ^ (a21*45u) ^ (a22*47u) ^ (a23*49u) ^ (a24*51u) ^ (a25*53u) ^ (a26*55u) ^ (a27*57u);
}
