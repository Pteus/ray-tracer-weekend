package main

import "core:fmt"
import "core:mem"
import "core:strings"
import stbi "vendor:stb/image"

BYTES_PER_PIXEL :: 3

RTW_Image :: struct {
	width, height: int,
	bytes:         []u8, // RGB, three bytes per pixel, rows from the top
}

// Returns ok = false if the file couldn't be loaded.
rtw_image_load :: proc(filename: string, allocator: mem.Allocator) -> (img: RTW_Image, ok: bool) {
	cpath := strings.clone_to_cstring(filename, context.temp_allocator)

	w, h, n: i32
	fdata := stbi.loadf(cpath, &w, &h, &n, BYTES_PER_PIXEL)
	if fdata == nil {return}
	defer stbi.image_free(fdata)

	total := int(w) * int(h) * BYTES_PER_PIXEL
	floats := ([^]f32)(fdata)[:total]

	img.width = int(w)
	img.height = int(h)
	img.bytes = make([]u8, total, allocator)
	for i in 0 ..< total {
		img.bytes[i] = float_to_byte(floats[i])
	}

	return img, true
}

// RGB bytes at x, y, clamped to the image. Magenta if there is no data.
rtw_image_pixel_data :: proc(img: RTW_Image, x, y: int) -> [3]u8 {
	if img.bytes == nil {return {255, 0, 255}}

	cx := clamp(x, 0, img.width - 1)
	cy := clamp(y, 0, img.height - 1)
	i := (cy * img.width + cx) * BYTES_PER_PIXEL
	return {img.bytes[i], img.bytes[i + 1], img.bytes[i + 2]}
}

@(private = "file")
float_to_byte :: proc(value: f32) -> u8 {
	if value <= 0 {return 0}
	if value >= 1 {return 255}
	return u8(256 * value)
}
