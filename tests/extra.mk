# Tests beyond `make test`. Run with:
#   make -f Makefile -f tests/extra.mk test-extra
.PHONY: test-extra

test-extra: $(CLI_BIN) protocol/udev_rule.h
	@d=$$(mktemp -d) && trap 'rm -rf "$$d"' EXIT && \
	  $(CC) $(CFLAGS) -o $$d/registry tests/test_registry.c devices/registry.c && $$d/registry && \
	  if pkg-config --exists glib-2.0; then \
	    $(CC) $(CFLAGS) $$(pkg-config --cflags glib-2.0) -o $$d/gui tests/test_gui_util.c gui/jsonutil.c gui/keymap.c $$(pkg-config --libs glib-2.0) && $$d/gui; \
	  else echo "glib not found, skipping GUI helper tests"; fi
	sh tests/test_cli.sh ./$(CLI_BIN)
