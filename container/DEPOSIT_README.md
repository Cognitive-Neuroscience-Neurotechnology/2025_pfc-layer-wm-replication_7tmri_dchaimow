# Software container for "Re-evaluating Laminar Specificity of Working Memory in Human Prefrontal Cortex"

This record contains the Apptainer (Singularity) container image with all software used for the analyses of

> Denis Chaimow, Jonas Karolis Degutis, Daniel Haenelt, Robert Trampel, Nikolaus Weiskopf, Romy Lorenz ([YEAR]). Re-evaluating Laminar Specificity of Working Memory in Human Prefrontal Cortex. *Imaging Neuroscience*. https://doi.org/[PAPER DOI]

a replication (7T VASO) of

> Finn, E. S., Huber, L., Jangraw, D. C., Molfese, P. J., & Bandettini, P. A. (2019). Layer-dependent activity in human prefrontal cortex during working memory. *Nature Neuroscience*, 22(10), 1687–1695. https://doi.org/10.1038/s41593-019-0487-z

together with the source code and licence texts of the included software.

- Analysis code: https://github.com/Cognitive-Neuroscience-Neurotechnology/2025_pfc-layer-wm-replication_7tmri_dchaimow (archived version: https://doi.org/10.5281/zenodo.24756112)
- Data (BIDS): OpenNeuro ds009142, https://openneuro.org/datasets/ds009142, https://doi.org/10.18112/openneuro.ds009142.v1.0.0

**Licence: the container bundles third-party software under various licences. Because of the licences of FSL and
MSM, it may be used for non-commercial research purposes only.** See `LICENSES.md` before use.

## Files

| File | Content |
|---|---|
| `pfc-layer-wm-replication_analysis-env_20261128T153546Z_md5fab0cbdce347b49e51107cd30eeff303.sif` | container image (15.4 GB) |
| `pfc-layer-wm-replication_analysis-env.tar.gz` | conda-pack archive of the Python environment of the analysis steps (identical to the one in the image), for a writable copy outside the container |
| `LICENSES.md` | licences of the included software: main components, licence texts, source code |
| `pfc-layer-wm-replication_LICENSES.zip` | licence texts and the licences of all conda and Ubuntu packages in the image (see `LICENSES.md`) |
| `pfc-layer-wm-replication_sources.tar` | source code archives of FSL and of the GPL components (AFNI, Connectome Workbench, SPM12, CAT12), with `sources.tsv` (repositories and revisions) and `SHA256SUMS` |
| `SHA256SUMS` | checksums of the files above |

## Contents of the image

Ubuntu 22.04 with, among others:

| Software | Version |
|---|---|
| FSL | 6.0.7.13 |
| FreeSurfer | 7.3.2 (no licence key included) |
| AFNI | 26.1.02 |
| ANTs | 2.5.3 |
| Connectome Workbench | 2.0.0 |
| ciftify (conda base environment, nibabel 3.2.2) | 2.3.3 |
| MSM (HCP version) | v3.0FSL |
| LAYNII | 2.7.0 |
| SPM12 with CAT12 (standalone), MATLAB Runtime | r7771, CAT12.8.2 r2166, R2017b (v93) |
| Python environment of the analysis steps (`/opt/envs/analysis`) | python 3.13.3, see `environment.yml` of the code repository |

All versions are pinned. The image is built in two steps from the definition files in the folder `container/` of
the code repository (`pfc-layer-wm-replication.def`, then `pfc-layer-wm-replication_analysis-env.def`, which adds the
Python environment); see `container/README.md` there. The definition file of the second step is also stored in
the image (`apptainer inspect --deffile <image>`). The `%test` section checks the versions of the main software and
the packages of the Python environment:

```bash
apptainer test pfc-layer-wm-replication_analysis-env_20261128T153546Z_md5fab0cbdce347b49e51107cd30eeff303.sif
```

## Usage

The analysis pipeline of the code repository runs all steps in this container (see the README of the code
repository). In short:

1. Download the image (and check it against `SHA256SUMS`), the data set from OpenNeuro, and the code
   (`git clone --recursive …`).
2. In `pipeline.sh`, set `APPTAINER_IMAGE` to the image, `STUDY_DATA_DIR` to the data set and, if needed,
   `APPTAINER_BINDPATH` so that the data set is accessible in the container. `CONDA_ENV` defaults to the
   environment in the image (`/opt/envs/analysis`).
3. FreeSurfer needs a licence key (free, from the FreeSurfer website) at `~/license.txt`.
4. Run `pipeline.sh`.

Single commands can be run with e.g. `apptainer exec <image> recon-all --version`; the Python environment is
activated with `source /opt/conda/etc/profile.d/conda.sh && conda activate /opt/envs/analysis`.

### Extending the Python environment

The environment in the image is read-only. To try out changes that need additional packages, extract
`pfc-layer-wm-replication_analysis-env.tar.gz` to a writable location, fix its paths inside the container, and point
`CONDA_ENV` in `pipeline.sh` to it:

```bash
mkdir -p <env_dir> && tar -xzf pfc-layer-wm-replication_analysis-env.tar.gz -C <env_dir>
apptainer exec <image> <env_dir>/bin/python <env_dir>/bin/conda-unpack
apptainer exec <image> bash -c "source /opt/conda/etc/profile.d/conda.sh && conda install -p <env_dir> <package>"
```
