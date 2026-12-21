package main

import "core:math"
import "core:math/linalg"

Dielectric :: struct {
	refraction_index: f64, // Refractive index in vacuum or air, or the ratio of the material's refractive index over the refractive index of the enclosing media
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
	// refraction_index
	ri := rec.front_face ? (1.0 / d.refraction_index) : d.refraction_index
	unit_direction := linalg.normalize(r.direction)
	// refacted := vec3_refract(unit_direction, rec.normal, ri)
	cos_theta := min(linalg.dot(-unit_direction, rec.normal), 1.0)
	sin_theta := math.sqrt(1.0 - cos_theta * cos_theta)

	cannot_refact := ri * sin_theta > 1.0
	direction: Vec3

	if cannot_refact || dielectric_reflectance(cos_theta, ri) > random_f64() {
		direction = vec3_reflect(unit_direction, rec.normal)
	} else {
		direction = vec3_refract(unit_direction, rec.normal, ri)
	}

	attenuation = Color{1, 1, 1}
	scattered = Ray {
		origin    = rec.p,
		direction = direction,
		time      = r.time,
	}

	return attenuation, scattered, true
}

dielectric_reflectance :: proc(cosine, refraction_index: f64) -> f64 {
	// Use Schlick's approximation for reflectance.
	r0 := (1 - refraction_index) / (1 + refraction_index)
	r0 = r0 * r0

	return r0 + (1 - r0) * math.pow((1 - cosine), 5)
}
