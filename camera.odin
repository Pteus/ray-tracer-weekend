package main

import "core:fmt"
import "core:math"
import "core:math/linalg"
import "core:math/rand"
import "core:os"
import "core:strings"

Camera :: struct {
	aspect_ratio:        f64, // Ratio of image width over height
	image_width:         int, // Rendered image width in pixel count
	image_height:        int, // Rendered image height
	center:              Point3, // Camera center
	pixel00_loc:         Point3, // Location of pixel 0,0
	pixel_delta_u:       Vec3, // Offset to pixel to the right
	pixel_delta_v:       Vec3, // Offset to pixel below
	samples_per_pixel:   int, // Count of random samples for each pixel
	pixel_samples_scale: f64, // Color scale factor for a sum of pixel samples
	max_depth:           int, // Maximum number of ray bounces into scene
	vfov:                f64, // Vertical view angle (field of view)
	look_from:           Point3, // Point camera is looking from
	look_at:             Point3, // Point camera is looking at
	v_up:                Vec3, // Camera-relative "up" direction
	u, v, w:             Vec3, // Camera frame basis vectors
	defocus_angle:       f64, // Variation angle of rays through each pixel
	focus_dist:          f64, // Distance from camera lookfrom point to plane of perfect focus
	defocus_disk_u:      Vec3, // Defocus disk horizontal radius
	defocus_disk_v:      Vec3, // Defocus disk vertical radius
	background:          Color, // Scene background color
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
				pixel_color += ray_color(cam^, cam.max_depth, r, world)
			}
			write_color(&sb, cam.pixel_samples_scale * pixel_color)

		}
	}

	os.write_string(os.stdout, strings.to_string(sb))
	fmt.eprintln("\rDone.                 ")
}

@(private = "file")
camera_initialize :: proc(cam: ^Camera) {
	// defaults
	if cam.focus_dist == 0 {cam.focus_dist = 10}
	if cam.aspect_ratio == 0 {cam.aspect_ratio = 1.0}
	if cam.image_width == 0 {cam.image_width = 100}
	if cam.samples_per_pixel == 0 {cam.samples_per_pixel = 100}
	if cam.max_depth == 0 {cam.max_depth = 10}
	if cam.vfov == 0 {cam.vfov = 90}

	cam.image_height = int(f64(cam.image_width) / cam.aspect_ratio)
	cam.image_height = (cam.image_height < 1) ? 1 : cam.image_height
	cam.pixel_samples_scale = f64(1.0) / f64(cam.samples_per_pixel)
	cam.center = cam.look_from

	// Determine viewport dimensions.
	theta := math.to_radians(cam.vfov)
	h := math.tan(theta / 2)
	viewport_height := 2.0 * h * cam.focus_dist
	viewport_width := viewport_height * (f64(cam.image_width) / f64(cam.image_height))

	// Calculate the u,v,w unit basis vectors for the camera coordinate frame.
	cam.w = linalg.normalize(cam.look_from - cam.look_at)
	cam.u = linalg.normalize(linalg.cross(cam.v_up, cam.w))
	cam.v = linalg.cross(cam.w, cam.u)

	// Calculate the vectors across the horizontal and down the vertical viewport edges.
	viewport_u := viewport_width * cam.u // Vector across viewport horizontal edge
	viewport_v := viewport_height * -cam.v // Vector down viewport vertical edge

	// Calculate the horizontal and vertical delta vectors from pixel to pixel.
	cam.pixel_delta_u = viewport_u / f64(cam.image_width)
	cam.pixel_delta_v = viewport_v / f64(cam.image_height)

	// Calculate the location of the upper left pixel.
	// corner = center + (go left) + (go up)
	viewport_upper_left := cam.center - (cam.focus_dist * cam.w) - viewport_u / 2 - viewport_v / 2
	// viewport_upper_left is the top left corner of the first pixel, we need to nudge our position to the middle of the pixel
	cam.pixel00_loc = viewport_upper_left + 0.5 * (cam.pixel_delta_u + cam.pixel_delta_v)

	// Calculate the camera defocus disk basis vectors.
	defocus_radius := cam.focus_dist * math.tan(math.to_radians(cam.defocus_angle / 2))
	cam.defocus_disk_u = cam.u * defocus_radius
	cam.defocus_disk_v = cam.v * defocus_radius
}

// Construct a camera ray originating from the origin and directed at randomly sampled
// point around the pixel location w, h.
camera_get_ray :: proc(cam: Camera, w, h: int) -> Ray {
	offset := Vec3{rand.float64() - 0.5, rand.float64() - 0.5, 0}
	pixel_sample :=
		cam.pixel00_loc +
		((f64(w) + offset.x) * cam.pixel_delta_u) +
		((f64(h) + offset.y) * cam.pixel_delta_v)

	ray_origin := (cam.defocus_angle <= 0) ? cam.center : camera_defocus_disk_sample(cam)
	ray_direction := pixel_sample - ray_origin
	ray_time := random_f64()

	return Ray{origin = ray_origin, direction = ray_direction, time = ray_time}
}


camera_defocus_disk_sample :: proc(cam: Camera) -> Vec3 {
	p := vec3_random_in_unit_disk()
	return cam.center + (p.x * cam.defocus_disk_u) + (p.y * cam.defocus_disk_v)
}

ray_color :: proc(cam: Camera, depth: int, r: Ray, world: []HittableObject) -> Color {
	// If we've exceeded the ray bounce limit, no more light is gathered.
	if depth <= 0 {
		return Color{0, 0, 0}
	}

	// If the ray hits nothing, return the background color.
	rec, hit := world_hit(world, r, Interval{0.001, math.INF_F64})
	if !hit {
		return cam.background
	}

	color_from_emission := material_color_emitted(rec.mat, rec.u, rec.v, rec.p)
	attenuation, scattered, ok := material_scatter(rec.mat, r, rec)
	if !ok {
		return color_from_emission
	}

	color_from_scatter := attenuation * ray_color(cam, depth - 1, scattered, world)

	return color_from_emission + color_from_scatter
}
