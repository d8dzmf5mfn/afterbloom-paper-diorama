shader_type canvas_item;
render_mode unshaded, blend_disabled;
uniform float travel;
uniform float elapsed;
uniform sampler2D skyline:filter_linear;
uniform sampler2D ground_map:filter_linear,repeat_disable;
uniform mat3 spin;
uniform vec2 aim;
uniform float bend;
uniform float radius;
uniform float zoom;
uniform float yscale;
uniform float north;
uniform vec2 view_size;
uniform float curve;
uniform float world_scale;
uniform vec2 source_offset;
uniform float ground_density;
uniform sampler2D coast:filter_linear,repeat_disable;
const vec2 MAP = vec2(3200.,1728.);
const vec3 KEY = vec3(-.554,-.495,.67);

float rnd(vec2 a){
	vec3 p=fract(a.xyx*vec3(.1031,.11369,.13787));
	p+=dot(p,p.yzx+19.19);
	return fract((p.x+p.y)*p.z);
}
float field(vec2 a) {
	vec2 i=floor(a), u=fract(a);
	u=u*u*(3.-2.*u);
	return mix(mix(rnd(i),rnd(i+vec2(1,0)),u.x),mix(rnd(i+vec2(0,1)),rnd(i+vec2(1)),u.x),u.y);
}
float fbm(vec2 p) {
	float v=0.;
	mat2 twist=mat2(vec2(1.65,1.31),vec2(-1.31,1.65));
	float amp=.52;
	for(int i=0;i<5;i++){
		v+=(field(p)-.5)*amp;
		p=twist*p+17.43;
		amp*=.5;
	}
	return v;
}
// Screen-space stipple lives on a two-pixel lattice. Only the transitions
// between adjacent ink shades use it. The sky stays still during the orbit.
float hatch(vec2 cell) {
	vec2 bit=mod(cell,2.);
	return .5*abs(bit.x-bit.y)+.25*bit.y-.375;
}
float pigment(float value,float levels,float ink) {
	return floor(value*levels+.5+ink)/levels;
}
vec3 sky(vec2 p,float t){
	vec2 cell=floor(p*.5);
	float d=hatch(cell);
	vec2 q=(cell+.5)*.002;
	float dust=fbm(q*vec2(2.8,5.1)+6.2);
	float haze=fbm(q*vec2(7.8,14.)+vec2(.38*dust,1.34*dust)+21.);
	float grain=fbm(q*vec2(27.,51.)+17.);
	float latitude=q.y+.34*q.x+dust*.46-.037;
	float arm=1.-smoothstep(.008,.36,abs(latitude+.085*haze));
	float density=arm*max(.04,.49+1.56*dust+.55*haze+.20*grain);
	float blue=smoothstep(-.27,.34,fbm(q*2.7+2.5)+.095*haze);
	vec3 bg=vec3(.045,.065,.127)+vec3(.038,.075,.106)*pigment(blue,6.,d*.56);
	bg+=vec3(.188,.146,.235)*pigment(density,9.,d*.71);
	float haze2=arm*smoothstep(.3,.86,density+.23*grain);
	bg+=vec3(.092,.041,.062)*pigment(haze2,5.,d*.67);

	float s=rnd(cell);
	float hot=rnd(cell+14.6);
	vec3 cold=vec3(.831,.953,.988);
	vec3 warm=vec3(1.,.897,.662);
	vec3 starlight=mix(cold,warm,step(.73,hot));
	float constellation=step(.9984-density*.0023,s);
	bg+=starlight*(.23+.46*rnd(cell+30.1))*constellation;
	float dust_stars=step(.988,rnd(cell+48.36))*arm*smoothstep(.1,.54,density);
	bg+=vec3(.20,.163,.191)*dust_stars;

	vec2 sector=floor((p+256.)/72.);
	vec2 center=floor((.2+.6*vec2(rnd(sector),rnd(sector+25.)))*36.);
	vec2 a=abs(mod(cell+128.,36.)-center);
	float power=rnd(sector+15.);
	float pulse=.78+.22*sin(t*(1.74+power)+rnd(sector+7.)*TAU);
	vec3 pearl=mix(cold,warm,step(.56,rnd(sector+8.8)));
	float point=1.-step(.5,a.x+a.y);
	float size=step(.835,power)+step(.948,power);
	float plus=(1.-step(.5,min(a.x,a.y)))*step(a.x,size)*step(a.y,size+step(1.5,size));
	float flare=plus*(1.-point)*(.61-.105*max(a.x,a.y));
	float gleam=step(1.5,size)*(1.-step(2.5,a.x+a.y))*.155;
	bg+=pearl*step(.645,power)*pulse*(.77*point+flare+gleam+.086*max(0.,1.-.215*length(a)));
	return bg;
}
// Sharp texel interiors close up. Integrate the pixel footprint at a distance.
vec3 sample_ground(vec2 p,vec2 footprint){
	p=p*ground_density+source_offset;
	vec2 f=clamp(footprint*ground_density,.01,6.);
	vec2 pa=p-.5;
	vec2 center=floor(pa)+.5+clamp((fract(pa)-.5)/f+.5,0.,1.);
	vec3 near=texture(ground_map,center/MAP).rgb;
	if(f.x<=1.0){return near;}
	vec3 acc=vec3(0.);
	for(int y=-1;y<=1;y++){
		for(int x=-1;x<=1;x++){
			acc+=texture(ground_map,(p+vec2(float(x),float(y))*max(vec2(0.),f-1.)*.41)/MAP).rgb;
		}
	}
	return mix(near,acc/9.,smoothstep(1.,1.8,f.x));
}
// Weather is projected on a second shell. Shear the prevailing current by latitude.
float vapour(vec2 at,float t){
	vec2 flow=at;
	flow.x-=t*.0137;
	flow.y+=.061*sin(flow.x*4.5+flow.y*2.1)+.048*sin(flow.x*2.6-1.2);
	vec2 v=flow*vec2(3.2,9.8);
	float curl=fbm(v*.68+3.3);
	float banks=fbm(v+vec2(1.31*curl,1.9*curl)+30.5);
	float fleeces=fbm(v*2.37+curl*3.5+5.);
	float x=banks+fleeces*.43+curl*.48;
	return x;
}
vec3 weather(vec2 q,vec3 col,float sun,float t){
	float d=length(q);
	float cover=smoothstep(.64,1.,d);
	float hole=smoothstep(.57,.91,d);
	if(q.y>.22) hole=max(hole,.43*smoothstep(.24,.67,q.y));
	float strength=smoothstep(.49,.79,travel)*hole*.67;
	vec2 v=floor(q*207.)/207.;
	float body=vapour(v,t)+cover*.093;
	float shadow=vapour(v-vec2(.019,.033),t);
	float crest=vapour(v-vec2(.006,.012),t)+cover*.093;
	float veil=smoothstep(.01,.14,body);
	float low=smoothstep(.133,.151,body);
	float mid=smoothstep(.204,.222,body);
	float high=smoothstep(.299,.315,body);
	float top=max(0.,low-smoothstep(.119,.15,crest));
	float sunlit=smoothstep(-.48,.66,sun);
	col*=1.-.255*strength*smoothstep(.093,.21,shadow);
	vec3 grey=mix(vec3(.245,.337,.548),vec3(.763,.828,.849),sunlit);
	vec3 white=mix(vec3(.577,.757,.87),vec3(1.,.957,.833),sunlit);
	float layer=clamp(.08+.51*mid+.39*high+.77*top,0.,1.);
	vec3 light=mix(grey,white,layer);
	return mix(col,light,strength*(.20*veil+.56*low+.17*mid+.11*top));
}
// Thin stationary bank contact and moving wave crests. The shore mask and
// sampling coordinates are fixed. Only phase, tint and facet lighting vary.
uniform sampler2D water_mask : filter_nearest, repeat_disable, hint_default_black;
uniform bool water_motion = true;
vec3 local_water(vec2 m,vec3 bed,float clock){
	vec2 uv=(m*ground_density+source_offset)/MAP;
	float coverage=texture(water_mask,uv).r;
	if(coverage<.5||!water_motion) return bed;
	float water=smoothstep(.035,.16,bed.b-bed.r);
	if(water<.01) return bed;
	vec2 p=floor(uv*MAP);
	vec2 d=1./MAP;
	float margin=min(min(texture(water_mask,uv+d*vec2(1.,0.)).r,texture(water_mask,uv-d*vec2(1.,0.)).r),
			min(texture(water_mask,uv+d*vec2(0.,1.)).r,texture(water_mask,uv-d*vec2(0.,1.)).r));
	float bank=1.-margin;
	float drift=sin(.047*p.x+.113*p.y+.64*clock);
	float swell=sin(.057*p.x+.52*p.y+1.21*drift-clock*1.32);
	float crest=sin(1.56*p.y-.084*p.x+.66*drift+clock*1.97);
	float cross_wave=sin(.72*p.y+.14*p.x+.72*swell-clock*1.02);
	float height=.52*swell+.29*crest+.19*cross_wave;
	float cluster=field(floor(p/vec2(15.,6.))*.81);
	float shine=smoothstep(.48,.91,.60*crest+.26*cross_wave+.18*swell+.21*drift);
	float foam=bank*smoothstep(.34,.93,swell+.22*drift);
	// Break bright strokes up at higher zoom. Do not shimmer above Nyquist.
	float gain=water*(1.-smoothstep(.28,.76,travel));
	vec3 c=bed+vec3(.014,.031,.036)*height;
	float glint=floor(6.*shine+.5)/6.*(.045+.19*cluster)+foam*.13;
	return mix(bed,mix(c,vec3(.82,.94,.94),glint),gain);
}

