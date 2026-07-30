variable "aws_region" {
  type        = string
  description = "AWS region."
}

variable "project_name" {
  type        = string
  description = "Project name for resource naming."
}

variable "enable_kms" {
  type        = bool
  description = "Enable creation of a shared KMS key for data plane resources."
  default     = true
}

variable "kms_alias_name" {
  type        = string
  description = "KMS alias name without alias/ prefix."
  default     = "platform-shared"
}

variable "kms_deletion_window_in_days" {
  type        = number
  description = "KMS deletion window in days."
  default     = 30
}

variable "enable_gitlab_oidc_role" {
  type        = bool
  description = "Enable IAM role for GitLab OIDC federation."
  default     = false
}

variable "create_gitlab_oidc_provider" {
  type        = bool
  description = "Create IAM OIDC provider for GitLab."
  default     = false
}

variable "gitlab_oidc_provider_arn" {
  type        = string
  description = "Existing IAM OIDC provider ARN for GitLab."
  default     = null
}

variable "gitlab_oidc_url" {
  type        = string
  description = "GitLab OIDC issuer URL."
  default     = "https://gitlab.com"
}

variable "gitlab_oidc_client_ids" {
  type        = list(string)
  description = "Client IDs for GitLab OIDC provider."
  default     = ["https://gitlab.com"]
}

variable "gitlab_oidc_thumbprint_list" {
  type        = list(string)
  description = "Thumbprint list for GitLab OIDC provider TLS cert."
  default     = ["9e99a48a9960b14926bb7f3b02e22da0ecd4eecb"]
}

variable "gitlab_oidc_audiences" {
  type        = list(string)
  description = "Allowed audience values from GitLab OIDC token."
  default     = ["https://gitlab.com"]
}

variable "gitlab_oidc_subjects" {
  type        = list(string)
  description = "Allowed subject patterns from GitLab OIDC token."
  default     = []
}

variable "gitlab_oidc_role_name" {
  type        = string
  description = "Optional IAM role name for GitLab OIDC role."
  default     = null
}

variable "gitlab_oidc_policy_arns" {
  type        = list(string)
  description = "IAM managed policy ARNs attached to GitLab OIDC role."
  default     = []
}

variable "enable_gitlab_oidc_terraform_policy" {
  type        = bool
  description = "Create and attach module-managed Terraform policy to GitLab OIDC role."
  default     = true
}

variable "gitlab_oidc_terraform_policy_name" {
  type        = string
  description = "Optional override for Terraform policy name attached to GitLab OIDC role."
  default     = null
}

variable "gitlab_oidc_terraform_policy_description" {
  type        = string
  description = "Description for module-managed Terraform IAM policy."
  default     = "Least-privilege policy for Terraform operations managed by GitLab OIDC role."
}

variable "gitlab_oidc_terraform_policy_json" {
  type        = string
  description = "Optional custom JSON for Terraform IAM policy. If null, module generates a default policy."
  default     = null
}

variable "terraform_state_bucket_name" {
  type        = string
  description = "Optional Terraform state S3 bucket name to scope IAM access."
  default     = null
}

variable "terraform_state_key_prefixes" {
  type        = list(string)
  description = "Allowed key prefixes in Terraform state S3 bucket, for example [\"terraform/prod/\"]."
  default     = []
}

variable "terraform_lock_table_name" {
  type        = string
  description = "Optional Terraform lock DynamoDB table name to scope IAM access."
  default     = null
}

variable "environment" {
  type        = string
  description = "Environment name."
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block."
}

variable "azs" {
  type        = list(string)
  description = "Availability zones."
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDRs."
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDRs."
}

variable "db_subnet_cidrs" {
  type        = list(string)
  description = "Database subnet CIDRs."
}

variable "allowed_ssh_cidrs" {
  type        = list(string)
  description = "Allowed CIDRs for bastion SSH access."
  default     = ["0.0.0.0/0"]
}

variable "enable_eks" {
  type        = bool
  description = "Enable EKS cluster and managed node group provisioning."
  default     = true
}

variable "kubernetes_version" {
  type        = string
  description = "Kubernetes version for EKS cluster."
  default     = "1.30"
}

