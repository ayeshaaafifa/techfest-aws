# Lab Step by Step Guide

Windows hai to saare commands WSL (Ubuntu) mein chalayen, kyun ke Ansible Windows par direct nahi chalta.
PowerShell (Admin) mein `wsl --install`, phir restart.
Project ko WSL ke home folder (`~`) mein rakhen, `/mnt/c` mein nahi, warna Ansible `ansible.cfg` ignore kar deta hai.

## Step 1: Tools install karen

```bash
sudo apt update
sudo apt install -y git unzip curl ansible wget gpg
```

Terraform (1.10 ya newer):

```bash
wget -O - https://apt.releases.hashicorp.com/gpg | sudo gpg --dearmor -o /usr/share/keyrings/hashicorp.gpg
echo "deb [signed-by=/usr/share/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(. /etc/os-release && echo $VERSION_CODENAME) main" | sudo tee /etc/apt/sources.list.d/hashicorp.list
sudo apt update && sudo apt install -y terraform
```

AWS CLI:

```bash
curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o awscliv2.zip
unzip awscliv2.zip && sudo ./aws/install
```

Check: `terraform -version`, `ansible --version`, `aws --version`

## Step 2: AWS login

```bash
aws configure        # access key, secret key, region ap-south-1, output json
aws sts get-caller-identity
```

AWS Academy / Learner Lab ho to "AWS Details" se poora credentials block (session token samet)
`~/.aws/credentials` mein paste karen. Yeh har session mein badalta hai.

## Step 3: SSH key banayen

```bash
ssh-keygen -t ed25519 -f ~/.ssh/techfest -N ""
```

(Bina passphrase ki key lab ke liye aasani ke liye hai.)

## Step 4: S3 bucket (sirf ek dafa)

Bucket ka naam duniya mein unique hona chahiye. Apna reg number use karen.

```bash
BUCKET=techfest-state-YOURREGNO     # sirf small letters, numbers, hyphen
aws s3api create-bucket --bucket $BUCKET --region ap-south-1
aws s3api put-bucket-versioning --bucket $BUCKET --versioning-configuration Status=Enabled
aws s3api put-public-access-block --bucket $BUCKET --public-access-block-configuration BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

## Step 5: GitHub repo (Task 1)

GitHub par khali repo `techfest-aws` banayen (README add na karen). Phir:

```bash
unzip techfest-aws.zip -d ~ && cd ~/techfest-aws
git init -b main
git add .
git commit -m "Tech Fest infrastructure"
git remote add origin https://github.com/USERNAME/techfest-aws.git
git push -u origin main
```

Password ki jagah GitHub Personal Access Token dena hoga (`repo` aur `workflow` scope).

## Step 6: Terraform (Tasks 2 se 5)

```bash
cd ~/techfest-aws/terraform
echo "my_ip = \"$(curl -s https://checkip.amazonaws.com)/32\"" > terraform.tfvars
terraform init -backend-config="bucket=$BUCKET"
terraform fmt -check
terraform validate
terraform plan
terraform apply          # "yes" likhen
terraform output
```

Screenshots: apply complete, outputs, EC2 instances, VPC, S3 mein state file.

## Step 7: Inventory aur ping (Task 6)

Apply ke 1-2 minute baad:

```bash
cd ../ansible
./make_inventory.sh
ansible web -m ping
```

Har server se `pong` aana chahiye. Screenshot len.

## Step 8: Playbook (Task 7)

```bash
ansible-playbook playbook.yml
```

`failed=0` hona chahiye. Screenshot len.

## Step 9: Website (Task 8)

```bash
terraform -chdir=../terraform output -raw website_url
```

URL browser mein `http://` ke sath kholen aur kai dafa refresh karen. Hostname badalna chahiye.
503 aaye to 1 minute ruken (health checks).

```bash
URL=$(terraform -chdir=../terraform output -raw website_url)
for i in 1 2 3 4 5 6; do curl -s $URL | grep "Served by"; done
```

Dono hostnames ke screenshots len.

## Step 10: Idempotency (Task 9)

```bash
ansible-playbook playbook.yml                 # changed=0
terraform -chdir=../terraform plan            # No changes
```

## Step 11: Destroy (Task 10)

```bash
terraform -chdir=../terraform destroy
```

AWS console (ap-south-1) mein check karen: EC2 instances "terminated", Load Balancers khali.
Screenshots len. S3 bucket reh jata hai (yeh Terraform se bahar bana tha). Evaluation ke baad console se
"Empty" karke delete kar den.

## Step 12: Submission

Report mein: architecture diagram (README wala), decisions, aur upar wale screenshots, sath GitHub link.
Sab ko `RegNo_Lab14.zip` mein dalen.

Note: lab file ke andar "Lab 15" likha hai magar file ka naam aur submission "Lab14" kehte hain.
Instructor se confirm kar len.

## Demo day

Demo se pehle ek dafa poora cycle practice karen. Demo wale din `terraform.tfvars` mein IP dobara update
karen, kyun ke WiFi badalne se IP badal jata hai aur SSH timeout hota hai.

## Aam masle

| Error | Hal |
|---|---|
| SSH timeout | `my_ip` purana hai: Step 6 wali echo command aur `terraform apply` dobara |
| Instance type not eligible | `terraform.tfvars` mein `instance_type = "t2.micro"` (ya t3.micro) |
| KeyPair already exists | Console se `techfest-key` delete karen |
| BucketAlreadyExists | Bucket ka koi aur naam len |

## Viva ke sawal

- **State file kya hai, S3 mein kyun?** Terraform ka record ke kya bana hua hai. S3 mein safe aur shared rehta hai.
- **Idempotency?** Dobara chalane par sirf wahi badalta hai jo desired state se alag ho.
- **Do AZs kyun?** Ek AZ band ho to doosra server chalta rahe, aur ALB ko bhi do chahiye.
- **Terraform aur Ansible mein farq?** Terraform infrastructure banata hai, Ansible servers ke andar configuration karta hai.
- **Health check?** ALB sirf us server ko traffic bhejta hai jo `/` par sahi jawab de.
