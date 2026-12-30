shader_type spatial;
uniform vec3 tint : source_color;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 float band=sin(local.z*17.);
 float seam=smoothstep(.90,.94,abs(local.y)/1.3);
 float rim=smoothstep(4.2,4.38,abs(local.z));
 float rust=fract(sin(dot(floor(local.yz*35.),vec2(31.6,41.4)))*144.5);
 ALBEDO=tint*(.89+.11*band+.11*rust);
 ALBEDO=mix(ALBEDO,vec3(.085,.07,.06),max(rim,seam)*.86);
 METALLIC=.53;
 ROUGHNESS=.51;
}
