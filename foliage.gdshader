shader_type spatial;
render_mode cull_disabled;
uniform sampler2D pine:source_color,filter_linear_mipmap_anisotropic;
uniform bool stone;
uniform float snow;
uniform float wet;
uniform float wind;
varying float altitude;
void vertex(){
 altitude=MODEL_MATRIX[3].y;
 if(!stone)VERTEX.x+=sin(TIME*1.2+MODEL_MATRIX[3].x)*wind*.014*pow(1.-UV.y,2.);
}
void fragment(){
 vec4 c=texture(pine,stone?vec2(.51,.01)+UV*.48:UV);
 if(!stone&&c.a<.49)discard;
 float up=stone?max(0.,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y):1.-UV.y*.53;
 ALBEDO=mix(c.rgb*(1.-.24*wet),vec3(.83,.9,.94),smoothstep(.11,.95,max(snow,smoothstep(239.,329.,altitude))*(up+.21+c.g*.48)));
 ROUGHNESS=.87-wet*.35;
 if(!FRONT_FACING)NORMAL=-NORMAL;
}
