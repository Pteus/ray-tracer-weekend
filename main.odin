package main

import "core:flags"
import "core:fmt"
import "core:mem"
import "core:mem/virtual"
import "core:os"

Scene :: enum {
	bouncing_spheres,
	checkered_spheres,
	earth,
	perlin_spheres,
	quads,
	simple_light,
	cornell_box,
}

Options :: struct {
	scene:   Scene `args:"pos=0" usage:"Scene to render."`,
	samples: int `usage: "Samples per pixel (default: 100)`,
}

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

	opts := Options {
		scene   = .bouncing_spheres,
		samples = 100,
	}
	flags.parse_or_exit(&opts, os.args)

	if opts.samples < 1 {
		fmt.eprintfln("ERROR: -samples must be at least 1 (got %v)", opts.samples)
		return
	}

	fmt.eprintfln("Rendering scene '%v' at %v samples per pixel", opts.scene, opts.samples)

	scene := opts.scene
	switch scene {
	case .bouncing_spheres:
		bouncing_spheres(scene_allocator, opts.samples)
	case .checkered_spheres:
		checkered_spheres(scene_allocator, opts.samples)
	case .earth:
		earth(scene_allocator, opts.samples)
	case .perlin_spheres:
		perlin_spheres(scene_allocator, opts.samples)
	case .quads:
		quads(scene_allocator, opts.samples)
	case .simple_light:
		simple_light(scene_allocator, opts.samples)
	case .cornell_box:
		cornell_box(scene_allocator, opts.samples)
	}
}
