package main

Metal :: struct {
	albedo: Color,
}

metal_scatter :: proc(
	m: Metal,
	r: Ray,
	rec: HitRecord,
) -> (
	attenuation: Color,
	scattered: Ray,
	ok: bool,
) {
	reflected := vec3_reflect(r.direction, rec.normal)

	scattered = Ray {
		origin    = rec.p,
		direction = reflected,
	}
	attenuation = m.albedo
	return attenuation, scattered, true
}
