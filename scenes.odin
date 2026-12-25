package main

import "core:fmt"
import "core:math/linalg"
import "core:mem"

bouncing_spheres :: proc(scene_allocator: mem.Allocator, samples_per_pixel: int) {
	world: [dynamic]HittableObject
	defer delete(world)

	ground_material := Lambertian {
		texture = checker_texture_make(
			0.32,
			Color{0.2, 0.3, 0.1},
			Color{0.9, 0.9, 0.9},
			scene_allocator,
		),
	}
	append(&world, sphere_make(Point3{0, -1000, 0}, 1000, ground_material))

	for a in -11 ..< 11 {
		for b in -11 ..< 11 {
			choose_mat := random_f64()
			center := Point3{f64(a) + 0.9 * random_f64(), 0.2, f64(b) + 0.9 * random_f64()}

			if linalg.length(center - Point3{4, 0.2, 0}) > 0.9 {
				if choose_mat < 0.8 {
					// diffuse (moves, so it gets motion blur)
					color := Color(vec3_random() * vec3_random())
					mat := lambertian_from_color(color)
					center2 := center + Vec3{0, random_f64_range(0, 0.5), 0}
					append(&world, sphere_make(center, center2, 0.2, mat))
				} else if choose_mat < 0.95 {
					// metal
					albedo := Color(vec3_random_range(0.5, 1))
					fuzz := random_f64_range(0, 0.5)
					mat := Metal {
						albedo = albedo,
						fuzz   = fuzz,
					}
					append(&world, sphere_make(center, 0.2, mat))
				} else {
					// glass
					mat := Dielectric {
						refraction_index = 1.5,
					}
					append(&world, sphere_make(center, 0.2, mat))
				}
			}
		}
	}

	material1 := Dielectric {
		refraction_index = 1.5,
	}
	append(&world, sphere_make(Point3{0, 1, 0}, 1.0, material1))

	material2 := lambertian_from_color({0.4, 0.2, 0.1})
	append(&world, sphere_make(Point3{-4, 1, 0}, 1.0, material2))

	material3 := Metal {
		albedo = {0.7, 0.6, 0.5},
		fuzz   = 0.0,
	}
	append(&world, sphere_make(Point3{4, 1, 0}, 1.0, material3))

	root := bvh_node_make(world[:], scene_allocator)
	scene := []HittableObject{root}

	cam := Camera {
		aspect_ratio      = 16.0 / 9.0,
		image_width       = 400,
		samples_per_pixel = samples_per_pixel,
		max_depth         = 50,
		vfov              = 20,
		look_from         = {13, 2, 3},
		look_at           = {0, 0, 0},
		v_up              = {0, 1, 0},
		defocus_angle     = 0.6,
		focus_dist        = 10.0,
	}

	camera_render(&cam, scene)
}

checkered_spheres :: proc(scene_allocator: mem.Allocator, samples_per_pixel: int) {
	world: [dynamic]HittableObject
	defer delete(world)

	checker := Lambertian {
		texture = checker_texture_make(
			0.32,
			Color{0.2, 0.3, 0.1},
			Color{0.9, 0.9, 0.9},
			scene_allocator,
		),
	}


	append(&world, sphere_make(Point3{0, -10, 0}, 10, checker))
	append(&world, sphere_make(Point3{0, 10, 0}, 10, checker))

	cam := Camera {
		aspect_ratio      = 16.0 / 9.0,
		image_width       = 400,
		samples_per_pixel = samples_per_pixel,
		max_depth         = 50,
		vfov              = 20,
		look_from         = {13, 2, 3},
		look_at           = {0, 0, 0},
		v_up              = {0, 1, 0},
		defocus_angle     = 0,
		focus_dist        = 10.0,
		background        = {0.70, 0.80, 1.00},
	}

	root := bvh_node_make(world[:], scene_allocator)
	scene := []HittableObject{root}

	camera_render(&cam, scene)
}

earth :: proc(scene_allocator: mem.Allocator, samples_per_pixel: int) {
	world: [dynamic]HittableObject
	defer delete(world)

	earth_image, ok := rtw_image_load("assets/earthmap.jpg", scene_allocator)
	if !ok {
		fmt.eprintfln("ERROR: could not load 'assets/earthmap.jpg' (run from the project root)")
		return
	}

	earth_surface := lambertian_make(earth_image)
	globe := sphere_make(Point3{0, 0, 0}, 2, earth_surface)

	append(&world, globe)

	cam := Camera {
		aspect_ratio      = 16.0 / 9.0,
		image_width       = 400,
		samples_per_pixel = samples_per_pixel,
		max_depth         = 50,
		vfov              = 20,
		look_from         = {0, 0, 12},
		look_at           = {0, 0, 0},
		v_up              = {0, 1, 0},
		defocus_angle     = 0,
		focus_dist        = 10.0,
		background        = {0.70, 0.80, 1.00},
	}

	root := bvh_node_make(world[:], scene_allocator)
	scene := []HittableObject{root}

	camera_render(&cam, scene)
}

perlin_spheres :: proc(scene_allocator: mem.Allocator, samples_per_pixel: int) {
	world: [dynamic]HittableObject
	defer delete(world)

	perlin_texture := noise_texture_make(4)
	append(&world, sphere_make(Point3{0, -1000, 0}, 1000, lambertian_make(perlin_texture)))
	append(&world, sphere_make(Point3{0, 2, 0}, 2, lambertian_make(perlin_texture)))

	cam := Camera {
		aspect_ratio      = 16.0 / 9.0,
		image_width       = 400,
		samples_per_pixel = samples_per_pixel,
		max_depth         = 50,
		vfov              = 20,
		look_from         = {13, 2, 3},
		look_at           = {0, 0, 0},
		v_up              = {0, 1, 0},
		defocus_angle     = 0,
		focus_dist        = 10.0,
		background        = {0.70, 0.80, 1.00},
	}

	root := bvh_node_make(world[:], scene_allocator)
	scene := []HittableObject{root}

	camera_render(&cam, scene)
}

