extends Node2D
## Pixel UI extracted from Blue Lake Tales.
const INK = Color("#24363b")
const DEEP = Color("#28273b")
const CREAM = Color("#f3e3ad")
const GOLD = Color("#e5ce78")
const PINK = Color("#e58db4")
const BLUE = Color("#7ad7db")
const UI_GLYPHS = {"A":[14,17,17,31,17,17,17],"B":[30,17,17,30,17,17,30],"C":[15,16,16,16,16,16,15],"D":[30,17,17,17,17,17,30],"E":[31,16,16,30,16,16,31],"F":[31,16,16,30,16,16,16],"G":[14,17,16,23,17,17,15],"H":[17,17,17,31,17,17,17],"I":[14,4,4,4,4,4,14],"J":[7,2,2,2,18,18,12],"K":[17,18,20,24,20,18,17],"L":[16,16,16,16,16,16,31],"M":[17,27,21,21,17,17,17],"N":[17,25,21,19,17,17,17],"O":[14,17,17,17,17,17,14],"P":[30,17,17,30,16,16,16],"Q":[14,17,17,17,21,18,13],"R":[30,17,17,30,20,18,17],"S":[15,16,16,14,1,1,30],"T":[31,4,4,4,4,4,4],"U":[17,17,17,17,17,17,14],"V":[17,17,17,17,17,10,4],"W":[17,17,17,21,21,27,17],"X":[17,17,10,4,10,17,17],"Y":[17,17,10,4,4,4,4],"Z":[31,1,2,4,8,16,31],"0":[14,17,19,21,25,17,14],"1":[4,12,4,4,4,4,14],"2":[14,17,1,2,4,8,31],"3":[30,1,1,14,1,1,30],"4":[2,6,10,18,31,2,2],"5":[31,16,16,30,1,1,30],"6":[14,16,16,30,17,17,14],"7":[31,1,2,4,8,8,8],"8":[14,17,17,14,17,17,14],"9":[14,17,17,15,1,1,14],"/":[1,1,2,4,8,16,16],"-":[0,0,0,31,0,0,0],":":[0,4,4,0,4,4,0],".":[0,0,0,0,0,6,6],"!":[4,4,4,4,4,0,4],"?":[14,17,1,2,4,0,4],"×":[0,0,17,10,4,10,17],"·":[0,0,0,4,0,0,0],"‹":[2,4,8,16,8,4,2],"›":[8,4,2,1,2,4,8],"↓":[4,4,4,4,21,14,4],"%":[25,26,2,4,8,11,19],"+":[0,4,4,31,4,4,0]}
const UI_PALETTES = [{"ink":"#2c2337","deep":"#3c374e","shadow":"#394d56","green":"#60845b","leaf":"#aaba54","lit":"#e6d677","cream":"#fff1c5","honey":"#ffc766","rusLit":"#f99946","rose":"#e57863","muted":"#a5b083"},{"ink":"#252631","deep":"#353943","shadow":"#3f5054","green":"#63776b","leaf":"#98a47f","lit":"#c9ca9d","cream":"#f8eed1","honey":"#ecc17d","rusLit":"#d68e60","rose":"#c77870","muted":"#a5b083"},{"ink":"#10132b","deep":"#202141","shadow":"#173250","green":"#246263","leaf":"#569778","lit":"#98d3a1","cream":"#fff1c5","honey":"#ffce69","rusLit":"#f99946","rose":"#e57863","muted":"#a5b083"},{"ink":"#322739","deep":"#3c374e","shadow":"#394d56","green":"#4d884c","leaf":"#9bc94f","lit":"#e0e875","cream":"#fff1c5","honey":"#ffc766","rusLit":"#f99946","rose":"#e57863","muted":"#a5b083"},{"ink":"#2c2337","deep":"#3c374e","shadow":"#394d56","green":"#60845b","leaf":"#aaba54","lit":"#e6d677","cream":"#fff1c5","honey":"#ffc766","rusLit":"#f99946","rose":"#e57863","muted":"#a5b083"}]
var palette_index := 0
func pixel(p: Vector2,size: Vector2,col: Color):
	draw_rect(Rect2(p.round(),size.round()),col)

func ui_color(key: String) -> Color:
	return Color(UI_PALETTES[palette_index][key])

func panel(r: Rect2, edge:=Color.TRANSPARENT, color:=Color.TRANSPARENT, alpha:=1.0):
	var p:=r.position
	var w:=r.size.x
	var h:=r.size.y
	var bg:=ui_color("ink") if color==Color.TRANSPARENT else color
	var border:=ui_color("leaf") if edge==Color.TRANSPARENT else edge
	var deep:=ui_color("deep")
	# Preserve the original overlapping alpha layers, including the pad opacity.
	pixel(p+Vector2(2,0),Vector2(w-4,h),Color(bg,alpha))
	pixel(p+Vector2(0,2),Vector2(w,h-4),Color(bg,alpha))
	pixel(p+Vector2(2,0),Vector2(w-4,1),Color(border,alpha))
	pixel(p+Vector2(0,2),Vector2(1,h-4),Color(border,alpha))
	pixel(p+Vector2(w-1,2),Vector2(1,h-4),Color(deep,alpha))
	pixel(p+Vector2(2,h-1),Vector2(w-4,1),Color(deep,alpha))

func ui_text(value: Variant, at: Vector2, size:=1, color:=Color.TRANSPARENT, align:=0):
	var wording:=str(value).to_upper()
	var col:=ui_color("cream") if color==Color.TRANSPARENT else color
	var width:=0
	for ch in wording: width+=(4 if ch==" " else 6)*size
	width-=size
	var x:=roundf(at.x-width*.5 if align==1 else at.x-width if align==2 else at.x)
	var y:=roundf(at.y-7*size)
	for ch in wording:
		if UI_GLYPHS.has(ch):
			for r in range(7):
				for j in range(5):
					if int(UI_GLYPHS[ch][r]) & (16>>j):
						pixel(Vector2(x+j*size,y+r*size),Vector2(size,size),col)
		x+=(4 if ch==" " else 6)*size

func button(r: Rect2,text: String,primary:=false):
	panel(r,ui_color("lit") if primary else ui_color("leaf"))
	if primary:
		pixel(r.position+Vector2(2,2),r.size-Vector2(4,4),ui_color("green"))
		pixel(r.position+Vector2(2,r.size.y-3),Vector2(r.size.x-4,1),ui_color("shadow"))
	if not text.is_empty(): ui_text(text,r.get_center()+Vector2(0,3),1,Color.TRANSPARENT,1)

