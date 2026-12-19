# Values live in environments/terraform/<env>.tfvars, which is gitignored.

variable "availability_zone" {
  description = "Lightsail zone inside ap-south-1 (Mumbai)"
  type        = string
  default     = "ap-south-1a"
}

variable "bundle_id" {
  description = "Lightsail plan (IDs as listed in ap-south-1 by `aws lightsail get-bundles`). micro_3_1 = $7/month: 1 GB RAM, 2 vCPUs, 40 GB SSD, 1 TB transfer, public IPv4. nano_3_1 = $5 with 512 MB."
  type        = string
  default     = "micro_3_1"
}

variable "blueprint_id" {
  description = "Operating system image"
  type        = string
  default     = "ubuntu_24_04"
}

variable "ssh_public_key" {
  description = "Optional: your SSH public key (contents of ~/.ssh/id_ed25519.pub) for plain `ssh` from your terminal. Leave empty to log in with Lightsail's browser SSH only."
  type        = string
  default     = ""
}

variable "ssh_allowed_cidrs" {
  description = "IPv4 ranges allowed to SSH in. Lightsail's browser SSH connects from AWS addresses, so keep it open while you use that."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "dns_zone" {
  description = "Existing Route 53 hosted zone, managed by the portfolio-aryan project (looked up, never changed here)"
  type        = string
  default     = "aryanthakur.dev"
}

variable "web_hostname" {
  description = "Where the web app is served; Caddy gets its HTTPS certificate for this name"
  type        = string
  default     = "whisper.aryanthakur.dev"
}

variable "relay_hostname" {
  description = "Where the relay answers; Caddy gets its HTTPS certificate for this name"
  type        = string
  default     = "relay.whisper.aryanthakur.dev"
}

variable "github_repo_subject" {
  description = "The repo's OIDC subject prefix (gh api repos/<owner>/<repo>/actions/oidc/customization/sub); immutable-subject form"
  type        = string
  default     = "repo:AryanThakur01@111557023/whisper-room@1489419359"
}

variable "deploy_branch" {
  description = "Only workflows running on this branch may deploy"
  type        = string
  default     = "prod"
}

variable "budget_email" {
  description = "Where the monthly budget alerts go"
  type        = string
}

variable "monthly_budget_usd" {
  description = "Alert when the month's AWS spend for this account passes 80% and 100% of this"
  type        = string
  default     = "8"
}
