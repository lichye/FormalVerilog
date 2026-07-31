.PHONY: task-plru task-nru task-formal-hls proof proof-plru proof-nru \
	proof-formal-hls clean

task-plru:
	$(MAKE) -C benchmarks/2023FMCAD/dawg-cache-partitioning-plru task

task-nru:
	$(MAKE) -C benchmarks/2023FMCAD/dawg-cache-partitioning-nru task

task-formal-hls:
	$(MAKE) -C benchmarks/formal-hls task

proof: proof-plru proof-nru proof-formal-hls

proof-plru:
	$(MAKE) -C benchmarks/2023FMCAD/dawg-cache-partitioning-plru proof

proof-nru:
	$(MAKE) -C benchmarks/2023FMCAD/dawg-cache-partitioning-nru proof

proof-formal-hls:
	$(MAKE) -C benchmarks/formal-hls proof

clean:
	$(MAKE) -C benchmarks/2023FMCAD/dawg-cache-partitioning-plru clean
	$(MAKE) -C benchmarks/2023FMCAD/dawg-cache-partitioning-nru clean
	$(MAKE) -C benchmarks/formal-hls clean
