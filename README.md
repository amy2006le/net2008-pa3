# net2008-pa3
Pipeline that turns an access log into a summary web page using Docker, Terraform and Ansible.

## What it does
logsum.py (in a Docker image) summarises data/access.log. Terraform creates the network,
volume, app container and an nginx report container. Ansible configures nginx and the page.

## Install
Docker, Terraform, Ansible (with the community.docker collection), Python 3.

## Run
    ./run.sh          # build, apply, configure, check
    ./run.sh destroy  # remove everything
Set student_id_last4 in infra/terraform.tfvars. Evidence is saved in evidence/.
