package main

// Axis-Aligned Bounding Boxe
AABB :: struct {
	x, y, z: Interval,
}

AABB_EMPTY :: AABB{INTERVAL_EMPTY, INTERVAL_EMPTY, INTERVAL_EMPTY}
AABB_UNIVERSE :: AABB{INTERVAL_UNIVERSE, INTERVAL_UNIVERSE, INTERVAL_UNIVERSE}

aabb_make :: proc {
	aabb_from_points,
	aabb_from_boxes,
	aabb_from_intervals,
	aabb_empty,
}

aabb_empty :: proc() -> AABB {
	return AABB_EMPTY
}

aabb_from_intervals :: proc(x, y, z: Interval) -> AABB {
	return aabb_pad_to_minimums(AABB{x, y, z})
}

// Returns the index of the longest axis of the bounding box.
aabb_longest_axis :: proc(box: AABB) -> int {
	x_size := interval_size(box.x)
	y_size := interval_size(box.y)
	z_size := interval_size(box.z)

	if x_size > y_size {
		return 0 if x_size > z_size else 2
	}
	return 1 if y_size > z_size else 2
}

aabb_from_points :: proc(a, b: Point3) -> AABB {
	// Treat the two points a and b as extrema for the bounding box, so we don't require a
	// particular minimum/maximum coordinate order.
	box := AABB {
		x = Interval{min(a.x, b.x), max(a.x, b.x)},
		y = Interval{min(a.y, b.y), max(a.y, b.y)},
		z = Interval{min(a.z, b.z), max(a.z, b.z)},
	}

	return aabb_from_intervals(box.x, box.y, box.z)
}

aabb_from_boxes :: proc(a, b: AABB) -> AABB {
	return AABB {
		x = Interval{min(a.x.min, b.x.min), max(a.x.max, b.x.max)},
		y = Interval{min(a.y.min, b.y.min), max(a.y.max, b.y.max)},
		z = Interval{min(a.z.min, b.z.min), max(a.z.max, b.z.max)},
	}
}

aabb_axis_interval :: proc(box: AABB, n: int) -> Interval {
	switch n {
	case 1:
		return box.y
	case 2:
		return box.z
	case:
		return box.x
	}
}

aabb_hit :: proc(box: AABB, r: Ray, ray_t: Interval) -> bool {
	t := ray_t

	for axis in 0 ..< 3 {
		ax := aabb_axis_interval(box, axis)
		adinv := 1.0 / r.direction[axis]

		t0 := (ax.min - r.origin[axis]) * adinv
		t1 := (ax.max - r.origin[axis]) * adinv

		if t0 < t1 {
			if t0 > t.min {t.min = t0}
			if t1 < t.max {t.max = t1}
		} else {
			if t1 > t.min {t.min = t1}
			if t0 < t.max {t.max = t0}
		}

		if t.max <= t.min {
			return false
		}
	}

	return true
}

@(private = "file")
// Adjust the AABB so that no side is narrower than some delta, padding if necessary.
aabb_pad_to_minimums :: proc(box: AABB) -> AABB {
	result := box
	delta := 0.0001

	if interval_size(result.x) < delta {result.x = interval_expand(result.x, delta)}
	if interval_size(result.y) < delta {result.y = interval_expand(result.y, delta)}
	if interval_size(result.z) < delta {result.z = interval_expand(result.z, delta)}

	return result
}
