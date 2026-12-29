extends Node3D
var a
var torso
var head
var eyes=[]
var arms=[]
var legs=[]
var elbows=[]
var bag
var pack
var grip
var haze=[]
var phase=0.0
var motion=0.0
var skin
var coat
var step_time=0.0
func build(art,i=-1):
    a=art
    var hero=i<0
    skin="e5ae8c" if hero else ["bd8969","9e684c","dda885","e1b699"][i%4]
    coat="b82032" if hero else ["51677c","926748","997036","466759","705772"][i%5]
    var hair="322020" if hero else ["53382b","957454","413332"][i%3]
    scale=Vector3.ONE*(0.91 if hero else 0.97+0.025*(i%4))
    torso=a.group(self,Vector3(0,0.80,0))
    var jeans="2f4a6e" if hero else ["393c49","4a4038","2c3440"][i%3]
    var lip="a4544c" if hero or i%2 else "955a4c"
    a.obj(torso,Vector3.ZERO,Vector3(1,1,0.68),coat,a.lathe("torso2",[[-0.2 if hero else -0.1,0.01],[-0.19 if hero else -0.08,0.19],[0.03,0.16],[0.14,0.147],[0.32,0.178],[0.42,0.19],[0.49,0.13],[0.53,0.01]]))
    a.obj(torso,Vector3(0,0.55,0),Vector3(0.12,0.14,0.12),skin,"c")
    a.obj(torso,Vector3(0,0.505,0),Vector3(0.2,0.085,0.18),"1f5a48" if hero else "c9b7a0","s")
    if hero:
        var front=[Vector3(0,-0.19,-0.13),Vector3(0,0.03,-0.11),Vector3(0,0.14,-0.101),Vector3(0,0.32,-0.122),Vector3(0,0.43,-0.128),Vector3(0,0.5,-0.08)]
        for j in 5:
            a.rod(torso,front[j],front[j+1],0.065,"153c2e")
            for s in [-1,1]: a.rod(torso,front[j]+Vector3(s*0.045,0,0),front[j+1]+Vector3(s*0.045,0,0),0.022,"8e1826")
        pack=a.group(torso,Vector3(0,0.22,0.185))
        a.obj(pack,Vector3.ZERO,Vector3.ONE,"6b4a32",a.slab("pack",rounded(0.26,0.32,0.09),0.13))
        a.obj(pack,Vector3(0,-0.06,0.07),Vector3.ONE,"845d3f",a.slab("pocket",rounded(0.19,0.13,0.04),0.04))
        for s in [-1,1]:
            a.rod(pack,Vector3(s*0.09,0.13,-0.02),Vector3(s*0.11,0.24,-0.2),0.028,"3d2b20")
            a.rod(pack,Vector3(s*0.11,0.24,-0.2),Vector3(s*0.1,-0.08,-0.305),0.028,"3d2b20")
    head=a.group(torso,Vector3(0,0.75,-0.017))
    a.obj(head,Vector3.ZERO,Vector3(0.416,0.474,0.404),skin,"s")
    a.obj(head,Vector3(0,0.125,0.047),Vector3(0.465,0.335,0.435),hair,"s")
    a.obj(head,Vector3(0,-0.015,0.108),Vector3(0.43,0.427 if hero else 0.30,0.26),hair,"s")
    a.obj(head,Vector3(0,-0.074,-0.195),Vector3(0.046,0.052,0.043),skin,"s")
    a.obj(head,Vector3(0,-0.127,-0.169),Vector3(0.078,0.014,0.022),"9f5449","s")
    if hero:
        a.obj(head,Vector3(0,-0.132,0.206),Vector3(0.38,0.45,0.155),hair,"s")
        a.rod(head,Vector3(-0.035,0.013,-0.239),Vector3(0.035,0.013,-0.239),0.009,"3b2b22")
    for s in [-1,1]:
        if hero:
            a.obj(head,Vector3(s*0.186,-0.061,-0.035),Vector3(0.072,0.44,0.159),hair,"s")
            a.obj(head,Vector3(s*0.093,0.157,-0.123),Vector3(0.224,0.126,0.104),hair,"s").rotation.z=-s*0.43
            a.rod(head,Vector3(s*0.168,0.01,-0.23),Vector3(s*0.205,0.015,0),0.009,"45362e")
            var rim=MeshInstance3D.new()
            head.add_child(rim)
            var ring=TorusMesh.new()
            ring.inner_radius=0.071
            ring.outer_radius=0.080
            ring.rings=20
            ring.ring_segments=6
            rim.mesh=ring
            rim.rotation.x=PI/2
            rim.position=Vector3(s*0.09,0.006,-0.235)
            rim.material_override=a.mat("473429")
            a.obj(head,rim.position,Vector3(0.144,0.144,0.008),"b6e5ed2a","s")
        var eye=a.group(head,Vector3(s*0.087,0.005,-0.183))
        eyes.append(eye)
        a.obj(eye,Vector3.ZERO,Vector3(0.079,0.088,0.039),"fff3df","s")
        a.obj(eye,Vector3(0,0,-0.016),Vector3(0.056,0.074,0.026),"4b3424","s")
        a.obj(eye,Vector3(0.012,0.015,-0.03),Vector3(0.014,0.016,0.008),"+fff6ea","s")
        a.obj(head,Vector3(s*0.085,0.081,-0.176),Vector3(0.084,0.014,0.022),hair,"s")
        var arm=a.group(torso,Vector3(s*0.188,0.43,0))
        a.obj(arm,Vector3.ZERO,Vector3.ONE,coat,a.lathe("upper",[[-0.27,0.001],[-0.255,0.052],[-0.12,0.06],[0,0.064],[0.035,0.001]]))
        var elbow=a.group(arm,Vector3(0,-0.255,0))
        a.obj(elbow,Vector3.ZERO,Vector3.ONE,coat,a.lathe("fore",[[-0.205,0.001],[-0.2,0.043],[-0.07,0.058],[0,0.053],[0.04,0.001]]))
        var hand=a.group(elbow,Vector3(0,-0.245,0))
        a.obj(hand,Vector3.ZERO,Vector3(0.065,0.11,0.085),skin,"s")
        a.rod(hand,Vector3(0,0.02,-0.025),Vector3(-s*0.02,-0.035,-0.062),0.024,skin)
        arms.append(arm)
        elbows.append(elbow)
        var hip=a.group(self,Vector3(s*0.095,0.801,0))
        var knee=a.group(hip,Vector3(0,-0.36,0))
        var foot=a.group(knee,Vector3(0,-0.36,0))
        a.obj(hip,Vector3.ZERO,Vector3.ONE,jeans,a.lathe("thigh",[[-0.39,0.001],[-0.37,0.06],[-0.28,0.066],[-0.12,0.088],[0,0.096],[0.07,0.001]]))
        a.obj(knee,Vector3.ZERO,Vector3.ONE,jeans,a.lathe("shin",[[-0.34,0.001],[-0.33,0.048],[-0.27,0.047],[-0.12,0.072],[0,0.062],[0.035,0.001]]))
        a.obj(foot,Vector3(0,0.035,0),Vector3(0.125,0.13,0.135),"141416","c")
        a.obj(foot,Vector3(0,-0.022,-0.045),Vector3(0.135,0.095,0.25),"141416","s")
        a.obj(foot,Vector3(0,-0.064,-0.045),Vector3(0.13,0.032,0.25),"0b0b0c")
        a.obj(knee,Vector3(0,-0.3,0),Vector3(0.12,0.12,0.12),"141416","c")
        legs.append([hip,knee,foot])
    if hero:
        bag=luggage(self)
        grip=bag.get_node("Grip")
        for j in 5:
            haze.append(a.obj(self,Vector3.ZERO,Vector3(0.12,0.21,0.12),"82ce4872","s"))
            haze.back().hide()
    return self
