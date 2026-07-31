.PHONY: all clean

all:
	sby -f pipeline_alignment.sby
	sby -f running_maximum.sby
	sby -f old_suffix_frame.sby
	sby -f old_suffix_sorted.sby

clean:
	rm -rf pipeline_alignment running_maximum old_suffix_frame old_suffix_sorted
