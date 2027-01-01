shader_type spatial;
render_mode cull_disabled,world_vertex_coords;
uniform sampler2D field:filter_linear,repeat_disable;
uniform sampler2D roads:filter_linear,repeat_disable;
uniform sampler2D lots:filter_nearest,repeat_disable;
uniform vec2 center;
uniform float snow;
uniform float wet;
uniform float wind;
varying float along;
varying float variety;
void vertex(){
 vec2 point=MODEL_MATRIX[3].xz;
 vec2 q=point-center;
 point=center+mod(q+40.,80.)-40.;
 vec2 uv=point+vec2(0.,1240.);
 float h=textureLod(field,uv/4100.+.5,0.).r;
 float d=textureLod(roads,uv/4097.+.5,0.).r*42.5;
 float in_town=textureLod(lots,uv/4096.+.5,0.).r;
 variety=.5+.5*sin(point.x*2.+point.y)*cos(point.y*.65);
 float port=step(abs(point.x),45.)*step(465.,point.y)*step(point.y,547.);
 float path=port*(1.-smoothstep(1.6,1.8,abs(abs(point.x)-11.)));
 float scale=(1.-smoothstep(24.,39.,length(point-center)))*smoothstep(4.9,6.1,d)*max(.62*port,smoothstep(2.5,4.2,h))*(1.-in_town)*(1.-path);
 vec2 field_a=abs(point-vec2(-1400.,-350.));
 vec2 field_b=abs(point-vec2(1280.,-580.));
 if((field_a.x<110.&&field_a.y<305.)||(field_b.x<110.&&field_b.y<305.)||h>120.||d<9.)scale=0.;
 VERTEX-=MODEL_MATRIX[3].xyz;
 along=VERTEX.y*2.8;
 VERTEX*=scale;
 VERTEX.y*=.64+variety*.85-snow*.54;
 VERTEX.x+=VERTEX.y*wind*.46*sin(point.x+TIME*2.3+point.y*.5);
 VERTEX+=vec3(point.x,h-.04,point.y);
}
void fragment(){
 ALBEDO=mix(mix(vec3(.044,.084,.013),vec3(.24,.31,.056),variety)*(.3+along)*(1.-wet*.32),vec3(.75,.84,.92),snow);
 ROUGHNESS=.91-wet*.31;
}
