.PHONY: proof property clean lemma0 lemma1 lemma2 lemma3 lemma4 lemma5

proof: lemma0 lemma1 lemma2 lemma3 lemma4 lemma5 property

lemma0:
	$(MAKE) -C lemma0

lemma1: lemma0
	$(MAKE) -C lemma1

lemma2: lemma1
	$(MAKE) -C lemma2

lemma3: lemma2
	$(MAKE) -C lemma3

lemma4: lemma3
	$(MAKE) -C lemma4

lemma5: lemma4
	$(MAKE) -C lemma5

property: lemma5
	$(MAKE) -C property

clean:
	@for directory in lemma0 lemma1 lemma2 lemma3 lemma4 lemma5 property; do \
		$(MAKE) -C $$directory clean; \
	done