vec3 planet(vec2 uv){
	float z=bend;
	vec2 p=(uv-.5)*view_size;
	vec2 rel=p/radius+aim;
	vec4 houses=texture(skyline,uv);
	vec2 cell=floor(p*.5);
	vec2 ink_rel=(2.*cell+1.)/radius+aim;
	float phase=smoothstep(.49,.85,travel);
	float rr=length(ink_rel);
	float stipple=hatch(cell)*.64;
	float r=length(rel);
	vec3 back=vec3(0.);
	vec2 dir=rel/max(.0001,r);
	float light=dot(dir,KEY.xy);
	if(rr>1.){
		back=sky(p,elapsed);
		float glow=exp(-max(0.,rr-1.)*20.);
		float haze=mix(glow,pigment(glow,11.,stipple*.94),.71);
		back+=vec3(.04,.086,.12)*step(rr,1.012);
		back+=vec3(.098,.34,.57)*haze*(.63+.47*light)+vec3(.84,.631,.30)*haze*haze*max(0.,light);
		return back*(1.-houses.a)+houses.rgb;
	}
	float h=sqrt(clamp(1.-r*r,0.,1.));
	vec3 n=vec3(rel,h);
	float sun=dot(n,KEY);
	vec3 globe=transpose(spin)*n;
	float theta=atan(length(globe.xy),globe.z);
	float distance_on_map=curve*tan(min(1.48,theta/curve));
	vec2 surface=globe.xy*(distance_on_map/max(.000001,length(globe.xy)))/bend;
	mat2 turn=mat2(vec2(cos(north),-sin(north)),vec2(sin(north),cos(north)));
	vec2 m=(turn*(surface*vec2(1.,2./yscale)))*vec2(933.,466.5)*world_scale;
	vec2 scale=vec2(1.,1./yscale)/zoom;
	vec2 foot=scale*mix(vec2(1.),1.+rel*rel*(1./max(.13,h)-1.),z);
	vec3 land=local_water(m,sample_ground(m,foot),elapsed);
	if(travel<.08){return land*(1.-houses.a)+houses.rgb;}
	vec4 beach=texture(coast,m/world_scale/vec2(4096.,2304.)+.5);
	vec2 depths=floor(surface*168.)/168.;
	float drift=fbm(depths*vec2(4.,8.)+13.);
	float swells=fbm(depths*vec2(12.,24.)+drift*3.);
	float tone=pigment(drift+swells*.34,8.,stipple*.45);
	vec3 sea=vec3(.087,.252,.412)+vec3(.089,.173,.168)*tone;
	float edge=dot(abs(m)/world_scale,vec2(1./1536.,1./768.));
	vec3 shelf=mix(beach.rgb,sea,smoothstep(.94,1.15,edge));
	vec3 col=mix(land,shelf,max(beach.a,smoothstep(.97,1.,edge))*smoothstep(.08,.55,travel));
	// Use the ocean tones to confine open-water ripples to the shelf and sea.
	float ocean=smoothstep(.086,.17,col.b-col.r)*smoothstep(.044,.113,col.g-col.r);
	ocean*=smoothstep(.28,.43,length(surface))*phase*float(water_motion);
	vec2 wave_cell=surface*vec2(157.,185.);
	float wave=field((floor(wave_cell)+smoothstep(.32,.68,fract(wave_cell)))*vec2(.33,1.)+6.17);
	float hollow=smoothstep(.62,.74,wave)*smoothstep(-.06,.16,swells+.35*drift);
	col+=vec3(.052,.077,.079)*hollow*ocean;
	col=col*(1.-houses.a)+houses.rgb;
	col=mix(col,col*vec3(.33,.45,.58)+vec3(.014,.04,.10),z*(1.-mix(smoothstep(-.33,.44,sun),pigment(smoothstep(-.33,.44,sun),11.,stipple),phase*.47)));
	col+=vec3(.106,.075,.019)*z*smoothstep(.48,1.,sun)*r;
	vec2 shell=ink_rel/1.035;
	vec2 clouds=ink_rel/max(.0001,rr)*asin(clamp(length(shell),0.,1.));
	clouds+=vec2(.18*spin[0].z,.14*spin[1].z);
	if(travel>.485 && r>.44) col=mix(weather(clouds,col,sun,elapsed),col,houses.a*.42);
	float falloff=pow(1.-sqrt(max(.0,1.-rr*rr)),2.);
	float rim=mix(falloff,pigment(falloff,10.,stipple*.78),.69)*(1.-.96*houses.a);
	col=mix(col,vec3(.185,.50,.737)+vec3(.63,.39,.21)*max(0.,light),rim*.93);
	col+=vec3(.37,.21,.062)*max(0.,light)*pow(r,11.)*(1.-houses.a);
	col=mix(col,vec3(.497,.789,.891),step(.982,rr)*.18*(1.-houses.a));
	if(rr>.993 && houses.a<.45) col=mix(col,vec3(.85,.962,.93),.42+.63*light);
	return col;
}
void fragment(){
	COLOR=vec4(planet(UV),1.);
}
