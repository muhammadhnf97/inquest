#!/usr/bin/env bash
# Regenerate testdata/ fixtures for manual inquest runs.
# Covers every pipeline case: guilty, acquitted, never-accused.
set -euo pipefail
cd "$(dirname "$0")/.."

rm -rf testdata
mkdir -p \
  testdata/guilty/node_modules \
  testdata/innocent/node_modules \
  testdata/nested/node_modules/node_modules \
  testdata/git/.git/node_modules \
  testdata/go-project/vendor \
  testdata/go-project-innocent/vendor \
  testdata/rust-project/target \
  testdata/next/.next \
  testdata/uv-project/.venv \
  testdata/symlink-node-modules

manifest='{"name": "fixture", "private": true}'

# --- guilty cases: artifact dir + manifest in parent ---
echo "$manifest" > testdata/guilty/package.json
echo 'console.log("never reached");' > testdata/guilty/node_modules/pkg.js

echo "$manifest" > testdata/nested/package.json
echo 'nested junk' > testdata/nested/node_modules/node_modules/inner.js

echo "$manifest" > testdata/next/package.json
echo '{}' > testdata/next/.next/build-manifest.json

echo 'module example.com/fixture

go 1.25' > testdata/go-project/go.mod
echo 'package main' > testdata/go-project/vendor/main.go

echo '[package]
name = "fixture"
version = "0.1.0"' > testdata/rust-project/Cargo.toml
echo 'fn main() {}' > testdata/rust-project/target/main.rs

# uv-managed venv: pyproject.toml is the evidence, no requirements.txt
printf '[project]\nname = "fixture"\nversion = "0.1.0"\n' > testdata/uv-project/pyproject.toml
echo 'print("hi")' > testdata/uv-project/.venv/main.py

# --- acquitted cases: artifact dir, no manifest ---
# (innocent/node_modules and go-project-innocent/vendor intentionally bare)

# --- never accused ---
mkdir -p testdata/file-suspect
echo 'not a dir — regular file named like an artifact' > testdata/file-suspect/node_modules
echo "$manifest" > testdata/file-suspect/package.json

echo "$manifest" > testdata/git/.git/package.json
echo 'git internals' > testdata/git/.git/node_modules/objects

echo "$manifest" > testdata/symlink-node-modules/package.json
ln -s ../guilty/node_modules testdata/symlink-node-modules/node_modules

echo "testdata regenerated"
find testdata | sort
