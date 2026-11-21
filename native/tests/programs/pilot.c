// Unsigned arithmetic makes the expected result independent of signed overflow.
__attribute__((noinline)) unsigned long chess_kernel(unsigned long a, unsigned long b) {
  return a + 4 * b + 5;
}
int main(void) {
  volatile unsigned long a = 3, b = 5;
  return chess_kernel(a, b) == 28 ? 0 : 1;
}
