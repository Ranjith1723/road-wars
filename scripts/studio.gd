extends Node3D
func build(g):
 position=Vector3(0,145,0)
 var graphite=g.mat("191f2c",.44)
 var trim=g.mat("323746",.49)
 var cyan=g.mat("38e8ed",0,true)
 var white=g.mat("eafbff",0,true)
 var floor_mat=g.mat("343949",.27)
 floor_mat.roughness=.38
 g.box(self,graphite,0,3,0,29,10,29)
 # Use independent interior surfaces so external lighting stays outside.
 g.box(self,floor_mat,0,-.36,0,26,.4,26)
 for side in [-1,1]:
  g.box(self,graphite,side*11,3,0,.4,8,23)
  g.box(self,graphite,0,3,side*11,23,8,.4)
  for j in range(-5,6):
   g.box(self,trim,side*10.69,3,j*2,.25,8,.12)
   g.box(self,trim,j*2,3,side*10.69,.12,8,.25)
   g.box(self,white,side*10.56,3,j*2,.04,3,.075)
  g.box(self,cyan,0,.5,side*10.4,22,.06,.08)
  g.box(self,cyan,side*10.4,.5,0,.08,.06,22)
  var label=Label3D.new()
  add_child(label)
  label.text="R O A D   / /   W A R S"
  label.position=Vector3(0,2,side*10.5)
  label.rotation.y=PI if side==1 else 0
  label.font_size=240
  label.modulate=Color("bae7ff")
  var light=OmniLight3D.new()
  add_child(light)
  light.position=Vector3(side*3.3,3.2,side*2.5)
  light.light_color=Color("b9daff" if side<0 else "fff1d7")
  light.light_energy=4.8
  light.omni_range=9
 for j in [-3,-1,1,3]:
  g.box(self,white,j,5.6,0,.44,.07,14)
 var deck=CylinderMesh.new()
 deck.radial_segments=112
 deck.top_radius=4.4
 deck.bottom_radius=4.4
 deck.height=.16
 g.part(self,deck,floor_mat,Vector3.DOWN*.08)
 var halo=TorusMesh.new()
 halo.rings=124
 halo.inner_radius=4.18
 halo.outer_radius=4.23
 g.part(self,halo,cyan)
 hide()

