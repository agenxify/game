shader_type spatial;
render_mode cull_disabled;
uniform sampler2D needles:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D leaves:source_color,filter_linear_mipmap_anisotropic;
uniform float snow;
uniform float wet;
uniform float wind;
varying float altitude;
void vertex(){
 altitude=MODEL_MATRIX[3].y;
 VERTEX.x+=sin(TIME*1.2+MODEL_MATRIX[3].x)*wind*.014*pow(max(0.,VERTEX.y),2.);
}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 vec3 base=COLOR.rgb;
 float up=max(0.,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
 float cold=max(snow,smoothstep(239.,329.,altitude));
 if(COLOR.a>.8){
  base*=.58+.44*texture(leaves,UV*vec2(.74,.084)).r+.16*sin(71.*UV.x+sin(UV.y));
 }else{
  if(COLOR.a>.36){
   vec4 a=texture(needles,UV);
   if(a.a<.42)discard;
   base*=a.rgb*1.31;
  }else{
   float cover=texture(leaves,UV).g;
   base*=.32+cover*1.3;
   if(cover<.084)discard;
  }
  BACKLIGHT=base*.29;
 }
 ALBEDO=mix(base*(1.-wet*.24),vec3(.84,.89,.93),smoothstep(.14,.94,cold*(up+.1)));
 ROUGHNESS=.85-wet*.34;
}
