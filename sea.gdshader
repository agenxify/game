shader_type spatial;
#include "res://atmosphere.gdshaderinc"
uniform sampler2D field:filter_linear,repeat_disable;
uniform sampler2D dome:source_color,repeat_enable;
uniform sampler2D reflection_map:source_color,filter_linear,repeat_disable;
uniform bool mirror_active;
uniform bool ultra=true;
uniform float clock;
uniform float swell=1.;
uniform vec4 wake;
varying vec3 p;
vec3 phase(vec2 q){
 return vec3(dot(q,vec2(.113,.17)),dot(q,vec2(.14,-.26)),dot(q,vec2(.52,.38)))+clock*vec3(1.41,1.72,-2.54);
}
float rock(vec2 q){return textureLod(field,(q+vec2(0.,3038.))/8196.+.5,0.).r;}
void vertex(){
 vec2 v=VERTEX.xz/4050.;
 VERTEX.xz*=.016+.984*v*v;
 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 vec3 a=phase(p.xz);
 float major_phase=dot(p.xz,vec2(.062,-.085))+1.016*clock;
 float cross_swell=dot(p.xz,vec2(.102,.036))-1.027*clock;
 float w=.81*sin(major_phase)+.128*cos(2.*major_phase+PI)+.43*cos(cross_swell)+.32*sin(a.x);
 w+=.23*cos(a.y)+.134*sin(a.z)+.118*cos(dot(p.xz,vec2(.28,.32))+2.05*clock)+.073*sin(dot(p.xz,vec2(.82,-.29))-2.91*clock);
 float depth=max(0.,-rock(p.xz));
 float surge=(depth-3.6)*.46;
 VERTEX.y=swell*w*(.16+.84*smoothstep(0.,8.,depth)+.21*exp(-surge*surge));
 p.y=VERTEX.y;
}
void fragment(){
 vec2 q=p.xz;
 vec3 a=phase(q);
 float depth=max(0.,p.y-rock(q));
 float primary=dot(q,vec2(.062,-.085))+1.016*clock;
 vec2 slope=(.81*cos(primary)+.256*sin(2.*primary))*vec2(.062,-.085);
 slope-=.43*sin(dot(q,vec2(.102,.036))-1.027*clock)*vec2(.102,.036);
 slope+=.32*cos(a.x)*vec2(.113,.17)-.23*sin(a.y)*vec2(.14,-.26)+.134*cos(a.z)*vec2(.52,.38);
 slope-=.118*sin(dot(q,vec2(.28,.32))+2.05*clock)*vec2(.28,.32);
 slope+=.073*cos(dot(q,vec2(.82,-.29))-2.91*clock)*vec2(.82,-.29);
 vec2 ripple=vec2(sin(q.x*2.1+q.y+clock*3.),cos(q.y*3.2-clock*3.6+sin(q.x)));
 float detail=1.-smoothstep(18.,96.,length(VERTEX));
 slope=slope*swell*(.36+.64*smoothstep(.0,6.,depth))+.027*ripple*detail;
 slope+=.035*sin(q.yx*.41+sin(q*.18+clock*.31)*2.+clock*.5);
 slope+=.021*sin(q.yx*1.73+clock+sin(q*.57+clock))*(.35+.65*detail);
 vec3 n=normalize(vec3(-slope.x,1.,-slope.y));
 NORMAL=(VIEW_MATRIX*vec4(n,0.)).xyz;
 vec3 v=normalize((INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz);
 vec3 r=reflect(-v,n);
 vec3 reflection=horizon(dome,r);
 // Trace the reflected ray through the same height field used by collision.
 if(ultra&&r.y<.62){
  float t=1.3;
  for(int i=0;i<23;i++){
   vec3 hit=p+r*t;
   float ground=rock(hit.xz);
   if(ground>.0&&ground>hit.y){
    reflection=mix(vec3(.006,.012,.017),vec3(.081,.129,.067),day)*(.68+.32*sin(ground*.27));
    break;
   }
   t=t*1.26+1.;
  }
 }
 if(mirror_active){
  vec2 uv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+clamp(slope,-.55,.55)*vec2(.078,.11);
  reflection=mix(reflection,texture(reflection_map,uv).rgb,.62*(1.-smoothstep(85.,210.,length(VERTEX))));
 }
 vec2 bow=q-wake.xy;
 float trail=dot(bow,vec2(sin(wake.z),cos(wake.z)));
 float side=abs(dot(bow,vec2(cos(wake.z),-sin(wake.z))));
 float foam=wake.w*(1.-smoothstep(1.,33.,trail))*smoothstep(-1.,2.,trail)*(1.-smoothstep(0.,1.85,abs(side-1.-trail*.26)));
 float edge=depth+.19*ripple.y+.15*sin(2.7*q.x+clock);
 float curl=smoothstep(.19,.71,p.y/swell)*(1.-smoothstep(1.,6.,depth));
 foam+=max(1.-smoothstep(.1,.84,edge),curl*(.78+.21*ripple.x));
 float lace=.5+.23*ripple.y+.19*sin(dot(q,vec2(3.71,6.71))+ripple.x*3.)+.08*sin(clock+q.x*16.);
 foam+=smoothstep(1.33,1.79,p.y/swell)*(.29+.62*lace);
 foam+=smoothstep(.39,.92,p.y/swell)*smoothstep(.3,.66,lace)*(1.-smoothstep(2.,8.,depth))*.79;
 float breaker=sin(4.*depth-clock*2.3+sin(q.x*.34+q.y*.16));
 foam+=smoothstep(.47,.95,breaker)*(1.-smoothstep(.55,3.7,depth))*.83;
 foam=clamp(foam*(.59+.62*lace),0.,1.);
 float fresnel=.046+.56*pow(1.-clamp(dot(n,v),0.,1.),4.);
 ALBEDO=mix(mix(vec3(.016,.57,.52),vec3(.004,.103,.196),1.-exp(-depth*.29)),vec3(.72,.83,.85),foam);
 vec3 sunbeam=normalize(day>.5?sun_dir:-sun_dir);
 float sparkle=pow(max(0.,dot(r,sunbeam)),210.);
 EMISSION=(reflection*fresnel+mix(vec3(.34,.51,.8),vec3(1.,.89,.61),day)*sparkle*(1.-cover*.78))*(1.-foam);
 ROUGHNESS=.218+foam*.54;
 ALPHA=clamp(.17+fresnel+.86*(1.-exp(-depth*.37))+foam,.2,1.);
}
