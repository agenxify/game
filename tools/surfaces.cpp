// Bake periodic 4K surface maps. Run from project root with tools/bake.sh.
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <vector>
using namespace std;
using byte_t=unsigned char;
constexpr int N=4096;
struct Pixel { byte_t r,g,b,a; };
float hash2(int x,int y,int s){
 unsigned v=x*28201343u+y*33055559u+s*16981693u;
 v=(v^(v>>16))*0x7feb352dU; v=(v^(v>>15))*0x846ca68bU;
 return float(v^(v>>16))/4294967296.f;
}
float mixf(float a,float b,float t){return a+(b-a)*t;}
float clamp1(float t){return max(0.f,min(t,1.f));}
float smooth(float a,float b,float v){float t=clamp1((v-a)/(b-a));return t*t*(3-2*t);}
float frac(float x){return x-floorf(x);}
float noise(float x,float y,int nx,int ny,int s){
 x=frac(x)*nx;y=frac(y)*ny;
 int i=int(x),j=int(y),ii=(i+1)%nx,jj=(j+1)%ny;
 float u=smooth(0,1,x-i),v=smooth(0,1,y-j);
 return mixf(mixf(hash2(i,j,s),hash2(ii,j,s),u),mixf(hash2(i,jj,s),hash2(ii,jj,s),u),v)-.5f;
}
float edge(float x){return .5f-fabsf(frac(x)-.5f);}
byte_t channel(float c){return byte_t(clamp1(c)*255+.5f);}
void save(vector<Pixel>&data,int layer,const char* type){
 char path[128];sprintf(path,"terrain/%d-%s.bank",layer,type);
 FILE* f=fopen(path,"wb");
 for(int n=N;n;n/=2){
  fwrite(data.data(),4,n*n,f);
  for(int j=0;j<n/2;j++)for(int i=0;i<n/2;i++){
   int k=2*j*n+i*2;
   auto b=(byte_t*)data.data();
   for(int c=0;c<4;c++)b[(j*n/2+i)*4+c]=(b[k*4+c]+b[k*4+4+c]+b[(k+n)*4+c]+b[(k+n+1)*4+c]+2)/4;
  }
 }
 fclose(f);
}
int main(){
 const int colors[][3]={{68,70,72},{152,106,71},{150,142,124},{140,143,141},{144,104,72},{104,120,55},{113,111,104},{198,172,128},{228,237,244}};
 for(int m=0;m<9;m++){
  vector<Pixel> albedo(N*N),normal(N*N);vector<float> field(N*N);
  #pragma omp parallel for
  for(int j=0;j<N;j++)for(int i=0;i<N;i++){
   float x=float(i)/N,y=float(j)/N;
   int key=200*m+7;
   float speck=hash2(i,j,key)-.5f;
   float large=noise(x,y,6,6,key+1),medium=noise(x,y,27,27,key+2),fine=noise(x,y,122,122,key+3);
   float grit=noise(x,y,737,737,key+4),grain=noise(x,y,1792,1792,key+5);
   float stone=0,seed=0,crack=0;
   if(m<3||m==6||m==7){
    int count=m==0?760:m==6?9:m==7?89:m==1?124:228;
    float u=(x+(m==6?.036f*medium+.008f*fine:0))*count,v=(y+(m==6?.08f*large+.004f*fine:0))*count;
    int a=floorf(u),b=floorf(v);
    float d1=10,d2=10;
    for(int q=a-1;q<=a+1;q++)for(int r=b-1;r<=b+1;r++){
     int ix=(q+count)%count,iy=(r+count)%count;
     float dx=q+.1f+.8f*hash2(ix,iy,key+7)-u,dy=r+.1f+.8f*hash2(ix,iy,key+8)-v;
     float d=dx*dx+dy*dy;
     if(d<d1){d2=d1;d1=d;seed=hash2(ix,iy,key+9)-.5f;}
     else d2=min(d,d2);
    }
    stone=1-smooth(.018,.32f+.24f*seed,d1);
    crack=1-smooth(.005,m==6?.07:.18,d2-d1);
   }
   float shade=.36f*large+.3f*medium+.27f*fine+.28f*grit+.26f*grain+.16f*speck;
   float h=.46f+.15f*medium+.16f*fine+.18f*grit+.15f*grain+.07f*speck;
   float rough=.77f-.25f*grit+.1f*grain;
   float tint=medium*.04f;
   if(m==0){shade+=stone*(.23f+seed)-crack*.24f;h+=stone*.18f;rough-=.18f;}
   if(m==1||m==7){float pebble=stone*smooth(.15,.35,seed);h+=.23f*pebble;shade=shade*.63f+pebble*.25f; tint+=.045f*large;}
   if(m==2){shade+=seed*.72f+.07f*stone-.24f*crack;h+=.27f*stone-.18f*crack;}
   if(m==3||m==4){
    float u=x*(m==3?19:6),v=y*(m==3?32:38);
    float row=floorf(v);u+=hash2(int(row),1,key)*.6f;
    float joint=min(edge(u)*(m==3?1.5f:6.f),edge(v));
    float bevel=smooth(.012,.069,joint+(m==3?.025f:.004f)*grit);
    float cell=hash2(int(floorf(u))%(m==3?19:6),int(row),key+22)-.5f;
    shade=.54f*shade+cell*.36f-.47f*(1-bevel);h=h*.61f+bevel*.32f;
    if(m==4){
     float rings=noise(x,y+.0025f*large,27,937,key+11);
     shade+=rings*.38f+.16f*noise(x,y,8,211,key+12);h+=.09f*rings;
     float nail=1-smooth(.024,.041,hypotf(6*edge(u)-.13f,edge(v)-.21f));
     h-=nail*.14f;shade-=.48f*nail;
    }
   }
   if(m==5){
    float blade=noise(x+.05f*y+.003f*fine,y,2010,180,key+51);
    float leaf=noise(x,y+.003f*medium,260,1340,key+52);
    shade+=.56f*blade+.35f*leaf; h+=.21f*blade+.19f*leaf;tint+=.14f*large+.08f*leaf;
   }
   if(m==6){shade+=.25f*seed-.42f*crack;h+=.16f*seed-.29f*crack;}
   if(m==8){shade=.13f*shade;h=.5f+.21f*large+.15f*medium+.036f*grain+.041f*speck;rough=.73f+.21f*speck;}
   auto color=[&](int c){return channel(colors[m][c]/255.f*(1+shade)+(c==0?tint:c==2?-tint:0));};
   albedo[j*N+i]={color(0),color(1),color(2),channel(rough)};
   field[j*N+i]=clamp1(h);
  }
  #pragma omp parallel for
  for(int j=0;j<N;j++)for(int i=0;i<N;i++){
   auto H=[&](int x,int y){return field[((j+y)&4095)*N+((i+x)&4095)];};
   float x=(H(-1,0)-H(1,0))*1.64f,y=(H(0,-1)-H(0,1))*1.64f;
   float z=.5f/sqrtf(1+x*x+y*y);
   float cavity=.97f+.97f*(H(0,0)-.25f*(H(-7,0)+H(7,0)+H(0,-7)+H(0,7)));
   normal[j*N+i]={channel(.5f+x*z),channel(.5f+y*z),channel(H(0,0)),channel(cavity)};
  }
  save(albedo,m,"color");save(normal,m,"relief");
  fprintf(stderr,"Layer %d done\n",m);
 }
}
