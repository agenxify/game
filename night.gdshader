shader_type sky;
#include "res://atmosphere.gdshaderinc"
uniform sampler2D clouds:source_color,filter_linear_mipmap,repeat_enable;
void sky(){
 vec3 ray=EYEDIR;
 vec2 tile=ray.xz/(.4+max(0.,ray.y))*320.;
 float seed=fract(sin(dot(floor(tile),vec2(12.71,87.63)))*4375.545);
 float stars=step(.976,seed)*(1.-smoothstep(.0,.31,length(fract(tile)-.5)))*smoothstep(.02,.3,ray.y);
 COLOR=horizon(clouds,ray)+stars*(1.-day)*(1.-cover)*.51;
}
