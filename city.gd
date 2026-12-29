extends Node3D
const Person=preload("res://actor.gd")
const SNOW="d4dfe4"
const STONE="b1a393"
const SLATE="474e56"
var a
var places=[]
var blocks=[]
var folk=[]
var birds=[]
var cars=[]
var banner_no=0
var tram
const TRAM_Z=46.4
const TRAM_SPEED=8.0
var wheels=[]
var lamps=[]
var horn=AudioStreamPlayer.new()
var quiet_horn=0.0
var flakes
var clock=0.0
var slopes=["845746","91644f","836854","77615a","93806e","815749"]
func block(v,d):
    blocks.append(Rect2(v.x-d.x*0.5-0.32,v.z-d.z*0.5-0.32,d.x+0.64,d.z+0.64))
    var b=StaticBody3D.new()
    add_child(b)
    b.position=v
    var s=CollisionShape3D.new()
    s.shape=BoxShape3D.new()
    s.shape.size=d
    b.add_child(s)
func poi(k,title,v,yaw=0.0):
    var p={"kind":k,"title":title,"pos":v,"yaw":yaw,"id":places.size(),"used":0,"home":randf()<0.77,"door":null}
    places.append(p)
    return p
func build(art):
    a=art
    a.tile(Vector3(0,-0.31,0),Vector3(340,0.5,340),SNOW)
    for x in [-46,-16,16,46]:
        a.tile(Vector3(x,-0.047,0),Vector3(7,0.07,205),"4b545b")
        for z in range(-86,87,4): a.tile(Vector3(x,-0.01,z),Vector3(0.09,0.011,1.8),"c5bfae")
    for z in [-39,-13,13,39]:
        a.tile(Vector3(0,-0.038,z),Vector3(211,0.068,8.5),"4a5259")
        for x in range(-90,91,4): a.tile(Vector3(x,0.001,z),Vector3(1.68,0.01,0.084),"c5bfae")
        for x in [-36,-7,7,36]:
            var v=Vector3(x,0,z+3.18*(1 if x>0 else -1))
            motor(v,false)
            for s in [-1,1]: a.tile(v+Vector3(2.19*s,0.009,0),Vector3(0.073,0.014,1.95),STONE)
        motor(Vector3(z,0,z+1.12),true,1)
        motor(Vector3(-z,0,z-1.12),true,-1)
        for x in [-11,21]:
            for i in 10: a.tile(Vector3(x,0.006,z-3.65+0.8*i),Vector3(1.56,0.01,0.31),"bdc1bf")
    for x in [-31,0,31]:
        for z in [-26,0,26]:
            a.tile(Vector3(x,-0.021,z),Vector3(23 if x!=0 else 25,0.04,17.37),"918f89")
    for i in range(-30,30):
        for j in range(-31,31):
            a.tile(Vector3((i+0.48*(j&1))*0.399,0.003,j*0.27),Vector3(0.385,0.016,0.258),["757574","888483","807e7d","8c8985"][randi()%4])
    var idx=0
    for center in [Vector3(0,0,-26),Vector3(31,0,-26),Vector3(31,0,0),Vector3(0,0,26),Vector3(-31,0,0)]:
        for side in [1,-1]:
            for col in 4:
                idx+=1
                if idx<=4 or idx>=33 and idx<=35: continue
                var kind={9:"school",18:"bar",30:"storage"}.get(idx,"house")
                house(center+Vector3((col-1.5)*5.52,0,side*5.72),side,idx,kind)
                if col==0 or col==3:
                    var out=-1.0 if col==0 else 1.0
                    banner(center+Vector3((col-1.5)*5.52+out*2.86,2.66,side*2.94),out*PI/2)
    # Outer streets use the same gables, windows and cornices as the inner streets.
    for z in [-82,-63,-51,51,63,82]:
        for x in range(-85,86,6):
            if abs(abs(x)-16)<6 or abs(abs(x)-46)<6: continue
            house(Vector3(x,0,z+randf_range(-0.85,0.85)),1 if z<0 else -1,randi_range(1,70),"far")
    for x in [-59,59,-76,76]:
        for z in range(-44,45,6):
            if abs(abs(z)-13)<7 or abs(abs(z)-39)<7: continue
            house(Vector3(x+randf_range(-0.65,0.65),0,z),1 if x<0 else -1,randi_range(1,70),"far",true)
    church()
    gym()
    bakery()
    decor()
    lights()
    park_things()
    park()
    market()
    for v in [Vector3(-6,0,3),Vector3(6,0,-3),Vector3(-38,0,-28),Vector3(-24,0,-23),Vector3(38,0,26),Vector3(-30,0,22)]:
        a.tile(v+Vector3(0,0.46,0),Vector3(2.2,0.1,0.55),"835c41")
        for y in [0.68,0.87]: a.tile(v+Vector3(0,y,0.25),Vector3(2.2,0.15,0.064),"8c6445")
        for s in [-1,1]: a.tile(v+Vector3(0.86*s,0.27,0),Vector3(0.09,0.54,0.45),SLATE)
        block(v+Vector3(0,0.44,0),Vector3(2.21,0.9,0.58))
        poi("bench","Bench",v+Vector3(0,0,-0.86))
    for x in [-41,-21,-10,10,21,41]:
        for z in [-34,-18,-8,8,18,34]:
            var v=Vector3(x,0,z)
            a.tile(v+Vector3(0,1.59,0),Vector3(0.095,3.18,0.095),"29383b","c")
            a.tile(v+Vector3(0,3.34,0),Vector3(0.31,0.51,0.31),"+ffd187")
            a.tile(v+Vector3(0,3.75,0),Vector3(0.6,0.37,0.6),"253539","p")
            a.tile(v+Vector3(0,0.09,0.38),Vector3(0.79,0.23,0.66),SNOW,"s")
    for x in [-40,-22,-10,10,23,40]:
        for z in [-5.9,5.9,19,33]:
            if not free_at(Vector3(x,0,z),1.2): continue
            pine(Vector3(x,0,z),randf_range(2.9,4.8))
    for i in 60:
        var v=Vector3(randf_range(-11,11),0,[-7.7,7.7,-17.95,17.95].pick_random())
        if free_at(v,1.1): a.tile(v+Vector3(0,0.21,0),Vector3(0.74,0.55,0.67),"406452","s")
    for z in [-47]:
        for x in range(-68,69,7): pine(Vector3(x,0,z),randf_range(3,6),false)
    for x in [-54,54]:
        for z in range(-40,41,8): pine(Vector3(x,0,z),randf_range(3,5),false)
    # Small fountain in Grand Place; the lawn in the park is dry.
    for spec in [[0.19,3.6,0.38,STONE],[0.4,3.25,0.06,SNOW],[1,0.57,1.2,STONE],[1.6,1.47,0.23,STONE]]:
        a.tile(Vector3(0,spec[0],0),Vector3(spec[1],spec[2],spec[1]),spec[3],"c")
    block(Vector3(0,0.7,0),Vector3(3.4,1.4,3.4))
    for z in [-13,13]:
        a.tile(Vector3(0,0.008,z),Vector3(25,0.012,8.5),"cobble:8a827a")
        for s in [-1,1]: a.tile(Vector3(0,0.05,z+s*4.3),Vector3(25,0.12,0.22),"stone:9a948c")
    park_more()
    road_details()
    tram_line()
    a.bake(self)
    build_tram()
    populate()
