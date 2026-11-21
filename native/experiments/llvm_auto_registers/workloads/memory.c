#include <stdint.h>
#include <stdatomic.h>
__attribute__((noinline)) uint64_t kernel(uint64_t n,uint64_t seed,volatile uint64_t *p) {
p[0]=p[0]; uint64_t a=p[1], b=p[2], c=p[3]; return (a+4*b)^c^seed^n;
}
