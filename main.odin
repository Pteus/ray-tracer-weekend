package main


main :: proc() {
	// World
	world: [dynamic]HittableObject
	defer delete(world)

	append(&world, Sphere{center = {0, 0, -1}, radius = 0.5})
	append(&world, Sphere{center = {0, -100.5, -1}, radius = 100})


	cam := Camera {
		aspect_ratio      = 16.0 / 9.0,
		image_width       = 400,
		samples_per_pixel = 100,
		max_depth         = 50,
	}
	camera_render(&cam, world[:])
}
