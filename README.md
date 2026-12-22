# Tech Fest Website: Automated Deployment on AWS

Terraform network aur servers banata hai, Ansible website configure karta hai.

## Architecture

```mermaid
flowchart TD
  U[User] -->|HTTP 80| ALB[Application Load Balancer]
  subgraph VPC[VPC 10.0.0.0/16]
    ALB --> W1[web-1, Nginx<br>public subnet 10.0.1.0/24, AZ a]
    ALB --> W2[web-2, Nginx<br>public subnet 10.0.2.0/24, AZ b]
  end
  A[Admin laptop] -->|SSH 22, sirf mera IP| W1
  A -->|SSH 22| W2
  A -->|state| S3[(S3 bucket)]
```

## Decisions

| Sawal | Faisla | Wajah |
|---|---|---|
| Network | VPC /16, do public /24 subnets, do AZs | ALB ko kam az kam do AZs chahiye. Private subnet ke liye NAT gateway lagta jo paid hai. |
| Web server | Nginx | Halka aur simple. Ek static page ke liye Docker ki zaroorat nahi. |
| Files kaise jati hain | Ansible `template` module, SSH par | Har server apna hostname page mein likhta hai. |
| Load balancer | AWS ALB | Health checks, do AZs, alag server manage nahi karna. |
| Keys | Private key sirf laptop par, AWS ko sirf public key | Private key GitHub par nahi jati. |
| State | S3: encrypted, versioned, public access band, lock file | State mein sensitive data ho sakta hai. |
| Cost | Micro instances, tags, kaam ke baad `terraform destroy` | ALB aur public IPs chalte rahen to paise lagte hain. |
| Extra feature | GitHub Actions: fmt aur validate | Har push par code check hota hai, AWS keys ke baghair. |

## Run

```bash
cd terraform
terraform init -backend-config="bucket=<BUCKET_NAME>"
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

HTTPS nahi hai, aur servers ka port 80 lab requirement ke mutabiq sab ke liye khula hai.
Behtar design mein port 80 sirf load balancer se allow hota.
