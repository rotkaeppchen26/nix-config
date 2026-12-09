# Define the function:
# $(1) = host
# $(2) = commit message (if provided, commit after the rebuild)
define rebuild_and_commit
	sudo nixos-rebuild switch --flake ./#$(1)
	@if [ -n "$(2)" ]; then \
		git add . && \
		git commit -m "$(2)"; \
	else \
		echo "Skipping git commit (no msg)."; \
	fi
endef

HOSTS := lenny holly

# Build only by default; pass 'msg' to commit
# Example: make lenny msg="update flake"
$(HOSTS):
	@$(call rebuild_and_commit,$@,$(msg))

.PHONY: $(HOSTS)

.PHONY: update
update:
	nix flake update

.PHONY: clean
clean:
	nix-collect-garbage -d
