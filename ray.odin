package main

import "core:math"
import "core:math/linalg"

Ray :: struct {
	origin:    Vec3,
	direction: Vec3,
}

ray_at :: proc(r: Ray, t: f64) -> Point3 {
	return r.origin + t * r.direction
}

ray_color :: proc(r: Ray, world: []HittableObject) -> Color {
	if rec, hit := hit_world(world, r, Interval{0, math.INF_F64}); hit {
		return Color(0.5 * (rec.normal + 1))
	}

	unit_direction := linalg.normalize(r.direction)
	a := 0.5 * (unit_direction.y + 1)
	return (1.0 - a) * Color{1, 1, 1} + a * Color{0.5, 0.7, 1.0}
}
