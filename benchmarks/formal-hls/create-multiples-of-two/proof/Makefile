.PHONY: proof property clean lemma0 lemma1 lemma2

proof: lemma0 lemma1 lemma2 property

lemma0:
	$(MAKE) -C lemma0 proof

lemma1: lemma0
	$(MAKE) -C lemma1 proof

lemma2: lemma1
	$(MAKE) -C lemma2 proof

property: lemma2
	$(MAKE) -C property proof

clean:
	$(MAKE) -C lemma0 clean
	$(MAKE) -C lemma1 clean
	$(MAKE) -C lemma2 clean
	$(MAKE) -C property clean
