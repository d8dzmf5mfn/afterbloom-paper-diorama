shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled,shadows_disabled;
uniform sampler2D paint:source_color,filter_nearest,repeat_disable;
uniform mat3 spin;
uniform vec2 aim;
uniform float bend;
uniform float zoom;
uniform float radius;
uniform float yscale;
uniform float north;
instance uniform vec4 clip;
instance uniform vec4 params;
instance uniform float order;
instance uniform vec2 slot;
uniform float curve;
uniform float world_scale;
instance uniform float facing;
instance uniform vec3 portico;
varying vec3 radial;

vec3 surface(vec2 pos){
	mat2 turn=mat2(vec2(cos(north),sin(north)),vec2(-sin(north),cos(north)));
	vec2 q=(turn*(pos*vec2(1.,2.)))*vec2(1.,yscale*.5)*bend/(933.*world_scale);
	float d=length(q);
	float a=curve*atan(d/curve);
	return spin*vec3(q*(sin(a)/max(.000001,d)),cos(a));
}

void vertex(){
	vec2 xy=clip.xy+UV*clip.zw;
	UV=(slot+xy)/2048.;
	vec3 pin=MODEL_MATRIX[3].xyz;
	float d=params.x;
	float roof=params.y;
	float layer=params.w;
	float h=0.;
	float k=params.z;
	// Invert the original 2:1 view. Front corner, both side walls and
	// roof have different depths but share the same source texels.
	float front=max(0.,d-abs(xy.x)*.48);
	float slope=front-xy.y;
	h=clamp(slope,0.,roof)+.87*max(0.,-xy.y-roof-front);
	if(k==2.){
		h=mix(h,max(0.,-xy.y*.73),.54);
	}
	if(k==3.) h=clamp(layer-xy.y,0.,layer+4.);
	if(k==4.) h=clamp(layer+front-xy.y,0.,layer+29.);
	if(k==5.) h=layer+clamp(xy.x*.5*facing-xy.y,-3.,3.);
	if(k==6.) h=layer+clamp(xy.x*.5*facing-xy.y+3.,0.,22.);
	if(k==7.) h=pin.z+clamp(-xy.y,0.,24.);
	vec2 ground=xy+vec2(0.,h-layer);
	if(k==7.)ground.y-=pin.z;
	vec3 n=surface(pin.xy+ground);
	vec3 axis=surface(pin.xy);
	// Erect walls toward each lot's own zenith as the camera rises.
	float pitch = max(0.,axis.z);
	// A shallow tangent frame leaves both original faces visible.
	vec2 plumb=normalize(vec2(axis.x*bend, min(-.19,axis.y*bend-.46*pitch*pitch-.85*(1.-bend))));
	vec2 right=vec2(-plumb.y,plumb.x);

	float yaw=clamp(-axis.x*.43,-.365,.365)*bend;
	vec2 floor_pos=mat2(vec2(cos(yaw),sin(yaw)),vec2(-sin(yaw),cos(yaw)))*vec2(ground.x,ground.y*2.);
	float ceiling=mix(.5,.24+.51*pitch,bend);
	float height_scale=mix(1.,.87+length(axis.xy)*.48,bend);
	vec2 block=right*floor_pos.x-plumb*(ceiling*floor_pos.y-h*height_scale);
	// Keep the base seated on the exact terrain sample. The lower walls
	// transition smoothly to the roof's tangent plane, even near the limb.
	vec2 foot=(n.xy-aim)*radius;
	vec2 xyout=mix(foot+plumb*h*height_scale*zoom,(axis.xy-aim)*radius+block*zoom,
			smoothstep(0.,max(10.,roof*.55),h));
	// These are cutout sprites. Changing depth within one silhouette cuts
	// holes through a nearby facade. Retain the city's stable lot ordering.
	float z=order;
	if(k>=3. && k<8.){
		// Project the track, wheels and deck at the same radial point.
		vec2 up=normalize(vec2(n.x*bend,min(-.19,n.y*bend-.46*n.z*n.z-.85*(1.-bend))));
		xyout=foot+up*h*zoom*mix(1.,.87+length(n.xy)*.48,bend);
		if(portico.y>portico.x && (pin.x+xy.x<portico.x || pin.x+xy.x>portico.y)){
			z=portico.z;
		}
	}else if(k==8.){
		z=pin.z;
		vec2 lean_dir=normalize(mix(vec2(0.,-1.),plumb,.93*bend));
		vec2 across=vec2(-lean_dir.y,lean_dir.x);
		// A crown is an upright cutout. Rotate the local axes around its
		// trunk, keeping one scale for both axes throughout the transition.
		vec2 leafy=across*xy.x-lean_dir*xy.y;
		xyout=(axis.xy-aim)*radius+leafy*zoom*smoothstep(-.032,.14,axis.z);
		n=axis;
	}
	VERTEX=vec3(xyout.x,-xyout.y,z)-pin;
	radial=n;
}
void fragment(){
	vec4 rgb=texture(paint,UV);
	if(rgb.a<.46 || radial.z<-.035)discard;
	vec3 paint_rgb=rgb.rgb;
	float edge=1.-smoothstep(.0,.44,radial.z);
	float face_light=dot(radial,vec3(-.54,-.48,.68));
	paint_rgb=mix(paint_rgb,vec3(.139,.244,.351)+vec3(.49,.35,.145)*max(0.,face_light),edge*.128);
	ALBEDO=paint_rgb;
}
