NAME     := raytracer
FLAGS    := -out:$(NAME)
OUTDIR   := generated
IMAGE    := $(OUTDIR)/image.ppm
SCENE    ?= bouncing_spheres
SAMPLES  ?= 100

.PHONY: all debug release run run-debug clean

all: release

# Debug: no optimization, debug symbols, bounds checks on
# (also enables the tracking allocator, since it's wrapped in `when ODIN_DEBUG`)
debug:
	odin build . $(FLAGS) -debug -o:none

# Release: optimized, like -O2/-O3 in C++
release:
	odin build . $(FLAGS) -o:speed -microarch:native

# The image folder is created on demand
$(OUTDIR):
	mkdir -p $(OUTDIR)

# Build release, then render to generated/image.ppm
run: release | $(OUTDIR)
	time ./$(NAME) $(SCENE) -samples:$(SAMPLES) > $(IMAGE)

# Build debug, then render (slow)
run-debug: debug | $(OUTDIR)
	time ./$(NAME) $(SCENE) -samples:$(SAMPLES) > $(IMAGE)

clean:
	rm -rf $(NAME) $(OUTDIR)