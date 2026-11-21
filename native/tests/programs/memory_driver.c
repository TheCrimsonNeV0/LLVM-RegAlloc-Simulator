extern void chess_memory(unsigned long, unsigned long, unsigned long, volatile unsigned long *);
int main(void) {
  volatile unsigned long out[4] = {0,0,0,0};
  chess_memory(3,5,7,out);
  return out[0]!=7 || out[1]!=7 || out[2]!=23 || out[3]!=7;
}
