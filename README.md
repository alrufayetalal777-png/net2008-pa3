# NET2008 PA3 — access log report

Docker summarizes `data/access.log`. Terraform creates the network, shared volume and two containers. Ansible configures nginx to serve the page, JSON and XML.

## Run on your laptop

1. Use Linux, macOS or Ubuntu on WSL 2. Install Git, Bash, Docker Engine or Desktop, Terraform 1.4+, Python 3, curl and Ansible. Start Docker.
2. Install the Docker connection plugin with `ansible-galaxy collection install community.docker`.
3. From the repository root, run `./run.sh`. Open the URL it prints (default `http://localhost:8800`).
4. The sample has 40 requests and 3 malformed lines. Replace `data/access.log` and rerun to publish a different log.
5. Run `./run.sh destroy` to remove the two containers, network and volume.

`infra/terraform.tfvars` holds the four-digit student ID suffix and can override `report_port`. A successful run writes the Terraform, Ansible, checker and JSON evidence to `evidence/`.
The committed sample evidence was captured on a GitHub-hosted Linux runner. Running the same command on your laptop regenerates all four files.