func rounded(w,h,r):
    var p=[]
    for c in [[1,1,0],[-1,1,1],[-1,-1,2],[1,-1,3]]:
        for j in 5:
            var t=(c[2]+j/4.0)*PI/2
            p.append(Vector2(c[0]*(w/2-r)+r*cos(t),c[1]*(h/2-r)+r*sin(t)))
    return p
func luggage(parent):
    var n=a.group(parent,Vector3(0.46,0,0.255))
    a.obj(n,Vector3(0,0.42,0),Vector3.ONE,"a51f36",a.slab("case",rounded(0.44,0.64,0.09),0.25))
    a.obj(n,Vector3(0,0.42,0),Vector3.ONE,"2a2024",a.slab("zip",rounded(0.45,0.65,0.094),0.025))
    for z in [-0.129,0.129]:
        for j in [-2,-1,0,1,2]: a.rod(n,Vector3(j*0.07,0.18,z),Vector3(j*0.07,0.66,z),0.018,"bb3048")
    for s in [-1,1]:
        for z in [-0.085,0.085]:
            a.obj(n,Vector3(s*0.16,0.085,z),Vector3(0.035,0.055,0.035),"222228","c")
            a.obj(n,Vector3(s*0.16,0.037,z),Vector3(0.072,0.035,0.072),"17171b","c").rotation.z=PI/2
        a.rod(n,Vector3(s*0.085,0.73,0.07),Vector3(s*0.085,0.95,0.07),0.022,"c3c6ca")
    a.rod(n,Vector3(-0.07,0.75,-0.03),Vector3(0.07,0.75,-0.03),0.03,"222228")
    a.obj(n,Vector3(0.1,0.66,0.15),Vector3(0.07,0.11,0.012),"e8c171").rotation.z=0.3
    a.obj(n,Vector3(0,0.96,0.07),Vector3(0.22,0.045,0.05),"222228").name="Grip"
    return n
