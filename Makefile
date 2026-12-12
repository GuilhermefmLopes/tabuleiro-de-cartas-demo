# Build wrapper — bakes in -vet (includes -vet-shadowing + unused-decl checks)
# so every build/run is vetted without remembering the flag.
#   make run    — compile and run from the repo root
#   make build  — compile only

run:
	odin run src/ -vet

build:
	odin build src/ -vet

.PHONY: run build
