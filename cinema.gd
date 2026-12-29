extends Node3D
const Person=preload("res://actor.gd")
var a
var g
var hero
var other
var cam
var k
var timer=0.0
var length_sec=0.0
var door
var tail
var prop
var drops=[]
var steam=[]
var board=[]
var view
var aim
var night
var night_glow
var keylight
var eat_ice=false
var eating_scoop
var eating_start=Vector3.ZERO
var eating_mouth=Vector3.ZERO
func b(x,y,z,w,h,d,c,shape="b"):
    return a.obj(self,Vector3(x,y,z),Vector3(w,h,d),c,shape)
func spin(p,v,i=-1):
    var n=Person.new()
    add_child(n)
    n.build(a,i)
    n.position=p
    n.rotation.y=v
    n.stride(0,0)
    if i<0: n.pack.visible=g.carry()
    return n
func setup(game,kind,point=null):
    g=game
    a=g.a
    k=kind
    position=Vector3(0,145,0)
    cam=Camera3D.new()
    add_child(cam)
    cam.fov=42
    cam.far=90
    cam.near=0.035
    cam.make_current()
    view=Vector3(1.85,1.57,3.45)
    aim=Vector3(0,1,0)
    keylight=OmniLight3D.new()
    add_child(keylight)
    keylight.position=Vector3(1.1,2.49,1.45)
    keylight.light_color=Color("ffe2b1")
    keylight.light_energy=0.94
    keylight.omni_range=5
    if k in ["talk","door","bench","street","eat"]:
        position=point.pos if point!=null else g.ana.position
        keylight.light_energy=0.23
        if k=="bench":
            position.z+=0.86
            hero=spin(Vector3(-0.23,0,0),0)
            hero.sit()
            if g.carry(): hero.luggage(self).position=Vector3(-1.37,0,-0.15)
            view=Vector3(1.2,1.45,-3.24)
            aim=Vector3(0,0.76,0)
            b(0.46,0.66,-0.04,0.24,0.32,0.255,"ae6937","s")
            b(0.46,0.85,-0.093,0.25,0.235,0.242,"d18a4a","s")
            for s in [-1,1]:
                b(0.46+s*0.084,0.972,-0.1,0.097,0.136,0.1,"b26034","p")
                b(0.46+s*0.048,0.86,-0.201,0.038,0.049,0.024,"203125","s")
                b(0.46+s*0.055,0.55,-0.154,0.081,0.08,0.084,"efd6ac","s")
            tail=a.group(self,Vector3(0.54,0.59,-0.045))
            for j in 8: a.obj(tail,Vector3(j*0.036,0.10*sin(j*0.33),0),Vector3(0.068,0.061,0.064),"ce8751" if j%2 else "994730","s")
        elif k=="street":
            hero=spin(Vector3(0,0,0),PI)
            if g.carry(): hero.luggage(self).position=Vector3(1.19,0,-0.31)
            view=Vector3(1.09,1.74,3.35)
            aim=Vector3(0,0.55,0)
        elif k=="talk":
            position=(g.ana.position+point.pos)*0.5
            rotation.y=point.pos.direction_to(g.ana.position).signed_angle_to(Vector3.LEFT,Vector3.UP)*-1
            hero=spin(Vector3(-0.73,0,0),-PI/2)
            other=spin(Vector3(0.73,0,0),PI/2,point.style)
            hero.stride(0,0,g.carry())
            view=Vector3(0.1,1.46,3.34)
        elif k=="eat":
            build_eating(point)
        else:
            door=point.door
            global_transform=door.get_parent().global_transform
            other=spin(Vector3(0.03,0,0.46),PI,point.id%5)
            hero=spin(Vector3(0.41,0,1.73),0.22)
            hero.stride(0,0,g.carry())
            aim=Vector3(0.04,1.05,1)
            view=Vector3(2.36,1.52,3.62)
    elif k=="shower": shower()
    elif k=="car": sleeper()
    elif k.begins_with("sleep_"): bedroom(k=="sleep_church")
    elif k=="cafe": cafe()
    elif k=="bar": pub()
    else: interior()
    if k in ["street","car","sleep_home","sleep_church"]:
        night=Label.new()
        var line=CanvasLayer.new()
        add_child(line)
        line.layer=6
        line.add_child(night)
        night.position=Vector2(0,45)
        night.size=Vector2(1280,58)
        night.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
        night.add_theme_font_size_override("font_size",32)
        night.add_theme_constant_override("outline_size",8)
        night.add_theme_color_override("font_outline_color",Color("142032"))
    dress()
    animate(0)
func build_eating(point):
    eat_ice=point.kind=="ice"
    rotation.y=point.yaw
    keylight.light_energy=0.52
    if eat_ice:
        position=point.pos-Vector3(0,0,1.10).rotated(Vector3.UP,point.yaw)
        point.frame.hide()
        door=null
        set_meta("frame",point.frame)
        other=point.vendor
    else:
        position=point.pos
        other=spin(Vector3(-0.18,0,-0.57),PI,1)
        b(0,0.46,0,1.55,0.92,0.48,"905737")
        b(0,0.96,0,1.68,0.08,0.54,"d9b27c")
        for i in 4: b(0.28+i*0.126,1.046,0,0.12,0.11,0.37,"e6a251","s")
    hero=spin(Vector3(0.17,0,0.88),0.47)
    if g.carry(): hero.luggage(self).position=Vector3(0.70,0,1.10)
    prop=a.group(self)
    if eat_ice:
        a.obj(prop,Vector3.ZERO,Vector3(0.13,0.17,0.13),"c8453c","c")
        eating_scoop=a.obj(prop,Vector3(0,0.09,0),Vector3(0.12,0.04,0.12),"6b3f2a","s")
        for m in 3: a.obj(prop,Vector3(-0.03+m*0.03,0.105,0),Vector3.ONE*0.032,"fff6ea","s")
    else:
        for s in [-1,1]: a.obj(prop,Vector3(0,0,s*0.05),Vector3(0.36,0.125,0.095),"ecaa5b","s")
        a.obj(prop,Vector3(0,0.036,0),Vector3(0.409,0.083,0.088),"ac4024","s")
        for i in 10: a.obj(prop,Vector3(-0.145+i*0.032,0.078,sin(i*1.65)*0.021),Vector3(0.052,0.023,0.033),"ffcf41","s")
    eating_start=Vector3(-0.16,1.38,-0.37)
    view=Vector3(-2.68,1.68,-0.57)
    aim=Vector3(0,1.25,0.14)
