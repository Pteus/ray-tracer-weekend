package main

import "core:fmt"
import "core:math"
import "core:math/linalg"
import "core:math/rand"
import "core:os"
import "core:strings"

Camera :: struct {
	aspect_ratio:        f64, // Ratio of image width over height
	image_width:         i32, // Rendered image width in pixel count
	image_height:        i32, // Rendered image height
	center:              Point3, // Camera center
	pixel00_loc:         Point3, // Location of pixel 0,0
	pixel_delta_u:       Vec3, // Offset to pixel to the right
	pixel_delta_v:       Vec3, // Offset to pixel below
	samples_per_pixel:   i32, // Count of random samples for each pixel
	pixel_samples_scale: f64, // Color scale factor for a sum of pixel samples
}

camera_render :: proc(cam: ^Camera, world: []HittableObject) {
	camera_initialize(cam)

	sb: strings.Builder
	strings.builder_init(&sb)
	defer strings.builder_destroy(&sb)

	fmt.sbprintf(&sb, "P3\n%d %d\n255\n", cam.image_width, cam.image_height)

	for h in 0 ..< cam.image_height {
		fmt.eprintf("\rScanlines remaining: %d ", cam.image_height - h)
		for w in 0 ..< cam.image_width {

			pixel_color := Color{0, 0, 0}
			for _ in 0 ..< cam.samples_per_pixel {
				r := camera_get_ray(cam^, w, h)
				pixel_color += ray_color(r, world)
			}
			write_color(&sb, cam.pixel_samples_scale * pixel_color)

		}
	}

	os.write_string(os.stdout, strings.to_string(sb))
	fmt.eprintln("\rDone.                 ")
}

@(private = "file")
camera_initialize :: proc(cam: ^Camera) {
	cam.image_height = i32(f64(cam.image_width) / cam.aspect_ratio)
	cam.image_height = (cam.image_height < 1) ? 1 : cam.image_height
	cam.pixel_samples_scale = f64(1.0) / f64(cam.samples_per_pixel)
	cam.center = Point3{0, 0, 0}

	// Determine viewport dimensions.
	focal_length :: 1.0
	viewport_height :: 2.0
	viewport_width := viewport_height * (f64(cam.image_width) / f64(cam.image_height))

	// Calculate the vectors across the horizontal and down the vertical viewport edges.
	viewport_u := Vec3{viewport_width, 0, 0}
	viewport_v := Vec3{0, -viewport_height, 0}

	// Calculate the horizontal and vertical delta vectors from pixel to pixel.
	cam.pixel_delta_u = viewport_u / f64(cam.image_width)
	cam.pixel_delta_v = viewport_v / f64(cam.image_height)

	// Calculate the location of the upper left pixel.
	// corner = center + (go left) + (go up)
	viewport_upper_left := cam.center - Vec3{0, 0, focal_length} - viewport_u / 2 - viewport_v / 2
	// viewport_upper_left is the top left corner of the first pixel, we need to nudge our position to the middle of the pixel
	cam.pixel00_loc = viewport_upper_left + 0.5 * (cam.pixel_delta_u + cam.pixel_delta_v)

}

// Construct a camera ray originating from the origin and directed at randomly sampled
// point around the pixel location w, h.
camera_get_ray :: proc(cam: Camera, w, h: i32) -> Ray {
	offset := Vec3{rand.float64() - 0.5, rand.float64() - 0.5, 0}
	pixel_sample :=
		cam.pixel00_loc +
		((f64(w) + offset.x) * cam.pixel_delta_u) +
		((f64(h) + offset.y) * cam.pixel_delta_v)

	ray_origin := cam.center
	ray_direction := pixel_sample - ray_origin

	return Ray{origin = ray_origin, direction = ray_direction}
}


@(private = "file")
ray_color :: proc(r: Ray, world: []HittableObject) -> Color {
	if rec, hit := hit_world(world, r, Interval{0, math.INF_F64}); hit {
		return Color(0.5 * (rec.normal + 1))
	}

	unit_direction := linalg.normalize(r.direction)
	a := 0.5 * (unit_direction.y + 1)
	return (1.0 - a) * Color{1, 1, 1} + a * Color{0.5, 0.7, 1.0}
}
