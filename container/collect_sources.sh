#!/bin/bash
# Downloads the source code of the software in the container, as listed in sources.tsv, to <output_dir>
# (one archive per repository and revision, plus SHA256SUMS), for the deposit of the container:
# - FSL (fslconda packages of FSL 6.0.7.13): the FSL licence requires the source to be included when passing on FSL
# - GPL components (AFNI, Connectome Workbench, SPM12 and CAT12 of the CAT12 standalone)
# Data packages (see note in sources.tsv) are skipped: their content is included unchanged in the image.
#
# Usage: collect_sources.sh <output_dir>
set -euo pipefail

out_dir=${1:?usage: collect_sources.sh <output_dir>}
manifest="$(dirname "$(realpath "$0")")/sources.tsv"
mkdir -p "${out_dir}"

# never ask for credentials (e.g. graphical password prompts for missing repositories)
export GIT_TERMINAL_PROMPT=0 GIT_ASKPASS=/bin/true SSH_ASKPASS=/bin/true

archive_url() {  # <git_url> <rev>
    local url=${1%.git} rev=$2
    case "${url}" in
        https://github.com/*) echo "${url}/archive/${rev}.tar.gz" ;;
        https://git.fmrib.ox.ac.uk/*) echo "${url}/-/archive/${rev}/$(basename "${url}")-${rev}.tar.gz" ;;
        *) echo "unknown host: ${url}" >&2; return 1 ;;
    esac
}

tail -n +2 "${manifest}" | while IFS=$'\t' read -r component package version git_url git_rev note; do
    [[ "${note}" == data\ package* ]] && continue
    repo=$(basename "${git_url%.git}")
    fname="${repo}-${git_rev}.tar.gz"
    [ -s "${out_dir}/${fname}" ] && continue  # already downloaded (or shared by several packages)
    url=$(archive_url "${git_url}" "${git_rev}")
    if curl -fsSL --retry 3 -o "${out_dir}/${fname}.part" "${url}"; then
        mv "${out_dir}/${fname}.part" "${out_dir}/${fname}"
        echo "ok      ${fname}"
    else
        rm -f "${out_dir}/${fname}.part"
        echo "FAILED  ${fname} (${url})"
    fi
done

cp "${manifest}" "${out_dir}/sources.tsv"
(cd "${out_dir}" && sha256sum ./*.tar.gz > SHA256SUMS)
echo "$(ls "${out_dir}"/*.tar.gz | wc -l) archives, $(du -sh --apparent-size "${out_dir}" | cut -f1)"