func bite_scene(q):
    var give=smoothstep(0.05,0.29,q)
    var take=smoothstep(0.30,0.47,q)
    var lift=smoothstep(0.48,0.58,q)-smoothstep(0.61,0.70,q)+smoothstep(0.71,0.81,q)-smoothstep(0.85,0.96,q)
    var eaten=smoothstep(0.58,0.65,q)+smoothstep(0.81,0.89,q)
    var exchange=Vector3(-0.14,1.37,0.12)
    var rest=Vector3(-0.15,1.16,0.54)
    hero.head.rotation.x=-0.12*lift+0.026*sin(timer*10)*take
    hero.head.rotation.y=0.15*take
    var lips=to_local(hero.head.to_global(Vector3(0,-0.125,-0.19)))
    if eat_ice:
        eating_scoop.scale=Vector3(0.215,0.208,0.215)*(1.0-0.33*eaten)
        eating_scoop.position.y=0.13-0.025*eaten
        eating_mouth=lips+Vector3(-0.044,-0.183+0.035*eaten,-0.039)
    else:
        prop.scale.x=1.0-0.30*eaten
        eating_mouth=lips+Vector3(-0.17*prop.scale.x,-0.037,-0.05)
    prop.position=eating_start.lerp(exchange,give).lerp(rest,take).lerp(eating_mouth,lift)
    var seller_hand=eating_start.lerp(exchange,give).lerp(Vector3(-0.23,1.15,-0.43),take)
    other.reach(1,to_global(seller_hand+Vector3(0,-0.045,-0.042)))
    other.head.rotation.x=0.07*sin(timer*4)
    var hand=Vector3(-0.12,0.87,0.76).lerp(prop.position+Vector3(-0.04,-0.039,0.05),smoothstep(0.11,0.30,q))
    hero.reach(0,to_global(hand))
    for eye in hero.eyes: eye.scale.y=1.0-0.82*smoothstep(0.91,1.0,lift)
    view=Vector3(-2.68,1.68,-0.57).lerp(Vector3(-1.31,1.54,-0.24),take)
    aim=Vector3(0,1.25,0.14).lerp(Vector3(0.095,1.29,0.76),take)
func shower():
    view=Vector3(0.9,1.75,4.3)
    aim=Vector3(0,1.05,0)
    b(0,-0.07,0.5,6,0.13,5,"concrete:2a2d31")
    for j in 9:
        for i in 15: b(-2.8+i*0.4,0.2+j*0.4,-1.2,0.385,0.385,0.05,"2b3036" if (i+j)%2 else "333940")
    b(-2.95,1.7,0.5,0.1,3.6,4,"concrete:23262b")
    b(-1.3,0.08,-0.5,1.8,0.14,1.3,"e8ecee")
    for x in [-2.2,-0.4]: b(x,1.2,0.15,0.05,2.4,0.05,"c3ccd0")
    a.rod(self,Vector3(-2.2,1.62,0.18),Vector3(-0.4,1.62,0.18),0.035,"c3ccd0")
    for j in 18: b(-2.14+j*0.1,0.9,0.18+0.03*sin(j*2.1),0.105,1.42,0.05,"59636d" if j%2 else "49525b")
    prop=a.group(self,Vector3(-1.3,1.77,-0.15))
    a.obj(prop,Vector3.ZERO,Vector3(0.3,0.36,0.3),"e5ae8c","s")
    a.obj(prop,Vector3(0,0.07,0),Vector3(0.34,0.27,0.33),"322020","s")
    a.obj(prop,Vector3(0,0.2,0),Vector3(0.22,0.12,0.22),"f4f8fb","s")
    for s in [-1,1]: a.obj(prop,Vector3(s*0.055,0,0.145),Vector3(0.04,0.008,0.01),"3b2a24")
    a.rod(self,Vector3(-1.3,2.45,-1.15),Vector3(-1.3,2.4,-0.3),0.04,"c3ccd0")
    b(-1.3,2.36,-0.3,0.3,0.08,0.3,"9caeb4","c")
    for i in 70: drops.append(b(-1.3,1,-0.3,0.009,0.12,0.009,"+a8d8ea"))
    for i in 15: steam.append(b(0,0,0,0.3,0.4,0.2,"e0f3ff30","s"))
    b(0.9,0.46,-0.75,1.7,0.09,0.5,"a9774e")
    for x in [0.15,1.65]: b(x,0.22,-0.75,0.08,0.44,0.45,"6d4a31")
    b(0.45,0.56,-0.75,0.5,0.11,0.38,"b82032")
    b(0.98,0.55,-0.75,0.42,0.09,0.36,"2f4a6e")
    b(0.98,0.63,-0.75,0.36,0.07,0.32,"153c2e")
    for x in [0.45,0.68]:
        b(x,0.12,-0.25,0.15,0.24,0.17,"141416","c")
        b(x,0.05,-0.16,0.16,0.1,0.28,"141416","s")
    if g.carry():
        var model=Person.new()
        model.a=a
        model.luggage(self).position=Vector3(2.1,0,-0.3)
        model.free()
        b(1.48,0.69,-0.75,0.3,0.36,0.2,"6b4a32","s")
        b(1.48,0.62,-0.64,0.2,0.14,0.07,"845d3f","s")
    b(0.9,1.75,-1.14,0.7,0.9,0.05,"cfe6ee")
    b(2.1,1.5,-1.1,0.5,0.75,0.1,"f0c9a0")
    b(-0.2,0.02,0.6,0.8,0.03,0.5,"a72f32")
