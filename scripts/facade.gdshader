shader_type spatial;
uniform vec3 neon:source_color;
uniform float night=1.;
varying vec3 world;
varying vec3 normal;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 normal=MODEL_NORMAL_MATRIX*NORMAL;
}
void fragment(){
 vec2 cell=vec2(dot(world.xz,vec2(normal.z,-normal.x)),world.y)/vec2(1.55,3.15);
 vec2 f=fract(cell);
 float lit=step(.39,fract(sin(dot(floor(cell),vec2(57.3,11.5)))*4375.3));
 float glass=step(.09,f.x)*step(.16,f.y)*step(f.y,.84);
 ALBEDO=mix(vec3(.116,.15,.2),vec3(.06,.145,.22),glass);
 METALLIC=.48;
 ROUGHNESS=.29;
 EMISSION=lit*glass*neon*night*.64+step(.957,f.y)*neon*.54;
}
