package main

Lambertian :: struct {
	texture: Texture,
}

lambertian_make :: proc {
	lambertian_from_color,
	lambertian_from_image,
	lambertian_from_texture,
}

lambertian_from_color :: proc(c: Color) -> Lambertian {
	return Lambertian{texture = Solid_Color{albedo = c}}
}

lambertian_from_image :: proc(img: RTW_Image) -> Lambertian {
	return Lambertian{texture = Image_Texture{image = img}}
}

lambertian_from_texture :: proc(tex: Texture) -> Lambertian {
	return Lambertian{texture = tex}
}

lambertian_scatter :: proc(
	l: Lambertian,
	r: Ray,
	rec: HitRecord,
) -> (
	attenuation: Color,
	scattered: Ray,
	ok: bool,
) {
	scatter_direction := rec.normal + vec3_random_unit_vector()

	// Catch degenerate scatter direction
	if vec3_is_near_zero(scatter_direction) {
		scatter_direction = rec.normal
	}

	scattered = Ray {
		origin    = rec.p,
		direction = scatter_direction,
		time      = r.time,
	}
	attenuation = texture_value(l.texture, rec.u, rec.v, rec.p)
	return attenuation, scattered, true
}