func free_at(v,r):
    for rect in blocks:
        if rect.grow(r).has_point(Vector2(v.x,v.z)): return false
    for p in places:
        if p.pos.distance_to(v)<r+1: return false
    return true
func house(v,s,i,k,sideways=false):
    var yaw=PI*(0.5 if sideways else 0)+(PI if s<0 else 0)
    var f=Vector3(0,0,1).rotated(Vector3.UP,yaw)
    var u=Vector3(1,0,0).rotated(Vector3.UP,yaw)
    var h=5.8+2.34*(i%3)
    var wall=("brick:" if i%3 else "plaster:")+slopes[(i*5+int(abs(v.z)))%6]
    var width=5.5 if k!="far" else 5.93
    var mid=v-f*2.78
    a.tile(mid+Vector3.UP*h*0.5,Vector3(width,h,5.56),wall,"b",yaw)
    a.tile(mid+Vector3(0,h+0.95,0),Vector3(width+0.08,2.04,5.76),"tile:"+SLATE,"r",yaw)
    a.tile(mid+Vector3(0,h+1.05,0),Vector3(width+0.09,2.02,5.78),SNOW,"r",yaw)
    a.tile(mid+u*1.55+Vector3(0,h+1.29,0),Vector3(0.5,1.65,0.46),wall)
    for y in [0.2,2.53,h]: a.tile(v+Vector3(0,y,0)+f*0.077,Vector3(width,0.137,0.20),STONE,"b",yaw)
    var floors=int((h-0.8)/2.37)
    for j in floors:
        for t in [-1.55,0.0,1.55]: window(v-f*5.58+u*t+Vector3(0,1.45+j*2.37,0),yaw+PI,(i+j)%5==0)
        for side in [-1,1]:
            for t in [1.5,4.1]: window(v-f*t+u*side*(width*0.5+0.02)+Vector3(0,1.45+j*2.37,0),yaw+side*PI/2,(i+j+int(t))%6==0)
    for side in [-1,1]:
        a.tile(v+u*side*(width*0.5-0.12)+f*0.12+Vector3(0,h*0.5,0),Vector3(0.09,h,0.09),"3a4046","c")
        for q in int(h/0.5): a.tile(v-f*5.58+u*side*(width*0.5-0.15)+Vector3(0,0.25+q*0.5,0),Vector3(0.34 if q%2 else 0.22,0.24,0.08),STONE,"b",yaw)
    if i%7==2 and k!="far": banner(v-f*5.68+Vector3(0,h-0.55,0),yaw+PI)
    if i%4==0:
        for j in 4:
            a.tile(v+f*0.08+Vector3(0,h+0.26+j*0.52,0),Vector3(5.28-j*1.22,0.52,0.18),wall,"b",yaw)
            a.tile(v+f*0.1+Vector3(0,h+0.5+j*0.52,0),Vector3(5.34-j*1.22,0.07,0.22),SNOW,"b",yaw)
    elif i%4==1:
        a.tile(v+Vector3(0,h+0.39,0),Vector3(2.33,1.65,1.22),wall,"r",yaw)
        a.tile(v+Vector3(0,h+0.41,0)+f*0.63,Vector3(0.75,0.75,0.08),SLATE,"c",yaw)
    elif i%4==2:
        a.tile(v+f*0.22+Vector3(0,4.04,0),Vector3(2.7,2.55,0.68),STONE,"b",yaw)
        a.tile(v+f*0.26+Vector3(0,5.41,0),Vector3(2.86,0.18,0.81),SNOW,"b",yaw)
    for j in range(2+i%3):
        for col in [-1,0,1]:
            if j==0 and col==0: continue
            var base=v+u*col*1.71+Vector3(0,1.37+j*2.37,0)+f*(0.59 if i%4==2 and j==1 and col==0 else 0.08)
            a.tile(base,Vector3(1.19,1.73,0.13),STONE,"b",yaw)
            a.tile(base+f*0.08,Vector3(1.02,1.55,0.06),"+dbad71" if (i+col+j)%4==0 else "415464","b",yaw)
            a.tile(base+f*0.13,Vector3(0.047,1.55,0.055),STONE,"b",yaw)
            a.tile(base+f*0.13+Vector3(0,0.29,0),Vector3(1.03,0.054,0.06),STONE,"b",yaw)
            for side in [-1,1]: a.tile(base+u*side*0.74+f*0.02,Vector3(0.24,1.66,0.07),["385348","6b3a34","3d4c63"][i%3],"b",yaw)
            a.tile(base+f*0.12-Vector3(0,0.29,0),Vector3(1.03,0.045,0.05),STONE,"b",yaw)
            a.tile(base+f*0.14+Vector3(0,1.04,0),Vector3(0.22,0.24,0.16),"d8cbb4","b",yaw)
            for side in [-1,1]:
                a.tile(base+u*side*0.39+f*0.115+Vector3(0,0.2,0),Vector3(0.2,1.1,0.015),"b9645a" if (i+col+j)%4==0 else "8fa0ad","b",yaw)
                for slat in 6: a.tile(base+u*side*0.74+f*0.065+Vector3(0,slat*0.25-0.63,0),Vector3(0.2,0.04,0.03),"23272e","b",yaw)
            a.tile(base+f*0.11+Vector3(0,0.93,0),Vector3(1.38,0.14,0.22),STONE,"b",yaw)
            a.tile(base+f*0.09-Vector3(0,0.85,0),Vector3(1.32,0.105,0.30),SNOW,"b",yaw)
            if i%4==3 and j==1:
                for bar in 6: a.tile(base+f*0.41+u*(bar*0.205-0.51)-Vector3(0,0.56,0),Vector3(0.032,0.62,0.032),SLATE)
                a.tile(base+f*0.41-Vector3(0,0.26,0),Vector3(1.19,0.056,0.055),SLATE,"b",yaw)
    for j in 16: a.tile(v+u*(j*0.34-2.55)+f*0.2+Vector3(0,h-0.17-0.04*(j%3),0),Vector3(0.05,0.18+0.08*(j%3),0.05),"dcebf2","p",yaw+0.01)
    a.tile(v+f*0.35+Vector3(0,0.06,0),Vector3(1.7,0.12,0.6),STONE,"b",yaw)
    a.tile(v+Vector3(0,1.15,0)+f*0.04,Vector3(1.36,2.31,0.15),"352d2c","b",yaw)
    for side in [-1,1]: a.tile(v+u*side*0.78+Vector3(0,1.25,0)+f*0.12,Vector3(0.17,2.5,0.22),STONE,"b",yaw)
    a.tile(v+Vector3(0,2.45,0)+f*0.14,Vector3(1.9,0.2,0.32),STONE,"b",yaw)
    if k=="far": return
    block(mid+Vector3(0,h/2,0),Vector3(width,h,5.56))
    var p=poi(k,"House "+str(i) if k=="house" else k.capitalize(),v+f*0.92,yaw)
    var n=a.group(self,v)
    n.rotation.y=yaw
    p.door=a.group(n,Vector3(-0.59,0,0.14))
    a.obj(p.door,Vector3(0.59,1.12,0),Vector3(1.18,2.23,0.08),"284644" if i%2 else "62382c")
    a.obj(p.door,Vector3(0.59,1.67,0.052),Vector3(0.84,0.68,0.04),"637780")
    a.obj(p.door,Vector3(0.99,1.03,0.085),Vector3(0.11,0.11,0.14),"e0ad5f","s")
    for y in [0.5,1.05]:
        for x in [0.32,0.86]:
            a.obj(p.door,Vector3(x,y,0.05),Vector3(0.4,0.42,0.025),"8a6a52")
            a.obj(p.door,Vector3(x,y,0.064),Vector3(0.31,0.33,0.025),"284644" if i%2 else "62382c")
    a.obj(p.door,Vector3(0.59,1.67,0.08),Vector3(0.04,0.68,0.02),"d8cbb4")
    a.obj(p.door,Vector3(0.59,1.3,0.09),Vector3(0.28,0.06,0.04),"e0ad5f")
    if k=="house":
        a.obj(n,Vector3(0.94,1.68,0.1),Vector3(0.4,0.31,0.1),"283744")
        a.text(n,Vector3(0.94,1.68,0.164),str(i),22)
    else:
        a.obj(n,Vector3(0,2.53,0.29),Vector3(4.84,0.57,0.16),"204443")
        a.text(n,Vector3(0,2.53,0.395),{"gym":"FITNESS & SHOWER","bakery":"WINTER BAKERY","bar":"THE LAMBIC BAR","school":"LANGUAGE SCHOOL","storage":"BAGGAGE"}[k])
        for l in 12: a.obj(n,Vector3(-2.2+l*0.4,2.22,0.52),Vector3(0.4,0.06,0.94),"953e37" if l%2 else "dac6a3").rotation.x=0.23
