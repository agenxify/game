shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never, depth_test_disabled;
uniform sampler2D scene : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_map : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec2 sun_uv;
uniform float rays;
uniform float rain;
uniform float haze;
uniform bool local_ao;
uniform vec4 lights[8];
uniform int sources;

void vertex(){POSITION=vec4(VERTEX.xy,1.,1.);}
vec3 reconstruct(vec2 uv,mat4 inv){
 float z=textureLod(depth_map,uv,0.).r;
 #if CURRENT_RENDERER == RENDERER_COMPATIBILITY
 z=2.*z-1.;
 #endif
 vec4 v=inv*vec4(uv*2.-1.,z,1.);
 return v.xyz/v.w;
}
void fragment(){
 vec2 uv=SCREEN_UV;
 vec3 col=textureLod(scene,uv,0.).rgb;
 vec3 pos=reconstruct(uv,INV_PROJECTION_MATRIX);
 float dist=length(pos);
 vec3 ray=normalize(pos);
 float grain=fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711,.00584))));
 // Hemisphere obscurance. Ignore discontinuities beyond the local radius.
 vec3 norm=normalize(cross(dFdx(pos),dFdy(pos)));
 if(dot(norm,ray)>0.)norm=-norm;
 if(local_ao && dist<55.){
  float occ=0.;
  for(int i=0;i<10;i++){
   float angle=2.39996*float(i)+grain*.58;
   float radius=.07+.076*float(i);
   vec2 sample_uv=uv+vec2(cos(angle),sin(angle))*vec2(PROJECTION_MATRIX[0][0],PROJECTION_MATRIX[1][1])*radius/max(1.,-2.*pos.z);
   vec3 delta=reconstruct(sample_uv,INV_PROJECTION_MATRIX)-pos;
   float d=length(delta);
   occ+=max(0.,dot(norm,delta)/max(.001,d)-.14)*(1.-smoothstep(.06,1.18,d));
  }
  col*=1.-min(.38,occ*.124)*(1.-smoothstep(26.,55.,dist));
 }
 // Integrate sky visibility along the projected solar ray.
 if(rays>.001){
  vec2 walk=sun_uv-uv;
  float light=0.;
  for(int i=0;i<18;i++){
   float t=(float(i)+grain)/18.;
   vec2 at=uv+walk*t*.88;
   float sky=1.-smoothstep(.000005,.00015,textureLod(depth_map,at,0.).r);
   light+=sky*(1.-t)*step(0.,min(min(at.x,at.y),min(1.-at.x,1.-at.y)));
  }
  col+=vec3(1.,.754,.49)*light*rays*.033*exp(-3.4*length(walk))*smoothstep(1.,17.,dist);
 }
 // Analytic line integral of Gaussian fog around nearby lights, clipped at the surface.
 for(int i=0;i<8;i++){
  if(i>=sources)break;
  float t=dot(lights[i].xyz,ray);
  float sigma=1.3+rain*1.36;
  vec3 radial=(ray*t-lights[i].xyz)/sigma;
  float volume=exp(-dot(radial,radial))*smoothstep(-sigma,sigma,t)*smoothstep(-sigma,sigma,dist-t);
  col+=vec3(1.,.73,.45)*volume*(.023+.116*rain+.058*haze)*lights[i].w;
 }
 ALBEDO=col;
 ALPHA=1.;
}
