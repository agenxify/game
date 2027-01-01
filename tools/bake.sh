#!/bin/sh
set -eu
mkdir -p terrain
bin=$(mktemp)
trap 'rm -f "$bin"' EXIT
c++ -std=c++17 -O3 -ffast-math -fopenmp tools/surfaces.cpp -o "$bin"
OMP_NUM_THREADS=3 "$bin"
