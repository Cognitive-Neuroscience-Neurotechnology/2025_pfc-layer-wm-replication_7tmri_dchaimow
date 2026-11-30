#!/bin/bash
# Checks the analysis environment in the container (run by %test of pfc-layer-wm-replication_analysis-env.def):
# all conda and pip packages at the pinned versions, main packages importable
set -euo pipefail
env_dir=/opt/envs/analysis
source /opt/conda/etc/profile.d/conda.sh
conda activate ${env_dir}
test "$(python -c 'import sys; print(sys.prefix)')" = "${env_dir}"
diff <(grep '^https' /opt/container/analysis_env_conda_explicit.txt | sort) \
     <(conda list -p ${env_dir} --explicit --md5 | grep '^https' | sort) \
    || { echo "conda packages differ from analysis_env_conda_explicit.txt"; exit 1; }
# package names normalized (pip freeze writes e.g. SQLAlchemy, lazy_loader)
missing_pip=$(comm -23 <(tr 'A-Z_' 'a-z-' < /opt/container/analysis_env_pip_pins.txt | sort) \
                       <(python -m pip freeze --all 2>/dev/null | tr 'A-Z_' 'a-z-' | sort))
test -z "${missing_pip}" || { echo "pip packages missing or differing: ${missing_pip}"; exit 1; }
python -c "import numpy, scipy, pandas, nibabel, nilearn, matplotlib, seaborn, statsmodels, pingouin, sklearn, numba, cv2, nipype"
echo "analysis environment tests passed"
