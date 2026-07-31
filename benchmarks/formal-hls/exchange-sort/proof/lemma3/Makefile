SBY ?= sby

.PHONY: proof clean

proof:
	$(SBY) -f suffix_lower_bound.sby
	$(SBY) -f prefix_to_suffix.sby
	$(SBY) -f sorted_prefix.sby
	$(SBY) -f child_completion.sby

clean:
	rm -rf suffix_lower_bound prefix_to_suffix sorted_prefix child_completion
