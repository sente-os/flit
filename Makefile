OPAM := opam exec --switch=flit --

.PHONY: setup build test lint

setup:
	@opam switch list --short | grep -qx flit || opam switch create flit --empty -y
	opam repo add open-opam https://github.com/open-opam/opam-repository.git --switch=flit --rank=1
	opam install . --switch=flit --deps-only --with-test --with-dev-setup -y

build:
	$(OPAM) dune build @all

test:
	$(OPAM) dune test --force

lint:
	$(OPAM) dune build @all
	$(OPAM) dune build --profile release @all
	$(OPAM) dune build @fmt
	$(OPAM) litany check
