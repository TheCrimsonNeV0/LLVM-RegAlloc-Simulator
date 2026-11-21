#include "kernel.h"
#include <stdio.h>
#include <stdlib.h>
int main(int argc,char **argv) {
 unsigned long n=argc>1?strtoul(argv[1],0,10):200000;uint64_t h=0;
 for(unsigned long i=0;i<n;i++) h+=mix_values(7331+(i&15));
 printf("%llu\n",(unsigned long long)h);return 0;
}