quads :: proc(scene_allocator: mem.Allocator, samples_per_pixel: int) {
	world: [dynamic]HittableObject
	defer delete(world)

	left_red := lambertian_make(Color{1.0, 0.2, 0.2})
	back_green := lambertian_make(Color{0.2, 1.0, 0.2})
	right_blue := lambertian_make(Color{0.2, 0.2, 1.0})
	upper_orange := lambertian_make(Color{1.0, 0.5, 0.0})
	lower_teal := lambertian_make(Color{0.2, 0.8, 0.8})

	append(&world, quad_make(Point3{-3, -2, 5}, Vec3{0, 0, -4}, Vec3{0, 4, 0}, left_red))
	append(&world, quad_make(Point3{-2, -2, 0}, Vec3{4, 0, 0}, Vec3{0, 4, 0}, back_green))
	append(&world, quad_make(Point3{3, -2, 1}, Vec3{0, 0, 4}, Vec3{0, 4, 0}, right_blue))
	append(&world, quad_make(Point3{-2, 3, 1}, Vec3{4, 0, 0}, Vec3{0, 0, 4}, upper_orange))
	append(&world, quad_make(Point3{-2, -3, 5}, Vec3{4, 0, 0}, Vec3{0, 0, -4}, lower_teal))


	cam := Camera {
		aspect_ratio      = 1.0,
		image_width       = 400,
		samples_per_pixel = samples_per_pixel,
		max_depth         = 50,
		vfov              = 80,
		look_from         = {0, 0, 9},
		look_at           = {0, 0, 0},
		v_up              = {0, 1, 0},
		defocus_angle     = 0,
		focus_dist        = 10.0,
		background        = {0.70, 0.80, 1.00},
	}

	root := bvh_node_make(world[:], scene_allocator)
	scene := []HittableObject{root}

	camera_render(&cam, scene)
}

simple_light :: proc(scene_allocator: mem.Allocator, samples_per_pixel: int) {
	world: [dynamic]HittableObject
	defer delete(world)

	perlin_noise_texture := noise_texture_make(4)
	append(&world, sphere_make(Point3{0, -1000, 0}, 1000, lambertian_make(perlin_noise_texture)))
	append(&world, sphere_make(Point3{0, 2, 0}, 2, lambertian_make(perlin_noise_texture)))

	diff_light := diffuse_light_make(Color{4, 4, 4})
	append(&world, sphere_make(Point3{0, 7, 0}, 2, diff_light))
	append(&world, quad_make(Point3{3, 1, -2}, Vec3{2, 0, 0}, Vec3{0, 2, 0}, diff_light))

	cam := Camera {
		aspect_ratio      = 16.0 / 9.0,
		image_width       = 400,
		samples_per_pixel = samples_per_pixel,
		max_depth         = 50,
		vfov              = 20,
		look_from         = {26, 3, 9},
		look_at           = {0, 2, 0},
		v_up              = {0, 1, 0},
		defocus_angle     = 0,
		focus_dist        = 10.0,
		background        = {0, 0, 0},
	}

	root := bvh_node_make(world[:], scene_allocator)
	scene := []HittableObject{root}

	camera_render(&cam, scene)
}

cornell_box :: proc(scene_allocator: mem.Allocator, samples_per_pixel: int) {
	world: [dynamic]HittableObject
	defer delete(world)

	red := lambertian_make(Color{0.65, 0.05, 0.05})
	white := lambertian_make(Color{0.73, 0.73, 0.73})
	green := lambertian_make(Color{0.12, 0.45, 0.15})
	light := diffuse_light_make(Color{15, 15, 15})

	append(&world, quad_make({555, 0, 0}, {0, 555, 0}, {0, 0, 555}, green))
	append(&world, quad_make({0, 0, 0}, {0, 555, 0}, {0, 0, 555}, red))
	append(&world, quad_make({343, 554, 332}, {-130, 0, 0}, {0, 0, -105}, light))
	append(&world, quad_make({0, 0, 0}, {555, 0, 0}, {0, 0, 555}, white))
	append(&world, quad_make({555, 555, 555}, {-555, 0, 0}, {0, 0, -555}, white))
	append(&world, quad_make({0, 0, 555}, {555, 0, 0}, {0, 555, -0}, white))

	// append() expects individual HittableObject
	// we can appends multiple using '..'' syntax (variadic syntax)
	append(&world, ..quad_box({130, 0, 65}, {295, 165, 230}, white, scene_allocator))
	append(&world, ..quad_box({265, 0, 295}, {430, 330, 460}, white, scene_allocator))

	cam := Camera {
		aspect_ratio      = 1.0,
		image_width       = 600,
		samples_per_pixel = samples_per_pixel,
		max_depth         = 50,
		vfov              = 40,
		look_from         = {278, 278, -800},
		look_at           = {278, 278, 0},
		v_up              = {0, 1, 0},
		defocus_angle     = 0,
		focus_dist        = 10.0,
		background        = {0, 0, 0},
	}

	root := bvh_node_make(world[:], scene_allocator)
	scene := []HittableObject{root}

	camera_render(&cam, scene)
}
