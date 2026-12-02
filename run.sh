#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
export ANSIBLE_NOCOLOR=1

# Find the Docker socket without hard-coding a username
export DOCKER_HOST="${DOCKER_HOST:-$(docker context inspect --format '{{.Endpoints.docker.Host}}')}"

if [ "${1:-}" = "destroy" ]; then
  terraform -chdir=infra init -input=false -no-color > /dev/null
  terraform -chdir=infra destroy -auto-approve -input=false -no-color
  exit 0
fi

mkdir -p evidence

echo "== 1. Build image"
docker build -t net2008-pa3:1.0 app/

echo "== 2. Terraform"
terraform -chdir=infra init -input=false -no-color
terraform -chdir=infra apply -auto-approve -input=false -no-color | tee evidence/terraform_apply.txt

REPORT_URL=$(terraform -chdir=infra output -raw report_url)
STUDENT=$(terraform -chdir=infra output -raw student_id_last4)

echo "== 3. Ansible (twice)"
cd ansible
ansible-playbook -i inventory.ini site.yml -e "student_id_last4=$STUDENT"
ansible-playbook -i inventory.ini site.yml -e "student_id_last4=$STUDENT" | tee ../evidence/ansible_run2.txt
cd ..
grep -q "changed=0" evidence/ansible_run2.txt

echo "== 4. Check report"
python3 tools/check_report.py "$REPORT_URL" | tee evidence/check_report.txt
curl -fsS "$REPORT_URL/summary.json" > evidence/summary.json

echo "Pipeline OK"
