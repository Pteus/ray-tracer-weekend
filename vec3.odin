package main

import "core:math"
import "core:math/linalg"
import "core:math/rand"

Vec3 :: [3]f64 // component-wise +, -, *, / work out of the box
Color :: distinct Vec3
Point3 :: Vec3

vec3_random :: proc() -> Vec3 {
	return Vec3{random_f64(), random_f64(), random_f64()}
}

vec3_random_range :: proc(min, max: f64) -> Vec3 {
	return Vec3{random_f64_range(min, max), random_f64_range(min, max), random_f64_range(min, max)}
}

vec3_random_unit_vector :: proc() -> Vec3 {
	for {
		p := vec3_random_range(-1, 1)
		lensq := linalg.length2(p)
		// 1e-160 < lensq -> If the random point lands extremely close to the origin,
		// lensq can underflow to 0 in floating point, and dividing by sqrt(0) gives NaN or infinity
		if 1e-160 < lensq && lensq <= 1 {
			return p / linalg.sqrt(lensq)
		}
	}
}

vec3_random_on_hemisphere :: proc(normal: Vec3) -> Vec3 {
	on_unit_sphere := vec3_random_unit_vector()

	if linalg.dot(on_unit_sphere, normal) > 0.0 {
		// In the same hemisphere as the normal
		return on_unit_sphere
	}

	return -on_unit_sphere
}


vec3_is_near_zero :: proc(v: Vec3) -> bool {
	s :: 1e-8
	return math.abs(v.x) < s && math.abs(v.y) < s && math.abs(v.z) < s
}

vec3_reflect :: proc(v, n: Vec3) -> Vec3 {
	return v - 2 * linalg.dot(v, n) * n
}

random_f64 :: proc() -> f64 {
	return rand.float64()
}


random_f64_range :: proc(min, max: f64) -> f64 {
	return min + (max - min) * rand.float64()
}
