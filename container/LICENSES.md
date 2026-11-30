# Licences of the software in the container

The container image bundles third-party software, each under its own licence. **Because of the licences of FSL
and MSM, the container may be used for non-commercial research purposes only.** By using or passing on the
container, you accept the licence conditions of the included software, in particular those of FSL (see
`FSL_LICENCE.txt`), which apply to every recipient.

This file lists the main components, their licences, the files in this folder with the licence texts, and where
their source code is. `sources/` refers to the folder of source archives distributed with the container
(created with `collect_sources.sh`, listed in `sources/sources.tsv` with repository and revision).

| Component | Version | Licence | Licence text | Source code |
|---|---|---|---|---|
| FSL | 6.0.7.13 | FSL licence: non-commercial use only; passing on without financial return allowed with this licence and the source code | `FSL_LICENCE.txt` (in the image: `/opt/fsl/LICENCE.FSL`) | `sources/` (all FSL packages, except data packages whose content is in the image) |
| MSM (HCP version, replaces FSL's `msm`) | v3.0FSL | "may only be used or distributed for non-commercial, research purposes" | `MSM_README.md` (README of the repository, the release itself contains no licence notice) | `sources/MSM_HOCR-v3.0FSL.tar.gz` |
| FreeSurfer | 7.3.2 | FreeSurfer Software License Agreement (Part B applies to recipients), third-party licences of included components | `FreeSurfer/license.freesurfer_SLA.txt`, `FreeSurfer/license.*.txt` | https://github.com/freesurfer/freesurfer (tag `v7.3.2`) |
| AFNI | 26.1.02 | GNU GPL v2 or later (MCW-copyrighted part), other parts see copyright notice | `AFNI_README.copyright.txt` (includes GPL v2) | `sources/afni-AFNI_26.1.02.tar.gz`, `sources/nifti_clib-*.tar.gz`, `sources/gifti_clib-*.tar.gz` |
| Connectome Workbench | 2.0.0 | GNU GPL v2 or later | `ConnectomeWorkbench_README.txt` | `sources/workbench-v2.0.0.tar.gz` |
| SPM12 | r7771 | GNU GPL v2 or later | `common-licenses/GPL-2` | `sources/spm12-r7771.tar.gz` |
| CAT12 (standalone, with SPM12) | 12.8.2 (r2166) | GNU GPL v2 or later | `common-licenses/GPL-2` | `sources/cat12-12.8.2.tar.gz` |
| MATLAB Runtime | R2017b (v93) | MATLAB Runtime License | `MATLAB_Runtime_license.txt` | not applicable (proprietary, unmodified) |
| ANTs | 2.5.3 | Apache License 2.0 | `ANTs_COPYING.txt` | https://github.com/ANTsX/ANTs (tag `v2.5.3`) |
| LAYNII | 2.7.0 | BSD 3-Clause | `LAYNII_LICENSE.txt` | https://github.com/layerfMRI/LAYNII (tag `v2.7.0`) |
| ciftify | 2.3.3 | MIT | `ciftify_LICENSE.txt` | https://github.com/edickie/ciftify (tag `2.3.3`) |
| jq | 1.7.1 | MIT (and others, see file) | `jq_COPYING.txt` | https://github.com/jqlang/jq (tag `jq-1.7.1`) |
| conda packages (base environment with ciftify, FSL environment, analysis environment `/opt/envs/analysis`) | see lists | see column `license` of the lists | `packages_conda_base.tsv`, `packages_conda_fsl.tsv`, `packages_conda_analysis.tsv`; texts in the package files (column `url`, folder `info/licenses`) | conda-forge feedstocks (https://github.com/conda-forge/<package>-feedstock), FSL channel: `sources/` |
| Ubuntu 22.04 packages | see list | see each package's copyright file | `packages_ubuntu.tsv`; texts in the image at `/usr/share/doc/<package>/copyright`, common licences in `common-licenses/` | Ubuntu snapshot archive of 2026-05-09 (https://snapshot.ubuntu.com/ubuntu/20260509T000000Z/, `apt-get source <package>`) |

Notes:

- No FreeSurfer licence key is included; a key (free, from the FreeSurfer website) must be provided as
  `~/license.txt`.
- Packages without a licence in the conda package lists: the packages of the FSL channel (URL containing
  `fslconda`) are under the FSL licence, except third-party packages distributed through it with their own licence,
  included in their source archives in `sources/` (`ciftilib`, `nidmresults`, `nidmresults-fsl`, `openslide-python`,
  `hlsvdpropy`, `fsl-fabber_core`, `fsl-fabber_models_*`, `fsl-oxford_asl`, `fsl-verbena`, `fsl-asl_mfree`); the `libopenvino*` and `tbb-devel` packages (conda-forge) are under the Apache License 2.0.
- The source revisions of eleven FSL packages built from a branch instead of a fixed version (noted in
  `sources/sources.tsv`) were determined as the last commit of that branch before the package was built.
- The definition files of the container (`pfc-layer-wm-replication.def`, `pfc-layer-wm-replication_analysis-env.def`)
  document how each component was obtained.
