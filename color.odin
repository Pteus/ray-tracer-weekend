package main

import "core:fmt"
import "core:math/linalg"
import "core:strings"


write_color :: proc(out: ^strings.Builder, pixel_color: Color) {
	r := linear_to_gamma(pixel_color.r)
	g := linear_to_gamma(pixel_color.g)
	b := linear_to_gamma(pixel_color.b)

	// Translate the [0,1] component values to the byte range [0,255].
	intensity := Interval {
		min = 0.000,
		max = 0.999,
	}
	rbyte := int(256 * interval_clamp(intensity, r))
	gbyte := int(256 * interval_clamp(intensity, g))
	bbyte := int(256 * interval_clamp(intensity, b))

	// Write out the pixel color components.
	fmt.sbprintf(out, "%d %d %d\n", rbyte, gbyte, bbyte)
}

// Apply a linear to gamma transform for gamma 2
linear_to_gamma :: proc(linear_component: f64) -> f64 {
	if linear_component > 0 {
		return linalg.sqrt(linear_component)
	}

	return 0
}
