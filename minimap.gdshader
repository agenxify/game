shader_type canvas_item;
uniform sampler2D heights:filter_linear,repeat_disable;
uniform sampler2D roads:filter_linear,repeat_disable;
uniform vec2 position_xz;
uniform float reach;
varying float map;
void vertex(){map=float(COLOR.r>.99&&COLOR.b>.99&&COLOR.g<.01);}
void fragment(){
 if(map>.5){
  vec2 q=(UV-.5)*2.;
  if(length(q)>1.)discard;
  vec2 p=position_xz+q*reach+vec2(0.,3038.);
  float h=texture(heights,p/8196.+.5).r;
  float d=texture(roads,p/8192.+.500061035).r*42.5;
  vec3 color=mix(vec3(.06,.22,.29),vec3(.19,.29,.23)+clamp(h*.001,0.,.19),step(0.,h));
  COLOR=vec4(mix(vec3(.83,.79,.62),color,smoothstep(3.,5.+reach*.01,d)),.94);
 }
}
