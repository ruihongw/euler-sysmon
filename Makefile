# euler-sysmon Makefile
# Build, install, test, and package automation
# Spec reference: packaging-spec.md section 4

NAME      = euler-sysmon
VERSION   = 1.0.0
PREFIX    ?= /usr
SYSCONFDIR ?= /etc
DESTDIR   ?=
LIBDIR    ?= $(PREFIX)/lib

# ============================================================================
# Default target
# ============================================================================

.PHONY: all install uninstall test lint dist rpm clean help

all: help

# ============================================================================
# Install target
# ============================================================================

install:
	@echo "Installing $(NAME) $(VERSION)..."
	install -Dm755 src/euler-sysmon.sh $(DESTDIR)$(PREFIX)/bin/euler-sysmon
	install -d $(DESTDIR)$(LIBDIR)/euler-sysmon
	install -Dm644 src/lib/utils.sh $(DESTDIR)$(LIBDIR)/euler-sysmon/utils.sh
	install -Dm644 src/lib/formatter.sh $(DESTDIR)$(LIBDIR)/euler-sysmon/formatter.sh
	install -Dm644 src/lib/sysinfo.sh $(DESTDIR)$(LIBDIR)/euler-sysmon/sysinfo.sh
	install -Dm644 src/lib/cpu.sh $(DESTDIR)$(LIBDIR)/euler-sysmon/cpu.sh
	install -Dm644 src/lib/memory.sh $(DESTDIR)$(LIBDIR)/euler-sysmon/memory.sh
	install -Dm644 src/lib/disk.sh $(DESTDIR)$(LIBDIR)/euler-sysmon/disk.sh
	install -Dm644 src/config/default.conf $(DESTDIR)$(SYSCONFDIR)/euler-sysmon/config
	install -Dm644 packaging/euler-sysmon.1 $(DESTDIR)$(PREFIX)/share/man/man1/euler-sysmon.1
	install -Dm644 LICENSE $(DESTDIR)$(PREFIX)/share/licenses/euler-sysmon/LICENSE
	install -Dm644 README.md $(DESTDIR)$(PREFIX)/share/doc/euler-sysmon/README.md
	@echo "$(NAME) $(VERSION) installed successfully."

# ============================================================================
# Uninstall target
# ============================================================================

uninstall:
	@echo "Uninstalling $(NAME)..."
	rm -f $(DESTDIR)$(PREFIX)/bin/euler-sysmon
	rm -rf $(DESTDIR)$(LIBDIR)/euler-sysmon
	rm -rf $(DESTDIR)$(SYSCONFDIR)/euler-sysmon
	rm -f $(DESTDIR)$(PREFIX)/share/man/man1/euler-sysmon.1
	rm -rf $(DESTDIR)$(PREFIX)/share/licenses/euler-sysmon
	rm -rf $(DESTDIR)$(PREFIX)/share/doc/euler-sysmon
	@echo "$(NAME) uninstalled."

# ============================================================================
# Test target
# ============================================================================

test:
	@echo "Running test suite..."
	@bash tests/run_all_tests.sh

# ============================================================================
# Lint target
# ============================================================================

lint:
	@echo "Running ShellCheck..."
	@shellcheck src/euler-sysmon.sh src/lib/*.sh
	@echo "All scripts passed ShellCheck."

# ============================================================================
# Distribution tarball
# ============================================================================

dist:
	@echo "Creating source tarball..."
	@mkdir -p dist/$(NAME)-$(VERSION)
	@cp -r src Makefile LICENSE README.md packaging dist/$(NAME)-$(VERSION)/
	@cd dist && tar czf $(NAME)-$(VERSION).tar.gz $(NAME)-$(VERSION)
	@rm -rf dist/$(NAME)-$(VERSION)
	@echo "Created dist/$(NAME)-$(VERSION).tar.gz"

# ============================================================================
# RPM build
# ============================================================================

rpm: dist
	@echo "Building RPM package..."
	@mkdir -p ~/rpmbuild/{SPECS,SOURCES,BUILD,RPMS,SRPMS}
	@cp dist/$(NAME)-$(VERSION).tar.gz ~/rpmbuild/SOURCES/
	@cp packaging/$(NAME).spec ~/rpmbuild/SPECS/
	@rpmbuild -ba ~/rpmbuild/SPECS/$(NAME).spec
	@echo "RPM build complete. Check ~/rpmbuild/RPMS/ for the package."

# ============================================================================
# Clean target
# ============================================================================

clean:
	@echo "Cleaning build artifacts..."
	@rm -rf dist/
	@echo "Clean complete."

# ============================================================================
# Help
# ============================================================================

help:
	@echo "euler-sysmon $(VERSION) - Build System"
	@echo ""
	@echo "Targets:"
	@echo "  install    Install euler-sysmon to the system"
	@echo "  uninstall  Remove euler-sysmon from the system"
	@echo "  test       Run the test suite"
	@echo "  lint       Run ShellCheck on all scripts"
	@echo "  dist       Create source tarball"
	@echo "  rpm        Build RPM package"
	@echo "  clean      Clean build artifacts"
	@echo "  help       Show this help message"
	@echo ""
	@echo "Variables:"
	@echo "  PREFIX     Installation prefix (default: /usr)"
	@echo "  DESTDIR    Staging directory for packaging"
	@echo "  SYSCONFDIR Configuration directory (default: /etc)"
