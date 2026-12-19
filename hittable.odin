package main

import "core:math/linalg"


HitRecord :: struct {
	p:          Point3,
	normal:     Vec3,
	mat:        Material,
	t:          f64,
	front_face: bool,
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
}

// Replaces the virtual `hit` call.
hit_object :: proc(obj: HittableObject, r: Ray, ray_t: Interval) -> (HitRecord, bool) {
	switch o in obj {
	case Sphere:
		return hit_sphere(o, r, ray_t)
	}

	return {}, false
}

// Replaces hittable_list::hit. The "list" is just a slice of objects.
hit_world :: proc(
	objects: []HittableObject,
	r: Ray,
	ray_t: Interval,
) -> (
	rec: HitRecord,
	hit_anything: bool,
) {
	closest_so_far := ray_t.max

	for obj in objects {
		if temp_rec, ok := hit_object(obj, r, Interval{ray_t.min, closest_so_far}); ok {
			hit_anything = true
			closest_so_far = temp_rec.t
			rec = temp_rec
		}
	}
	return
}
