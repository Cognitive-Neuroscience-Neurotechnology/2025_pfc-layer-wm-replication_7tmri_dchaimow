#!/bin/bash
# Collects the licence texts of the software in the container and lists the licences of all conda and Ubuntu
# packages, for the deposit of the container (see LICENSES.md, which is copied along).
#
# Usage: collect_licenses.sh <container_image> <sources_dir> <output_dir>
#   <sources_dir>: output of collect_sources.sh (for the AFNI copyright notice)
set -euo pipefail

image=${1:?usage: collect_licenses.sh <container_image> <sources_dir> <output_dir>}
sources_dir=$(realpath "${2:?}")
out_dir=${3:?}
script_dir="$(dirname "$(realpath "$0")")"
mkdir -p "${out_dir}"
out_dir=$(realpath "${out_dir}")

# licence texts included in the image
apptainer exec -B "${out_dir}" "${image}" bash -c "
    set -e
    cd '${out_dir}'
    cp /opt/fsl/LICENCE.FSL FSL_LICENCE.txt
    mkdir -p FreeSurfer && cp /usr/local/freesurfer/7.3.2/docs/license.*.txt FreeSurfer/
    cp /opt/workbench/README.txt ConnectomeWorkbench_README.txt
    cp /opt/laynii/LICENSE LAYNII_LICENSE.txt
    cp /opt/mcr/v93/MCR_license.txt MATLAB_Runtime_license.txt
    cp /opt/conda/lib/python3.11/site-packages/ciftify-2.3.3.dist-info/LICENSE ciftify_LICENSE.txt
    mkdir -p common-licenses && cp /usr/share/common-licenses/{GPL-2,GPL-3,LGPL-2.1,LGPL-3,Apache-2.0,BSD} common-licenses/
"

# licence texts not included in the image (from the exact versions used)
curl -fsSL -o "${out_dir}/ANTs_COPYING.txt" https://raw.githubusercontent.com/ANTsX/ANTs/v2.5.3/COPYING.txt
curl -fsSL -o "${out_dir}/jq_COPYING.txt" https://raw.githubusercontent.com/jqlang/jq/jq-1.7.1/COPYING
tar -xzOf "${sources_dir}/afni-AFNI_26.1.02.tar.gz" afni-AFNI_26.1.02/doc/README/README.copyright \
    > "${out_dir}/AFNI_README.copyright.txt"
# (the source of the release v3.0FSL contains no licence notice; it is in the README of the master branch)
curl -fsSL -o "${out_dir}/MSM_README.md" \
    https://raw.githubusercontent.com/ecr05/MSM_HOCR/c9d899676c3fc15b55ff2863765951533e35ad8d/README.md

# licences of all conda packages (base environment with ciftify, FSL, analysis environment) and Ubuntu packages
apptainer exec -B "${out_dir}" "${image}" /opt/conda/bin/python -I -c "
import glob, json, os
for env, name in [('/opt/conda', 'conda_base'), ('/opt/fsl', 'conda_fsl'), ('/opt/envs/analysis', 'conda_analysis')]:
    rows = []
    for f in sorted(glob.glob(os.path.join(env, 'conda-meta', '*.json'))):
        d = json.load(open(f))
        rows.append('\t'.join(str(d.get(k) or '') for k in ('name', 'version', 'build', 'license', 'url')))
    with open(os.path.join('${out_dir}', 'packages_' + name + '.tsv'), 'w') as out:
        out.write('name\tversion\tbuild\tlicense\turl\n' + '\n'.join(rows) + '\n')
"
apptainer exec -B "${out_dir}" "${image}" bash -c "
    { printf 'package\tversion\tsource_package\tcopyright_file_in_image\n'
      dpkg-query -W -f '\${Package}\t\${Version}\t\${source:Package}\t/usr/share/doc/\${Package}/copyright\n'
    } > '${out_dir}/packages_ubuntu.tsv'
"

cp "${script_dir}/LICENSES.md" "${out_dir}/"
echo "licence files in ${out_dir}:"
ls "${out_dir}"
