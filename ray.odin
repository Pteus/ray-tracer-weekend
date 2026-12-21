package main

import "core:math"
import "core:math/linalg"


Ray :: struct {
	origin:    Vec3,
	direction: Vec3,
	time:      f64,
}

ray_at :: proc(r: Ray, t: f64) -> Point3 {
	return r.origin + t * r.direction
}

ray_color :: proc(r: Ray, depth: i32, world: []HittableObject) -> Color {
	// If we've exceeded the ray bounce limit, no more light is gathered.
	if depth <= 0 {
		return Color{0, 0, 0}
	}

	if rec, hit := hit_world(world, r, Interval{0.001, math.INF_F64}); hit {
		if attenuation, scattered, ok := material_scatter(rec.mat, r, rec); ok {
			return attenuation * ray_color(scattered, depth - 1, world)
		}
		return Color{0, 0, 0}
	}

	unit_direction := linalg.normalize(r.direction)
	a := 0.5 * (unit_direction.y + 1)
	return (1.0 - a) * Color{1, 1, 1} + a * Color{0.5, 0.7, 1.0}
}
