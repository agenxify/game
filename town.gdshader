shader_type spatial;
uniform sampler2D stone:source_color,filter_linear_mipmap_anisotropic;
uniform float night;
uniform float wet;
uniform float snow;
varying vec3 p;
varying vec3 n;
varying float address;
float hash(vec2 v){
 vec3 v3=fract(vec3(v.xyx)*vec3(.1031,.1030,.0973));
 v3+=dot(v3,v3.yzx+33.33);
 return fract((v3.x+v3.y)*v3.z);
}
void vertex(){
 p=VERTEX;
 n=NORMAL;
 address=hash(MODEL_MATRIX[3].xz);
}
void fragment(){
 vec2 plane=abs(n.y)>.6?p.xz:vec2(p.x+p.z,p.y);
 float ch=COLOR.a;
 vec2 patch=ch<.7?vec2(.01,.51):vec2(.51,.01);
 vec3 grain=texture(stone,patch+abs(fract(plane*.176)-.5)*.96).rgb;
 float ice=smoothstep(.04,.89,snow+.18*grain.r)*step(.45,n.y)*step(2.4,p.y);
 vec3 base=COLOR.rgb*(.76+.48*grain);
 float rough=.76-wet*.27;
 if(ch>.87&&ch<.94){
  // Plaster on walls and ceilings, short pile on rugs.
  base=COLOR.rgb*(.872+.074*grain.g+.031*texture(stone,patch+abs(fract(plane*.96)-.5)*.96).r);
  rough=.9;
 }else if(ch>.78&&ch<.84){
  vec2 tile=abs(fract(plane*.32)-.5);
  float seam=smoothstep(.486,.5,max(tile.x,tile.y));
  base=COLOR.rgb*(.78+.23*grain.r)*(1.-.37*seam);
  rough=.49-wet*.29;
 }else if(ch>.26 && ch<.53){
  // Mullions, recessed rooms, blinds and curtains anchored to each address.
  bool tall=ch>.4;
  vec2 grid=tall?plane/vec2(2.53,3.65):plane/vec2(1.84,3.14);
  vec2 pane=fract(grid);
  vec2 id=floor(grid)+vec2(13.,17.)*address;
  float seed=hash(id);
  float lit=smoothstep(.68,.75,seed);
  float day=1.-night;
  vec2 edge=min(pane,1.-pane);
  float glass=smoothstep(.017,.039,edge.x)*smoothstep(.072,.102,edge.y);
  float blind=step(.43,hash(id+1.))*smoothstep(.97-.43*hash(id-1.),.99,pane.y);
  vec3 ray=(INV_VIEW_MATRIX*vec4(VIEW,0.)).xyz;
  float fres=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
  float reflection=clamp(.46+ray.y*-.69+.07*sin(plane.x*.37+address*8.),.14,1.);
  vec3 tint=mix(vec3(.87,.65,.42),vec3(.44,.64,.81),smoothstep(.58,.91,hash(id+8.)));
  float curtain=1.-smoothstep(.1,.36,edge.x+hash(id-6.)*.22);
  float wall=mix(.36,.93,smoothstep(.12,.85,pane.y));
  float shade=mix(1.,.39,curtain)*mix(1.,.31,blind);
  vec2 room=pane-.5+ray.xy*.11;
  float shade_lamp=exp(-length((room-vec2(.18,.26))*vec2(1.,2.))*8.);
  vec3 interior=tint*(wall*.376+shade_lamp*.51)*lit*shade;
  base=mix(vec3(.04,.065,.087),COLOR.rgb*reflection*.83,glass);
  EMISSION=glass*(interior*(night*.97+.024)+vec3(.027,.064,.088)*(.2+.8*fres)*(.66+day*1.87));
  METALLIC=.33*glass;
  rough=mix(.44,.17,glass)+.06*grain.g;
 }else if(ch>.53 && ch<.58){
  base=COLOR.rgb*.6;
  rough=.18;
  METALLIC=.6;
 }else if(ch<.23){
  EMISSION=COLOR.rgb*(.16+night*(ch<.13?3.7:(ch<.17?1.92:.54)));
  rough=.32;
 }
 float stain=smoothstep(.23,.78,grain.r)*exp(-max(0.,p.y)*.78);
 base*=1.-.27*stain;
 AO=clamp(.82+.23*grain.r-.28*stain,.35,1.);
 rough=clamp(rough+.072*(grain.g-.47),.065,.97);
 ALBEDO=mix(base,vec3(.81,.86,.95),ice);
 ROUGHNESS=rough;
}