func reach(i,target):
    var local=torso.to_local(target)-arms[i].position
    var d=clampf(local.length(),0.08,0.499)
    var lift=acos(clampf((0.065+d*d-0.06)/(0.51*d),-1,1))
    var bend=PI-acos(clampf((0.125-d*d)/0.125,-1,1))
    arms[i].quaternion=Quaternion(Vector3.DOWN,local.normalized())*Quaternion(Vector3.RIGHT,-lift)
    elbows[i].rotation=Vector3(bend,0,0)
func stride(dt,speed,carry=false,dirty=false):
    step_time+=dt
    motion=move_toward(motion,clampf(speed/1.5,0,1),dt*4)
    var run=clampf((speed-2.4)/1.6,0,1)
    phase+=dt*speed*lerpf(4.3,3.1,run)
    var m=smoothstep(0,1,motion)
    var height=0.0
    for i in 2:
        var t=phase+i*PI
        var swing=maxf(0,-sin(t))
        var h=lerpf(0.42,0.68,run)*cos(t)*m
        var k=-(0.08+lerpf(0.95,1.5,run)*swing*swing)*m
        legs[i][0].rotation.x=h
        legs[i][1].rotation.x=k
        legs[i][2].rotation.x=-(h+k)+(0.22*cos(t)-0.1)*swing*m
        height=maxf(height,0.36*cos(h)+0.36*cos(h+k))
        arms[i].rotation=Vector3(-lerpf(0.35,0.7,run)*cos(t)*m,0,(i*2-1)*0.09)
        elbows[i].rotation=Vector3(0.14+(0.22+run)*m-0.15*cos(t)*m,0,0)
    for leg in legs: leg[0].position.y=0.081+height
    torso.position.y=0.08+height+0.004*sin(step_time*2)*(1-m)
    torso.rotation=Vector3(-0.04*m-0.14*run,0.07*cos(phase)*m,0.022*sin(phase)*m)
    head.rotation.y=-torso.rotation.y
    var blink=0.1 if fmod(step_time+get_index()*0.7,3.7)<0.12 else 1.0
    for e in eyes: e.scale.y=blink
    if bag!=null:
        bag.visible=carry
        pack.visible=carry
        if carry:
            bag.rotation.x=-0.65*m
            bag.position=Vector3(0.42,0,0.255).lerp(Vector3(0.32,0.02,0.64),m)
            bag.scale.y=1.0-0.07*m
            reach(1,grip.global_position)
        for i in haze.size():
            var t=fmod(step_time*0.61+i*0.2,1.0)
            haze[i].visible=dirty
            haze[i].position=Vector3(sin(i*4+t*3)*0.41,0.68+t*1.26,0.1+cos(i+t*5)*0.32)
            haze[i].scale=Vector3(0.136,0.29,0.136)*maxf(0.01,sin(t*PI))
func sit():
    torso.position.y=0.54
    torso.rotation=Vector3.ZERO
    for e in elbows: e.rotation.x=0.9
    for limb in legs:
        limb[0].position.y=0.54
        limb[0].rotation.x=PI/2
        limb[1].rotation.x=-PI/2
        limb[2].rotation.x=0
    if bag!=null: bag.hide()