func cross(v,h):
    a.tile(v+Vector3(0,h*0.5,0),Vector3(h*0.11,h,h*0.11),"e3b64f")
    a.tile(v+Vector3(0,h*0.68,0),Vector3(h*0.6,h*0.11,h*0.11),"e3b64f")
func window(v,yaw,lit):
    var n=Vector3(0,0,1).rotated(Vector3.UP,yaw)
    var u=Vector3(1,0,0).rotated(Vector3.UP,yaw)
    a.tile(v,Vector3(1.0,1.45,0.08),STONE,"b",yaw)
    a.tile(v+n*0.04,Vector3(0.82,1.27,0.04),"+dbad71" if lit else "34465a","b",yaw)
    a.tile(v+n*0.07,Vector3(0.05,1.27,0.03),"e8e2d6","b",yaw)
    a.tile(v+n*0.07+Vector3(0,0.2,0),Vector3(0.82,0.05,0.03),"e8e2d6","b",yaw)
    a.tile(v+n*0.09-Vector3(0,0.75,0),Vector3(1.14,0.1,0.2),SNOW,"b",yaw)
    a.tile(v+n*0.04+Vector3(0,0.8,0),Vector3(1.14,0.16,0.14),"brick:8a4a38","b",yaw)
    for s in [-1,1]: a.tile(v+u*s*0.58+n*0.02,Vector3(0.14,1.4,0.06),"40594c","b",yaw)
func banner(v,yaw):
    var n=Vector3(0,0,1).rotated(Vector3.UP,yaw)
    a.tile(v,Vector3(4.6,0.8,0.08),"8e2430","b",yaw)
    for y in [-0.45,0.45]: a.tile(v+Vector3(0,y,0),Vector3(4.8,0.08,0.1),"e3b64f","b",yaw)
    var words=["WELCOME TO BRUSSELS!","MERRY CHRISTMAS!","HAPPY NEW YEAR 2027!"]
    a.text(self,v+n*0.08,words[banner_no%3],34).rotation.y=yaw
    banner_no+=1
func door(v,w,h,leaf,glass):
    a.tile(v+Vector3(0,h/2,0),Vector3(w+0.34,h+0.2,0.1),STONE)
    for s in [-1,1]:
        var x=s*w/4
        a.tile(v+Vector3(x,h/2,0.08),Vector3(w/2-0.05,h-0.06,0.08),leaf)
        if glass:
            a.tile(v+Vector3(x,h*0.6,0.13),Vector3(w/2-0.24,h*0.58,0.03),"9fc6d6")
            a.tile(v+Vector3(x,h*0.6,0.15),Vector3(0.04,h*0.58,0.02),leaf)
        else:
            for y in [0.68,0.3]: a.tile(v+Vector3(x,h*y,0.13),Vector3(w/2-0.28,h*0.26,0.04),"6e4a38")
        a.tile(v+Vector3(x,h*0.14,0.13),Vector3(w/2-0.22,h*0.14,0.04),"c9a45a" if glass else "2d201e")
        a.tile(v+Vector3(s*0.1,h*0.46,0.2),Vector3(0.05,0.42,0.07),"e0ad5f")
    a.tile(v+Vector3(0,h+0.3,0.2),Vector3(w+0.6,0.12,0.5),"2c3238")
    a.tile(v+Vector3(0,h+0.4,0.2),Vector3(w+0.55,0.08,0.45),SNOW)
    a.tile(v+Vector3(0,0.05,0.32),Vector3(w+0.6,0.1,0.55),"concrete:9a9a98")
func church():
    var v=Vector3(-33,0,5.5)
    block(v+Vector3(0,4,-2.75),Vector3(8.4,8,5.5))
    a.tile(v+Vector3(0,3.1,-2.75),Vector3(8.4,6.2,5.5),"stone:"+STONE)
    a.tile(v+Vector3(0,7.6,-2.75),Vector3(8.6,3,5.9),"tile:"+SLATE,"r")
    a.tile(v+Vector3(0,7.6,-0.1),Vector3(5.4,2.9,0.4),STONE,"r")
    cross(v+Vector3(0,9.0,0.05),2.3)
    for x in [-3.33,3.33]:
        a.tile(v+Vector3(x,4.7,0),Vector3(1.75,9.4,1.32),"stone:938777")
        a.tile(v+Vector3(x,11.65,0),Vector3(2.61,4.5,2.61),"34514f","p")
        cross(v+Vector3(x,13.8,0),1.2)
        for y in [4,7.65]:
            a.tile(v+Vector3(x,y,0.69),Vector3(0.73,1.7,0.08),"283744")
            a.tile(v+Vector3(x,y+0.85,0.66),Vector3(0.73,0.73,0.12),"283744","s")
    for i in 16:
        var t=i*PI/8
        a.tile(v+Vector3(0.83*cos(t),5+0.83*sin(t),0.12),Vector3(0.39,0.39,0.18),"+bb795a" if i%2 else "53758c","s")
    a.tile(v+Vector3(0,5,0.12),Vector3(1.31,1.31,0.15),"+d9aa61","s")
    door(v+Vector3(0,0,0.06),2.1,2.6,"573d36",false)
    for x in [-2.6,0.0,2.6]: window(v+Vector3(x,2.4,-5.54),PI,true)
    for s in [-1,1]:
        for z in [-1.6,-3.9]:
            window(v+Vector3(s*4.23,2.4,z),s*PI/2,true)
            a.tile(v+Vector3(s*4.35,2.0,z+1.1),Vector3(0.35,4.0,0.45),"stone:938777")
    banner(v+Vector3(0,4.7,-5.6),PI)
    a.text(self,v+Vector3(0,3.24,0.27),"ST. ANNE  /  SHELTER",35)
    poi("church","St. Anne",v+Vector3(0,0,1))
