package main

import "core:math/rand"

POINT_COUNT :: 256

Perlin :: struct {
	randfloat:              [POINT_COUNT]f64,
	perm_x, perm_y, perm_z: [POINT_COUNT]int,
}

perlin_make :: proc() -> Perlin {
	p: Perlin

	for i in 0 ..< POINT_COUNT {
		p.randfloat[i] = random_f64()
	}

	perlin_generate_perm(p.perm_x[:])
	perlin_generate_perm(p.perm_y[:])
	perlin_generate_perm(p.perm_z[:])

	return p
}

perlin_noise :: proc(pn: Perlin, p: Point3) -> f64 {
	i := int(4 * p.x) & 255
	j := int(4 * p.y) & 255
	k := int(4 * p.z) & 255

	// ~ is Odin xor
	return pn.randfloat[pn.perm_x[i] ~ pn.perm_y[j] ~ pn.perm_z[k]]
}

@(private = "file")
perlin_generate_perm :: proc(perm: []int) {
	for i in 0 ..< len(perm) {
		perm[i] = i
	}

	permute(perm)
}


@(private = "file")
permute :: proc(p: []int) {
	for i := len(p) - 1; i > 0; i -= 1 {
		target := random_int_range(0, i)
		p[i], p[target] = p[target], p[i]
	}
}


// Random int in [min, max], both ends included.
random_int_range :: proc(min, max: int) -> int {
	return min + rand.int_max(max - min + 1)
}
