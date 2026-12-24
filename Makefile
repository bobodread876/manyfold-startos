ARCHES := x86 arm
# overrides to s9pk.mk must precede the include statement
include node_modules/@start9labs/start-sdk/s9pk.mk

# The admin script runs as a non-root account on a new library. Check before packing.
.PHONY: verify-inputs
ingredients: verify-inputs
verify-inputs:
	python3 -IB repair-spec/materialize.py --prepare
	python3 -IB repair-spec/check-assets.py