func shopfront(v,w,h,wall,sign_text):
    block(v+Vector3(0,h/2,-2.75),Vector3(w,h,5.5))
    a.tile(v+Vector3(0,h/2,-2.75),Vector3(w,h,5.5),wall)
    for y in [0.15,3.1,h]: a.tile(v+Vector3(0,y,0.08),Vector3(w+0.2,0.18,0.25),STONE)
    for s in [-1,1]:
        var x=s*w*0.3
        a.tile(v+Vector3(x,1.55,0.05),Vector3(w*0.32,2.1,0.1),"+dbad71")
        for j in [-1,0,1]: a.tile(v+Vector3(x+j*w*0.16,1.55,0.13),Vector3(0.07,2.2,0.07),"33302f")
    door(v+Vector3(0,0,0.04),1.5,2.15,"2c3238" if h>5 else "5a3526",true)
    for t in [-2.6,0.0,2.6]:
        window(v+Vector3(t,1.7,-5.54),PI,false)
        window(v+Vector3(t,3.8,-5.54),PI,true)
    for s in [-1,1]:
        for t in [-1.4,-4.0]: window(v+Vector3(s*(w/2+0.02),1.7,t),s*PI/2,false)
    banner(v+Vector3(0,h-0.2,-5.62),PI)
    a.tile(v+Vector3(0,2.78,0.2),Vector3(w*0.7,0.55,0.16),"204443")
    a.text(self,v+Vector3(0,2.78,0.31),sign_text)
func gym():
    var v=Vector3(-5.6,0,-20.3)
    shopfront(v,8.8,6.4,"concrete:657381","FITNESS & SHOWER")
    for j in 6:
        a.tile(v+Vector3(j*1.35-3.4,4.6,0.05),Vector3(1.1,2.0,0.1),"8fb4c4")
        a.tile(v+Vector3(j*1.35-3.4,4.6,0.12),Vector3(1.1,0.06,0.05),"2c3238")
    a.tile(v+Vector3(0,6.65,-2.75),Vector3(9.0,0.4,5.7),"3d444c")
    a.tile(v+Vector3(0,6.93,-2.75),Vector3(8.6,0.18,5.3),SNOW)
    a.tile(v+Vector3(0,6,0.2),Vector3(1.8,0.12,0.12),"e8b04a")
    for s in [-1,1]: a.tile(v+Vector3(s*0.85,6,0.2),Vector3(0.22,0.7,0.22),"e8b04a")
    poi("gym","Gym",v+Vector3(0,0,0.92))
func bakery():
    var v=Vector3(5.6,0,-20.3)
    shopfront(v,8.0,4.6,"brick:9c5a41","WINTER BAKERY")
    a.tile(v+Vector3(0,6.0,-2.75),Vector3(8.4,2.8,5.9),"5b3a34","r")
    a.tile(v+Vector3(0,6.2,-2.75),Vector3(8.1,2.6,5.92),SNOW,"r")
    a.tile(v+Vector3(2.6,6.6,-2.75),Vector3(0.6,2.2,0.6),"7a4636")
    for j in 4: a.tile(v+Vector3(2.6+j*0.18,8.0+j*0.45,-2.75),Vector3.ONE*(0.4+j*0.14),"e6e9ec60","s")
    for j in 17: a.tile(v+Vector3(j*0.4-3.2,2.4,0.5),Vector3(0.4,0.08,0.95),"a7443a" if j%2 else "efdcb8")
    for s in [-1,1]:
        for j in 5: a.tile(v+Vector3(s*2.4+j*0.38-0.76,0.75,0.2),Vector3(0.34,0.2,0.18),"c98a45","s")
    poi("bakery","Bakery",v+Vector3(0,0,0.92))
func bare_tree(v):
    a.tile(v+Vector3(0,1.1,0),Vector3(0.24,2.2,0.24),"4d3d36","c")
    for i in 9:
        var t=i*2.4
        var from=v+Vector3(0,1.5+i*0.17,0)
        var to=from+Vector3(cos(t)*(1.2-i*0.08),0.8,sin(t)*(1.2-i*0.08))
        for n in [a.rod(self,from,to,0.07,"4d3d36"),a.rod(self,from+Vector3(0,0.05,0),to+Vector3(0,0.04,0),0.04,SNOW)]:
            n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
    block(v+Vector3(0,1,0),Vector3(0.4,2,0.4))
func decor():
    for x in [-37,-25,-5,5,25,37]:
        var v=Vector3(x,0,-8.2 if absi(x)!=25 else 8.2)
        if free_at(v,0.8): bare_tree(v)
    for i in 650:
        var z=[-39,-13,13,39].pick_random()+[-4.5,4.5].pick_random()+randf_range(-0.2,0.2)
        var d=randf_range(0.5,1.5)
        a.tile(Vector3(randf_range(-50,50),0.01,z),Vector3(d,d*0.2,d*0.6),SNOW,"s")
    for i in 500:
        var d=randf_range(0.2,0.7)
        a.tile(Vector3(randf_range(-42,42),0.008,randf_range(-33,33)),Vector3(d,0.025,d*0.7),"dde6ea","s")
func pine(v,h,solid=true):
    a.tile(v+Vector3(0,h*0.18,0),Vector3(h*0.07,h*0.36,h*0.07),"51402f","c")
    for j in 6:
        var d=h*(0.6-j*0.083)
        var at=v+Vector3(0,h*(0.3+0.123*j),0)
        var turn=j*0.9+v.x
        a.tile(at,Vector3(d,h*0.24,d),"284b3b" if j%2 else "305745","n",turn)
        a.tile(at+Vector3(0,h*0.043,0),Vector3(d*0.77,h*0.19,d*0.77),SNOW,"n",turn+0.14)
        for k in 4:
            var t=turn+k*TAU/4
            a.tile(at+Vector3(cos(t)*d*0.32,-h*0.035,sin(t)*d*0.32),Vector3(d*0.17,d*0.07,d*0.17),"e9f0f3","s")
    if solid: block(v+Vector3(0,1,0),Vector3(0.52,2,0.52))
