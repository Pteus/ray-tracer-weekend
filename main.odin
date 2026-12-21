package main

import "core:math/linalg"

main :: proc() {
	world: [dynamic]HittableObject
	defer delete(world)

	ground_material := Lambertian {
		albedo = {0.5, 0.5, 0.5},
	}
	append(&world, Sphere{center = {0, -1000, 0}, radius = 1000, mat = ground_material})

	for a in -11 ..< 11 {
		for b in -11 ..< 11 {
			choose_mat := random_f64()
			center := Point3{f64(a) + 0.9 * random_f64(), 0.2, f64(b) + 0.9 * random_f64()}

			if linalg.length(center - Point3{4, 0.2, 0}) > 0.9 {
				sphere_material: Material

				if choose_mat < 0.8 {
					// diffuse
					albedo := Color(vec3_random() * vec3_random())
					sphere_material = Lambertian {
						albedo = albedo,
					}
				} else if choose_mat < 0.95 {
					// metal
					albedo := Color(vec3_random_range(0.5, 1))
					fuzz := random_f64_range(0, 0.5)
					sphere_material = Metal {
						albedo = albedo,
						fuzz   = fuzz,
					}
				} else {
					// glass
					sphere_material = Dielectric {
						refraction_index = 1.5,
					}
				}

				append(&world, Sphere{center = center, radius = 0.2, mat = sphere_material})
			}
		}
	}

	material1 := Dielectric {
		refraction_index = 1.5,
	}
	append(&world, Sphere{center = {0, 1, 0}, radius = 1.0, mat = material1})

	material2 := Lambertian {
		albedo = {0.4, 0.2, 0.1},
	}
	append(&world, Sphere{center = {-4, 1, 0}, radius = 1.0, mat = material2})

	material3 := Metal {
		albedo = {0.7, 0.6, 0.5},
		fuzz   = 0.0,
	}
	append(&world, Sphere{center = {4, 1, 0}, radius = 1.0, mat = material3})

	cam := Camera {
		aspect_ratio      = 16.0 / 9.0,
		image_width       = 1200,
		samples_per_pixel = 10,
		max_depth         = 50,
		vfov              = 20,
		look_from         = {13, 2, 3},
		look_at           = {0, 0, 0},
		v_up              = {0, 1, 0},
		defocus_angle     = 0.6,
		focus_dist        = 10.0,
	}

	camera_render(&cam, world[:])
}
