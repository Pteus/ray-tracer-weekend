package main
import "base:runtime"
import "core:math/rand"
import "core:slice"


// BVH: Bounding Volume Hierarchy.
// A tree of boxes that lets a ray skip most of the scene without testing every object.
//
// - Bounding volume: a simple shape that fully encloses something more complicated.
//   Here it is the AABB, a box aligned to the axes, which is cheap to test.
// - Hierarchy: the boxes are nested. A big box contains smaller boxes, which contain
//   smaller ones, down to single objects.
// - Together: each node is a box around everything below it, and the leaves are the
//   actual objects (the spheres).
BVH_Node :: struct {
	left, right: HittableObject, // the two children
	bbox:        AABB, // box around both children, tested before descending
}

bvh_node_make :: proc(objects: []HittableObject, allocator: runtime.Allocator) -> ^BVH_Node {
	bbox := aabb_empty()

	for o in objects {
		bbox = aabb_make(bbox, object_bbox(o))
	}

	axis := aabb_longest_axis(bbox)

	comparator: proc(a, b: HittableObject) -> bool
	switch axis {
	case 0:
		comparator = box_x_compare
	case 1:
		comparator = box_y_compare
	case:
		comparator = box_z_compare
	}

	node := new(BVH_Node, allocator)

	switch len(objects) {
	case 1:
		node.left = objects[0]
		node.right = objects[0]
	case 2:
		node.left = objects[0]
		node.right = objects[1]
	case:
		slice.sort_by(objects, comparator)
		mid := len(objects) / 2
		node.left = bvh_node_make(objects[:mid], allocator)
		node.right = bvh_node_make(objects[mid:], allocator)
	}

	node.bbox = bbox

	return node
}


bvh_node_hit :: proc(bvh_node: ^BVH_Node, r: Ray, ray_t: Interval) -> (rec: HitRecord, ok: bool) {
	if !aabb_hit(bvh_node.bbox, r, ray_t) {
		return
	}

	left_rec, hit_left := object_hit(bvh_node.left, r, ray_t)
	right_rec, hit_right := object_hit(
		bvh_node.right,
		r,
		Interval{min = ray_t.min, max = hit_left ? left_rec.t : ray_t.max},
	)

	if hit_right {return right_rec, true}
	if hit_left {return left_rec, true}

	return
}


@(private = "file")
box_compare :: proc(a, b: HittableObject, axis_index: int) -> bool {
	a_axis := aabb_axis_interval(object_bbox(a), axis_index)
	b_axis := aabb_axis_interval(object_bbox(b), axis_index)

	return a_axis.min < b_axis.min
}

@(private = "file")
box_x_compare :: proc(a, b: HittableObject) -> bool {return box_compare(a, b, 0)}

@(private = "file")
box_y_compare :: proc(a, b: HittableObject) -> bool {return box_compare(a, b, 1)}

@(private = "file")
box_z_compare :: proc(a, b: HittableObject) -> bool {return box_compare(a, b, 2)}
