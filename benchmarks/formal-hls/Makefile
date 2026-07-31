CASES := array-madd reverse-symbols create-multiples-of-two \
	binarysearch-iter bubble-sort exchange-sort

.PHONY: proof task clean $(CASES)

proof: $(CASES)

$(CASES):
	$(MAKE) -C $@ proof

task:
	@for case in $(CASES); do $(MAKE) -C $$case task || exit $$?; done

clean:
	@for case in $(CASES); do $(MAKE) -C $$case clean; done
