.PHONY: proof property clean lemma0 lemma1 lemma2 lemma3 lemma4

proof: lemma0 lemma1 lemma2 lemma3 lemma4 property

lemma0:
	$(MAKE) -C lemma0 proof

lemma1: lemma0
	$(MAKE) -C lemma1 proof

lemma2: lemma1
	$(MAKE) -C lemma2 proof

lemma3: lemma2
	$(MAKE) -C lemma3 proof

lemma4: lemma3
	$(MAKE) -C lemma4 proof

property: lemma4
	$(MAKE) -C property proof

clean:
	$(MAKE) -C lemma0 clean
	$(MAKE) -C lemma1 clean
	$(MAKE) -C lemma2 clean
	$(MAKE) -C lemma3 clean
	$(MAKE) -C lemma4 clean
	$(MAKE) -C property clean
