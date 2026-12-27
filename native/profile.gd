extends RefCounted

# Horizontal sections: height, half width, nose, tail, corner radius.
static func loft(rows:Array, steps:int=5) -> ArrayMesh:
 var vertices=PackedVector3Array()
 var normals=PackedVector3Array()
 var triangles=PackedInt32Array()
 var count=4*(steps+1)
 for r in rows:
  var radius=minf(r[4],minf(r[1],(r[3]-r[2])*.5))
  for corner in 4:
   var cx=(r[1]-radius)*(1 if corner in [0,3] else -1)
   var cz=r[3]-radius if corner<2 else r[2]+radius
   for i in steps+1:
    var a=(corner+float(i)/steps)*PI*.5
    vertices.append(Vector3(cx+radius*cos(a),r[0],cz+radius*sin(a)))
 for layer in rows.size():
  for k in count:
   var p=layer*count+k
   var next=layer*count+(k+1)%count
   var tangent=vertices[next]-vertices[layer*count+(k+count-1)%count]
   var up=vertices[mini(rows.size()-1,layer+1)*count+k]-vertices[maxi(0,layer-1)*count+k]
   normals.append(up.cross(tangent).normalized())
   if layer>0:triangles.append_array(PackedInt32Array([p-count,next-count,p,p,next-count,next]))
 for end in [0,1]:
  var base=vertices.size()
  for k in count:
   vertices.append(vertices[end*(rows.size()-1)*count+k])
   normals.append(Vector3.UP if end else Vector3.DOWN)
  for i in range(1,count-1):
   triangles.append_array(PackedInt32Array([base,base+i,base+i+1] if end else [base,base+i+1,base+i]))
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_INDEX]=triangles
 var out=ArrayMesh.new()
 out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 return out
