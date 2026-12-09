# Resolve the repo through symlinks, so ~/Makefile works from any directory
FLAKE_DIR := $(patsubst %/,%,$(dir $(realpath $(lastword $(MAKEFILE_LIST)))))

# Define the function:
# $(1) = host
# $(2) = commit message (if provided)
# $(3) = local flag (if "true", skips commit)
define rebuild_and_commit
	sudo nixos-rebuild switch --flake "$(FLAKE_DIR)#$(1)"
	@if [ "$(3)" != "true" ]; then \
		git -C "$(FLAKE_DIR)" add -A && \
		git -C "$(FLAKE_DIR)" commit -m "$(if $(2),$(2),nixos-rebuild: updated $(1))"; \
	else \
		echo "Skipping git commit (local=true)."; \
	fi
endef

HOSTS := lenny holly

# Allow passing a message via 'msg' and skipping via 'local=true'
# Example: make lenny msg="update flake" local=true
$(HOSTS):
	@$(call rebuild_and_commit,$@,$(msg),$(local))

.PHONY: $(HOSTS)

.PHONY: update
update:
	nix flake update --flake "$(FLAKE_DIR)"

.PHONY: clean
clean:
	nix-collect-garbage -d
