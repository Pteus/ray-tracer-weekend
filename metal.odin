package main

import "core:math/linalg"

Metal :: struct {
	albedo: Color,
	fuzz:   f64,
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
	fuzz := min(m.fuzz, 1)
	reflected := vec3_reflect(r.direction, rec.normal)
	reflected = linalg.normalize(reflected) + (fuzz * vec3_random_unit_vector())

	scattered = Ray {
		origin    = rec.p,
		direction = reflected,
		time      = r.time,
	}
	attenuation = m.albedo
	return attenuation, scattered, linalg.dot(scattered.direction, rec.normal) > 0
}
