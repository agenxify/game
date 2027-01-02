uniform vec3 sun_dir=vec3(.67,.68,-.3);
uniform float day=1.;
uniform float cover=.24;
uniform sampler2D panorama:filter_linear_mipmap,repeat_enable;
uniform float drift=0.;
vec3 horizon(sampler2D atlas,vec3 ray){
 float y=clamp(ray.y,0.,1.);
 vec2 uv=vec2(atan(ray.x,ray.z)/TAU+.5+drift,.42-.41*y);
 // Wrap the second panorama away from the longitude seam. Avoid implicit
 // gradient spikes when neighboring pixels straddle -PI and PI.
 vec3 clouds=textureLod(atlas,uv,0.).rgb;
 float seam=abs(atan(ray.x,-ray.z));
 vec2 alternate=vec2(atan(-ray.x,-ray.z)/TAU+.58+drift,uv.y);
 clouds=mix(textureLod(atlas,alternate,0.).rgb,clouds,smoothstep(.08,.44,seam));
 float cloud=smoothstep(.09,.44,clouds.b*.84+cover*.47);
 float sunset=(1.-smoothstep(.0,.39,abs(sun_dir.y)))*day;
 vec3 daylight=mix(vec3(.61,.78,.91),vec3(.017,.187,.63),pow(y,.48));
 daylight=mix(daylight,vec3(1.,.32,.14),sunset*exp(-y*2.8));
 vec3 sky=mix(vec3(.022,.047,.105)+vec3(.064,.082,.116)*(1.-y),daylight,day);
 vec3 haze=mix(vec3(.07,.095,.148),vec3(.83,.85,.88)*(1.-cover*.68),day);
 float sun=length(ray-sun_dir);
 float moon=length(ray+sun_dir);
 sky+=vec3(1.,.83,.56)*day*(.68*exp(-7.*sun)+4.*(1.-smoothstep(.014,.019,sun)));
 sky+=vec3(.78,.86,1.)*(1.-day)*(.23*exp(-10.*moon)+1.1*(1.-smoothstep(.023,.026,moon)));
 sky+=vec3(.32,.06,.16)*sunset*exp(-abs(y-.17)*7.);
 vec2 coord=vec2(atan(ray.x,ray.z)/TAU+.5+drift*.22,.407-asin(y)*.255);
 vec3 hdr=min(textureLod(panorama,coord,1.).rgb,vec3(5.));
 sky=mix(sky,hdr*vec3(.87,.98,1.12),(.19+.43*sunset)*day*smoothstep(.02,.24,y));
 vec3 result=mix(sky,haze+clouds*(.14+.54*day),cloud*.97);
 #if CURRENT_RENDERER != RENDERER_COMPATIBILITY
 // Night colors were authored on the sRGB display used by Compatibility.
 result=mix(pow(max(result,vec3(0.)),vec3(2.2)),result,day);
 #endif
 return result;
}
