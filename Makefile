TOOLS := $(shell awk 'NF {print $$1}' .tool-versions)
CLUSTER ?= platform
KIND_CONFIG := clusters/kind/$(CLUSTER).yaml

.PHONY: tools tools-check hooks hooks-run kind-up kind-down kind-nodes kind-list

tools:
	@./scripts/tools.sh

tools-check:
	@for t in $(TOOLS); do printf '%-10s ' "$$t"; command -v "$$t" || echo MISSING; done
	@printf '%-10s ' awscli; aws --version 2>/dev/null || echo MISSING
	@asdf current

hooks:
	@pre-commit install

hooks-run:
	@pre-commit run --all-files

kind-up:
	@test -f $(KIND_CONFIG) || { echo "missing $(KIND_CONFIG)"; exit 1; }
	kind create cluster --config $(KIND_CONFIG)

kind-down:
	kind delete cluster --name $(CLUSTER)

kind-nodes:
	kubectl --context kind-$(CLUSTER) get nodes -o wide --show-labels

kind-list:
	kind get clusters
