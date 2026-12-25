package main

import "core:math/linalg"

// Everything the renderer needs to know about the closest ray-object hit.
HitRecord :: struct {
	p:          Point3, // the point in space where the ray hit the surface
	normal:     Vec3, // surface normal at the hit, always facing against the ray (unit length)
	mat:        Material, // material of the object that was hit, used to scatter the ray
	t:          f64, // distance along the ray to the hit: p = origin + t * dir
	front_face: bool, // true if the ray hit from outside, false if it hit from inside
	u, v:       f64, // surface coordinates of the ray-object hit point
}
// Sets the hit record normal vector.
// NOTE: outward_normal is assumed to have unit length.
set_face_normal :: proc(rec: ^HitRecord, r: Ray, outward_normal: Vec3) {
	rec.front_face = linalg.dot(r.direction, outward_normal) < 0
	rec.normal = outward_normal if rec.front_face else -outward_normal
}


// Replaces the `hittable` base class: an HittableObject is exactly one of these shapes.
// Add new shapes here (and a case in hit_object below).
HittableObject :: union {
	Sphere,
	^BVH_Node,
	Quad,
}

// Replaces the virtual `hit` call.
object_hit :: proc(obj: HittableObject, r: Ray, ray_t: Interval) -> (HitRecord, bool) {
	switch o in obj {
	case Sphere:
		return sphere_hit(o, r, ray_t)
	case ^BVH_Node:
		return bvh_node_hit(o, r, ray_t)
	case Quad:
		return quad_hit(o, r, ray_t)
	}

	return {}, false
}

// Replaces hittable_list::hit. The "list" is just a slice of objects.
world_hit :: proc(
	objects: []HittableObject,
	r: Ray,
	ray_t: Interval,
) -> (
	rec: HitRecord,
	hit_anything: bool,
) {
	closest_so_far := ray_t.max

	for obj in objects {
		if temp_rec, ok := object_hit(obj, r, Interval{ray_t.min, closest_so_far}); ok {
			hit_anything = true
			closest_so_far = temp_rec.t
			rec = temp_rec
		}
	}
	return
}

object_bbox :: proc(obj: HittableObject) -> AABB {
	switch o in obj {
	case Sphere:
		return o.bbox
	case ^BVH_Node:
		return o.bbox
	case Quad:
		return o.bbox
	}

	return AABB_EMPTY
}
