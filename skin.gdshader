shader_type spatial;
render_mode cull_disabled, diffuse_burley;
void fragment(){
 if(!FRONT_FACING)NORMAL=-NORMAL;
 vec3 c=COLOR.rgb;
 float skin=smoothstep(.033,.13,c.r-c.b)*smoothstep(.1,.55,c.r);
 ALBEDO=c;
 ROUGHNESS=.72-.21*skin;
 // Diffusion in Forward+, with warm, thin-tissue transmission on GL.
 #if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
 SSS_STRENGTH=skin*.38;
 SSS_TRANSMITTANCE_COLOR=vec4(c*vec3(1.,.42,.28),1.);
 SSS_TRANSMITTANCE_DEPTH=.024;
 #endif
 BACKLIGHT=skin*c*vec3(.36,.138,.08);
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 EMISSION=c*vec3(.04,.012,.009)*skin*edge;
}
