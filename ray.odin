package main

import "core:math/linalg"
Ray :: struct {
	origin:    Vec3,
	direction: Vec3,
}

ray_at :: proc(r: Ray, t: f64) -> Point3 {
	return r.origin + t * r.direction
}

ray_color :: proc(r: Ray) -> Color {
	t := hit_sphere(Point3{0, 0, -1}, 0.5, r)
	if t > 0.0 {
		n := linalg.normalize(ray_at(r, t) - Vec3{0, 0, -1})
		return Color(0.5 * (n + 1))
	}

	unit_direction := linalg.normalize(r.direction)
	a := 0.5 * (unit_direction.y + 1)
	return (1.0 - a) * Color{1, 1, 1} + a * Color{0.5, 0.7, 1.0}
}
