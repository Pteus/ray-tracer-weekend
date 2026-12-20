package main

import "core:math"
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
	// refacted := vec3_refract(unit_direction, rec.normal, ri)
	cos_theta := min(linalg.dot(-unit_direction, rec.normal), 1.0)
	sin_theta := math.sqrt(1.0 - cos_theta * cos_theta)

	cannot_refact := ri * sin_theta > 1.0
	direction: Vec3

	if cannot_refact {
		direction = vec3_reflect(unit_direction, rec.normal)
	} else {
		direction = vec3_refract(unit_direction, rec.normal, ri)
	}

	attenuation = Color{1, 1, 1}
	scattered = Ray {
		origin    = rec.p,
		direction = direction,
	}

	return attenuation, scattered, true
}
