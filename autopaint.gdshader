shader_type spatial;
uniform sampler2D grit:filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D panorama:filter_linear_mipmap,repeat_enable;
uniform float night;
uniform float wet;
varying vec3 local;
varying vec3 face;
void vertex(){
 local=VERTEX;
 face=NORMAL;
}
void fragment(){
 vec2 uv=abs(face.y)>.55?local.xz:vec2(local.x+local.z,local.y);
 float speck=texture(grit,uv*3.7).r;
 float grime=texture(grit,uv*.49).g;
 float scratch=smoothstep(.75,.97,texture(grit,uv*vec2(.28,16.)).g)*.22;
 float dirt=pow(1.-smoothstep(.25,.82,local.y),2.)*grime;
 float fres=pow(1.-max(dot(NORMAL,VIEW),0.),4.);
 vec3 r=(INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).xyz;
 vec2 env=vec2(atan(r.x,r.z)/TAU+.5,acos(clamp(r.y,-1.,1.))/PI);
 vec3 sky=min(vec3(3.),textureLod(panorama,env,2.6).rgb);
 vec3 color=COLOR.rgb;
 float id=COLOR.a;
 bool glass=id<.63&&id>.47;
 bool metal=id>.68&&id<.81;
 bool lamp=id<.28;
 float coat=glass?.28:.86;
 ALBEDO=mix(color*(.94+.09*speck),vec3(.21,.165,.108),dirt*.26)+scratch*.045;
 ROUGHNESS=clamp((glass?.108:.235)+dirt*.31+scratch+.086*(speck-.5)-.072*wet,.055,.88);
 METALLIC=metal?.85:(glass?.22:.39);
 CLEARCOAT=coat;
 CLEARCOAT_ROUGHNESS=.13;
 SPECULAR=.52;
 EMISSION=sky*(glass?.27:.068)*(.21+.79*fres)*(1.-.95*night)*(1.-dirt*.7);
 if(lamp){EMISSION=color*(.34+2.65*night);}
 AO=1.-dirt*.28;
}
