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

quad_make :: proc(Q: Point3, u, v: Vec3, mat: Material, box: AABB) -> Quad {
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

	intersection := ray_at(r, t)

	rec.t = t
	rec.p = intersection
	rec.mat = q.mat
	set_face_normal(&rec, r, q.normal)

	return
}

// Compute the bounding box of all four vertices.
// set_bounding_box
@(private = "file")
quad_bounding_box :: proc(Q: Point3, u, v: Vec3) -> AABB {
	bbox_diagonal1 := aabb_make(Q, Q + u + v)
	bbox_diagonal2 := aabb_make(Q + u, Q + v)
	return aabb_make(bbox_diagonal1, bbox_diagonal2)
}
