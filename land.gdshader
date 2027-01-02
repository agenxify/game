shader_type spatial;
uniform sampler2D roads:filter_linear,repeat_disable;
uniform sampler2D meadow:source_color,filter_linear_mipmap_anisotropic;
uniform sampler2DArray color_maps:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2DArray relief_maps:filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D ground037_alb_ht:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D ground037_nrm_rgh:filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D rock023_alb_ht:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D rock023_nrm_rgh:filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D reflection_map:source_color,filter_linear, repeat_disable;
uniform vec4 mirror_plane;
uniform bool mirror_active;
float hash21(vec2 q){
 vec3 r=fract(q.xyx*vec3(.1031,.103,.0973));
 r+=dot(r,r.yzx+33.33);
 return fract((r.x+r.y)*r.z);
}
float value_noise(vec2 q){
 vec2 i=floor(q),f=fract(q);
 f=f*f*(3.-2.*f);
 return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),mix(hash21(i+vec2(0.,1.)),hash21(i+1.),f.x),f.y);
}
uniform float snow;
uniform float wet;
uniform float showers;
uniform sampler2D tracks:filter_linear,repeat_disable;
uniform vec2 track_origin;
varying vec3 p;
varying vec3 n;
void vertex(){
 n=NORMAL;
 float d=textureLod(roads,(VERTEX.xz+vec2(4096.5,7134.5))/8192.,0.).r*42.5;
 VERTEX.y+=snow*mix(.031,.146,smoothstep(4.,8.,d))*smoothstep(.21,.94,n.y)*smoothstep(.0,1.,VERTEX.y);
 p=VERTEX;
}
void fragment(){
 vec2 q=p.xz;
 vec2 info=texture(roads,(q+vec2(4096.5,7134.5))/8192.).rg;
 float d=info.x*42.5;
 float kind=round(info.y*5.);
 float width=kind==4.?2.55:(kind==0.?4.75:3.95);
 vec3 cover=texture(meadow,q*.24).rgb;
 float variation=texture(meadow,q*.008).g;
 float crag=smoothstep(.08,.36,1.-n.y);
 float port=(1.-smoothstep(38.,74.,abs(q.x)))*smoothstep(405.,465.,q.y)*(1.-smoothstep(542.,550.,q.y));
 float coast=(1.-smoothstep(3.8,6.1,p.y+variation*.52-.25))*mix(.18,1.,max(smoothstep(405.,450.,q.y),1.-smoothstep(2.4,4.7,p.y)));
 float dune=smoothstep(2350.,3000.,q.x)*(1.-smoothstep(-3000.,-1940.,q.y))*(1.-smoothstep(158.,204.,p.y));
 float layer=crag>.49?6.:(coast>.42&&port<.5?7.:5.);
 vec2 proj=q;
 if(crag>.5)proj+=p.y*n.xz;
 vec3 base=vec3(proj/7.,layer);
 vec4 surface=texture(color_maps,base);
 vec4 relief=texture(relief_maps,base);
 if(layer==5. || layer==6.){
  vec2 at=proj/4.7;
  vec4 diffuse=layer==5.?texture(ground037_alb_ht,at):texture(rock023_alb_ht,at);
  vec4 normalmap=layer==5.?texture(ground037_nrm_rgh,at):texture(rock023_nrm_rgh,at);
  surface=vec4(diffuse.rgb*(layer==5.?vec3(.29,.54,.34):vec3(.68))*mix(.81,1.14,variation),normalmap.a);
  relief=vec4(normalmap.rg,diffuse.a,.96);
 }
 if(layer==7.)surface.rgb=mix(surface.rgb,vec3(.83,.63,.38)*(.76+.49*relief.z),.62);
 if(layer==5.)surface.rgb=mix(surface.rgb,vec3(.47,.22,.096)*(.76+.4*variation),dune*.93);
 if(layer==6.)surface.rgb*=.52+.37*texture(meadow,proj*.026).r;
 float patch=smoothstep(0.,.5,variation);
 surface.rgb*=mix(.84,1.21,patch);
 float road=1.-smoothstep(width-.21,width+.27,d+relief.b*.32-.16);
 vec3 uv=vec3(q/6.,kind);
 vec4 paving=texture(color_maps,uv);
 vec4 bump=texture(relief_maps,uv);
 float aa=max(.025,fwidth(d));
 float paint=(1.-smoothstep(.05,.05+aa,d))*smoothstep(.2,.5,fract((q.x+q.y)*.125));
 float stripe=1.-smoothstep(.06,.06+aa,abs(d-width+.51));
 if(kind<.1)paving.rgb+=(paint*vec3(.78,.47,.08)+stripe*.49)*clamp(.17/aa,0.,1.)*bump.a;
 surface=mix(surface,paving,road);
 relief=mix(relief,bump,road);
 // Stone promenades alternate with planted strips along the harbor.
 float walk=abs(abs(q.x)-11.);
 float plaza=port*(1.-smoothstep(1.45,1.6,walk));
 vec3 blocks=vec3(q/6.,3.);
 surface=mix(surface,texture(color_maps,blocks),plaza);
 relief=mix(relief,texture(relief_maps,blocks),plaza);
 float tyre=(1.-smoothstep(.06,.4,abs(d-1.36)))*road;
 float amount=smoothstep(.0,.38,max(snow,smoothstep(238.,351.,p.y+variation*87.+38.*sin(q.x*.014+sin(q.y*.012))))*1.24+variation*.26-relief.z*.39-.1*road-.19*tyre)*smoothstep(.43,.84,n.y);
 vec2 mark=(q-track_origin)/64.+.5;
 float rut=texture(tracks,mark).r*(1.-smoothstep(.41,.49,max(abs(mark.x-.5),abs(mark.y-.5))));
 amount*=1.-rut*.67;
 vec3 ice=vec3(q/5.,8.);
 surface=mix(surface,texture(color_maps,ice),amount);
 relief=mix(relief,texture(relief_maps,ice),amount);
 float water=max(wet,1.-smoothstep(.05,1.4,p.y))*(1.-amount);
 float puddle=smoothstep(.41,.84,water+.52*variation-relief.b*.53)*(1.-crag);
 if(q.x>-1540.&&q.x<350.&&q.y>-1880.&&q.y<460.){
  vec2 tiles=abs(fract(q*.58)-.5);
  float seam=smoothstep(.473,.499,max(tiles.x,tiles.y));
  float kerb=1.-smoothstep(.08,.23,abs(d-5.04));
  vec3 cement=vec3(.41,.415,.398)*(.74+.36*cover.r-.27*seam+.38*kerb);
  surface.rgb=mix(surface.rgb,cement,smoothstep(4.64,4.9,d)*(1.-smoothstep(8.96,9.13,d))*(1.-amount));
 }
 float tar=road*(1.-amount)*step(kind,.1);
 vec2 slope=(relief.rg-.5)*1.15*(1.-puddle*.87);
 float rough=mix(surface.a*(1.-water*.47),.09,puddle);
 float cavity=relief.a;
 if(tar>.001){
  float near_mix=1.-smoothstep(8.,32.,length(VERTEX));
  float grit=(value_noise(q*94.)-.5)*near_mix;
  float patchiness=value_noise(q*.59)+.33*value_noise(q*4.7);
  float crack=1.-smoothstep(.001,.019,abs(value_noise(q*1.71+patchiness*.51)-.52));
  crack*=near_mix*smoothstep(.47,.93,patchiness);
  float wear=.79+patchiness*.23+grit*.49-crack*.49-.12*tyre;
  surface.rgb*=mix(1.,wear,tar);
  cavity*=1.-tar*(crack*.43+max(0.,-grit)*.21);
  float film=smoothstep(.14,1.16,water*(.29+.89*patchiness+.11*tyre));
  rough=mix(rough,mix(clamp(.63+grit*.31+surface.a*.19,.38,.97),.068,film),tar);
  slope+=vec2(grit,value_noise(q*66.+.38)-.5)*.125*tar*near_mix*(1.-.83*film);
  if(showers>.01 && near_mix>.0){
   vec2 drop=q*2.8;
   vec2 cell=floor(drop);
   float age=fract(TIME*1.63+hash21(cell));
   vec2 center=fract(drop)-.29-.42*vec2(hash21(cell+2.),hash21(cell-4.));
   float radius=length(center);
   float ring=sin(71.*(radius-age*.34))*exp(-26.*abs(radius-age*.34));
   slope+=showers*film*near_mix*ring*(1.-age)*center/max(.01,radius)*.118;
  }
  if(mirror_active){
   vec2 uv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+slope*.077;
   float fade=(1.-smoothstep(.08,1.85,abs(dot(p,mirror_plane.xyz)-mirror_plane.w)))*(1.-smoothstep(58.,126.,length(VERTEX)));
   float grazing=pow(1.-abs(dot(NORMAL,VIEW)),3.);
   vec2 streak=vec2(.0015,.005)*(1.5-film);
   vec3 mirrored=texture(reflection_map,uv).rgb*.5;
   mirrored+=.25*(texture(reflection_map,uv+streak).rgb+texture(reflection_map,uv-streak).rgb);
   float glaze=tar*fade*film*(.32+.6*grazing);
   // The reflected viewport has already been exposed and tone mapped.
   #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
   EMISSION=mirrored*glaze*1.33;
   #else
   EMISSION=mirrored*glaze*.29;
   #endif
   surface.rgb*=1.-glaze;
  }
 }
 AO=clamp(cavity,0.,1.);
 ALBEDO=surface.rgb*cavity*.78*(1.-.39*water);
 ROUGHNESS=rough;
 NORMAL=normalize(mat3(VIEW_MATRIX)*(n+vec3(slope.x,0.,slope.y)));
}
