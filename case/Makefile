# Build the printable files and pictures: make -j4
# Check them:                             make check
SCAD = p4-camera-case.scad
PARTS = shell base head_fixed head_tilt shoe_tilt mount_plate leg coupler foot fit_test
VIEWS = assembly assembly_leg assembly_tilt assembly_plate exploded

MAC_OPENSCAD = /Applications/OpenSCAD.app/Contents/MacOS/OpenSCAD
OPENSCAD ?= $(or $(shell command -v openscad),$(MAC_OPENSCAD))
export OPENSCAD
PYTHON ?= python3
RUN = $(OPENSCAD) --backend=manifold -D 'part="$*"'

CAM_assembly = 0,0,0,72,0,30,200
CAM_assembly_leg = 0,0,0,75,0,30,200
CAM_assembly_tilt = 0,0,0,78,0,50,200
CAM_assembly_plate = 0,0,0,65,0,215,200
CAM_exploded = 0,0,0,65,0,30,200

.PHONY: all check clean
all: $(PARTS:%=stl/%.stl) $(PARTS:%=3mf/%.3mf) $(VIEWS:%=images/%.png)

stl/%.stl: $(SCAD)
	@mkdir -p $(@D)
	$(RUN) --export-format binstl -o $@ $<

3mf/%.3mf: $(SCAD)
	@mkdir -p $(@D)
	$(RUN) -o $@ $<

images/%.png: $(SCAD)
	@mkdir -p $(@D)
	$(RUN) --render --imgsize=1000,800 --camera=$(CAM_$*) --viewall --autocenter \
	  --colorscheme=Tomorrow -o $@ $<

check:
	$(PYTHON) check.py

clean:
	$(RM) -r .build
