OPENSCAD ?= openscad
SCAD := cray_ymp.scad
SCALE ?= 1.0
SCAD_FLAGS := -D 'scale=$(SCALE)'

.PHONY: all body roof base_plate ios2 ios2_body ios2_roof \
        view-assembly view-layout view-exploded view-cutaway clean

all: body roof base_plate ios2 ios2_body ios2_roof

body: $(SCAD)
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="body"' -o cray_ymp_body.stl $(SCAD)

roof: $(SCAD)
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="roof"' -o cray_ymp_roof.stl $(SCAD)

base_plate: $(SCAD)
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="base_plate"' -o cray_ymp_base_plate.stl $(SCAD)

ios2: $(SCAD)
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="ios2"' -o cray_ymp_ios2.stl $(SCAD)

ios2_body: $(SCAD)
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="ios2_body"' -o cray_ymp_ios2_body.stl $(SCAD)

ios2_roof: $(SCAD)
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="ios2_roof"' -o cray_ymp_ios2_roof.stl $(SCAD)

view-assembly:
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="assembly"' -D 'show_pi_ghost=true' $(SCAD)

view-layout:
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="layout"' $(SCAD)

view-exploded:
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="exploded"' -D 'show_pi_ghost=true' $(SCAD)

view-cutaway:
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="cutaway"' $(SCAD)

clean:
	rm -f cray_ymp_*.stl