func sleeper():
    view=Vector3(-0.55,1.62,3.35)
    aim=Vector3(0,0.98,0)
    b(0,-0.13,0,14,0.2,10,"c9d4da")
    b(0,2,-4,14,5,0.1,"1a2533")
    for i in 14: b(-5+i*0.75,1.5+sin(i)*0.6,-3.9,0.22,0.32,0.05,"+cf9256")
    b(0,0.55,0.95,2.3,0.55,0.55,"2f4a66")
    b(0,0.85,0.9,2.2,0.09,0.75,"2f4a66")
    b(-0.3,0.91,0.95,0.8,0.05,0.5,"e8eef2","s")
    b(0,0.4,1.24,2.34,0.2,0.1,"22262c")
    for s in [-1,1]:
        b(s*0.85,0.66,1.23,0.34,0.16,0.08,"cfd6da","s")
        b(s*1.1,0.3,0.9,0.3,0.6,0.6,"17181c","s")
        b(s*1.13,0.65,0,0.12,0.6,1.5,"2f4a66")
        a.rod(self,Vector3(s*1.12,0.9,0.6),Vector3(s*0.92,1.82,0.2),0.1,"2f4a66")
        b(s*0.45,0.95,-0.58,0.6,0.85,0.18,"3a3f4b")
        b(s*0.45,1.48,-0.6,0.3,0.24,0.16,"3a3f4b","s")
    b(0,1.86,-0.2,2.02,0.13,1.0,"2f4a66")
    b(0,1.95,-0.2,1.9,0.12,0.95,"eef3f6","s")
    b(0,1.36,0.42,1.9,0.9,0.015,"9fc4e018")
    b(0,0.83,0.55,2.15,0.2,0.22,"23272f")
    var wheel=MeshInstance3D.new()
    var ring=TorusMesh.new()
    ring.inner_radius=0.19
    ring.outer_radius=0.235
    wheel.mesh=ring
    wheel.material_override=a.mat("141416")
    add_child(wheel)
    wheel.position=Vector3(0.5,0.98,0.34)
    wheel.rotation.x=1.2
    hero=spin(Vector3(-0.38,0.14,-0.24),PI)
    hero.sit()
    hero.torso.rotation.x=0.22
    hero.head.rotation=Vector3(0.1,0,0.4)
    for e in hero.eyes: e.scale.y=0.08
    b(-0.38,0.88,0.02,0.7,0.34,0.4,"386961","s")
    board.append(a.text(self,Vector3(0.05,1.55,0.2),"z z z",40))
    night_glow=OmniLight3D.new()
    add_child(night_glow)
    night_glow.position=Vector3(-0.3,1.6,0.3)
    night_glow.light_color=Color("fcbd81")
    night_glow.omni_range=2.5
func picture(p,w,h,c):
    b(p.x,p.y,p.z,w+0.09,h+0.09,0.03,"c9a45a")
    b(p.x,p.y,p.z-0.02,w,h,0.02,c)
    b(p.x,p.y-h*0.2,p.z-0.035,w*0.9,h*0.3,0.01,"5a7a5a")
    b(p.x+w*0.2,p.y+h*0.2,p.z-0.035,h*0.22,h*0.22,0.01,"f0c060","s")
func plant(p):
    b(p.x,p.y+0.15,p.z,0.28,0.3,0.28,"a0563a","c")
    for i in 14: b(p.x+0.15*cos(i*2.4),p.y+0.36+i*0.025,p.z+0.15*sin(i*2.4),0.2,0.09,0.13,"3f7a4a" if i%2 else "2f6240","s")
func clock(p):
    b(p.x,p.y,p.z,0.42,0.42,0.05,"3a2418","s")
    b(p.x,p.y,p.z-0.035,0.34,0.34,0.02,"f4efe0","s")
    b(p.x,p.y+0.06,p.z-0.055,0.02,0.13,0.01,"222222")
    b(p.x+0.045,p.y,p.z-0.055,0.1,0.02,0.01,"222222")
func books(p,n):
    b(p.x,p.y-0.16,p.z,n*0.07+0.1,0.04,0.28,"5a3a28")
    for i in n:
        var h=0.22+0.06*((i*7)%3)
        b(p.x-n*0.035+i*0.07,p.y-0.14+h/2,p.z,0.055,h,0.2,["8e3a30","2f4a6e","3f6a48","c09040","6a4a6e"][i%5])
func candle(p,h):
    b(p.x,p.y+h/2,p.z,0.07,h,0.07,"f1e6cc","c")
    steam_fire.append(b(p.x,p.y+h+0.05,p.z,0.045,0.11,0.045,"+ffc24a","p"))
