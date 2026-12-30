shader_type spatial;
render_mode cull_disabled;
uniform sampler2D pavement : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain : hint_normal, filter_linear_mipmap, repeat_enable;
uniform int zone;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec2 uv=UV*vec2(3.2,1.0);
 vec3 base=texture(pavement,uv).rgb;
 float lane=abs(fract(UV.x*3.0)-0.5);
 float rut=1.0-smoothstep(.035,.125,abs(lane-.17));
 float sand=smoothstep(.41,.5,abs(UV.x-.5));
 float wear=texture(pavement,pos.xz*.046).g;
 ALBEDO=mix(base*vec3(.36,.42,.51)*(.83+wear*.8)*(1.0-.23*rut),vec3(.32,.23,.15),sand*.35);
 ROUGHNESS=.84-rut*.19;
 if(zone==1){ROUGHNESS=.18; ALBEDO*=vec3(.36,.41,.62);METALLIC=.42;}
 if(zone==2){ALBEDO=ALBEDO*.64+vec3(.18,.24,.31);ROUGHNESS=.31;}
 if(zone==4){ALBEDO*=vec3(1.46,.89,.55);ROUGHNESS=.52;}
 NORMAL_MAP=texture(grain,uv).rgb;
 NORMAL_MAP_DEPTH=.23;
}
