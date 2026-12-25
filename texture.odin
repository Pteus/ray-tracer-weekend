package main


import "core:math"
import "core:mem"

Texture :: union {
	Solid_Color,
	^Checker_Texture,
	Image_Texture,
	Noise_Texture,
}

texture_value :: proc(tex: Texture, u, v: f64, p: Point3) -> Color {
	switch t in tex {
	case Solid_Color:
		return solid_color_texture_value(t, u, v, p)
	case ^Checker_Texture:
		return checker_texture_value(t, u, v, p)
	case Image_Texture:
		return image_texture_value(t, u, v, p)
	case Noise_Texture:
		return noise_texture_value(t, u, v, p)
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

solid_color_texture_value :: proc(sc: Solid_Color, u, v: f64, p: Point3) -> Color {
	return sc.albedo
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
	allocator: mem.Allocator,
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
	allocator: mem.Allocator,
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


Image_Texture :: struct {
	image: RTW_Image,
}

image_texture_value :: proc(img_tex: Image_Texture, u, v: f64, p: Point3) -> Color {
	// If we have no texture data, then return solid cyan as a debugging aid.
	if img_tex.image.width <= 0 {
		return Color{0, 1, 1}
	}

	// Clamp input texture coordinates to [0,1] x [1,0]
	u_clamped := math.clamp(u, 0, 1)
	v_clamped := 1.0 - math.clamp(v, 0, 1) // Flip V to image coordinates

	i := int(u_clamped * f64(img_tex.image.width))
	j := int(v_clamped * f64(img_tex.image.height))
	pixel := rtw_image_pixel_data(img_tex.image, i, j)

	color_scale := 1.0 / 255.0
	return color_scale * Color{f64(pixel.x), f64(pixel.y), f64(pixel.z)}
}


Noise_Texture :: struct {
	noise: Perlin_Noise,
	scale: f64,
}

noise_texture_make :: proc(scale: f64) -> Noise_Texture {
	return Noise_Texture{noise = perlin_make(), scale = scale}
}

noise_texture_value :: proc(nt: Noise_Texture, u, v: f64, p: Point3) -> Color {
	return(
		Color{0.5, 0.5, 0.5} *
		(1 + math.sin(nt.scale * p.z + 10 * perlin_turbulence(nt.noise, p, 7))) \
	)
}
