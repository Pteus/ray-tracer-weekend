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
