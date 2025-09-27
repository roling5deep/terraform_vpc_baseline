# Terraform VPC Baseline

Production-ready **network baseline** on AWS using Terraform.

- ✅ VPC with DNS enabled  
- ✅ Public & private subnets (by AZ)  
- ✅ Internet Gateway (IGW) for public subnets  
- ✅ NAT Gateway(s) for private subnets  
- ✅ Route tables wired correctly  
- ✅ Modular structure (easy to extend)

---

## 🧱 Architecture

                      ┌──────────────────────────┐
                      │          VPC             │
                      │       10.0.0.0/16        │
                      └───────────┬──────────────┘
                                  │
             ┌────────────────────┴────────────────────┐
             │                                         │
     ┌───────▼────────┐                        ┌───────▼────────┐
     │ Internet GW     │                       │ NAT Gateway(s)  │
     │ (IGW)           │                       │ + Elastic IP     │
     └───────┬─────────┘                       └───────┬─────────┘
             │                                         │
    ┌────────▼────────┐                        ┌───────▼────────┐
    │ Public RTB      │                        │ Private RTBs    │
    │ 0.0.0.0/0 → IGW │                        │ 0.0.0.0/0 → NAT │
    └────────┬────────┘                        └────────┬────────┘
             │                                         │
  ┌──────────▼─────────┐                   ┌───────────▼──────────┐
  │ Public Subnet(s)   │                   │ Private Subnet(s)     │
  │ (AZ a, b, …)       │                   │ (AZ a, b, …)          │
  │ Public IPs on      │                   │ No direct Internet     │
  │ launch (true)      │                   │ (egress via NAT)       │
  └────────────────────┘                   └────────────────────────┘

  ---

## 📁 Layout

.
├── main.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars            # your environment values (example included)
└── modules/
└── network/
├── main.tf
├── variables.tf
└── outputs.tf

---

## ✅ Prerequisites

- Terraform ≥ 1.3
- AWS credentials (profile or env vars)

---

## ⚙️ Variables (root)

| Name                          | Type                         | Default     | Description |
|-------------------------------|------------------------------|-------------|-------------|
| `aws_region`                  | `string`                     | —           | AWS region (e.g., `us-west-1`) |
| `aws_profile`                 | `string`                     | —           | AWS named profile (from `~/.aws/credentials`) |
| `vpc_name`                    | `string`                     | —           | Name prefix for resources/tags |
| `vpc_cidr`                    | `string`                     | —           | VPC CIDR, e.g., `10.0.0.0/16` |
| `public_subnets`              | `map(object({cidr, az}))`    | —           | Map of public subnets |
| `private_subnets`             | `map(object({cidr, az}))`    | —           | Map of private subnets |
| `enable_multi_az_nat`         | `bool`                       | `false`     | `true` = one NAT per AZ |
| `nat_gateway_public_subnet_key` | `string`                   | `public-1`  | Host subnet for NAT when not multi-AZ |
| `extra_tags`                  | `map(string)`                | `{}`        | Extra tags applied to all resources |

### Example `terraform.tfvars`
```hcl
aws_region  = "us-west-1"
aws_profile = "edge"

vpc_name = "ryan-dev"
vpc_cidr = "10.0.0.0/16"

public_subnets = {
  public-1 = { cidr = "10.0.1.0/24", az = "us-west-1a" }
  public-2 = { cidr = "10.0.3.0/24", az = "us-west-1b" }
}

private_subnets = {
  private-1 = { cidr = "10.0.2.0/24", az = "us-west-1a" }
  private-2 = { cidr = "10.0.4.0/24", az = "us-west-1b" }
}

enable_multi_az_nat           = false
nat_gateway_public_subnet_key = "public-1"

extra_tags = {
  Owner = "ryan"
  Env   = "dev"
}

🚀 Usage
terraform fmt
terraform init

Safe apply (review plan, then auto-approve)
terraform plan -out=tfplan
terraform show tfplan
terraform apply -auto-approve tfplan

Destroy
terraform destroy

📤 Outputs
	•	vpc_id
	•	igw_id
	•	public_subnet_ids (map)
	•	private_subnet_ids (map)
	•	public_route_table_id
	•	private_route_table_ids (map)
	•	nat_gateway_ids (map)
	•	nat_eip_ids (map)

