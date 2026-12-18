package main

import "core:fmt"
import "core:os"
import "core:strings"

Vec3 :: [3]f64 // component-wise +, -, *, / work out of the box
Color :: distinct Vec3
Point3 :: Vec3

main :: proc() {
	// Image
	aspect_ratio := 16.0 / 9.0
	image_width :: 400

	// Calculate the image height, and ensure that it's at least 1.
	image_height := i32(image_width / aspect_ratio)
	image_height = (image_height < 1) ? 1 : image_height

	// World
	world: [dynamic]HittableObject
	defer delete(world)
	append(&world, Sphere{center = {0, 0, -1}, radius = 0.5})
	append(&world, Sphere{center = {0, -100.5, -1}, radius = 100})

	// Camera
	focal_length :: 1.0
	viewport_height :: 2.0
	viewport_width := viewport_height * (f64(image_width) / f64(image_height))
	camera_center :: Point3{0, 0, 0}

	// Calculate the vectors across the horizontal and down the vertical viewport edges.
	viewport_u := Vec3{viewport_width, 0, 0}
	viewport_v := Vec3{0, -viewport_height, 0}

	// Calculate the horizontal and vertical delta vectors from pixel to pixel.
	pixel_delta_u := viewport_u / image_width
	pixel_delta_v := viewport_v / f64(image_height)

	// Calculate the location of the upper left pixel.
	// corner = center + (go left) + (go up)
	viewport_upper_left :=
		camera_center - Vec3{0, 0, focal_length} - viewport_u / 2 - viewport_v / 2
	// viewport_upper_left is the top left corner of the first pixel, we need to nudge our position to the middle of the pixel
	pixel00_loc := viewport_upper_left + 0.5 * (pixel_delta_u + pixel_delta_v)

	// Render
	sb: strings.Builder
	strings.builder_init(&sb)
	defer strings.builder_destroy(&sb)

	fmt.sbprintf(&sb, "P3\n%d %d\n255\n", image_width, image_height)

	for h in 0 ..< image_height {
		fmt.eprintf("\rScanlines remaining: %d ", image_height - h)
		for w in 0 ..< image_width {
			pixel_center := pixel00_loc + (f64(w) * pixel_delta_u) + (f64(h) * pixel_delta_v)
			ray_direction := pixel_center - camera_center
			ray := Ray {
				origin    = camera_center,
				direction = ray_direction,
			}

			pixel_color := ray_color(ray, world[:])
			write_color(&sb, pixel_color)
		}
	}

	os.write_string(os.stdout, strings.to_string(sb))
	fmt.eprintln("\rDone.                 ")
}
