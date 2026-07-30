variable "project_name" {
  description = "Project or workload name used for tags and resource naming."
  type        = string
}

variable "environment" {
  description = "Environment name (dev, uat, prod)."
  type        = string
}

variable "tags" {
  description = "Additional tags applied to resources."
  type        = map(string)
  default     = {}
}

variable "enable_gitlab_oidc_role" {
  description = "Create IAM role assumable via GitLab OIDC for CI/CD."
  type        = bool
  default     = false
}

variable "create_gitlab_oidc_provider" {
  description = "Create IAM OIDC provider for GitLab. If false, provide gitlab_oidc_provider_arn."
  type        = bool
  default     = false
}

variable "gitlab_oidc_provider_arn" {
  description = "Existing IAM OIDC provider ARN for GitLab."
  type        = string
  default     = null
}

variable "gitlab_oidc_url" {
  description = "GitLab OIDC issuer URL."
  type        = string
  default     = "https://gitlab.com"
}

variable "gitlab_oidc_client_ids" {
  description = "Client IDs for GitLab OIDC provider."
  type        = list(string)
  default     = ["https://gitlab.com"]
}

variable "gitlab_oidc_thumbprint_list" {
  description = "Thumbprint list for OIDC provider TLS certificate."
  type        = list(string)
  default     = ["9e99a48a9960b14926bb7f3b02e22da0ecd4eecb"]
}

variable "gitlab_oidc_audiences" {
  description = "Allowed audience values in GitLab OIDC token."
  type        = list(string)
  default     = ["https://gitlab.com"]
}

variable "gitlab_oidc_subjects" {
  description = "Allowed subject patterns in GitLab OIDC token."
  type        = list(string)
  default     = []
}

variable "gitlab_oidc_role_name" {
  description = "Optional override for GitLab OIDC role name."
  type        = string
  default     = null
}

variable "gitlab_oidc_policy_arns" {
  description = "Managed policy ARNs attached to the GitLab OIDC role."
  type        = list(string)
  default     = []
}

variable "enable_gitlab_oidc_terraform_policy" {
  description = "Create and attach a Terraform-focused IAM policy to the GitLab OIDC role."
  type        = bool
  default     = true
}

variable "gitlab_oidc_terraform_policy_name" {
  description = "Optional override for Terraform policy name attached to GitLab OIDC role."
  type        = string
  default     = null
}

variable "gitlab_oidc_terraform_policy_description" {
  description = "Description for Terraform policy attached to GitLab OIDC role."
  type        = string
  default     = "Least-privilege policy for Terraform operations managed by GitLab OIDC role."
}

variable "gitlab_oidc_terraform_policy_json" {
  description = "Optional custom IAM policy JSON. If null, module generates a default Terraform policy."
  type        = string
  default     = null
}

variable "terraform_state_bucket_name" {
  description = "Optional S3 bucket name for Terraform state. When set, state S3 permissions are scoped to this bucket."
  type        = string
  default     = null
}

variable "terraform_state_key_prefixes" {
  description = "List of allowed key prefixes inside Terraform state bucket, for example [\"terraform/dev/\"]."
  type        = list(string)
  default     = []
}

variable "terraform_lock_table_name" {
  description = "Optional DynamoDB table name for Terraform state locking. When set, lock table permissions are scoped to this table."
  type        = string
  default     = null
}
