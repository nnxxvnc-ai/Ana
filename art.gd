extends RefCounted
var mats={}
var meshes={}
var batches={}
func mat(key):
    if not mats.has(key):
        var kind=key.get_slice(":",0) if ":" in key else ""
        var c=key.get_slice(":",1) if ":" in key else key
        var m=StandardMaterial3D.new()
        m.albedo_color=Color(c.trim_prefix("+"))
        m.roughness=0.88
        if c.begins_with("+"):
            m.emission_enabled=true
            m.emission=m.albedo_color
            m.emission_energy_multiplier=0.92
        if m.albedo_color.a<0.999:
            m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
            m.cull_mode=BaseMaterial3D.CULL_DISABLED
        if kind!="":
            var t=tex(kind)
            m.albedo_color=m.albedo_color.lightened(0.18)
            m.albedo_texture=t[0]
            m.normal_enabled=true
            m.normal_texture=t[1]
            m.uv1_triplanar=true
            m.uv1_world_triplanar=true
            m.uv1_scale=Vector3.ONE*(0.35 if kind=="cobble" else 0.5)
        mats[key]=m
    return mats[key]
func group(p,v=Vector3.ZERO):
    var n=Node3D.new()
    p.add_child(n)
    n.position=v
    return n
func mesh(k):
    if meshes.has(k): return meshes[k]
    if k=="n": return needles()
    var m
    match k:
        "b": m=BoxMesh.new()
        "s":
            m=SphereMesh.new()
            m.radial_segments=12
            m.rings=6
        "r": m=PrismMesh.new()
        _:
            m=CylinderMesh.new()
            m.height=1.0
            m.bottom_radius=0.5
            m.top_radius=0.0 if k=="p" else 0.5
            m.radial_segments=12
            m.rings=1
    meshes[k]=m
    return m
func obj(p,v,d,c,k="b"):
    var n=MeshInstance3D.new()
    p.add_child(n)
    n.mesh=mesh(k)
    n.material_override=mat(c)
    n.position=v
    n.scale=d
    return n
func rod(p,u,v,w,c):
    var n=obj(p,(u+v)*0.5,Vector3(w,u.distance_to(v),w),c,"c")
    n.quaternion=Quaternion(Vector3.UP,(v-u).normalized())
    return n
func text(p,v,t,sz=32):
    var n=Label3D.new()
    p.add_child(n)
    n.text=t
    n.font_size=sz
    n.position=v
    n.pixel_size=0.009
    n.modulate=Color("ffebbb")
    n.outline_size=4
    return n
# Bake repeated static details in local 24 m groups, keeping doors and actors independent.
func tile(v,d,c,k="b",yaw=0.0):
    var key="%s:%s:%d:%d"%[c,k,floori(v.x/24.0),floori(v.z/24.0)]
    if not batches.has(key): batches[key]=[c,k,[]]
    batches[key][2].append(Transform3D(Basis(Vector3.UP,yaw)*Basis.from_scale(d),v))
func bake(p):
    for data in batches.values():
        var mm=MultiMesh.new()
        mm.transform_format=MultiMesh.TRANSFORM_3D
        mm.mesh=mesh(data[1])
        mm.instance_count=data[2].size()
        for i in mm.instance_count: mm.set_instance_transform(i,data[2][i])
        var n=MultiMeshInstance3D.new()
        p.add_child(n)
        n.multimesh=mm
        n.material_override=mat(data[0])
        if data[0].begins_with("+") or data[2].size()>500: n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    batches.clear()
func tri(st,v,n):
    var o=[0,2,1] if (v[1]-v[0]).cross(v[2]-v[0]).dot(n[0]+n[1]+n[2])>0 else [0,1,2]
    for i in o:
        st.set_normal(n[i])
        st.add_vertex(v[i])
func start_mesh():
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    return st
# Smooth body of revolution from [height,radius] pairs.
func lathe(key,pr):
    if meshes.has(key): return key
    var st=start_mesh()
    for i in pr.size()-1:
        for j in 16:
            var v=[]
            var n=[]
            for q in [[i,j],[i+1,j],[i+1,j+1],[i,j+1]]:
                var lo=pr[maxi(q[0]-1,0)]
                var hi=pr[mini(q[0]+1,pr.size()-1)]
                var t=q[1]*TAU/16
                v.append(Vector3(cos(t)*pr[q[0]][1],pr[q[0]][0],sin(t)*pr[q[0]][1]))
                n.append(Vector3(cos(t),-(hi[1]-lo[1])/maxf(0.001,hi[0]-lo[0]),sin(t)).normalized())
            tri(st,[v[0],v[1],v[2]],[n[0],n[1],n[2]])
            tri(st,[v[0],v[2],v[3]],[n[0],n[2],n[3]])
    meshes[key]=st.commit()
    return key
