package main
import "base:runtime"
import "core:math"

Texture :: union {
	Solid_Color,
	^Checker_Texture,
}

texture_value :: proc(tex: Texture, u, v: f64, p: Point3) -> Color {
	switch t in tex {
	case Solid_Color:
		return t.albedo
	case ^Checker_Texture:
		return checker_texture_value(t, u, v, p)
	}

	return Color{0, 0, 0}
}


Solid_Color :: struct {
	albedo: Color,
}

solid_color_make :: proc {
	solid_color_from_color,
	solid_color_from_rbg,
}

solid_color_from_rbg :: proc(r, g, b: f64) -> Solid_Color {
	return Solid_Color{albedo = Color{r, g, b}}
}

solid_color_from_color :: proc(c: Color) -> Solid_Color {
	return Solid_Color{albedo = c}
}


Checker_Texture :: struct {
	inv_scale: f64,
	even:      Texture,
	odd:       Texture,
}


checker_texture_make :: proc {
	checker_texture_from_colors,
	checker_texture_from_textures,
}

checker_texture_from_textures :: proc(
	scale: f64,
	even, odd: Texture,
	allocator: runtime.Allocator,
) -> ^Checker_Texture {
	c := new(Checker_Texture, allocator)
	c.inv_scale = 1.0 / scale
	c.even = even
	c.odd = odd
	return c
}

checker_texture_from_colors :: proc(
	scale: f64,
	c1, c2: Color,
	allocator: runtime.Allocator,
) -> ^Checker_Texture {
	return checker_texture_from_textures(
		scale,
		solid_color_from_color(c1),
		solid_color_from_color(c2),
		allocator,
	)
}

checker_texture_value :: proc(c: ^Checker_Texture, u, v: f64, p: Point3) -> Color {
	x := int(math.floor(c.inv_scale * p.x))
	y := int(math.floor(c.inv_scale * p.y))
	z := int(math.floor(c.inv_scale * p.z))

	is_even := (x + y + z) % 2 == 0

	return texture_value(c.even if is_even else c.odd, u, v, p)
}