func dress():
    match k:
        "bar":
            for x in [-1.75,-1.3]:
                picture(Vector3(x,2.35,1.8),0.3,0.4,"d9c8a0")
            clock(Vector3(1.95,2.3,1.8))
            var barman=spin(Vector3(1.35,0,1.55),0,3)
            barman.head.rotation.y=0.25
            spin(Vector3(-0.95,0,1.15),-0.5,4)
            for i in 4:
                b(-0.3+i*0.42,1.22,1.05,0.09,0.17,0.09,"d8901f","c")
                b(-0.3+i*0.42,1.32,1.05,0.1,0.04,0.1,"fff2d4","s")
            b(0.38,0.77,-0.5,0.11,0.012,0.11,"c9a06a","c")
            b(-0.3,0.79,-0.52,0.2,0.06,0.2,"e8e0d0","c")
            for i in 9: b(-0.3+0.05*cos(i*2.4),0.83+0.004*i,-0.52+0.05*sin(i*2.4),0.035,0.03,0.035,"d9a441","s")
        "cafe":
            clock(Vector3(-1.0,2.4,1.88))
            plant(Vector3(-1.9,0,1.5))
            picture(Vector3(-1.5,1.8,1.88),0.55,0.45,"cfe0e8")
            b(2.0,2.2,1.88,0.75,0.9,0.04,"26302c")
            a.text(self,Vector3(2.0,2.25,1.84),"CAFÉ  €2\nCROISSANT  €3\nGAUFRE  €4",22).rotation.y=PI
            spin(Vector3(1.8,0,0.45),0.4,1)
            for x in [-0.5,0.7,1.6]:
                a.rod(self,Vector3(x,3.3,0.5),Vector3(x,2.45,0.5),0.015,"222222")
                b(x,2.38,0.5,0.34,0.2,0.34,"+f0c070","p")
            b(0.3,0.8,-0.68,0.1,0.11,0.1,"d8ecf4","c")
            b(0.3,0.95,-0.68,0.02,0.22,0.02,"3f7a4a")
            b(0.3,1.07,-0.68,0.1,0.07,0.1,"d8485a","s")
        "school":
            clock(Vector3(1.75,2.5,-2.08))
            books(Vector3(1.55,1.35,-2.0),9)
            books(Vector3(1.55,0.95,-2.0),9)
            picture(Vector3(-1.75,2.2,-2.08),0.55,0.4,"9ec8e0")
            plant(Vector3(1.75,0,-1.6))
            for i in 3: b(-2.1,2.6,-1.2+i*0.3,0.03,0.4,0.3,["2a4a9a","f4f4f4","c03838"][i])
            b(-0.55,0.92,-0.68,0.24,0.24,0.24,"4a86b8","s")
            b(-0.55,0.79,-0.68,0.15,0.04,0.15,"8a6a3a","c")
        "office","chapel":
            books(Vector3(-1.2,2.0,-2.0),12)
            books(Vector3(1.3,2.3,-2.0),8)
            clock(Vector3(0.45,2.4,-2.08))
            plant(Vector3(1.4,0,-1.55))
            b(0,0.005,0,2.2,0.012,1.7,"8e3a3a")
            b(-0.48,0.775,-0.38,0.26,0.035,0.19,"3f6a48")
            b(-0.46,0.81,-0.39,0.22,0.035,0.17,"8e3a30")
            for i in 4: b(0.35+i*0.04,0.766,-0.34-i*0.03,0.18,0.004,0.13,"f4f0e4")
            if k=="chapel":
                for i in 4: candle(Vector3(-1.75+i*0.17,0.9,-1.85),0.2+0.06*(i%2))
                b(-1.5,0.45,-1.85,0.85,0.9,0.35,"stone:9a8f80")
        "shower":
            for i in 5:
                var x=-0.15+i*0.46
                b(x,2.05,-1.1,0.44,1.3,0.12,"3d4650")
                for j in 4: b(x,2.5-j*0.05,-1.03,0.26,0.018,0.01,"15181b")
                b(x+0.14,1.9,-1.02,0.035,0.13,0.035,"d8a030")
                a.text(self,Vector3(x,2.25,-1.02),str(12+i),20)
            for i in 4:
                var p=Vector3(2.5,0.3+(i%2)*0.35,0.3+(i/2)*0.6)
                a.rod(self,p+Vector3(-0.17,0,0),p+Vector3(0.17,0,0),0.04,"aab0b6")
                for s in [-1,1]: b(p.x+s*0.17,p.y,p.z,0.09,0.2,0.2,"101113","s")
            b(2.5,0.12,0.6,0.55,0.05,1.3,"15181b")
            b(2.5,0.48,0.6,0.55,0.05,1.3,"15181b")
            b(1.0,2.95,-1.08,1.7,0.09,0.04,"+e0433a")
            a.text(self,Vector3(1.0,3.18,-1.05),"NO PAIN, NO GAIN",30)
            b(1.75,0.6,-0.7,0.09,0.24,0.09,"3a9ad0","c")
            b(0.45,0.68,-0.75,0.4,0.05,0.3,"f0ece2")
        "car":
            b(0.05,1.66,0.38,0.012,0.2,0.012,"222222")
            b(0.05,1.52,0.38,0.09,0.15,0.02,"4a9a5a","p")
            b(0.0,1.72,0.4,0.3,0.09,0.05,"15181b")
            b(0.0,0.96,0.45,0.1,0.13,0.1,"d8c8b0","c")
            for i in 40: b(-3+fmod(i*1.37,6.0),0.2+fmod(i*0.71,2.6),1.2+fmod(i*0.53,1.0),0.025,0.025,0.025,"+f3f9ff","s")
        "eat":
            for i in 3: b(-0.55+i*0.14,1.2,-0.05,0.1,0.13,0.1,"c8453c","c")
            b(0.45,1.17,0,0.3,0.05,0.3,"f4f0e8","c")
            for i in 6: b(0.45+0.08*cos(i),1.22,0.08*sin(i),0.1,0.07,0.1,"b9742f","s")
