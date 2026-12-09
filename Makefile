TOOLS := $(shell awk 'NF {print $$1}' .tool-versions)

.PHONY: tools tools-check

tools:
	@./scripts/tools.sh

tools-check:
	@for t in $(TOOLS); do printf '%-10s ' "$$t"; command -v "$$t" || echo MISSING; done
	@asdf current
