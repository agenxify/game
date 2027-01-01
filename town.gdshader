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
 if(COLOR.a<.4){
  base=COLOR.rgb;
  EMISSION=vec3(1.,.62,.29)*night*.85;
 }
 ALBEDO=mix(base,vec3(.86,.91,.98),amount);
 ROUGHNESS=COLOR.a<.4?.13:.82-wet*.27;
}
