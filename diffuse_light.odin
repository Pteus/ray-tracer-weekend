package main

Diffuse_Light :: struct {
	tex: Texture,
}

diffuse_light_make :: proc {
	diffuse_light_from_color,
	diffuse_light_from_texture,
}

diffuse_light_from_texture :: proc(t: Texture) -> Diffuse_Light {
	return Diffuse_Light{tex = t}
}

diffuse_light_from_color :: proc(c: Color) -> Diffuse_Light {
	return Diffuse_Light{tex = solid_color_make(c)}
}

diffuse_light_emitted_color :: proc(dl: Diffuse_Light, u, v: f64, p: Point3) -> Color {
	return texture_value(dl.tex, u, v, p)
}


diffuse_light_scatter :: proc(
	dl: Diffuse_Light,
	r: Ray,
	rec: HitRecord,
) -> (
	attenuation: Color,
	scattered: Ray,
	ok: bool,
) {
	return attenuation, scattered, false
}
