OPENSCAD ?= openscad
SCAD := cray_ymp.scad
NAMEPLATE_SCAD := cray_zmp3_nameplate.scad
SCALE ?= 1.0
SCAD_FLAGS := -D 'scale=$(SCALE)'

.PHONY: all body roof base_plate ios2 ios2_body ios2_roof nameplate \
        view-assembly view-layout view-exploded view-cutaway view-nameplate clean

all: body roof base_plate ios2 ios2_body ios2_roof nameplate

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

nameplate: $(NAMEPLATE_SCAD)
	$(OPENSCAD) $(SCAD_FLAGS) -o cray_zmp3_nameplate.stl $(NAMEPLATE_SCAD)

view-assembly:
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="assembly"' -D 'show_pi_ghost=true' $(SCAD)

view-layout:
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="layout"' $(SCAD)

view-exploded:
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="exploded"' -D 'show_pi_ghost=true' $(SCAD)

view-cutaway:
	$(OPENSCAD) $(SCAD_FLAGS) -D 'part="cutaway"' $(SCAD)

view-nameplate:
	$(OPENSCAD) $(SCAD_FLAGS) $(NAMEPLATE_SCAD)

clean:
	rm -f cray_ymp_*.stl cray_zmp3_nameplate.stl
