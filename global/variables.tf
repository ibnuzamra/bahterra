variable "aws_region" {
  description = "AWS region for global resources."
  type        = string
  default     = "ap-southeast-1"
}

variable "state_bucket_name" {
  description = "S3 bucket name for terraform remote state."
  type        = string
}

variable "create_lock_table" {
  description = "Whether to create DynamoDB lock table for Terraform state locking."
  type        = bool
  default     = false
}

variable "lock_table_name" {
  description = "DynamoDB table name for terraform state locking when create_lock_table is true."
  type        = string
  default     = null
}

variable "tags" {
  description = "Tags for global resources."
  type        = map(string)
  default     = {}
}
