variable "cluster_name" {
  description = "EKS cluster name."
  type        = string
}

variable "cluster_role_arn" {
  description = "IAM role ARN used by EKS control plane."
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs used by EKS control plane."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Additional security groups attached to EKS ENIs."
  type        = list(string)
  default     = []
}

variable "kubernetes_version" {
  description = "Kubernetes version for EKS cluster."
  type        = string
  default     = "1.30"
}

variable "endpoint_private_access" {
  description = "Enable private endpoint for the EKS API server."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Enable public endpoint for the EKS API server."
  type        = bool
  default     = true
}

variable "enabled_cluster_log_types" {
  description = "Control plane log types to enable."
  type        = list(string)
  default     = ["api", "audit", "authenticator"]
}

variable "addons" {
  description = "EKS managed addons configuration keyed by addon name."
  type = map(object({
    addon_version            = optional(string)
    resolve_conflicts_update = optional(string, "OVERWRITE")
  }))
  default = {
    coredns    = {}
    kube-proxy = {}
    vpc-cni    = {}
  }
}

variable "tags" {
  description = "Additional tags applied to resources."
  type        = map(string)
  default     = {}
}