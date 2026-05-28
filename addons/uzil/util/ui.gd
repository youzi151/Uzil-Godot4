
func is_hover (control: Control, gpos: Vector2) -> bool :
	var rect : Rect2 = control.get_global_rect()
	if not rect.has_point(gpos) : return false
	
	if control is TextureRect :
		var loc_pos : Vector2 = gpos - rect.position
		loc_pos /= control.get_global_transform().get_scale()
		var img : Image = control.texture.get_image()
		loc_pos = (loc_pos / control.size) * Vector2(img.get_size())
		var color : Color = img.get_pixelv(loc_pos)
		if color.a < 0.2 : return false
	elif control is TextureButton :
		var loc_pos : Vector2 = gpos - rect.position
		loc_pos /= control.get_global_transform().get_scale()
		var img : Image = control.texture_normal.get_image()
		loc_pos = (loc_pos / control.size) * Vector2(img.get_size())
		var color : Color = img.get_pixelv(loc_pos)
		if color.a < 0.2 : return false
	
	return true
