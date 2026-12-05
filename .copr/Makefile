# Used by Fedora COPR (build source type "SCM", method "make_srpm").
# COPR calls:  make -f .copr/Makefile srpm outdir=<dir>
outdir ?= dist

.PHONY: srpm
srpm:
	command -v git >/dev/null && command -v rpmbuild >/dev/null || dnf install -y git-core rpm-build
	packaging/build-srpm.sh "$(outdir)"
