uniform vec3 sun_dir=vec3(.67,.68,-.3);
uniform float day=1.;
uniform float cover=.24;
uniform float drift=0.;
vec3 horizon(sampler2D atlas,vec3 ray){
 float y=clamp(ray.y,0.,1.);
 vec2 uv=vec2(atan(ray.x,ray.z)/TAU+.5+drift,.42-.41*y);
 vec3 clouds=texture(atlas,uv).rgb;
 clouds=mix(texture(atlas,uv+vec2(.23,0.)).rgb,clouds,smoothstep(.05,.14,abs(fract(uv.x)-.5)));
 float cloud=smoothstep(.09,.44,clouds.b*.84+cover*.47);
 float sunset=(1.-smoothstep(.0,.39,abs(sun_dir.y)))*day;
 vec3 daylight=mix(vec3(.61,.78,.91),vec3(.032,.234,.62),pow(y,.48));
 daylight=mix(daylight,vec3(1.,.32,.14),sunset*exp(-y*2.8));
 vec3 sky=mix(vec3(.002,.005,.014)+vec3(.012,.017,.026)*(1.-y),daylight,day);
 vec3 haze=mix(vec3(.012,.025,.04),vec3(.83,.85,.88)*(1.-cover*.68),day);
 float sun=length(ray-sun_dir);
 float moon=length(ray+sun_dir);
 sky+=vec3(1.,.83,.56)*day*(.68*exp(-7.*sun)+4.*(1.-smoothstep(.014,.019,sun)));
 sky+=vec3(.78,.86,1.)*(1.-day)*(.23*exp(-10.*moon)+1.1*(1.-smoothstep(.023,.026,moon)));
 sky+=vec3(.32,.06,.16)*sunset*exp(-abs(y-.17)*7.);
 return mix(sky,haze+clouds*(.14+.54*day),cloud*.97);
}
