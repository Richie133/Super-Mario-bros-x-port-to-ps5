extends RefCounted
# modMain.OpenLevel, line-oriented VB6 Write # format, releases 63–65.
var blocks := []
var actors := []
var start := Vector2.ZERO
var bounds := Vector2.ZERO
var origin := Vector2.ZERO

func point(lines: PackedStringArray, i: int) -> Vector2:
	return Vector2(float(lines[i]), float(lines[i+1])) - origin

func read_level(path: String) -> bool:
	blocks.clear()
	actors.clear()
	var l := FileAccess.get_file_as_string(path).replace("\r","").split("\n")
	if l.size() < 264 or int(l[0]) not in [63,64,65]:
		return false
	origin = Vector2(float(l[3]), float(l[4]))
	bounds = Vector2(float(l[6]), float(l[5])) - origin
	start = point(l,255) + Vector2(float(l[257])/2, float(l[258]))
	var i := 263
	while i < l.size() and l[i] != '"next"':
		if i+11 >= l.size(): return false
		var r := Rect2(point(l,i), Vector2(float(l[i+3]),float(l[i+2])))
		if not r.has_area(): return false
		if l[i+6] != "#TRUE#":
			blocks.append({"rect":r,"id":int(l[i+4]),"content":int(l[i+5])})
		i += 12
	i += 1
	while i < l.size() and l[i] != '"next"':
		i += 4 # background objects
	i += 1
	while i < l.size() and l[i] != '"next"':
		if i+14 >= l.size(): return false
		var id := int(l[i+3])
		var pos := point(l,i)
		i += 4
		if id == 91 and int(l[i]) == 288: i += 1
		if id in [91,96,283,284,288,289,260,28,229,230,232,233,234,236,244,243,76,161,121,122,123,124,176,177]:
			i += 1
		if l[i] == "#TRUE#": i += 3
		actors.append({"id":id,"pos":pos})
		i += 11
	return i < l.size() and bounds.x > 0 and bounds.y > 0
