package main

import "core:math"
import "core:math/linalg"

Sphere :: struct {
	center: Ray,
	radius: f64,
	mat:    Material,
	bbox:   AABB,
}


sphere_make :: proc {
	sphere_make_static,
	sphere_make_moving,
}

// Stationary sphere
sphere_make_static :: proc(static_center: Point3, radius: f64, mat: Material) -> Sphere {
	rvec := Vec3{radius, radius, radius}
	box := aabb_make(static_center - rvec, static_center + rvec)

	return Sphere {
		center = Ray{origin = static_center, direction = {0, 0, 0}},
		radius = max(0, radius),
		mat = mat,
		bbox = box,
	}
}

// Moving sphere
sphere_make_moving :: proc(center1, center2: Point3, radius: f64, mat: Material) -> Sphere {
	rvec := Vec3{radius, radius, radius}
	box1 := aabb_from_points(center1 - rvec, center1 + rvec)
	box2 := aabb_from_points(center2 - rvec, center2 + rvec)

	return Sphere {
		center = Ray{origin = center1, direction = center2 - center1},
		radius = max(0, radius),
		mat = mat,
		bbox = aabb_make(box1, box2),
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
	rec.u, rec.v = sphere_get_uv(s, outward_normal)
	rec.mat = s.mat

	return rec, true

}

// Maps a point on a unit sphere to texture coordinates (u, v).
//
// Inputs:
// - p: a given point on the sphere of radius one, centered at the origin
//
// Returns:
// - u: value in [0,1], the angle around the Y axis, starting from X=-1
// - v: value in [0,1], the angle from Y=-1 to Y=+1
//
// Example:
//
//	<1 0 0> yields <0.50 0.50>      <-1  0  0> yields <0.00 0.50>
//	<0 1 0> yields <0.50 1.00>      < 0 -1  0> yields <0.50 0.00>
//	<0 0 1> yields <0.25 0.50>      < 0  0 -1> yields <0.75 0.50>
sphere_get_uv :: proc(s: Sphere, p: Point3) -> (u, v: f64) {
	theta := math.acos(-p.y)
	phi := math.atan2(-p.z, p.x) + math.PI

	u = phi / (2 * math.PI)
	v = theta / math.PI
	return
}
