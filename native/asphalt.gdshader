shader_type spatial;
uniform sampler2D grain : repeat_enable,filter_linear_mipmap;
uniform sampler2D rough_normal : hint_normal,repeat_enable,filter_linear_mipmap;
uniform float meters;
varying vec3 road;
varying float across;
void vertex(){
 across=VERTEX.x;
 road=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 road.z-=meters;
}
void fragment(){
 vec2 uv=road.xz/4.0;
 float g=texture(grain,uv).r;
 float wear=1.-smoothstep(.16,.57,abs(abs(mod(across+2.,4.)-2.)-.87));
 float patch=texture(grain,road.xz/44.).r;
 ALBEDO=vec3(.063,.068,.075)*(.56+.52*g+.37*patch-.19*wear);
 ROUGHNESS=.68+g*.28-wear*.12;
 NORMAL_MAP=texture(rough_normal,uv).rgb;
 NORMAL_MAP_DEPTH=.32;
}
