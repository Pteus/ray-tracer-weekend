package main

Lambertian :: struct {
	albedo: Color,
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
	attenuation = l.albedo
	return attenuation, scattered, true
}
