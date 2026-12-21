package main

import "core:math"
import "core:math/linalg"

Sphere :: struct {
	center: Ray,
	radius: f64,
	mat:    Material,
}


sphere_make :: proc {
	sphere_make_static,
	sphere_make_moving,
}

// Stationary sphere
sphere_make_static :: proc(static_center: Point3, radius: f64, mat: Material) -> Sphere {
	return Sphere {
		center = Ray{origin = static_center, direction = {0, 0, 0}},
		radius = max(0, radius),
		mat = mat,
	}
}

// Moving sphere
sphere_make_moving :: proc(center1, center2: Point3, radius: f64, mat: Material) -> Sphere {
	return Sphere {
		center = Ray{origin = center1, direction = center2 - center1},
		radius = max(0, radius),
		mat = mat,
	}
}
// Solves the ray-sphere intersection quadratic and checks the discriminant:
//   discriminant <  0 : no real solutions, the ray misses the sphere
//   discriminant == 0 : one solution (double root), the ray grazes the sphere at a single point
//   discriminant >  0 : two solutions, the ray passes through, entering at one point and exiting at another
sphere_hit :: proc(s: Sphere, r: Ray, ray_t: Interval) -> (rec: HitRecord, ok: bool) {
	current_center := ray_at(s.center, r.time)
	oc := current_center - r.origin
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
	outward_normal := (rec.p - current_center) / s.radius
	set_face_normal(&rec, r, outward_normal)
	rec.mat = s.mat

	return rec, true

}
