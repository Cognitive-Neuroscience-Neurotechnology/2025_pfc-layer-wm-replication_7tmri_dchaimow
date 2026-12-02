# Container for the analysis pipeline

`pfc-layer-wm-replication.def` defines an Apptainer container with only the software used by the pipeline
(steps 00–23), with all versions pinned. It replaces the general-purpose `gfae` containers, whose unpinned recipe
no longer produces a working ciftify: later `pip` installs (e.g. pydeface 2.1.0, which requires
nibabel ≥ 5.3) upgrade nibabel beyond the 3.2.2 required by ciftify 2.3.3.

## Software versions

Steps 00–02 (anatomy) use the versions of the `gfae_20240902T132553Z` container, steps 03–23 those of the
`gfae_20260509T025235Z` container (with which the functional analyses were run); both containers have identical
versions of most packages.

| Software | Used in steps | Version | Source |
|---|---|---|---|
| Ubuntu | all | 22.04 | `ubuntu:jammy-20260410` (by digest), apt packages from the Ubuntu snapshot archive of 2026-05-09 |
| conda base environment (ciftify) | 00, 02 | python 3.11.9, nibabel 3.2.2, … | Miniforge 24.3.0-0, all packages pinned to the base environment of `gfae_20240902` (`base_env_*_pins.txt`) |
| ciftify | 00, 02 | 2.3.3 | PyPI |
| MSM (HCP) | 02 | v3.0FSL | `msm_ubuntu_v3` release binary (replaces FSL's `msm`) |
| FreeSurfer | 01, 02, 04, 11, 12 | 7.3.2 | release package |
| Connectome Workbench | 00, 02, 07–10, 20 | 2.0.0 | HCP release zip |
| FSL (incl. fsleyes 1.12.4) | 00, 03, 10–12 | 6.0.7.13 | `fslinstaller.py -V 6.0.7.13` |
| AFNI | 03, 06, 11 | 26.1.02 | built from the source tag (command line programs only) |
| ANTs | 04, 11, 12 | 2.5.3 | release zip |
| LAYNII | 03 | 2.7.0 | release zip |
| MATLAB Runtime, SPM12 with CAT12 | 01, 03 | R2017b (v93), CAT12.8.2 r2166 | MathWorks installer, CAT12 standalone release |
| GNU parallel, bc, tcsh, jq | 03, 06 | 20210822, 1.07.1, 6.21.00, 1.7.1 | apt snapshot, jq release binary |

Two components differ from what the respective `gfae` container used:
- Connectome Workbench is 2.0.0 for all steps (steps 07–10 and 20 were run with 2.1.0), and it is the HCP's own
  build instead of the NeuroDebian package.
- AFNI is compiled from source instead of AFNI's precompiled binaries of the same version.

## Python environment of the analysis steps

The conda environment of the analysis steps (`../environment.yml`, python 3.13.3) is added in a second build
(`pfc-layer-wm-replication_analysis-env.def`) on top of the image built from `pfc-layer-wm-replication.def`, so that
all other software stays byte-identical to the image with which the results were produced. It is created at
`/opt/envs/analysis` from the exact package list of the environment that was used:
`analysis_env_conda_explicit.txt` (download URLs and md5 checksums of the conda packages, installed without
dependency solving) and `analysis_env_pip_pins.txt` (pip packages, installed without dependencies). The `%test`
section checks the environment against both lists.

The environment that was used had been moved after its creation, so that some of its files referred to its
previous location; copying it into the container was therefore not an option. The newly created environment
contains the identical package files, with paths referring to `/opt/envs/analysis`.

A conda-pack archive of the environment in the container, `pfc-layer-wm-replication_analysis-env.tar.gz`, is
distributed with the container (https://doi.org/10.5281/zenodo.24755840), for a writable copy of the environment outside the container (see the main
README, "Extending the conda environment"). It was created with

```bash
apptainer exec <container_image> <conda-pack> -p /opt/envs/analysis -o pfc-layer-wm-replication_analysis-env.tar.gz --arcroot ""
```

with `conda-pack` installed in a separate environment.

## Building (tailored to nyx, the HPC cluster of the MPI for Biological Cybernetics)

`build.sh` is tailored to nyx: it builds without root access (`--fakeroot`) and puts the temporary files and the
cache of the build into `~/ptmp/tmp`, a writable location with enough space. On other systems, these settings may
need to be adapted (or the image built with `apptainer build` directly).

From the directory containing the files of the respective definition file:

```bash
./build.sh pfc-layer-wm-replication.def               # base image, includes the pin files from this directory
./build.sh pfc-layer-wm-replication_analysis-env.def  # needs the base image and the analysis_env_* files
```

`build.sh` names the image `<definition file name>_<build time>_md5<checksum>.sif`. The base image file name in
`pfc-layer-wm-replication_analysis-env.def` (`From:`) must be adapted after rebuilding the base image.

The `%test` sections of the definition files check the versions of the main software, that all programs used by the
pipeline are available, and the packages of the analysis environment. `build.sh` runs them on the finished image
(`apptainer test <image>`), as tests run during a `--fakeroot` build can fail where the image works.

## Files

- `pfc-layer-wm-replication.def`: the container definition (all software except the analysis environment)
- `pfc-layer-wm-replication_analysis-env.def`: adds the analysis environment to the base image
- `base_env_conda_pins.txt`, `base_env_pip_pins.txt`: pinned packages of the conda base environment, taken from
  the base environment of the `gfae_20240902` container (the dependency closure of ciftify and conda)
- `analysis_env_conda_explicit.txt`, `analysis_env_pip_pins.txt`: packages of the analysis environment
- `test_analysis_env.sh`: checks the analysis environment in the container (run by `%test`)
- `LICENSES.md`: licences of the software in the container (main components, licence texts, source code)
- `sources.tsv`: source repositories and revisions of FSL (all packages of FSL's conda channel in the image) and of
  the GPL components AFNI, Connectome Workbench, SPM12 and CAT12
- `collect_sources.sh <output_dir>`: downloads the source archives listed in `sources.tsv` (for the deposit)
- `collect_licenses.sh <image> <sources_dir> <output_dir>`: collects the licence texts and lists the licences of all
  conda and Ubuntu packages in the image (for the deposit)
- `build.sh`: builds and names the image
