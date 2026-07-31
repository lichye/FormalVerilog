.PHONY: proof property clean lemma0

proof: lemma0 property

lemma0:
	$(MAKE) -C lemma0 proof

property: lemma0
	$(MAKE) -C property proof

clean:
	$(MAKE) -C lemma0 clean
	$(MAKE) -C property clean
