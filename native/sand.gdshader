shader_type spatial;
uniform sampler2D height_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D detail : repeat_enable,filter_linear_mipmap;
uniform sampler2D normals : hint_normal,repeat_enable,filter_linear_mipmap;
uniform float meters;
uniform float road_x;
uniform float relief;
uniform vec3 soil : source_color;
uniform bool fine;
varying vec2 ground;
float elevation(vec2 p){
 float edge=smoothstep(18.,64.,abs(p.x));
 float h=textureLod(height_map,p/235.,0.).r;
 return edge*(relief*h*h+1.1*sin(p.y*.09));
}
void vertex(){
 ground=VERTEX.xz+vec2(road_x,-meters);
 float h=elevation(ground);
 VERTEX.y+=h;
 vec3 slope=normalize(vec3(h-elevation(ground+vec2(1.,0.)),1.,h-elevation(ground+vec2(0.,1.))));
 NORMAL=slope;
 TANGENT=normalize(vec3(slope.y,-slope.x,0.));
 BINORMAL=normalize(cross(TANGENT,slope));
}
void fragment(){
 vec2 uv=ground/13.;
 float grain=texture(detail,uv).r;
 float strata=texture(height_map,ground/140.).r;
 ALBEDO=soil*(.55+grain*.42+strata*.44);
 NORMAL_MAP=texture(normals,uv).rgb;
 NORMAL_MAP_DEPTH=fine?.75:.36;
 ROUGHNESS=.59+.4*grain;
}
