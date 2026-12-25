package main

Quad :: struct {
	Q:    Point3,
	u, v: Vec3, // the two side vectors, from Q along each edge
	mat:  Material,
	bbox: AABB,
}

quad_make :: proc(Q: Point3, u, v: Vec3, mat: Material, box: AABB) -> Quad {
	bbox_diagonal1 := aabb_make(Q, Q + u + v)
	bbox_diagonal2 := aabb_make(Q + u, Q + v)

	return Quad{Q = Q, u = u, v = v, mat = mat, bbox = aabb_make(bbox_diagonal1, bbox_diagonal2)}
}

quad_hit :: proc(quad: Quad, r: Ray, ray_t: Interval) -> (rec: HitRecord, ok: bool) {
	return // TODO
}
