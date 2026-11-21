#include "kernel.h"
uint64_t mix_values(uint64_t seed) {
  uint64_t a[32];
  for (unsigned i=0;i<32;i++) { seed ^= seed<<13; seed ^= seed>>7; seed ^= seed<<17; a[i]=seed; }
  for (unsigned j=0;j<12;j++) for(unsigned i=0;i<32;i++) a[i]=(a[i]+a[(i+7)&31])^(a[(i+17)&31]>>3);
  uint64_t h=0;for(unsigned i=0;i<32;i++)h=(h*33)^a[i];return h;
}