variable "node_instance_types" {
  type        = list(string)
  description = "Instance types for EKS managed node group."
  default     = ["t3.medium"]
}

variable "node_desired_size" {
  type        = number
  description = "Desired number of EKS worker nodes."
  default     = 2
}

variable "node_min_size" {
  type        = number
  description = "Minimum number of EKS worker nodes."
  default     = 1
}

variable "node_max_size" {
  type        = number
  description = "Maximum number of EKS worker nodes."
  default     = 4
}

variable "enable_alb" {
  type        = bool
  description = "Enable Application Load Balancer provisioning."
  default     = false
}

variable "alb_internal" {
  type        = bool
  description = "Whether ALB is internal."
  default     = false
}

variable "alb_ingress_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to access ALB listener ports."
  default     = ["0.0.0.0/0"]
}

variable "alb_target_port" {
  type        = number
  description = "Backend target port for ALB target group."
  default     = 30080
}

variable "alb_target_protocol" {
  type        = string
  description = "Backend protocol for ALB target group."
  default     = "HTTP"
}

variable "alb_enable_https" {
  type        = bool
  description = "Enable HTTPS listener on ALB."
  default     = false
}

variable "alb_certificate_arn" {
  type        = string
  description = "ACM certificate ARN for ALB HTTPS listener."
  default     = null
}

variable "enable_acm" {
  type        = bool
  description = "Enable ACM certificate provisioning for ALB HTTPS."
  default     = false
}

variable "acm_domain_name" {
  type        = string
  description = "Primary domain for ACM certificate. If null, route53_record_name is used."
  default     = null
}

variable "acm_subject_alternative_names" {
  type        = list(string)
  description = "SAN list for ACM certificate."
  default     = []
}

variable "enable_route53_alias" {
  type        = bool
  description = "Enable Route53 alias record creation to ALB."
  default     = false
}

variable "route53_zone_id" {
  type        = string
  description = "Route53 hosted zone ID for ACM validation and alias records."
  default     = null
}

variable "route53_record_name" {
  type        = string
  description = "DNS record name pointing to ALB, for example app-dev.example.com."
  default     = null
}

variable "route53_record_type" {
  type        = string
  description = "Route53 record type for ALB alias."
  default     = "A"
}

variable "enable_bastion_instance" {
  type        = bool
  description = "Enable bastion EC2 instance provisioning."
  default     = false
}

variable "bastion_ami_id" {
  type        = string
  description = "AMI ID for bastion instance."
  default     = "ami-xxxxxxxxxxxxxxxxx"
}

variable "bastion_instance_type" {
  type        = string
  description = "Instance type for bastion host."
  default     = "t3.micro"
}

variable "bastion_key_name" {
  type        = string
  description = "Optional key pair name for bastion SSH access."
  default     = null
}

variable "bastion_associate_eip" {
  type        = bool
  description = "Attach Elastic IP to bastion host."
  default     = true
}

variable "enable_app_ec2" {
  type        = bool
  description = "Enable private EC2 app instance provisioning."
  default     = false
}

variable "app_ami_id" {
  type        = string
  description = "AMI ID for app EC2 instance."
  default     = "ami-xxxxxxxxxxxxxxxxx"
}

variable "app_instance_type" {
  type        = string
  description = "Instance type for app EC2."
  default     = "t3.micro"
}

variable "app_port" {
  type        = number
  description = "Application port opened on app EC2 from ALB."
  default     = 30080
}

variable "enable_rds" {
  type        = bool
  description = "Enable RDS provisioning."
  default     = false
}

variable "rds_engine" {
  type        = string
  description = "RDS engine name."
  default     = "postgres"
}

variable "rds_engine_version" {
  type        = string
  description = "RDS engine version."
  default     = "16.3"
}

variable "rds_instance_class" {
  type        = string
  description = "RDS instance class."
  default     = "db.t4g.micro"
}

variable "rds_allocated_storage" {
  type        = number
  description = "RDS allocated storage in GiB."
  default     = 20
}

variable "rds_max_allocated_storage" {
  type        = number
  description = "RDS max autoscaled storage in GiB."
  default     = 100
}

variable "rds_db_name" {
  type        = string
  description = "Initial RDS database name."
  default     = "appdb"
}

