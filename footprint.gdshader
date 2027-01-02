shader_type spatial;
render_mode unshaded,depth_draw_never,fog_disabled;
void fragment(){
 vec2 d=(UV-.5)*2.;
 ALBEDO=vec3(.009,.012,.018);
 ALPHA=.61*(1.-smoothstep(.16,1.,dot(d,d)));
}