func park():
    a.tile(Vector3(-31,0.006,-26),Vector3(22,0.024,16),"c9d4da")
    for x in [-40,-36,-27,-22]:
        for z in [-32,-20]: pine(Vector3(x,0,z),randf_range(3,5))
    for i in 70:
        var v=Vector3(randf_range(-41,-21),0.022,randf_range(-33,-19))
        a.tile(v,Vector3(1.9,0.06,1.65),SNOW,"s")
    var tree=Vector3(-31,0,-30)
    pine(tree,6.8)
    for i in 105:
        var r=1.92-i*0.014
        a.tile(tree+Vector3(r*cos(i*0.312),1.31+i*0.048,r*sin(i*0.312)),Vector3(0.124,0.124,0.124),["+ffc96d","+db4541","+ffeeaa"][i%3],"s")
    for i in 5:
        var t=i*TAU/5
        a.tile(tree+Vector3(0.25*sin(t),7+0.25*cos(t),0),Vector3(0.33,0.33,0.33),"+ffd264","s")
    var cart=Vector3(-31,0,-26)
    block(cart+Vector3(0,0.52,0),Vector3(1.1,1.1,2.1))
    var n=a.group(self,cart)
    n.rotation.y=PI/2
    var frame=a.group(n)
    a.obj(n,Vector3(0,0.66,0),Vector3(1.96,0.84,0.9),"7a3f4a")
    a.obj(n,Vector3(0,1.11,0),Vector3(2.08,0.08,1.02),"f6d6ad")
    for s in [-1,1]:
        a.rod(frame,Vector3(s,1.1,-0.45),Vector3(s,2.35,-0.45),0.05,SLATE)
        a.obj(n,Vector3(s*0.7,0.27,0.45),Vector3(0.54,0.14,0.54),SLATE,"c").rotation.x=PI/2
        for j in 4: a.obj(n,Vector3(s*(0.45+j*0.13),1.2,0.2),Vector3(0.11,0.09,0.11),["e58aa0","f0c04a","8a5a3a","9fd0c0"][j],"s")
    for j in 10: a.obj(frame,Vector3(-1.035+0.23*j,2.38,0),Vector3(0.23,0.1,1.3),"ae473e" if j%2 else "f4dfba")
    a.text(n,Vector3(0,0.7,0.47),"COCOA & SWEETS",26)
    var vendor=citizen(3,cart+Vector3(-0.72,0,0))
    vendor.rotation.y=-PI/2
    a.obj(vendor.head,Vector3(0,-0.1,0.13),Vector3(0.37,0.42,0.17),"6a3b28","s")
    a.obj(vendor.torso,Vector3(0,0.12,-0.135),Vector3(0.24,0.45,0.02),"f4efe6")
    var stall=poi("ice","Cocoa cart",cart+Vector3(1.1,0,0),PI/2)
    stall.vendor=vendor
    stall.frame=frame
func park_things():
    for z in [-33.6,-18.6]:
        for i in 30:
            var x=-41.8+i*0.74
            if absf(x+31)>2.5:
                a.tile(Vector3(x,0.4,z),Vector3(0.06,0.8,0.06),"2b3336")
                a.tile(Vector3(x+0.37,0.65,z),Vector3(0.74,0.05,0.04),"2b3336")
    for v in [Vector3(-37,0,-29),Vector3(-25.5,0,-22.5)]:
        for j in 3: a.tile(v+Vector3(0,[0.35,0.9,1.3][j],0),Vector3.ONE*[0.8,0.55,0.38][j],"eef3f6","s")
        a.tile(v+Vector3(0,1.3,0.22),Vector3(0.07,0.07,0.22),"e07a28","s")
        a.tile(v+Vector3(0,1.56,0),Vector3(0.3,0.25,0.3),"222228","c")
        block(v+Vector3(0,0.5,0),Vector3(0.8,1,0.8))
    var g=Vector3(-25,0,-29)
    a.tile(g+Vector3(0,0.12,0),Vector3(3.6,0.24,3.6),STONE,"c")
    for i in 6: a.tile(g+Vector3(cos(i*TAU/6)*1.55,1.4,sin(i*TAU/6)*1.55),Vector3(0.12,2.6,0.12),"e8e2d6","c")
    a.tile(g+Vector3(0,3.2,0),Vector3(4,1.1,4),"34514f","p")
    a.tile(g+Vector3(0,3.55,0),Vector3(2.4,0.75,2.4),SNOW,"p")
    block(g+Vector3(0,1,0),Vector3(3.3,2,3.3))
    for v in [Vector3(-34,0,-22),Vector3(-28,0,-22),Vector3(-34,0,-28)]:
        a.tile(v+Vector3(0,0.46,0),Vector3(1.8,0.1,0.5),"835c41")
        a.tile(v+Vector3(0,0.8,-0.23),Vector3(1.8,0.35,0.07),"835c41")
        for s in [-1,1]: a.tile(v+Vector3(s*0.7,0.23,0),Vector3(0.09,0.46,0.45),SLATE)
        block(v+Vector3(0,0.5,0),Vector3(1.8,1,0.5))
    for v in [Vector3(-39,0,-23),Vector3(-22,0,-25),Vector3(-34,0,-32),Vector3(-28,0,-32)]: bare_tree(v)
    for i in 40:
        var v=Vector3(randf_range(-41,-21),0.18,[-32.8,-19.4].pick_random())
        a.tile(v,Vector3(0.7,0.45,0.6),"3d5a48","s")
        a.tile(v+Vector3(0,0.18,0),Vector3(0.55,0.2,0.45),SNOW,"s")
