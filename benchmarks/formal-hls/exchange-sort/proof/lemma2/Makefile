SBY ?= sby

.PHONY: proof clean

proof:
	$(SBY) -f scanned_minimum.sby
	$(SBY) -f unscanned_lower_bound.sby
	$(SBY) -f prefix_frame.sby

clean:
	rm -rf scanned_minimum unscanned_lower_bound prefix_frame
