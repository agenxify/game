shader_type spatial;
render_mode cull_disabled;
uniform float wind;
varying vec3 pos;
void vertex(){
 pos=VERTEX;
 float tip=smoothstep(5.,8.,VERTEX.y);
 float a=TIME*1.75+MODEL_MATRIX[3].x;
 VERTEX.x+=tip*wind*.43*sin(a);
 VERTEX.y+=tip*.065*length(VERTEX.xz)*cos(a*1.3+VERTEX.z);
}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 float rib=sin(29.*pos.y+pos.x*3.+pos.z*4.);
 float fold=sin(pos.x*67.+pos.z*89.+sin(pos.y*44.));
 ALBEDO=COLOR.rgb*(pos.y<6.5?.76+.14*rib+.11*fold:.84+.18*fold);

 ROUGHNESS=.78;
 BACKLIGHT=COLOR.rgb*.35;
}
