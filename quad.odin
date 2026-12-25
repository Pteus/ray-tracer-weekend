package main

import "core:math"
import "core:math/linalg"
import "core:mem"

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

quad_box :: proc(a, b: Point3, mat: Material, allocator: mem.Allocator) -> []HittableObject {
	// Returns the 3D box (six sides) that contains the two opposite vertices a & b.
	sides := make([dynamic]HittableObject, allocator)

	min := Point3{min(a.x, b.x), min(a.y, b.y), min(a.z, b.z)}
	max := Point3{max(a.x, b.x), max(a.y, b.y), max(a.z, b.z)}

	dx := Vec3{max.x - min.x, 0, 0}
	dy := Vec3{0, max.y - min.y, 0}
	dz := Vec3{0, 0, max.z - min.z}

	append(&sides, quad_make({min.x, min.y, max.z}, dx, dy, mat)) // front
	append(&sides, quad_make({max.x, min.y, max.z}, -dz, dy, mat)) // right
	append(&sides, quad_make({max.x, min.y, min.z}, -dx, dy, mat)) // back
	append(&sides, quad_make({min.x, min.y, min.z}, dz, dy, mat)) // left
	append(&sides, quad_make({min.x, max.y, max.z}, dx, -dz, mat)) // top
	append(&sides, quad_make({min.x, min.y, min.z}, dx, dz, mat)) // bottom

	return sides[:]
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