func park_more():
    var o=Vector3(-37.5,0,-25.5)
    for x in [-1.3,1.3]:
        for z in [-0.6,0.6]: a.rod(self,o+Vector3(x,0,z),o+Vector3(x,2.3,0),0.09,"8e3a30")
    a.rod(self,o+Vector3(-1.4,2.3,0),o+Vector3(1.4,2.3,0),0.1,"8e3a30")
    for x in [-0.55,0.55]:
        for s in [-0.2,0.2]: a.rod(self,o+Vector3(x+s,2.3,0),o+Vector3(x+s,0.6,0),0.025,"33383d")
        a.tile(o+Vector3(x,0.6,0),Vector3(0.55,0.08,0.28),"d49a3a")
    block(o+Vector3(0,0.5,0),Vector3(2.8,1,1))
    var sl=Vector3(-24.5,0,-23)
    a.rod(self,sl+Vector3(0,1.4,0),sl+Vector3(1.9,0.15,0),0.5,"3a7ca0")
    for j in 6: a.tile(sl+Vector3(-0.45,0.2+j*0.23,0),Vector3(0.1,0.06,0.6),"d49a3a")
    for z in [-0.3,0.3]: a.rod(self,sl+Vector3(-0.45,0,z),sl+Vector3(-0.45,1.7,z),0.07,"33383d")
    block(sl+Vector3(0.6,0.5,0),Vector3(2.4,1,0.7))
    var rink=Vector3(-37,0.04,-21.5)
    a.tile(rink,Vector3(5.5,0.03,3.6),"bfe0ee")
    for s in [-1,1]:
        a.tile(rink+Vector3(0,0.12,s*1.85),Vector3(5.6,0.22,0.12),"a7443a")
        a.tile(rink+Vector3(s*2.8,0.12,0),Vector3(0.12,0.22,3.7),"a7443a")
    for j in 14:
        var p=Vector3(-31+cos(j*0.45)*1.5,0.15,-30+sin(j*0.45)*1.5)
        a.tile(p,Vector3(0.32,0.3,0.32),["b83a3a","2f6a8e","3f7a4a","d4a040"][j%4])
        a.tile(p,Vector3(0.34,0.31,0.07),"f4efe6")
    var st=Vector3(-27.5,0,-31)
    a.tile(st+Vector3(0,0.4,0),Vector3(1.1,0.8,1.1),"stone:8f8a82")
    a.tile(st+Vector3(0,1.35,0),Vector3(0.45,1.1,0.35),"4f6b60","c")
    a.tile(st+Vector3(0,2.05,0),Vector3(0.34,0.34,0.34),"4f6b60","s")
    a.rod(self,st+Vector3(0.15,1.7,0),st+Vector3(0.6,2.2,0),0.1,"4f6b60")
    block(st+Vector3(0,0.5,0),Vector3(1.1,1,1.1))
    for q in [Vector3(-40,0,-27),Vector3(-33.5,0,-19.6),Vector3(-22,0,-30)]:
        a.tile(q+Vector3(0,0.45,0),Vector3(0.5,0.9,0.5),"2f4a3c","c")
        a.tile(q+Vector3(0,0.93,0),Vector3(0.58,0.1,0.58),SNOW,"c")
        a.tile(q+Vector3(1,0.8,0),Vector3(0.08,1.6,0.08),"5a3a28","c")
        a.tile(q+Vector3(1,1.5,0),Vector3(0.9,0.28,0.06),"c9a06a")
        a.text(self,q+Vector3(1,1.5,0.05),"PARC ROYAL",15)
    for q in [Vector3(-29,0,-23.5),Vector3(-23,0,-32),Vector3(-6,0,5),Vector3(7,0,-6)]:
        a.tile(q+Vector3(0,0.2,0),Vector3(0.28,0.3,0.45),"c9823f","s")
        a.tile(q+Vector3(0,0.42,0.18),Vector3(0.24,0.22,0.22),"d8924a","s")
        for s in [-1,1]: a.tile(q+Vector3(s*0.07,0.57,0.18),Vector3(0.08,0.11,0.07),"a8652c","p")
        a.rod(self,q+Vector3(0,0.2,-0.2),q+Vector3(0.1,0.55,-0.36),0.055,"c9823f")
    for j in 24:
        var x=-37+j*0.52
        a.tile(Vector3(x,2.9-0.3*sin(fmod(j,8)/8.0*PI),-24),Vector3.ONE*0.11,["+ffc96d","+db4541","+9fe0a0"][j%3],"s")
    for x in [-37,-32.8,-28.6,-24.5]: a.tile(Vector3(x,1.5,-24),Vector3(0.08,3,0.08),"33383d","c")
func lights():
    for c in ["ff3b30","ffc21a","35d46a"]:
        var m=StandardMaterial3D.new()
        m.albedo_color=Color(c)
        m.emission=Color(c)
        lamps.append(m)
    for x in [-11,21]:
        for z in [-39,-13,13,39]:
            for s in [-1,1]:
                var v=Vector3(x-s*1.1,0,z+s*4.6)
                a.tile(v+Vector3(0,1.5,0),Vector3(0.11,3,0.11),"22272b","c")
                a.tile(v+Vector3(0,3.2,0),Vector3(0.3,0.9,0.3),"15181b")
                a.tile(v+Vector3(0,2.1,0),Vector3(0.26,0.5,0.26),"15181b")
                for j in 3: a.obj(self,v+Vector3(0,3.47-j*0.27,0),Vector3(0.36,0.21,0.21),"000000","s").material_override=lamps[j]
                for j in 2: a.obj(self,v+Vector3(0,2.22-j*0.24,0),Vector3(0.16,0.17,0.31),"000000").material_override=lamps[j*2]
    var w=AudioStreamWAV.new()
    w.format=AudioStreamWAV.FORMAT_16_BITS
    w.mix_rate=22050
    var data=PackedByteArray()
    data.resize(17640)
    for i in 8820:
        var t=i/22050.0
        data.encode_s16(i*2,int((signf(sin(TAU*410*t))+signf(sin(TAU*515*t)))*4500*minf(1,(0.4-t)*20)))
    w.data=data
    horn.stream=w
    horn.volume_db=-8
    add_child(horn)
func market():
    for x in [-38,-31,-24]:
        for z in [20,31]:
            var v=Vector3(x,0,z)
            block(v+Vector3(0,0.5,0),Vector3(3,1,1.4))
            a.tile(v+Vector3(0,0.47,0),Vector3(3,0.94,1.4),"754f3c")
            for s in [-1,1]: a.tile(v+Vector3(s*1.4,1.6,0),Vector3(0.08,1.75,0.08),"61493c")
            a.tile(v+Vector3(0,2.5,0),Vector3(3.5,0.84,2.35),SNOW,"r")
            for j in 11: a.tile(v+Vector3(j*0.24-1.2,1,0.17),Vector3(0.26,0.26,0.34),"bb5142" if j%2 else "d19744","s")
    a.tile(Vector3(31,0.02,26),Vector3(6,0.05,17),SNOW)
    for z in [21,31]: a.tile(Vector3(31,0.064,z),Vector3(6.7,0.07,2.5),"895f44")

