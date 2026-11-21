__attribute__((noinline)) void chess_memory(unsigned long a, unsigned long b,
                                           unsigned long anchor, volatile unsigned long *out) {
  out[0] = anchor;
  out[1] = anchor;
  out[2] = a + 4*b;
  out[3] = anchor;
}
