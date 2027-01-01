shader_type spatial;
render_mode cull_disabled;
uniform float wind;
void vertex(){
 float tip=smoothstep(5.,8.,VERTEX.y);
 float a=TIME*1.75+MODEL_MATRIX[3].x;
 VERTEX.x+=tip*wind*.43*sin(a);
 VERTEX.y+=tip*.065*length(VERTEX.xz)*cos(a*1.3+VERTEX.z);
}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 ALBEDO=COLOR.rgb;
 ROUGHNESS=.78;
 BACKLIGHT=COLOR.rgb*.35;
}
