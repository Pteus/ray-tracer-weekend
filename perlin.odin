package main

import "core:math"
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
	u := p.x - math.floor(p.x)
	v := p.y - math.floor(p.y)
	w := p.z - math.floor(p.z)

	u = u * u * (3 - 2 * u)
	v = v * v * (3 - 2 * v)
	w = w * w * (3 - 2 * w)

	i := int(math.floor(p.x))
	j := int(math.floor(p.y))
	k := int(math.floor(p.z))

	c: [2][2][2]f64

	for di in 0 ..< 2 {
		for dj in 0 ..< 2 {
			for dk in 0 ..< 2 {
				c[di][dj][dk] =
					pn.randfloat[pn.perm_x[(i + di) & 255] ~ pn.perm_y[(j + dj) & 255] ~ pn.perm_z[(k + dk) & 255]]
			}
		}
	}

	// // ~ is Odin xor
	// 	return pn.randfloat[pn.perm_x[i] ~ pn.perm_y[j] ~ pn.perm_z[k]]
	return trilinear_interp(c, u, v, w)
}


// Random int in [min, max], both ends included.
random_int_range :: proc(min, max: int) -> int {
	return min + rand.int_max(max - min + 1)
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


@(private = "file")
trilinear_interp :: proc(c: [2][2][2]f64, u, v, w: f64) -> f64 {
	accum := 0.0
	for i in 0 ..< 2 {
		fi := f64(i)
		for j in 0 ..< 2 {
			fj := f64(j)
			for k in 0 ..< 2 {
				fk := f64(k)
				accum +=
					(fi * u + (1 - fi) * (1 - u)) *
					(fj * v + (1 - fj) * (1 - v)) *
					(fk * w + (1 - fk) * (1 - w)) *
					c[i][j][k]
			}
		}
	}

	return accum
}
