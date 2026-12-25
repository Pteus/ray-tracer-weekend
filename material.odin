package main

Material :: union {
	Lambertian,
	Metal,
	Dielectric,
	Diffuse_Light,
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
	case Diffuse_Light:
		return diffuse_light_scatter(m, r_in, rec)
	case:
		return {}, {}, false
	}
}

material_color_emitted :: proc(mat: Material, u, v: f64, p: Point3) -> Color {
	switch m in mat {
	case Lambertian:
		return Color{0, 0, 0}
	case Metal:
		return Color{0, 0, 0}
	case Dielectric:
		return Color{0, 0, 0}
	case Diffuse_Light:
		return diffuse_light_emitted_color(m, u, v, p)
	case:
		return Color{0, 0, 0}
	}
}
