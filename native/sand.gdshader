shader_type spatial;
uniform sampler2D detail : repeat_enable,filter_linear_mipmap;
uniform sampler2D normals : hint_normal,repeat_enable;
uniform float meters;
uniform bool north;
varying vec2 ground;
void vertex(){
 ground=VERTEX.xz-vec2(0.,meters);
 float ridge=smoothstep(19.,64.,abs(ground.x));
 float sand=textureLod(detail,ground/160.,0.).r;
 VERTEX.y+=ridge*(sand* (north?46.:9.) + sin(ground.y*.17)*1.2);
}
void fragment(){
 vec2 uv=ground/12.;
 float grain=texture(detail,uv).r;
 float ripples=sin(ground.y*8.+grain*10.+TIME)*.035;
 ALBEDO=(north?vec3(.23,.34,.13):vec3(.72,.44,.21))*(.69+grain*.43+ripples);
 NORMAL_MAP=texture(normals,uv).rgb;
 ROUGHNESS=.58+.41*texture(detail,uv*.34).r;
}
