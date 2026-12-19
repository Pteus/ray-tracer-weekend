package main

import "core:math/linalg"
Dielectric :: struct {
	refaction_index: f64, // Refractive index in vacuum or air, or the ratio of the material's refractive index over the refractive index of the enclosing media
}

dielectric_scatter :: proc(
	d: Dielectric,
	r: Ray,
	rec: HitRecord,
) -> (
	attenuation: Color,
	scattered: Ray,
	ok: bool,
) {
	ri := rec.front_face ? (1.0 / d.refaction_index) : d.refaction_index
	unit_direction := linalg.normalize(r.direction)
	refacted := vec3_refract(unit_direction, rec.normal, ri)

	scattered = Ray {
		origin    = rec.p,
		direction = refacted,
	}
	return Color{1, 1, 1}, scattered, true
}
