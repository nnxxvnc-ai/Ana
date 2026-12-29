extends Control
const INK=Color("122931f2")
const PAPER=Color("fff3dc")
const GOLD=Color("ffc872")
const MINT=Color("80d7be")
var g
var popup=Panel.new()
var actions=[]
var intro
func boxstyle(color):
    var st=StyleBoxFlat.new()
    st.bg_color=color
    st.set_corner_radius_all(12)
    return st
func setup(game):
    g=game
    size=Vector2(1280,720)
    mouse_filter=MOUSE_FILTER_IGNORE
    add_child(popup)
    popup.position=Vector2(354,170)
    popup.size=Vector2(572,380)
    popup.add_theme_stylebox_override("panel",boxstyle(INK))
    popup.hide()
    for item in [["Work",g.work],["Night",g.evening],["Finish work",g.finish],["Music",g.band.toggle]]:
        var button=btn(self,item[0],item[1])
        button.position=Vector2(1134,19+actions.size()*43)
        button.size=Vector2(128,36)
        actions.append(button)
    actions[2].position=Vector2(1134,19)
    actions[3].position=Vector2(1134,105)
func btn(parent,title,fn):
    var u=Button.new()
    parent.add_child(u)
    u.text=title
    u.focus_mode=FOCUS_NONE
    u.add_theme_stylebox_override("normal",boxstyle(Color("215650")))
    u.add_theme_stylebox_override("hover",boxstyle(Color("377866")))
    u.pressed.connect(fn)
    return u
func menu(title,desc,items):
    for n in popup.get_children():
        popup.remove_child(n)
        n.queue_free()
    popup.show()
    for j in 2:
        var l=Label.new()
        popup.add_child(l)
        l.position=Vector2(24,14 if j==0 else 61)
        l.size=Vector2(525,44 if j==0 else 99)
        l.add_theme_color_override("font_color",GOLD if j==0 else PAPER)
        l.add_theme_font_size_override("font_size",25 if j==0 else 16)
        l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
        l.text=title if j==0 else desc
    if items[0][1]!=g.start and items[0][1]!=g.free_walk: items.append(["Back",g.free_walk])
    for j in items.size():
        var u=btn(popup,items[j][0],choose.bind(items[j][1]))
        u.position=Vector2(22,171+j*49)
        u.size=Vector2(528,42)
    refresh()
func choose(fn):
    g.free_walk()
    fn.call()
    refresh()
func refresh():
    actions[0].visible=g.mode=="walk" and g.workplace()!=null and g.worked<360
    actions[1].visible=g.mode=="walk"
    actions[2].visible=g.mode=="work"
    actions[3].visible=g.mode in ["walk","work"]
    actions[3].text="Music: on" if g.band.enabled else "Music: off"
    queue_redraw()
