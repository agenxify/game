shader_type spatial;
uniform sampler2D weave:source_color,filter_linear_mipmap_anisotropic;
uniform vec4 dye:source_color;
varying vec3 pos;
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-MODEL_MATRIX[3].xyz;}
void fragment(){
 vec2 uv=vec2(pos.x+.54*pos.z,pos.y);
 float thread=texture(weave,uv*2.8).r;
 float wear=texture(weave,uv*.41).g;
 float crease=sin(uv.y*122.+sin(uv.x*29.+uv.y*12.)*1.6);
 float relief=thread+.2*crease;
 ALBEDO=dye.rgb*(.52+.57*thread+.82*wear+.048*crease);
 ROUGHNESS=clamp(.53+thread+.1*crease,.34,.92);
 NORMAL=normalize(NORMAL+vec3(dFdx(relief),dFdy(relief),0.)*.31);
}
