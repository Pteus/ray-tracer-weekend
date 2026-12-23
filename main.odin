package main

import "core:fmt"
import "core:math/linalg"
import "core:mem"
import "core:mem/virtual"

main :: proc() {
	when ODIN_DEBUG {
		track: mem.Tracking_Allocator
		mem.tracking_allocator_init(&track, context.allocator)
		context.allocator = mem.tracking_allocator(&track)
		fmt.eprintln("tracking allocator active (debug build)")

		defer {
			// Details first, so the summary at the bottom is the last thing printed.
			leaked_bytes := 0
			for _, entry in track.allocation_map {
				leaked_bytes += entry.size
				fmt.eprintfln("- leaked %v bytes @ %v", entry.size, entry.location)
			}

			for entry in track.bad_free_array {
				fmt.eprintfln("- bad free %p @ %v", entry.memory, entry.location)
			}

			// Summary
			fmt.eprintln("=== tracking allocator summary ===")
			fmt.eprintfln(
				"peak memory: %.2f MiB",
				f64(track.peak_memory_allocated) / (1024 * 1024),
			)
			if len(track.allocation_map) > 0 {
				fmt.eprintfln(
					"LEAKED: %v allocations, %v bytes (%.2f KiB)",
					len(track.allocation_map),
					leaked_bytes,
					f64(leaked_bytes) / 1024,
				)
			} else {
				fmt.eprintln("no leaks")
			}
			if len(track.bad_free_array) > 0 {
				fmt.eprintfln("BAD FREES: %v", len(track.bad_free_array))
			}

			mem.tracking_allocator_destroy(&track)
		}
	}


	scene_arena: virtual.Arena
	if err := virtual.arena_init_growing(&scene_arena); err != nil {
		panic("could not create the scene arena")
	}
	defer virtual.arena_destroy(&scene_arena)
	scene_allocator := virtual.arena_allocator(&scene_arena)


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
		samples_per_pixel = 10,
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
