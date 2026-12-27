shader_type canvas_item;
uniform sampler2D frame : hint_screen_texture,filter_linear;
uniform float speed;
void fragment(){
 vec2 v=SCREEN_UV-vec2(.5,.43);
 vec2 shift=v*smoothstep(.28,.64,length(v))*speed*.006;
 vec3 c=vec3(0.);
 for(int i=0;i<5;i++){c+=texture(frame,SCREEN_UV-shift*float(i)).rgb;}
 COLOR=vec4(c*.2,1.);
}
