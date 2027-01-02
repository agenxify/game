shader_type spatial;
render_mode cull_disabled;
uniform sampler2D leaves:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2D grain:filter_linear_mipmap,repeat_enable;
uniform int species;
uniform float snow;
uniform float wet;
uniform float wind;
uniform float daylight=1.;
varying float altitude;
varying float shade;
varying vec3 local;
void vertex(){
 local=VERTEX;
 altitude=MODEL_MATRIX[3].y;
 float phase=dot(MODEL_MATRIX[3].xz,vec2(.46,.28));
 shade=.89+.17*sin(phase);
 float h=clamp(VERTEX.y*(species==2?.126:1.),0.,1.);
 float gust=sin(TIME*1.24+phase);
 VERTEX.x+=gust*wind*h*h*(species==2?.27:.019);
 if(COLOR.a<.8&&species<4){
  VERTEX.y+=(1.-UV.y)*wind*sin(TIME*2.6+phase+VERTEX.z*4.)*(species==2?.175:.009);
 }
}
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 float up=clamp(abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).y),0.,1.);
 float coat=max(snow,smoothstep(228.,331.,altitude));
 vec3 base=COLOR.rgb;
 if(COLOR.a>.8){
  float h=local.y*(species==2?1.:15.);
  vec2 p=vec2(UV.x*2.,h);
  float grain_a=texture(grain,p*vec2(1.,.46)).r;
  float ridges=texture(grain,p*vec2(3.,.095)).g;
  base*=.54+.65*grain_a+.38*ridges;
  if(species==1)base*=1.-.76*smoothstep(.58,.72,texture(grain,p*vec2(.31,2.6)).r);
  if(species==2)base*=.54+.55*smoothstep(.01,.19,fract(h*4.6+grain_a*.35));
  coat*=.08;
 }else{
  vec4 tex=texture(leaves,UV);
  if(tex.a<mix(.38,.165,smoothstep(26.,155.,length(VERTEX))))discard;
  base*=tex.rgb*shade;
  if(species==4||species==5)up=1.-UV.y*.64;
  if(species==0||species==4)base*=vec3(.94,1.02,.88);
  BACKLIGHT=base*.48;
  float load=texture(grain,UV*vec2(.67,.92)).g;
  // Match the coverage mask across linear and sRGB renderers.
  float density=tex.g;
  #if CURRENT_RENDERER != RENDERER_COMPATIBILITY
  density=1.055*pow(max(density,0.),1./2.4)-.055;
  #endif
  float patch=smoothstep(.14,.64,load*.78+density*.78);
  coat*=patch*(.47+.56*up)*(.84+.16*UV.x);
 }
 ALBEDO=mix(base*(1.-wet*.19),vec3(.79,.86,.94),smoothstep(.19,.95,coat));
 EMISSION=base*vec3(.066,.074,.054)*(1.-coat*.62)*daylight;
 ROUGHNESS=.83-wet*.32;
}
