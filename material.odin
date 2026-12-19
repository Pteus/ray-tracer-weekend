package main

Material :: union #no_nil {
	Lambertian,
	Metal,
	Dielectric,
}

// Replaces the virtual `scatter`. Instead of the bool + two output references,
// it returns (attenuation, scattered, ok).
material_scatter :: proc(
	mat: Material,
	r_in: Ray,
	rec: HitRecord,
) -> (
	attenuation: Color,
	scattered: Ray,
	ok: bool,
) {
	switch m in mat {
	case Lambertian:
		return lambertian_scatter(m, r_in, rec)

	case Metal:
		return metal_scatter(m, r_in, rec)

	case Dielectric:
		return dielectric_scatter(m, r_in, rec)
	}

	return {}, {}, false
}
