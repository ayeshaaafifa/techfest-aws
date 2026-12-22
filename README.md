cd ~/techfest-aws
cat > README.md <<'EOF'
# Tech Fest Website: Automated Deployment on AWS

Terraform creates the network and servers. Ansible installs and configures the website.

## Architecture

```mermaid
flowchart TD
  U[User] -->|HTTP 80| ALB[Application Load Balancer]
  subgraph VPC[VPC 10.0.0.0/16]
    ALB --> W1[web-1 with Nginx<br>public subnet 10.0.1.0/24, AZ a]
    ALB --> W2[web-2 with Nginx<br>public subnet 10.0.2.0/24, AZ b]
  end
  A[Admin VM] -->|SSH 22, my IP only| W1
  A -->|SSH 22, my IP only| W2
  A -->|state| S3[(S3 bucket)]
```

## Design Decisions

| Topic | Choice | Reason |
|---|---|---|
| Region | ap-south-1 (Mumbai) | Region used for my AWS account |
| Network | /16 VPC, two public /24 subnets in two AZs | The load balancer needs two AZs. Private subnets would need a paid NAT gateway. |
| Web server | Nginx | Lightweight and enough for a static page |
| File delivery | Ansible template module over SSH | Each page shows its server hostname |
| Load balancer | AWS Application Load Balancer | Health checks and no extra server to manage |
| Secrets | Private key stays on my VM | Only the public key is sent to AWS |
| State | S3 with versioning, encryption, locking and no public access | State can contain sensitive data |
| Cost | Micro instances, tags, terraform destroy after use | Running resources cost money |
| Extra feature | GitHub Actions running fmt and validate | Code is checked on every push |

Registration is handled by a Google Form linked from the website.

## How to Run

```bash
cd terraform
echo "my_ip = \"$(curl -s https://checkip.amazonaws.com)/32\"" > terraform.tfvars
terraform init -backend-config="bucket=techfest-state-020031320318"
terraform apply
cd ../ansible
./make_inventory.sh
ansible web -m ping
ansible-playbook playbook.yml
```

## Cleanup

```bash
cd terraform && terraform destroy
```

## Limitations

The site uses HTTP only. Port 80 on the servers is open to everyone, as the lab requires.
EOF