var steam_fire=[]
func bedroom(chapel):
    view=Vector3(2.5,2.05,-0.9)
    aim=Vector3(0,0.5,0.15)
    keylight.position=Vector3(0.9,2.0,0.6)
    keylight.light_color=Color("ffc88a")
    var y=0.14 if chapel else 0.66
    b(0,-0.08,0,9,0.15,9,"stone:7d766c" if chapel else "7a5236")
    b(-1.9,1.7,0,0.14,3.6,7,"stone:8a8276" if chapel else "plaster:c9b49a")
    b(0,1.7,2.3,7,3.6,0.14,"stone:8a8276" if chapel else "plaster:b8a48c")
    if chapel:
        for z in [-0.9,0.6,2.0]:
            b(-1.81,2.0,z,0.04,1.8,0.7,"2a221e")
            for i in 6:
                for j in 3: b(-1.78,1.3+i*0.27,z-0.2+j*0.2,0.02,0.25,0.18,["+c04848","+3f74b0","+d0a83a","+3f9060"][(i+j*2+int(z*3))&3])
            b(-1.78,2.95,z,0.03,0.68,0.68,"+d0a83a","s")
        for i in 7: candle(Vector3(-1.4+i*0.14,0,1.75-0.08*(i%2)),0.18+0.09*(i%3))
        for z in [-1.9,-2.8]:
            b(0,0.45,z,2.8,0.1,0.45,"6a4428")
            b(0,0.82,z-0.22,2.8,0.6,0.08,"6a4428")
        b(1.0,1.9,2.2,0.12,1.3,0.06,"e3b64f")
        b(1.0,2.2,2.2,0.75,0.12,0.06,"e3b64f")
        b(0,0.04,0,1.15,0.08,2.1,"8a7a5a")
        keylight.light_energy=0.7
    else:
        b(0,0.3,0,1.35,0.3,2.2,"6a4428")
        b(0,0.5,0,1.25,0.2,2.1,"f0ece4")
        b(0,0.75,1.14,1.45,1.1,0.1,"5a3820")
        b(-1.15,0.3,0.85,0.5,0.6,0.5,"7a5030")
        b(-1.15,0.72,0.85,0.05,0.25,0.05,"c9a45a","c")
        b(-1.15,0.95,0.85,0.36,0.26,0.36,"+f4c070","p")
        b(0.95,1.05,1.95,1.2,2.1,0.55,"8a5a34")
        for x in [0.89,1.01]: b(x,1.1,1.66,0.03,0.22,0.03,"e0b060")
        b(0.95,1.05,1.67,0.02,2.0,0.01,"4a2e1a")
        b(-1.81,1.8,-0.4,0.04,1.2,1.3,"1c2c46")
        for z in [-1.15,0.35]: b(-1.77,1.75,z,0.06,1.45,0.28,"8e3a48")
        for i in 12: b(-1.77,1.35+fmod(i*0.31,0.95),-0.95+fmod(i*0.47,1.1),0.02,0.025,0.025,"+f3f9ff","s")
        picture(Vector3(-0.5,2.0,2.2),0.6,0.45,"cfe0e8")
        books(Vector3(-1.4,1.6,2.1),8)
        plant(Vector3(-1.45,0,-1.4))
        b(0.2,0.01,-0.2,2.6,0.02,1.8,"a86a5a")
    b(0,y+0.02,0.76,0.62,0.14,0.42,"ffffff","s")
    hero=spin(Vector3(0,y+0.13,-0.78),0)
    hero.rotation.x=PI/2
    hero.head.rotation.y=-0.5
    hero.pack.visible=false
    for e in hero.eyes: e.scale.y=0.08
    board.append(b(0,y+0.24,-0.28,0.82,0.2,1.35,"4a6a8a" if chapel else "b8485a","s"))
    if chapel:
        var model=Person.new()
        model.a=a
        model.luggage(self).position=Vector3(0.95,0,0.7)
        model.free()
        b(0.95,0.2,0.1,0.34,0.4,0.24,"6b4a32","s")
        for x in [0.75,0.95]: b(x,0.09,-0.75,0.15,0.17,0.3,"141416","s")
    board.append(a.text(self,Vector3(0,y+0.85,0.8),"z z z",36))
    board[1].rotation.y=PI*0.6
func seat():
    hero=spin(Vector3(0,0,0.09),0)
    hero.sit()
    b(0,0.424,0.11,0.55,0.09,0.55,"753832")
    b(0,0.74,0.4,0.55,0.69,0.06,"634330")
    b(0,0.73,-0.55,1.25,0.06,0.62,"8a5432")
    b(0,0.36,-0.55,0.12,0.72,0.12,"4a2f22","c")