func txt(x,y,t,sz=16,c=PAPER): draw_string(ThemeDB.fallback_font,Vector2(x,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
func panel(x,y,w,h,c=INK): draw_style_box(boxstyle(c),Rect2(x,y,w,h))
func icon(i,v):
    draw_set_transform(v)
    match i:
        0:
            draw_circle(Vector2.ZERO,12,GOLD)
            txt(-5,6,"€",16,INK)
        1:
            draw_arc(Vector2.ZERO,11,0,TAU,24,MINT,2,true)
            draw_polyline(PackedVector2Array([Vector2(0,-7),Vector2(0,0),Vector2(6,3)]),MINT,2,true)
        2:
            draw_rect(Rect2(-11,-9,22,19),PAPER,false,2)
            draw_line(Vector2(-10,-4),Vector2(10,-4),PAPER,2)
            for x in [-6,6]: draw_line(Vector2(x,-12),Vector2(x,-6),GOLD,3)
        3: draw_colored_polygon(PackedVector2Array([Vector2(3,-13),Vector2(-9,2),Vector2(-2,2),Vector2(-5,13),Vector2(9,-3),Vector2(2,-3)]),GOLD if g.energy>20 else Color("ff7161"))
        4:
            draw_line(Vector2(-11,-7),Vector2(-11,8),PAPER,2)
            draw_line(Vector2(-11,5),Vector2(11,5),PAPER,2)
            draw_line(Vector2(11,0),Vector2(11,8),PAPER,2)
            draw_circle(Vector2(-6,0),3,MINT)
            draw_rect(Rect2(-1,-4,12,7),MINT)
    draw_set_transform(Vector2.ZERO)
func pt(v): return Vector2(434+v.x*7.1,358+v.z*6.38)
func citymap():
    panel(41,29,1198,661)
    panel(67,70,734,574,Color("819392"))
    for x in [-46,-16,16,46]: draw_line(pt(Vector3(x,0,-44)),pt(Vector3(x,0,44)),Color("4a5961"),49)
    for z in [-39,-13,13,39]: draw_line(pt(Vector3(-51,0,z)),pt(Vector3(51,0,z)),Color("4a5961"),53)
    panel(136,142,154,103,Color("446a56"))
    txt(154,168,"PARK",16)
    txt(161,536,"MARKET",16,INK)
    panel(631,467,43,112,Color("d4dfe4"))
    txt(353,356,"GRAND PLACE",16,INK)
    var glyph={"gym":"G","school":"L","church":"C","bakery":"B","ice":"I","storage":"S","bar":"P"}
    for p in g.city.places:
        var v=pt(p.pos)
        if p.kind in glyph:
            draw_circle(v,13,INK)
            txt(v.x-6,v.y+6,glyph[p.kind],17,GOLD)
        elif p.kind=="house": draw_rect(Rect2(v-Vector2(14,8),Vector2(28,16)),Color("af8d6c") if p.used!=g.day else Color("5b6665"))
        elif p.kind=="car": draw_rect(Rect2(v-Vector2(10,4),Vector2(20,8)),PAPER)
        elif p.kind=="person" and p.actor.visible: draw_circle(v,3,INK)
        if p==g.tip or p==g.workplace(): draw_arc(v,17,0,TAU,24,GOLD if p==g.tip else MINT,3)
    var pos=pt(g.ana.position)
    draw_circle(pos,9,PAPER)
    draw_circle(pos,6,Color("c02d36"))
    draw_line(pos,pos-Vector2(sin(g.yaw),cos(g.yaw))*21,PAPER,3)
    txt(837,110,"BRUSSELS",31,GOLD)
    var rows=["G    Fitness & shower","L    French school   09:00–18:00","C    St. Anne's shelter","B    Bakery   /   €5 coffee","I     Cocoa cart   /   €3 + 1 XP","S    Baggage lockers","P    Lambic bar","Gold ring    /    Referral","Mint ring    /    Home","M or Esc    /    Close map"]
    for i in rows.size(): txt(840,169+i*46,rows[i],17)
func _draw():
    if g.mode=="map":
        citymap()
        return
    if g.mode=="film":
        if g.shot.k in ["bench","eat"]:
            panel(18,18,116,43)
            icon(1,Vector2(39,39))
            txt(60,46,"%02d:%02d"%[floori(g.minutes/60),int(g.minutes)%60])
        if g.shot.k in ["talk","door","bar","school","eat","cafe"]:
            panel(396,635,488,48)
            txt(420,665,{"talk":"Asking a local for a lead…","door":"Negotiations at the doorstep…","bar":"A little taste of Brussels","school":"Practicing French with the teacher","eat":"Hot cocoa in the park…","cafe":"Coffee and a croissant…"}[g.shot.k],19)
        return
    if g.mode=="menu": return
    var values=[str(g.cash),"%02d:%02d"%[floori(g.minutes/60),int(g.minutes)%60],str(g.day),str(int(g.energy))+"%",g.bed_name()]
    for i in 5:
        var x=18+i*107
        panel(x,18,100 if i!=4 else 144,43)
        icon(i,Vector2(x+21,39))
        txt(x+41,46,values[i],16)
    panel(18,70,436,34)
    txt(31,93,"French %d   /   %d XP      Clean %d%%     Mood %d%%     %s"%[g.level(),g.xp,int(g.clean),int(g.mood),"Bag" if g.carry() else "Stored" if g.stored else "Home"],14)
    if g.mode=="work":
        panel(325,622,630,64)
        txt(349,649,"Online   /   %s    •    %d min    •    €%d pending"%[g.workplace().title if g.workplace()!=null else "Visit",int(g.session),floori(g.owed)],18,GOLD)
        txt(349,672,"Space to finish and collect pay    /    €15 per hour",15)
    else:
        if g.near_label!="":
            panel(408,566,465,47)
            txt(434,597,g.near_label,19,GOLD)
        if g.left>0:
            panel(280,623,720,47)
            txt(305,653,g.message,16)
        txt(24,698,"M   Map      E   Interact      N   Night      V   Music",15)

func words(y,t,sz,c):
    var l=Label.new()
    intro.add_child(l)
    l.text=t
    l.position=Vector2(0,y)
    l.size=Vector2(1280,sz*2)
    l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    l.add_theme_font_size_override("font_size",sz)
    l.add_theme_color_override("font_color",c)
    l.add_theme_constant_override("outline_size",8)
    l.add_theme_color_override("font_outline_color",INK)
func title():
    intro=ColorRect.new()
    intro.color=Color(0.04,0.1,0.15,0.5)
    intro.size=Vector2(1280,720)
    add_child(intro)
    words(80,"ANA IN BRUSSELS",68,PAPER)
    words(175,"F I R S T   S N O W",28,GOLD)
    words(255,"Find a bed before 20:00. Work online and save €250 for your own room.",19,PAPER)
    words(590,"WASD walk   •   Shift run   •   Right drag look   •   E interact\nM map   •   Space work   •   N night   •   V music",16,MINT)
    var items=[["Begin winter",begin],["Music on / off",g.band.toggle]]
    if not OS.has_feature("web"): items.append(["Quit",get_tree().quit])
    for j in items.size():
        var u=btn(intro,items[j][0],items[j][1])
        u.position=Vector2(490,335+j*68)
        u.size=Vector2(300,54)
        u.add_theme_font_size_override("font_size",22)
func begin():
    intro.queue_free()
    intro=null
    g.start()
