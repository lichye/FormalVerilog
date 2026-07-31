.PHONY: all clean

all:
	sby -f completed_pass_maximum.sby
	sby -f fresh_read_partition.sby
	sby -f active_prefix_bound.sby

clean:
	rm -rf completed_pass_maximum fresh_read_partition active_prefix_bound