func pub():
    view=Vector3(1.35,1.45,-2.05)
    aim=Vector3(0,1.08,0)
    keylight.position=Vector3(0.7,2.1,-0.6)
    keylight.light_energy=1.3
    b(0,-0.09,0,8,0.17,8,"4e2f1f")
    b(0,1.7,1.9,7,3.5,0.15,"24402f")
    b(-2.3,1.7,0,0.15,3.5,6,"24402f")
    for i in 11:
        b(-2.5+i*0.5,0.55,1.79,0.44,1.0,0.08,"4a2a1a")
        b(-2.5+i*0.5,0.55,1.73,0.3,0.78,0.04,"5c3620")
    b(0.55,0.55,1.25,2.6,1.05,0.4,"5a321e")
    b(0.55,1.1,1.2,2.75,0.08,0.55,"2e1b12")
    a.rod(self,Vector3(-0.75,0.25,0.98),Vector3(1.85,0.25,0.98),0.045,"d4a84a")
    for i in 4:
        b(0.2+i*0.25,1.28,1.1,0.05,0.28,0.05,"d4a84a","c")
        b(0.2+i*0.25,1.46,1.1,0.07,0.14,0.07,["1d1d1f","8e2a26","e8e0cc","2a5a3c"][i],"s")
    for j in 3:
        b(0.55,1.45+j*0.4,1.75,2.5,0.05,0.2,"2e1b12")
        for i in 14:
            var c=["3c5a32","8a3f1c","c99a3a","57222a"][(i+j)%4]
            b(-0.55+i*0.17,1.6+j*0.4,1.72,0.09,0.23,0.09,c,"c")
            b(-0.55+i*0.17,1.74+j*0.4,1.72,0.035,0.09,0.035,c,"c")
    a.text(self,Vector3(0.55,2.75,1.7),"THE LAMBIC ARMS",40).rotation.y=PI
    b(-1.65,0.65,1.6,0.95,1.3,0.45,"7a4a3a")
    b(-1.65,0.45,1.36,0.58,0.62,0.04,"140d0a")
    for i in 5: steam.append(b(-1.82+i*0.085,0.3,1.32,0.09,0.25,0.05,"+ff8a2a" if i%2 else "+ffc24a","p"))
    b(-1.65,1.33,1.55,1.15,0.1,0.55,"3a241a")
    b(-1.65,1.85,1.78,0.6,0.6,0.08,"2a1a12","s")
    b(-1.65,1.85,1.73,0.45,0.45,0.04,"c9b98a","s")
    for i in 4:
        for j in 3: b(-2.2,1.5+j*0.3,-0.6+i*0.28,0.03,0.28,0.26,["+b8862e","+2f6a52","+8e3a30"][(i+j)%3])
    for x in [-0.9,0.9]:
        a.rod(self,Vector3(x,3,0.4),Vector3(x,2.3,0.4),0.02,"1a1a1a")
        b(x,2.22,0.4,0.4,0.2,0.4,"+e0a64a","p")
    seat()
    prop=a.group(self)
    var beer=a.group(prop,Vector3(0,-0.095,0))
    a.obj(beer,Vector3.ZERO,Vector3.ONE,"c4701a",a.lathe("beer",[[0,0.001],[0.002,0.04],[0.12,0.052],[0.17,0.055],[0.171,0.001]]))
    board.append(beer)
    board.append(a.obj(prop,Vector3(0,0.077,0),Vector3(0.112,0.035,0.112),"fff2d4","s"))
    a.obj(prop,Vector3.ZERO,Vector3.ONE,"e8f6ff40",a.lathe("pint",[[-0.102,0.001],[-0.1,0.046],[0.025,0.058],[0.047,0.067],[0.068,0.06],[0.105,0.064]]))
func cafe():
    view=Vector3(1.4,1.55,-1.95)
    aim=Vector3(0,1.05,0.1)
    keylight.light_energy=1.2
    b(0,-0.09,0,8,0.17,8,"b79a78")
    b(0,1.7,2.0,7,3.5,0.15,"e8cfa8")
    b(-2.3,1.7,0,0.15,3.5,6,"d9b98e")
    b(0.7,0.5,1.3,2.3,1.0,0.5,"7a4a30")
    for j in 2:
        b(0.7,1.08+j*0.25,1.3,2.2,0.03,0.45,"e8f0f4")
        for i in 9: b(-0.25+i*0.24,1.15+j*0.25,1.25,0.18,0.1,0.14,["d99a48","b9742f","e5b065"][(i+j)%3],"s")
    b(0.7,1.3,1.04,2.3,0.55,0.02,"dff4ff28")
    for j in 2:
        b(0.7,1.95+j*0.42,1.84,2.3,0.05,0.22,"6a422c")
        for i in 8: b(-0.3+i*0.29,2.08+j*0.42,1.82,0.24,0.18,0.16,"b9742f","s")
    other=spin(Vector3(-0.3,0,1.68),0,2)
    a.text(self,Vector3(0.7,2.85,1.85),"BOULANGERIE",38).rotation.y=PI
    b(-2.2,1.65,0.2,0.04,1.5,2.0,"+a9c4d8")
    for z in [-0.8,0.2,1.2]: b(-2.16,1.65,z,0.05,1.55,0.07,"5a3a28")
    for v in [Vector3(-1.5,0,0.7),Vector3(1.8,0,0.1)]:
        b(v.x,0.72,v.z,0.6,0.05,0.6,"8a5432","c")
        b(v.x,0.36,v.z,0.07,0.72,0.07,"3a2a20","c")
    seat()
    b(-0.2,0.775,-0.5,0.27,0.015,0.27,"f4f0e8","c")
    for i in 5: b(-0.29+i*0.045,0.81,-0.5+0.035*abs(i-2),0.075,0.055+0.012*(2-abs(i-2)),0.07,"d08a3a","s")
    prop=a.group(self)
    a.obj(prop,Vector3.ZERO,Vector3(0.11,0.12,0.11),"f4f0e8","c")
    a.obj(prop,Vector3(0,0.062,0),Vector3(0.095,0.008,0.095),"5a3520","c")
    for i in 3: steam.append(b(0.2,0.95,-0.42,0.04,0.08,0.04,"ffffff30","s"))
