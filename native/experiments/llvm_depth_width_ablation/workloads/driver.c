#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
uint64_t kernel(uint64_t,uint64_t,volatile uint64_t*);
uint64_t reference_kernel(uint64_t,uint64_t,volatile uint64_t*);
uint64_t helper(uint64_t x){return ((x<<7)^(x>>11))*UINT64_C(6364136223846793005)+1;}
static double seconds(struct timespec t){return t.tv_sec+t.tv_nsec*1e-9;}
int main(int argc,char **argv){
 uint64_t n=argc>1?strtoull(argv[1],0,10):32,reps=argc>2?strtoull(argv[2],0,10):1;
 volatile uint64_t p[64],q[64];for(unsigned i=0;i<64;++i)p[i]=q[i]=(UINT64_C(1442695040888963407)*(i+1))^(UINT64_C(0xabcdf012));
 uint64_t gold[16];for(unsigned i=0;i<16;++i){gold[i]=reference_kernel(n,7331+i,q);uint64_t actual=kernel(n,7331+i,p);if(actual!=gold[i]){fprintf(stderr,"mismatch %u %llu %llu\n",i,(unsigned long long)actual,(unsigned long long)gold[i]);return 2;}}
 uint64_t expected=0,cycle=0;for(unsigned i=0;i<16;++i)cycle+=gold[i];expected=cycle*(reps/16);for(unsigned i=0;i<reps%16;++i)expected+=gold[i];
 uint64_t sum=0;struct timespec a,b;clock_gettime(CLOCK_MONOTONIC,&a);
 for(uint64_t i=0;i<reps;++i)sum+=kernel(n,7331+(i&15),p);
 clock_gettime(CLOCK_MONOTONIC,&b);if(sum!=expected)return 3;
 printf("%.9f %llu\n",seconds(b)-seconds(a),(unsigned long long)sum);return 0;
}
