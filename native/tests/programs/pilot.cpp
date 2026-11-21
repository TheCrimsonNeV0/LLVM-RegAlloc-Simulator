extern "C" __attribute__((noinline)) unsigned long chess_cpp_kernel(unsigned long a, unsigned long b) {
  return a + 4 * b + 5;
}
int main() {
  volatile unsigned long a = 3, b = 5;
  return chess_cpp_kernel(a, b) == 28 ? 0 : 1;
}
