shader_type spatial;
uniform sampler2D stone:source_color,filter_linear_mipmap_anisotropic;
uniform float night;
uniform float wet;
uniform float snow;
varying vec3 p;
varying vec3 n;
void vertex(){p=VERTEX;n=NORMAL;}
void fragment(){
 vec2 plane=abs(n.y)>.6?p.xz:vec2(p.x+p.z,p.y);
 vec2 patch=vec2(.51,.01);
 if(COLOR.a<.7)patch=vec2(.01,.51);
 vec3 tex=texture(stone,patch+abs(fract(plane*.135)-.5)*.96).rgb;
 float amount=smoothstep(.04,.89,snow+.18*tex.r)*step(.45,n.y)*step(2.4,p.y);
 vec3 base=COLOR.rgb*(.58+tex*1.25);
 if(COLOR.a>.78 && COLOR.a<.84){
  vec2 tile=fract(plane*.073);
  float seam=smoothstep(.001,.009,min(tile.x,tile.y));
  base=COLOR.rgb*(.75+.25*tex.x)*mix(.62,1.,seam);
 }
 if(COLOR.a<.4){
  base=COLOR.rgb;
  EMISSION=vec3(1.,.62,.29)*night*.85;
 }
 if(COLOR.a>.41&&COLOR.a<.51){
  vec2 grid=plane/vec2(2.35,3.24);
  vec2 pane=fract(grid);
  float r=fract(sin(dot(floor(grid),vec2(39.41,73.8)))*631.42);
  float glass=step(.065,pane.x)*step(.17,pane.y)*step(pane.y,.91);
  float blinds=step(.55,r)*smoothstep(.75,.9,pane.y);
  glass*=1.-blinds*.6;
  base=mix(vec3(.05,.085,.115),COLOR.rgb*mix(.66,1.25,r),glass);
  EMISSION=night*glass*step(.69,r)*mix(vec3(.49,.77,1.),vec3(1.,.6,.26),fract(r*7.))*(.17+.38*fract(r*22.))*(.48+.52*pane.y);
  METALLIC=.54;
 }
 if(COLOR.a<.22)EMISSION=COLOR.rgb*(.4+night*2.1);
 ALBEDO=mix(base,vec3(.86,.91,.98),amount);
 ROUGHNESS=COLOR.a<.52?.13:.82-wet*.27;
}
