#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
return seed+4*p[0]+5+n;
}
