SBY ?= sby

.PHONY: proof clean

proof:
	$(SBY) -f child_structure.sby
	$(SBY) -f parent_structure.sby

clean:
	rm -rf child_structure parent_structure