variable "rds_username" {
  type        = string
  description = "RDS master username."
  default     = "appadmin"
}

variable "rds_password" {
  type        = string
  description = "RDS master password."
  default     = null
  nullable    = true
  sensitive   = true
}

variable "rds_manage_master_user_password" {
  type        = bool
  description = "Use AWS-managed Secrets Manager password for RDS master user."
  default     = true
}

variable "rds_kms_key_id" {
  type        = string
  description = "Optional KMS key ARN for RDS storage and managed master secret."
  default     = null
}

variable "rds_port" {
  type        = number
  description = "RDS port."
  default     = 5432
}

variable "rds_multi_az" {
  type        = bool
  description = "Enable Multi-AZ for RDS."
  default     = false
}

variable "rds_deletion_protection" {
  type        = bool
  description = "Enable RDS deletion protection."
  default     = true
}

variable "rds_skip_final_snapshot" {
  type        = bool
  description = "Skip final snapshot on RDS destroy."
  default     = false
}

variable "rds_apply_immediately" {
  type        = bool
  description = "Apply RDS changes immediately."
  default     = false
}

variable "enable_efs" {
  type        = bool
  description = "Enable EFS provisioning."
  default     = false
}

variable "efs_kms_key_id" {
  type        = string
  description = "Optional KMS key for EFS encryption."
  default     = null
}

variable "enable_elasticache" {
  type        = bool
  description = "Enable ElastiCache Redis provisioning."
  default     = false
}

variable "elasticache_node_type" {
  type        = string
  description = "Node type for ElastiCache Redis."
  default     = "cache.t4g.micro"
}

variable "elasticache_num_cache_clusters" {
  type        = number
  description = "Number of ElastiCache cache clusters."
  default     = 2
}

variable "elasticache_port" {
  type        = number
  description = "ElastiCache Redis port."
  default     = 6379
}

variable "elasticache_multi_az_enabled" {
  type        = bool
  description = "Enable Multi-AZ for ElastiCache."
  default     = true
}

variable "elasticache_kms_key_id" {
  type        = string
  description = "Optional KMS key for ElastiCache encryption."
  default     = null
}

variable "enable_ecr" {
  type        = bool
  description = "Enable ECR repository provisioning."
  default     = true
}

variable "ecr_repository_names" {
  type        = list(string)
  description = "List of ECR repositories to create."
  default     = ["platform/app"]
}

variable "ecr_scan_on_push" {
  type        = bool
  description = "Enable vulnerability scan on image push."
  default     = true
}

variable "ecr_image_tag_mutability" {
  type        = string
  description = "ECR tag mutability setting."
  default     = "MUTABLE"
}

variable "enable_cloudwatch_alarms" {
  type        = bool
  description = "Enable baseline CloudWatch alarms for RDS, NAT, and EC2."
  default     = true
}

variable "cloudwatch_create_sns_topic" {
  type        = bool
  description = "Create SNS topic for CloudWatch alarm notifications."
  default     = false
}

variable "cloudwatch_sns_topic_name" {
  type        = string
  description = "Optional SNS topic name for CloudWatch alarms."
  default     = null
}

variable "cloudwatch_alarm_actions" {
  type        = list(string)
  description = "Alarm action ARNs for CloudWatch alarms."
  default     = []
}

variable "cloudwatch_ok_actions" {
  type        = list(string)
  description = "OK action ARNs for CloudWatch alarms."
  default     = []
}

variable "cloudwatch_nat_bytes_out_threshold" {
  type        = number
  description = "NAT Gateway BytesOutToDestination threshold per 5 minutes."
  default     = 1000000000
}

variable "cloudwatch_rds_cpu_threshold" {
  type        = number
  description = "RDS CPU threshold percentage."
  default     = 80
}

variable "cloudwatch_rds_free_storage_threshold_bytes" {
  type        = number
  description = "RDS free storage threshold in bytes."
  default     = 21474836480
}

variable "cloudwatch_ec2_cpu_threshold" {
  type        = number
  description = "EC2 CPU threshold percentage."
  default     = 80
}

variable "common_tags" {
  type        = map(string)
  description = "Common tags shared by resources."
  default     = {}
}
