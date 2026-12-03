#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

if (( $# > 1 )) || [[ $# == 1 && $1 != destroy ]]; then
    echo "Usage: ./run.sh [destroy]" >&2
    exit 2
fi

# Use the same local engine as the Docker CLI, including Docker Desktop on macOS.
if [[ -z ${DOCKER_HOST:-} && -z ${DOCKER_CONTEXT:-} ]]; then
    DOCKER_HOST=$(docker context inspect --format '{{.Endpoints.docker.Host}}')
    export DOCKER_HOST
fi

tf=(terraform -chdir=infra)
if [[ ${1:-} == destroy ]]; then
    "${tf[@]}" init -input=false -no-color
    exec "${tf[@]}" destroy -input=false -auto-approve -no-color
fi

docker build -t net2008-pa3:1.0 app/
"${tf[@]}" init -input=false -no-color

# Publish the four evidence files together only after all checks pass.
staging=$(mktemp -d "${TMPDIR:-/tmp}/pa3-evidence.XXXXXXXX")
trap 'rm -rf "$staging"' EXIT
"${tf[@]}" apply -input=false -auto-approve -no-color 2>&1 | tee "$staging/terraform_apply.txt"
student_id=$("${tf[@]}" output -raw student_id_last4)
report_url=$("${tf[@]}" output -raw report_url)

export ANSIBLE_NOCOLOR=1 ANSIBLE_STDOUT_CALLBACK=default
playbook=(ansible-playbook -i ansible/inventory.ini ansible/site.yml -e "student_id_last4=$student_id")
"${playbook[@]}"
"${playbook[@]}" 2>&1 | tee "$staging/ansible_run2.txt"
if ! grep -Eq '^pa3-report[[:space:]]*:.*[[:space:]]changed=0([[:space:]]|$)' "$staging/ansible_run2.txt"; then
    echo "The second Ansible run changed the report container." >&2
    exit 1
fi

python3 tools/check_report.py "$report_url" | tee "$staging/check_report.txt"
curl -fsS "$report_url/summary.json" -o "$staging/summary.json"
mkdir -p evidence
mv "$staging/"* evidence/
echo "Report available at $report_url"
