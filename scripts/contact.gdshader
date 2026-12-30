shader_type spatial;
render_mode unshaded,blend_mix,depth_draw_never,cull_disabled;
void fragment(){
 vec2 d=abs(UV-.5)*2.;
 ALBEDO=vec3(.004,.003,.006);
 ALPHA=.84*(1.-smoothstep(.45,1.,length(d*d)));
}
