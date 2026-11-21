#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#ifndef KERNEL_SCALE
#define KERNEL_SCALE 5
#endif
#ifndef KERNEL_OFFSET
#define KERNEL_OFFSET 9
#endif
extern unsigned long chess_kernel(unsigned long, unsigned long);
static double seconds(struct timespec t) { return t.tv_sec + t.tv_nsec*1e-9; }
int main(int argc, char **argv) {
  unsigned long n=argc>1 ? strtoul(argv[1],0,10) : 10000000;
  unsigned long sum=0;
  struct timespec start,end;
  clock_gettime(CLOCK_MONOTONIC,&start);
  for(unsigned long i=0;i<n;++i) sum+=chess_kernel(i,i+1);
  clock_gettime(CLOCK_MONOTONIC,&end);
  unsigned long expected=KERNEL_SCALE*(n*(n-1)/2)+KERNEL_OFFSET*n;
  if(sum!=expected) return 1;
  printf("%.9f %lu\n",seconds(end)-seconds(start),sum);
  return 0;
}
