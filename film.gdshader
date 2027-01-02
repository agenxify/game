shader_type canvas_item;
render_mode unshaded;
uniform sampler2D scene:hint_screen_texture,filter_linear_mipmap,repeat_disable;
uniform float shutter;
uniform float rotation;
uniform vec2 axis;
uniform float night;
uniform float rain;
uniform bool quality;
void fragment(){
 vec2 uv=SCREEN_UV;
 vec2 r=uv-.5;
 vec3 col=textureLod(scene,uv,0.).rgb;
 if(shutter>.001){
  vec2 vel=(r*axis.y+vec2(.68*axis.x-.18*rotation,0.))*shutter;
  vel*=.074*smoothstep(.15,.54,length(r));
  for(int i=1;i<8;i++)col+=textureLod(scene,uv-vel*float(i)/7.,0.).rgb;
  col*=.125;
 }
 if(quality){
  vec3 halo=textureLod(scene,uv,2.2).rgb*.64+textureLod(scene,uv,4.).rgb*.36;
  col+=max(halo-.42,vec3(0.))*(.035+.37*night+.22*rain);
 }
 float l=dot(col,vec3(.2126,.7152,.0722));
 vec3 tint=mix(vec3(.951,1.009,1.047),vec3(1.039,1.008,.955),smoothstep(.09,.82,l));
 col=mix(vec3(l),col,1.054)*tint;
 col+=night*vec3(.019,.029,.04)*max(.0,1.-l*2.);
 col*=1.-.16*dot(r,r);
 COLOR=vec4(max(vec3(0.),col),1.);
}