# Side outline (x,y) given thickness along z.
func slab(key,pts,d):
    if meshes.has(key): return key
    var st=start_mesh()
    var p=PackedVector2Array(pts)
    var ids=Geometry2D.triangulate_polygon(p)
    var area=0.0
    for i in p.size(): area+=p[i].cross(p[(i+1)%p.size()])
    for z in [-d*0.5,d*0.5]:
        var n=Vector3(0,0,signf(z))
        for i in range(0,ids.size(),3):
            tri(st,[Vector3(p[ids[i]].x,p[ids[i]].y,z),Vector3(p[ids[i+1]].x,p[ids[i+1]].y,z),Vector3(p[ids[i+2]].x,p[ids[i+2]].y,z)],[n,n,n])
    for i in p.size():
        var u=p[i]
        var w=p[(i+1)%p.size()]
        var e=(w-u).normalized()
        var n=Vector3(e.y,-e.x,0)*(1.0 if area>0 else -1.0)
        var v=[Vector3(u.x,u.y,-d*0.5),Vector3(w.x,w.y,-d*0.5),Vector3(w.x,w.y,d*0.5),Vector3(u.x,u.y,d*0.5)]
        tri(st,[v[0],v[1],v[2]],[n,n,n])
        tri(st,[v[0],v[2],v[3]],[n,n,n])
    meshes[key]=st.commit()
    return key
# Ragged fir tier: alternating long and short drooping boughs.
func needles():
    var st=start_mesh()
    var top=Vector3(0,0.5,0)
    var base=Vector3(0,-0.3,0)
    var rim=[]
    for i in 22:
        var r=0.34 if i%2 else 0.5+0.04*sin(i*2.3)
        rim.append(Vector3(cos(i*TAU/22)*r,-0.36 if i%2 else -0.5,sin(i*TAU/22)*r))
    for i in 22:
        var u=rim[i]
        var w=rim[(i+1)%22]
        var n=(u-top).cross(w-top).normalized()
        if n.y<0: n=-n
        tri(st,[top,u,w],[n,n,n])
        tri(st,[base,u,w],[Vector3.DOWN,Vector3.DOWN,Vector3.DOWN])
    meshes["n"]=st.commit()
    return meshes["n"]
var textures={}
func tex(kind):
    if textures.has(kind): return textures[kind]
    var img=Image.create(128,128,false,Image.FORMAT_RGB8)
    var rng=RandomNumberGenerator.new()
    rng.seed=7
    var cell={"brick":Vector2i(32,16),"stone":Vector2i(64,32),"tile":Vector2i(16,16),"cobble":Vector2i(16,16),"concrete":Vector2i(64,64),"plaster":Vector2i(128,128)}[kind]
    var shade=[]
    for n in 256: shade.append(rng.randf_range(-0.13,0.1))
    for y in 128:
        var row=y/cell.y
        for x in 128:
            var px=(x+(row%2)*cell.x/2)%128
            var v=0.84+shade[(row*17+px/cell.x*7)%256]+rng.randf_range(-0.05,0.05)
            var dx=px%cell.x
            var dy=y%cell.y
            match kind:
                "brick","stone":
                    if dx<2 or dy<2: v=1.0
                "tile":
                    v*=0.55+0.45*dy/15.0
                    if dx<1: v*=0.6
                "cobble":
                    var d=Vector2(dx-7.5,dy-7.5).length()/9.0
                    v=0.4 if d>0.88 else v*(1.12-0.4*d*d)
                "concrete":
                    if dx<1 or dy<1: v*=0.65
                "plaster": v=0.92+rng.randf_range(-0.07,0.07)
            img.set_pixel(x,y,Color(v,v,v))
    var bump=img.duplicate()
    bump.bump_map_to_normal_map(5.0)
    img.generate_mipmaps()
    bump.generate_mipmaps()
    textures[kind]=[ImageTexture.create_from_image(img),ImageTexture.create_from_image(bump)]
    return textures[kind]
