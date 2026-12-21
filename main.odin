package main

import "core:math"

main :: proc() {
	// World
	world: [dynamic]HittableObject
	defer delete(world)

	// R := math.cos(math.PI / 4)

	// material_left := Lambertian {
	// 	albedo = Color{0, 0, 1},
	// }

	// material_right := Lambertian {
	// 	albedo = Color{1, 0, 0},
	// }

	// append(&world, Sphere{center = {-R, 0, -1}, radius = R, mat = material_left})
	// append(&world, Sphere{center = {R, 0, -1}, radius = R, mat = material_right})

	material_ground := Lambertian {
		albedo = Color{0.8, 0.8, 0.0},
	}

	material_center := Lambertian {
		albedo = Color{0.1, 0.2, 0.5},
	}

	material_left := Dielectric {
		refaction_index = 1.5,
	}

	material_bubble := Dielectric {
		refaction_index = 1.0 / 1.5,
	}

	material_right := Metal {
		albedo = Color{0.8, 0.6, 0.2},
		fuzz   = 1,
	}

	append(&world, Sphere{center = {0, -100.5, -1}, radius = 100, mat = material_ground})
	append(&world, Sphere{center = {0, 0, -1.2}, radius = 0.5, mat = material_center})
	append(&world, Sphere{center = {-1, 0, -1}, radius = 0.5, mat = material_left})
	append(&world, Sphere{center = {-1, 0, -1}, radius = 0.4, mat = material_bubble})
	append(&world, Sphere{center = {1, 0, -1}, radius = 0.5, mat = material_right})


	cam := Camera {
		aspect_ratio      = 16.0 / 9.0,
		image_width       = 400,
		samples_per_pixel = 100,
		max_depth         = 50,
		vfov              = 20,
		look_from         = Point3{-2, 2, 1},
		look_at           = Point3{0, 0, -1},
		v_up              = Vec3{0, 1, 0},
		defocus_angle     = 10,
		focus_dist        = 3.4,
	}
	camera_render(&cam, world[:])
}
