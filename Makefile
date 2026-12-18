NAME  := raytracer
FLAGS := -out:$(NAME)

.PHONY: all debug release run clean

all: release

# Debug: no optimization, debug symbols, bounds checks on
debug:
	odin build . $(FLAGS) -debug -o:none

# Release: optimized, like -O2/-O3 in C++
release:
	odin build . $(FLAGS) -o:speed -microarch:native

# Build release, then render to image.ppm
run: release
	./$(NAME) > image.ppm

clean:
	rm -f $(NAME) image.ppm