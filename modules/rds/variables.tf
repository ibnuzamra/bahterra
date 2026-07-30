variable "identifier" {
  description = "RDS instance identifier."
  type        = string
}

variable "engine" {
  description = "RDS engine name."
  type        = string
  default     = "postgres"
}

variable "engine_version" {
  description = "RDS engine version."
  type        = string
  default     = "16.3"
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Allocated storage in GiB."
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Autoscaling storage upper limit in GiB."
  type        = number
  default     = 100
}

variable "storage_type" {
  description = "RDS storage type."
  type        = string
  default     = "gp3"
}

variable "storage_encrypted" {
  description = "Enable storage encryption."
  type        = bool
  default     = true
}

variable "kms_key_id" {
  description = "KMS key ID/ARN used for encryption."
  type        = string
  default     = null
}

variable "db_name" {
  description = "Initial database name."
  type        = string
}

variable "username" {
  description = "Master username."
  type        = string
}

variable "password" {
  description = "Master password."
  type        = string
  default     = null
  nullable    = true
  sensitive   = true
}

variable "manage_master_user_password" {
  description = "Use Secrets Manager managed master password."
  type        = bool
  default     = true
}

variable "master_user_secret_kms_key_id" {
  description = "Optional KMS key ARN for the RDS managed secret."
  type        = string
  default     = null
}

variable "port" {
  description = "Database port."
  type        = number
  default     = 5432
}

variable "db_subnet_group_name" {
  description = "DB subnet group name."
  type        = string
}

variable "vpc_security_group_ids" {
  description = "Security groups attached to RDS instance."
  type        = list(string)
}

variable "multi_az" {
  description = "Enable Multi-AZ deployment."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Backup retention in days."
  type        = number
  default     = 7
}

variable "backup_window" {
  description = "Preferred backup window."
  type        = string
  default     = "03:00-04:00"
}

variable "maintenance_window" {
  description = "Preferred maintenance window."
  type        = string
  default     = "Mon:04:00-Mon:05:00"
}

variable "skip_final_snapshot" {
  description = "Skip final snapshot on destroy."
  type        = bool
  default     = false
}

variable "deletion_protection" {
  description = "Enable deletion protection."
  type        = bool
  default     = true
}

variable "apply_immediately" {
  description = "Apply modifications immediately."
  type        = bool
  default     = false
}

variable "performance_insights_enabled" {
  description = "Enable Performance Insights."
  type        = bool
  default     = true
}

variable "monitoring_interval" {
  description = "Enhanced monitoring interval in seconds."
  type        = number
  default     = 60
}

variable "monitoring_role_arn" {
  description = "IAM role ARN for enhanced monitoring."
  type        = string
  default     = null
}

variable "tags" {
  description = "Additional tags applied to resources."
  type        = map(string)
  default     = {}
}