func motor(v,moving,dir=1):
    var n=a.group(self,v)
    var c=["8e2f31","2f4a66","4f6b60","b9bcc0","2d3035"].pick_random()
    n.rotation.y=PI if dir<0 else 0
    var body=[Vector2(-2.02,0.36),Vector2(-1.78,0.3)]
    for x in [-1.3,1.3]:
        for j in 9: body.append(Vector2(x-cos(j*PI/8)*0.42,0.3+sin(j*PI/8)*0.42))
    body.append_array([Vector2(1.95,0.3),Vector2(2.07,0.46),Vector2(2.03,0.72),Vector2(1.75,0.84),Vector2(0.92,0.96),Vector2(-1.55,0.99),Vector2(-1.97,0.9),Vector2(-2.06,0.6)])
    a.obj(n,Vector3.ZERO,Vector3.ONE,c,a.slab("carbody",body,1.72))
    a.obj(n,Vector3.ZERO,Vector3.ONE,"6f93a8",a.slab("carglass",[Vector2(-1.5,0.96),Vector2(0.94,0.93),Vector2(0.3,1.45),Vector2(-0.95,1.47)],1.54))
    a.obj(n,Vector3.ZERO,Vector3.ONE,c,a.slab("carroof",[Vector2(-1.04,1.43),Vector2(0.37,1.41),Vector2(0.22,1.53),Vector2(-0.85,1.55)],1.6))
    a.obj(n,Vector3(-0.32,1.56,0),Vector3(1.05,0.07,1.4),SNOW,"s")
    a.obj(n,Vector3(2.04,0.56,0),Vector3(0.07,0.2,0.75),"1b1d21")
    for x in [-2.04,2.04]:
        a.obj(n,Vector3(x,0.4,0),Vector3(0.14,0.17,1.7),"24262b")
        a.obj(n,Vector3(x*1.04,0.42,0),Vector3(0.02,0.12,0.42),"e9e6da")
    for s in [-1,1]:
        a.rod(n,Vector3(-0.35,0.97,s*0.785),Vector3(-0.35,1.45,s*0.785),0.085,c)
        a.rod(n,Vector3(0.93,0.95,s*0.78),Vector3(0.3,1.45,s*0.78),0.06,c)
        a.rod(n,Vector3(-1.5,0.96,s*0.78),Vector3(-0.95,1.47,s*0.78),0.13,c)
        for x in [-0.35,0.78]: a.obj(n,Vector3(x,0.62,s*0.862),Vector3(0.015,0.6,0.008),"1b1d21")
        a.obj(n,Vector3(-0.1,0.85,s*0.875),Vector3(0.18,0.035,0.02),"d5d8db")
        a.obj(n,Vector3(0.78,1.02,s*0.95),Vector3(0.16,0.13,0.24),c,"s")
        a.obj(n,Vector3(1.99,0.68,s*0.6),Vector3(0.14,0.13,0.34),"+fff0c4" if moving else "cfd6da","s")
        a.obj(n,Vector3(-2.02,0.73,s*0.66),Vector3(0.1,0.18,0.26),"+a62e28" if moving else "6e2624","s")
        a.obj(n,Vector3(1.93,0.55,s*0.72),Vector3(0.1,0.07,0.14),"e0922f","s")
        a.rod(n,Vector3(-0.85,0.34,s*0.87),Vector3(0.85,0.34,s*0.87),0.09,"24262b")
        a.rod(n,Vector3(-1.5,0.9,s*0.868),Vector3(1.5,0.86,s*0.868),0.018,"d5d8db")
        a.rod(n,Vector3(0.86,0.97,s*0.1),Vector3(0.55,1.22,s*0.55),0.018,"15171a")
        for x in [-1.3,1.3]:
            for k in 8: a.rod(n,Vector3(x-cos(k*PI/8)*0.43,0.3+sin(k*PI/8)*0.43,s*0.87),Vector3(x-cos((k+1)*PI/8)*0.43,0.3+sin((k+1)*PI/8)*0.43,s*0.87),0.05,"24262b")
        for k in 3: a.obj(n,Vector3(2.08,0.49+k*0.065,s*0.18),Vector3(0.02,0.018,0.35),"c6c9cd")
        for x in [-1.3,1.3]:
            var w=a.group(n,Vector3(x,0.36,s*0.8))
            a.obj(w,Vector3.ZERO,Vector3(0.72,0.23,0.72),"18191d","c").rotation.x=PI/2
            a.obj(w,Vector3(0,0,s*0.12),Vector3(0.44,0.025,0.44),"b9bdc2","c").rotation.x=PI/2
            for j in 5: a.obj(w,Vector3(0,0,s*0.138),Vector3(0.05,0.39,0.015),"6d737a").rotation.z=j*TAU/5
            if moving: wheels.append([w,dir])
    if moving: cars.append([n,dir,randf_range(4,6)])
    else:
        block(v+Vector3(0,0.6,0),Vector3(4.1,1.2,1.8))
        var p=poi("car","Parked car",v)
        p.home=randf()<0.47
func citizen(i,v):
    var n=Person.new()
    add_child(n)
    n.position=v
    return n.build(a,i)
func populate():
    var paths=[[-10,10,-4.4],[20,42,7.9],[-41,-22,-21.5],[-11,11,4.5],[-41,-22,7.85],[-11,11,-18],[20,42,-18],[-11,11,18],[-11,11,34],[-41,-22,23.8],[21,41,31],[-41,-22,-7.6],[-11,11,-34],[21,41,-34],[21,41,-7.7],[21,41,21]]
    for i in paths.size():
        var line=paths[i]
        var v=Vector3(lerpf(line[0],line[1],randf()),0,line[2])
        var p=poi("person","Local resident",v)
        p.style=i
        p.actor=citizen(i,v)
        p.route=line
        p.dir=1
        folk.append(p)
    for i in 15:
        var b=a.group(self)
        var origin=Vector3(randf_range(-39,-24),0.16,randf_range(-28,-23))
        a.obj(b,Vector3.ZERO,Vector3(0.21,0.245,0.37),"82919c","s")
        a.obj(b,Vector3(0,0.146,-0.128),Vector3(0.156,0.164,0.149),"435865","s")
        a.obj(b,Vector3(0,0.132,-0.224),Vector3(0.055,0.04,0.117),"db9945","s")
        for s in [-1,1]:
            var wing=a.group(b,Vector3(s*0.061,0.036,0))
            a.obj(wing,Vector3(s*0.129,0,0),Vector3(0.28,0.054,0.212),"435360","s")
        birds.append([b,origin,0.0])
    flakes=CPUParticles3D.new()
    add_child(flakes)
    flakes.amount=2600
    flakes.lifetime=7
    flakes.preprocess=4
    flakes.local_coords=false
    flakes.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
    flakes.emission_box_extents=Vector3(16,3,16)
    flakes.direction=Vector3(0.18,-1,0.05)
    flakes.gravity=Vector3(0.032,-0.13,0)
    flakes.spread=12
    flakes.initial_velocity_min=1.15
    flakes.initial_velocity_max=1.85
    var m=SphereMesh.new()
    m.radial_segments=5
    m.rings=3
    m.material=a.mat("+f3f9ff")
    flakes.mesh=m
    flakes.scale_amount_min=0.014
    flakes.scale_amount_max=0.047
    flakes.emitting=true
func can_move(v,from):
    if absf(v.x)>49.45 or absf(v.z)>42.65: return false
    for rect in blocks:
        if rect.has_point(Vector2(v.x,v.z)): return false
    for p in folk:
        if p.actor.visible and v.distance_to(p.pos)<0.86 and v.distance_to(p.pos)<from.distance_to(p.pos): return false
    for car in cars:
        var w=v-car[0].position
        var u=from-car[0].position
        if absf(w.x)<2.23 and absf(w.z)<1.14 and not (absf(u.x)<2.23 and absf(u.z)<1.14): return false
    return true