func sip(t,rest):
    var cycle=fmod(t,2.8)
    var f=smoothstep(0.3,1.0,cycle)*(1-smoothstep(1.8,2.5,cycle))
    hero.head.rotation.x=0.2*f
    var lips=to_local(hero.head.to_global(Vector3(0,-0.125,-0.19)))
    prop.position=rest.lerp(lips+Vector3(0.01,-0.055,-0.075),f)
    prop.rotation.x=0.75*f
    hero.reach(1,to_global(prop.position+Vector3(0.075,-0.01,0.01)))
    for e in hero.eyes: e.scale.y=1.0-0.85*smoothstep(0.7,1.0,f)
func interior():
    var bar=k=="bar"
    var lesson=k=="school"
    var chapel=k=="chapel"
    b(0,-0.09,0,10,0.17,10,"81563c")
    b(0,1.5,-2.24,9,3.56,0.18,"69452f" if bar else "69827d")
    b(-2.23,1.5,0,0.14,3.56,7,"97775e")
    for i in 18: b(-4+i*0.49,0.46,-2.08,0.47,0.96,0.1,"634536")
    hero=spin(Vector3(0,0,0.09),0)
    hero.sit()
    b(0,0.424,0.11,0.58,0.093,0.58,"753832")
    b(0,0.74,0.398,0.58,0.69,0.067,"634330")
    for x in [-0.215,0.215]:
        for z in [-0.1,0.31]: b(x,0.211,z,0.07,0.422,0.07,"483331")
    b(0,0.716,-0.622,1.9,0.086,0.75,"ad7648")
    for x in [-0.83,0.83]: b(x,0.348,-0.63,0.088,0.69,0.57,"734a32")
    keylight.position=Vector3(0.78,1.95,-0.41)
    keylight.light_energy=1.46
    view=Vector3(2.48,1.4,0.82)
    aim=Vector3(0,0.91,-0.32)
    if bar:
        view=Vector3(1.86,1.44,-1.83)
        aim=Vector3(0,1.12,-0.04)
        b(0,1.58,1.39,7,3.34,0.16,"653c2e")
        for j in 2:
            b(0,1.06+j*0.53,1.17,5,0.076,0.36,"422b22")
            for i in 15:
                var x=-2.2+i*0.31
                var c="32503c" if i%2 else "88421f"
                b(x,1.25+j*0.53,1.15,0.135,0.311,0.135,c,"c")
                b(x,1.452+j*0.53,1.15,0.059,0.108,0.059,c,"c")
                b(x,1.24+j*0.53,1.15,0.14,0.103,0.14,"d9bd80","c")
        a.text(self,Vector3(-0.59,2.39,1.1),"BRUSSELS   /   LAMBIC   1898",42).rotation.y=PI
        for i in 3: b(-1.65+i*0.18,1.87,0.728,0.18,0.64,0.02,["212122","ebbf47","ad3335"][i])
        prop=a.group(self)
        a.obj(prop,Vector3.ZERO,Vector3(0.17,0.202,0.17),"ae5f12","c")
        a.obj(prop,Vector3(0,0.111,0),Vector3(0.174,0.052,0.174),"fff0c6","s")
        a.obj(prop,Vector3.ZERO,Vector3(0.186,0.243,0.186),"d8f8ff4f","c")
        a.obj(prop,Vector3(0,-0.15,0),Vector3(0.035,0.094,0.035),"bacfd0","c")
        a.obj(prop,Vector3(0,-0.197,0),Vector3(0.133,0.016,0.133),"bacfd0","c")
    elif lesson:
        view=Vector3(1.36,1.66,1.86)
        aim=Vector3(-0.09,1.13,-0.73)
        b(0,1.73,-2,3.62,1.54,0.09,"23483e")
        other=spin(Vector3(-1.14,0,-1.6),PI,2)
        a.text(self,Vector3(0.2,2.14,-1.922),"FRENCH   /   ASKING FOR A ROOM",31)
        for j in 3: board.append(a.text(self,Vector3(0.22,1.8-0.288*j,-1.92),["Bonjour !","Avez-vous une chambre ?","Merci beaucoup."][j],33))
        b(0,0.768,-0.49,0.55,0.014,0.355,"efe0bf")
        prop=b(0.13,0.85,-0.48,0.018,0.18,0.019,"36434c")
    else:
        if chapel:
            for i in 6:
                for j in 5: b(-2.116,1.12+0.299*j,-1.51+i*0.31,0.049,0.273,0.286,["+984745","+406ba4","+b39439"][(j+i)%3])
            b(-2.06,1.76,-0.78,0.073,1.27,0.091,"eedabb")
            b(-2.06,1.98,-0.78,0.073,0.094,0.72,"eedabb")
        else:
            for j in 6:
                b(-2.11,1.21+0.24*j,-0.72,0.065,0.22,1.54,"+7394a8")
            b(-2.06,1.81,-0.72,0.065,1.7,0.063,"ece2c6")
        b(0,0.785,-0.51,0.596,0.047,0.39,"505c66")
        b(0,1.01,-0.71,0.608,0.43,0.045,"202a34")
        b(0,1.01,-0.683,0.557,0.38,0.012,"+1c4351")
        for i in 8: board.append(b(-0.052,1.154-i*0.039,-0.666,0.32+0.088*sin(i),0.013,0.009,"+87dcbf"))
        b(0.54,0.861,-0.53,0.16,0.21,0.16,"eee0bd","c")
        b(0.54,0.968,-0.53,0.135,0.01,0.135,"503120","c")
        b(-0.64,1,-0.64,0.038,0.49,0.038,"b99965","c")
        b(-0.64,1.29,-0.64,0.44,0.32,0.44,"+eead63","p")
