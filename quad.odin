package main

import "core:math"
import "core:math/linalg"

Quad :: struct {
	Q:      Point3,
	u, v:   Vec3, // the two side vectors, from Q along each edge
	mat:    Material,
	bbox:   AABB,
	normal: Vec3,
	D:      f64,
	w:      Vec3,
}

quad_make :: proc(Q: Point3, u, v: Vec3, mat: Material) -> Quad {
	n := linalg.cross(u, v)
	normal := linalg.normalize(n)
	D := linalg.dot(normal, Q)
	bbox := quad_bounding_box(Q, u, v)
	w := n / linalg.dot(n, n)

	return Quad{Q = Q, u = u, v = v, mat = mat, bbox = bbox, normal = normal, D = D, w = w}
}

quad_hit :: proc(q: Quad, r: Ray, ray_t: Interval) -> (rec: HitRecord, ok: bool) {
	denom := linalg.dot(q.normal, r.direction)

	// No hit if the ray is parallel to the plane.
	if math.abs(denom) < 1e-8 {
		return
	}

	// Return false if the hit point parameter t is outside the ray interval.
	t := (q.D - linalg.dot(q.normal, r.origin)) / denom
	if !interval_contains(ray_t, t) {
		return
	}

	// Determine if the hit point lies within the planar shape using its plane coordinates.
	intersection := ray_at(r, t)
	planar_hitpt_vector := intersection - q.Q
	alpha := linalg.dot(q.w, linalg.cross(planar_hitpt_vector, q.v))
	beta := linalg.dot(q.w, linalg.cross(q.u, planar_hitpt_vector))

	u, v, interior := is_interior(alpha, beta)
	if !interior {
		return
	}

	rec.u = u
	rec.v = v
	rec.t = t
	rec.p = intersection
	rec.mat = q.mat
	set_face_normal(&rec, r, q.normal)

	return rec, true
}

// Compute the bounding box of all four vertices.
// set_bounding_box
@(private = "file")
quad_bounding_box :: proc(Q: Point3, u, v: Vec3) -> AABB {
	bbox_diagonal1 := aabb_make(Q, Q + u + v)
	bbox_diagonal2 := aabb_make(Q + u, Q + v)
	return aabb_make(bbox_diagonal1, bbox_diagonal2)
}

@(private = "file")
is_interior :: proc(a, b: f64) -> (u, v: f64, ok: bool) {
	unit_interval := Interval{0, 1}

	// Given the hit point in plane coordinates, return false if it is outside the
	// primitive, otherwise set the hit record UV coordinates and return true.
	if !interval_contains(unit_interval, a) || !interval_contains(unit_interval, b) {
		return
	}

	return a, b, true
}
