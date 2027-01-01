shader_type canvas_item;
render_mode unshaded, blend_disabled;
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

// Inverse isometric projection onto the very same grid as the simulation.
// Offshore pigment changes with depth. It cannot move or mask the land.
uniform int quarter_turn;
uniform sampler2D depth_field:filter_linear,repeat_disable;
void fragment(){
	vec2 g=(UV-.5)*vec2(4096.,2304.)/vec2(1536.,768.);
	if(quarter_turn==1) g=vec2(g.y,-g.x);
	if(quarter_turn==2) g=-g;
	if(quarter_turn==3) g=vec2(-g.y,g.x);
	vec2 tile=.5+.5*vec2(g.y+g.x,g.y-g.x);
	float outer=max(abs(g.x)+abs(g.y)-1.,0.);
	float dist=texture(depth_field,tile).r+outer*4.8;
	float diff=fbm(g*vec2(6.,11.)+vec2(7.,1.));
	float shallow=1.-smoothstep(.05,1.,dist+.25*diff);
	float banks=floor(shallow*6.+.5)/6.;
	vec3 water=mix(vec3(.087,.252,.412),vec3(.131,.585,.658),mix(shallow,banks,.82));
	float foam=1.-smoothstep(.06,.24,dist+.03*diff);
	water=mix(water,vec3(.38,.77,.745),.72*floor(foam*4.+.5)*.25);
	float fleck=field(floor(g*vec2(384.,192.))*vec2(.274,1.));
	float glint=smoothstep(.765,.86,fleck)*smoothstep(-.22,.095,diff);
	water+=vec3(.7,.74,.68)*glint*(.12+.22*shallow);
	COLOR=vec4(water,smoothstep(.052,.17,dist));
}