func animate(dt):
    timer+=dt
    var t=timer
    var q=clampf(t/maxf(0.01,length_sec),0,1)
    if night!=null:
        var minute=int(lerpf(g.minutes,1920,q))%1440
        night.text="%02d:%02d"%[floori(minute/60.0),minute%60]
        var daylight=1-smoothstep(0,0.28,q)+smoothstep(0.74,1,q)
        g.env.ambient_light_energy=0.16+daylight*0.3
        g.sun.light_energy=0.035+daylight*0.45
        keylight.light_energy=0.31+daylight*0.46
        if night_glow: night_glow.light_energy=0.55+daylight*0.55
    for j in steam_fire.size(): steam_fire[j].scale.y=0.11+0.03*sin(t*9+j*1.7)
    match k:
        "sleep_home","sleep_church":
            board[0].scale.y=0.2+0.012*sin(t*1.7)
            board[1].position.y=aim.y+0.5+0.06*sin(t*1.4)
        "eat": bite_scene(q)
        "car":
            hero.torso.scale=Vector3(1,1+0.018*sin(t*1.8),1)
            board[0].position.y=1.55+0.07*sin(t*1.4)
        "street":
            var f=smoothstep(0,2.45,t)
            hero.position=Vector3(0.76*f,0.234*f+0.009*sin(t*2)*f,0)
            hero.rotation=Vector3(0,0,PI*0.5*f)
            hero.rotate_object_local(Vector3.UP,PI)
            for e in hero.eyes: e.scale.y=1-0.92*f
        "shower":
            prop.rotation.z=0.12*sin(t*3)
            for i in drops.size():
                drops[i].position=Vector3(-1.3+0.14*sin(i*27),2.3-2.1*fmod(1.47*t+i*0.083,1),-0.3+0.14*cos(i*16))
            for i in steam.size():
                var f=fmod(0.32*t+0.156*i,1)
                steam[i].position=Vector3(-1.31+1.74*fmod(0.32*i,1)+0.14*sin(t+i),1.92+f,0.12)
                steam[i].scale=Vector3.ONE*(0.014+0.36*sin(f*PI))
        "bench":
            hero.head.rotation.y=-0.4+0.18*cos(t)
            hero.arms[1].rotation.z=0.55+0.15*cos(2*t)
            tail.rotation.y=sin(3*t)*0.65
        "door","talk":
            if door:
                door.rotation.y=-1.4*smoothstep(0,0.68,t)*(1-smoothstep(0.83,1,q))
                other.visible=q>0.162 and q<0.86
            other.head.rotation.x=0.09*sin(7*t)
            other.arms[0].rotation.x=0.35+0.15*cos(t*3)
            other.elbows[0].rotation.x=0.9+0.35*cos(t*5)
            hero.head.rotation.x=0.1*sin(5*t)
            hero.arms[0].rotation.x=0.3+0.12*sin(3*t)
            hero.elbows[0].rotation.x=0.8+0.3*sin(4*t)
        "bar":
            sip(t,Vector3(0.22,0.862,-0.42))
            var level=1.0-0.65*smoothstep(0.15,0.95,q)
            board[0].scale.y=level
            board[1].position.y=-0.095+0.171*level
            for j in steam.size(): steam[j].scale.y=0.22+0.09*sin(t*11+j*2)
        "cafe":
            sip(t,Vector3(0.22,0.825,-0.42))
            other.head.rotation.y=0.15*sin(t)
            for j in steam.size(): steam[j].position=prop.position+Vector3(sin(t*2+j)*0.02,0.09+fmod(t*0.15+j*0.07,0.2),0)
        "school":
            for j in 3: board[j].visible=q>0.235*j
            other.arms[0].rotation.z=1.62+0.35*sin(t*3)
            hero.head.rotation.x=-0.13-0.27*sin(t*2)
            prop.position.x=0.129*sin(4*t)
            hero.reach(1,prop.global_position)
        _:
            for i in 2: hero.reach(i,to_global(Vector3((2*i-1)*0.11+0.023*cos(t*6),0.85+sin(14*t+3*i)*0.019,-0.46)))
            hero.head.rotation.x=-0.14+0.044*sin(t*2)
            for j in board.size(): board[j].visible=j<=int(t*3)%10
    cam.position=view*(1-0.044*sin(q*PI))
    if k in ["talk","bench","street","door"]:
        var qray=PhysicsRayQueryParameters3D.create(to_global(aim),cam.global_position)
        var world=get_world_3d().direct_space_state
        var collision=world.intersect_ray(qray)
        if not collision.is_empty():
            var alt=to_global(Vector3(-cam.position.x,cam.position.y+0.64,-cam.position.z))
            qray.to=alt
            if k!="door" and world.intersect_ray(qray).is_empty(): cam.global_position=alt
            elif collision.position.distance_to(to_global(aim))>1.56: cam.global_position=collision.position+collision.normal*0.12
            else: cam.position=Vector3(0,4.33,0.52)
    cam.look_at(to_global(aim),Vector3.UP)
func close():
    if k=="eat" and eat_ice:
        other.stride(0,0)
        other.head.rotation=Vector3.ZERO
    if door: door.rotation.y=0
    if has_meta("frame"): get_meta("frame").show()
    queue_free()
