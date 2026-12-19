package main

import "core:math"
import "core:math/linalg"

Sphere :: struct {
	center: Point3,
	radius: f64,
	mat:    Material,
}

// Solves the ray-sphere intersection quadratic and checks the discriminant:
//   discriminant <  0 : no real solutions, the ray misses the sphere
//   discriminant == 0 : one solution (double root), the ray grazes the sphere at a single point
//   discriminant >  0 : two solutions, the ray passes through, entering at one point and exiting at another
hit_sphere :: proc(s: Sphere, r: Ray, ray_t: Interval) -> (rec: HitRecord, ok: bool) {
	oc := s.center - r.origin
	a := linalg.length2(r.direction)
	h := linalg.dot(r.direction, oc)
	c := linalg.length2(oc) - s.radius * s.radius

	discriminant := h * h - a * c
	if discriminant < 0 do return

	sqrtd := math.sqrt(discriminant)

	// Find the nearest root that lies in the acceptable range.
	root := (h - sqrtd) / a
	if !interval_surrounds(ray_t, root) {
		root = (h + sqrtd) / a
		if !interval_surrounds(ray_t, root) {
			return
		}
	}

	rec.t = root
	rec.p = ray_at(r, rec.t)
	outward_normal := (rec.p - s.center) / s.radius
	set_face_normal(&rec, r, outward_normal)
	rec.mat = s.mat

	return rec, true

}
