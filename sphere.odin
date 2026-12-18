package main

import "core:math/linalg"


// Solves the ray-sphere intersection quadratic and checks the discriminant:
//   discriminant <  0 : no real solutions, the ray misses the sphere
//   discriminant == 0 : one solution (double root), the ray grazes the sphere at a single point
//   discriminant >  0 : two solutions, the ray passes through, entering at one point and exiting at another
hit_sphere :: proc(center: Point3, radius: f64, r: Ray) -> f64 {
	oc := center - r.origin
	a := linalg.dot(r.direction, r.direction)
	b := -2.0 * linalg.dot(r.direction, oc)
	c := linalg.dot(oc, oc) - radius * radius
	discriminant := b * b - 4 * a * c

	if discriminant < 0 {
		return -1.0
	} else {
		return (-b - linalg.sqrt(discriminant)) / (2.0 * a)
	}
}
