shader_type spatial;
render_mode cull_disabled,world_vertex_coords;
uniform sampler2D field:filter_linear,repeat_disable;
uniform sampler2D roads:filter_linear,repeat_disable;
uniform sampler2D lots:filter_nearest,repeat_disable;
uniform vec2 center;
uniform float snow;
uniform float wet;
uniform float wind;
uniform float daylight=1.;
varying float along;
varying float variety;
void vertex(){
 vec2 point=MODEL_MATRIX[3].xz;
 vec2 q=point-center;
 point=center+mod(q+40.,80.)-40.;
 vec2 uv=point+vec2(0.,3038.);
 float h=textureLod(field,uv/8196.+.5,0.).r;
 float d=textureLod(roads,uv/8192.+.500061035,0.).r*42.5;
 float in_town=textureLod(lots,uv/8192.+.5,0.).r;
 variety=.5+.5*sin(point.x*2.+point.y)*cos(point.y*.65);
 float clump=.5+.5*sin(point.x*.86+sin(point.y*.74)*2.)*cos(point.y*.94);
 variety=mix(variety,clump,.56);
 float port=step(abs(point.x),45.)*step(465.,point.y)*step(point.y,547.);
 float path=port*(1.-smoothstep(1.6,1.8,abs(abs(point.x)-11.)));
 float scale=(1.-smoothstep(24.,39.,length(point-center)))*smoothstep(4.9,6.1,d)*max(.62*port,smoothstep(2.5,4.2,h))*(1.-in_town)*(1.-path);
 vec2 field_a=abs(point-vec2(-2800.,-1258.));
 vec2 field_b=abs(point-vec2(2580.,-1718.));
 if((field_a.x<330.&&field_a.y<1000.)||(field_b.x<330.&&field_b.y<1000.)||h>235.||h<3.96||(point.y>413.&&h<5.33)||(point.x>2740.&&point.y< -2450.)||d<9.)scale=0.;
 VERTEX-=MODEL_MATRIX[3].xyz;
 along=VERTEX.y*2.8;
 VERTEX*=scale;
 VERTEX.y*=.36+clump*1.24+variety*.34-snow*.35;
 VERTEX.x+=VERTEX.y*wind*.46*sin(point.x+TIME*2.3+point.y*.5);
 VERTEX+=vec3(point.x,h-.04,point.y);
}
void fragment(){
 ALBEDO=mix(mix(vec3(.044,.084,.013),vec3(.24,.31,.056),variety)*(.3+along)*(1.-wet*.32),vec3(.75,.84,.92),snow);
 EMISSION=ALBEDO*.09*daylight;
 BACKLIGHT=ALBEDO*.34;
 ROUGHNESS=.91-wet*.31;
}
