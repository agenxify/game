shader_type canvas_item;
uniform sampler2D heights:filter_linear,repeat_disable;
varying float terrain;
void vertex(){
 terrain=float(COLOR.r>.99&&COLOR.b>.99&&COLOR.g<.01);
}
void fragment(){
 if(terrain>.5){
  float h=texture(heights,UV).r;
  float slope=texture(heights,UV+vec2(.002)).r-h;
  float line=1.-smoothstep(.0,.055,abs(fract(h*.05)-.5));
  vec3 color=mix(vec3(.105,.21,.21),vec3(.39,.46,.39),smoothstep(4.,154.,h));
  color+=clamp(slope*.009,-.07,.07)-.052*line;
  color=mix(vec3(.45,.65,.61),color,smoothstep(.0,1.8,h));
  COLOR=vec4(color,smoothstep(-.8,.1,h));
 }else{
  COLOR=COLOR;
 }
}
