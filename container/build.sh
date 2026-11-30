#!/bin/bash
# Helper script for building the container, tailored to nyx (the HPC cluster of the MPI for Biological Cybernetics):
# builds without root access (--fakeroot) and uses ~/ptmp/tmp, a writable location with enough space, for the
# temporary files and the cache of the build. Adapt these settings for other systems.
#
# Usage: build.sh <definition file> [<image name without .sif>]
shopt -s extglob

export APPTAINER_TMPDIR=~/ptmp/tmp
export APPTAINER_CACHEDIR=~/ptmp/tmp
export APPTAINER_BINDPATH=

deffile=${1}
container_fname=${2-$(basename $deffile .def)}.sif

# Build the container; the %test section is run afterwards on the finished image, as tests run during a
# --fakeroot build can fail where the image works (e.g. importing cv2 of the analysis environment)
set -e
apptainer build --fakeroot --notest $container_fname $deffile
apptainer test $container_fname

# Name the container with the build date and md5 checksum
md5=$(md5sum $container_fname | cut -d' ' -f1)
build_date=$(date -u +"%Y%m%dT%H%M%SZ")
mv ${container_fname} ${container_fname%.sif}_${build_date}_md5${md5}.sif
