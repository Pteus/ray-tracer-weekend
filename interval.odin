package main

import "core:math"

Interval :: struct {
	min, max: f64,
}

INTERVAL_EMPTY :: Interval{+math.INF_F64, -math.INF_F64}
INTERVAL_UNIVERSE :: Interval{-math.INF_F64, +math.INF_F64}

interval_size :: proc(i: Interval) -> f64 {
	return i.max - i.min
}

interval_contains :: proc(i: Interval, x: f64) -> bool {
	return i.min <= x && x <= i.max
}

interval_surrounds :: proc(i: Interval, x: f64) -> bool {
	return i.min < x && x < i.max
}

interval_clamp :: proc(i: Interval, x: f64) -> f64 {
	if x < i.min do return i.min
	if x > i.max do return i.max

	return x
}

interval_expand :: proc(i: Interval, delta: f64) -> Interval {
	padding := delta / 2

	return {min = i.min - padding, max = i.max + padding}
}
