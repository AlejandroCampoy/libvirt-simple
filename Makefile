# libvirt-simple: install/uninstall the vm-* scripts into a bin directory.
# Scripts are symlinked, so edits in this repo take effect immediately.
#
# Usage:
#   make            # same as 'make install'
#   make install    # symlink vm-* into BIN_DIR (default: ~/.local/bin)
#   make uninstall  # remove the symlinks
#   make install BIN_DIR=/some/other/bin

BIN_DIR ?= $(HOME)/.local/bin
SCRIPTS := vm-create vm-destroy vm-list vm-ssh vm-start vm-stop

.PHONY: all install uninstall

all: install

install:
	mkdir -p "$(BIN_DIR)"
	@for s in $(SCRIPTS); do \
		ln -sf "$(CURDIR)/$$s" "$(BIN_DIR)/$$s"; \
		echo "installed: $(BIN_DIR)/$$s -> $(CURDIR)/$$s"; \
	done

uninstall:
	@for s in $(SCRIPTS); do \
		if [ -L "$(BIN_DIR)/$$s" ]; then \
			rm -f "$(BIN_DIR)/$$s"; \
			echo "removed: $(BIN_DIR)/$$s"; \
		else \
			echo "skipped: $(BIN_DIR)/$$s (not a symlink)"; \
		fi; \
	done
