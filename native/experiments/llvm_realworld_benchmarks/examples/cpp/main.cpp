#include <array>
#include <cstdint>
#include <cstdlib>
#include <iostream>
static std::uint64_t shortest_paths(unsigned seed) {
 constexpr unsigned N=48;std::array<unsigned,N> dist;std::array<bool,N> used{};dist.fill(1000000);dist[0]=0;
 for(unsigned step=0;step<N;step++) {
  unsigned u=N;for(unsigned i=0;i<N;i++)if(!used[i]&&(u==N||dist[i]<dist[u]))u=i;
  used[u]=true;
  for(unsigned v=0;v<N;v++)if(!used[v]) {unsigned w=1+((u*131+v*17+seed*23)%97);if(dist[u]+w<dist[v])dist[v]=dist[u]+w;}
 }
 std::uint64_t h=0;for(auto x:dist)h=h*33+x;return h;
}
int main(int argc,char **argv) {
 unsigned long n=argc>1?std::strtoul(argv[1],nullptr,10):10000;std::uint64_t h=0;
 for(unsigned long i=0;i<n;i++)h+=shortest_paths(7331+(i&15));std::cout<<h<<'\n';return 0;
}
