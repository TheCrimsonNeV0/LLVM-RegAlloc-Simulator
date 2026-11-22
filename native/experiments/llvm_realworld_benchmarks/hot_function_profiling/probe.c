/* Stage-A profiling fixture, not an application-performance workload. */
#include <stdint.h>
#include <stdio.h>
__attribute__((noinline)) uint64_t profile_inner(uint64_t x) {
  for (unsigned i=0;i<1000000;i++) { x^=x<<13; x^=x>>7; x^=x<<17; }
  return x;
}
__attribute__((noinline)) uint64_t profile_outer(uint64_t x) {
  for(unsigned i=0;i<1000;i++)x=profile_inner(x);
  return x;
}
int main(void) { printf("%llu\n",(unsigned long long)profile_outer(7331)); return 0; }