func tick(dt,ana,time):
    clock+=dt
    tram.position.x=wrapf(tram.position.x+TRAM_SPEED*dt,-150.0,150.0)
    flakes.position=ana+Vector3(0,7,0)
    var cycle=fmod(clock,16.0)
    var light=2 if cycle<8 else 1 if cycle<9.5 else 0
    for j in 3:
        lamps[j].emission_enabled=j==light
        lamps[j].albedo_color=lamps[j].emission if j==light else lamps[j].emission.darkened(0.8)
    quiet_horn=maxf(0,quiet_horn-dt)
    for car in cars:
        var diff=ana-car[0].position
        var front=diff.x*car[1]
        var factor=clampf((front-2.65)/4.0,0,1) if front>0 and absf(diff.z)<1.49 else 1.0
        if light<2:
            for x in [-11,21]:
                var d=(x-car[0].position.x)*car[1]
                if d>3.0 and d<6.0: factor=minf(factor,clampf((d-3.1)/2.0,0,1))
        var crossing=absf(ana.x+11)<1.1 or absf(ana.x-21)<1.1
        if quiet_horn==0 and not crossing and absf(diff.z)<1.49 and front>0 and front<8:
            horn.play()
            quiet_horn=2.5
        for w in wheels:
            if w[0].get_parent()==car[0]: w[0].rotate_z(-factor*dt*car[2]/0.36)
        car[0].position.x=wrapf(car[0].position.x+factor*dt*car[1]*car[2],-87,87)
    for i in folk.size():
        var p=folk[i]
        p.actor.visible=i<(2 if time>=1320 else 5 if time>=1140 else 16)
        if not p.actor.visible: continue
        var speed=1.16+0.11*(i%4)
        var nx=p.pos.x+speed*p.dir*dt
        if nx<p.route[0] or nx>p.route[1]: p.dir*=-1
        p.actor.rotation.y=lerp_angle(p.actor.rotation.y,-PI*0.5*p.dir,dt*6)
        if Vector3(nx,0,p.pos.z).distance_to(ana)<0.96 and (ana.x-p.pos.x)*p.dir>0:
            speed=0
            if (ana.x-p.pos.x)*p.dir>0: p.dir*=-1
        else:
            p.pos.x=nx
            p.actor.position=p.pos
        p.actor.stride(dt,speed)
    for i in birds.size():
        var b=birds[i][0]
        var t=clock+i*2.8
        var high=i>=11 or ana.distance_to(birds[i][1])<2.4
        birds[i][2]=move_toward(birds[i][2],1.0 if high else 0.0,dt*1.5)
        var f=birds[i][2]
        b.position=birds[i][1]+Vector3(cos(t)*(0.44+f*2),f*(3.8+sin(t)),sin(t)*(0.44+f*2))
        b.rotation.y=PI-t
        b.rotation.x=sin(t*5)*0.19*(1-f)
        b.get_child(3).rotation.z=lerpf(-1.32,sin(t*16)*0.79,f)
        b.get_child(4).rotation.z=-b.get_child(3).rotation.z

func road_details():
    var parts=[[-105.0,-49.6],[-42.4,-19.6],[-12.4,12.4],[19.6,42.4],[49.6,105.0]]
    for z in [-39,-13,13,39]:
        for r in parts:
            var x=(r[0]+r[1])*0.5
            var w=r[1]-r[0]
            for s in [-1,1]:
                a.tile(Vector3(x,0.02,z+s*4.3),Vector3(w,0.07,0.18),"stone:9a948c")
                a.tile(Vector3(x,0.002,z+s*2.2),Vector3(w,0.008,0.07),"c5bfae")
        for x in [-11,21]:
            a.tile(Vector3(x-1.0,0.012,z+1.12),Vector3(0.2,0.01,1.9),"e9e6da")
            a.tile(Vector3(x+1.0,0.012,z-1.12),Vector3(0.2,0.01,1.9),"e9e6da")
func tram_line():
    a.tile(Vector3(0,-0.028,TRAM_Z),Vector3(320,0.06,3.3),"cobble:6f6a66")
    for s in [-1,1]:
        a.tile(Vector3(0,0.012,TRAM_Z+s*0.72),Vector3(320,0.035,0.09),"b9bdc2")
        a.tile(Vector3(0,0.008,TRAM_Z+s*0.62),Vector3(320,0.02,0.07),"1b1d21")
        a.tile(Vector3(0,0.02,TRAM_Z+s*1.72),Vector3(320,0.07,0.14),"e9e6da")
    a.tile(Vector3(0,4.55,TRAM_Z),Vector3(320,0.025,0.025),"22272b")
    for x in range(-140,141,14):
        if absf(absf(x)-16)<5 or absf(absf(x)-46)<5: continue
        a.tile(Vector3(x,2.4,TRAM_Z+2.2),Vector3(0.14,4.8,0.14),"29383b","c")
        a.tile(Vector3(x,4.62,TRAM_Z+1.05),Vector3(0.06,0.06,2.4),"29383b")
func build_tram():
    tram=a.group(self,Vector3(-40,0,TRAM_Z))
    for c in [-6.9,0.0,6.9]:
        var car=a.group(tram,Vector3(c,0,0))
        a.obj(car,Vector3(0,0.85,0),Vector3(6.5,1.0,2.3),"c9cdd1")
        a.obj(car,Vector3(0,1.9,0),Vector3(6.4,1.1,2.24),"24303a")
        a.obj(car,Vector3(0,2.62,0),Vector3(6.5,0.36,2.3),"c9cdd1")
        a.obj(car,Vector3(0,2.88,0),Vector3(5.6,0.18,1.9),"6d737a")
        a.obj(car,Vector3(0,1.24,0),Vector3(6.52,0.2,2.33),"a4713f")
        for x in [-2.2,-0.7,0.8,2.3]:
            a.obj(car,Vector3(x,1.95,0),Vector3(1.15,0.8,2.28),"+d9c391")
        for x in [-1.45,1.55]:
            a.obj(car,Vector3(x,1.45,0),Vector3(0.09,1.95,2.34),"a4713f")
        for x in [-2.2,2.2]:
            a.obj(car,Vector3(x,0.34,0),Vector3(1.3,0.42,1.9),"24262b")
            for s in [-1,1]:
                a.obj(car,Vector3(x,0.3,s*0.72),Vector3(0.6,0.12,0.6),"18191d","c").rotation.x=PI/2
        for s in [-1,1]:
            var t=a.text(car,Vector3(0,0.82,s*1.17),"STIB  MIVB",34)
            t.modulate=Color("6b4423")
            t.rotation.y=0.0 if s>0 else PI
    for x in [-3.45,3.45]:
        a.obj(tram,Vector3(x,1.6,0),Vector3(0.45,2.3,2.0),"2d3035")
    for s in [-1,1]:
        a.obj(tram,Vector3(s*10.25,1.45,0),Vector3(0.22,2.1,2.1),"c9cdd1")
        a.obj(tram,Vector3(s*10.37,1.95,0),Vector3(0.05,0.9,1.8),"24303a")
        var board=a.text(tram,Vector3(s*10.42,2.62,0),"92 SCHAERBEEK",28)
        board.rotation.y=s*PI/2
        for z in [-0.7,0.7]:
            a.obj(tram,Vector3(s*10.39,0.8,z),Vector3(0.08,0.18,0.28),"+fff0c4" if s>0 else "+a62e28","s")
    a.rod(tram,Vector3(-0.9,2.95,0),Vector3(0.2,3.75,0),0.08,"22272b")
    a.rod(tram,Vector3(0.2,3.75,0),Vector3(-0.4,4.53,0),0.06,"22272b")
    a.obj(tram,Vector3(-0.4,4.51,0),Vector3(0.14,0.05,1.4),"22272b")
