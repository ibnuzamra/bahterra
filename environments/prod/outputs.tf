output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "database_subnet_group_name" {
  value = module.vpc.database_subnet_group_name
}

output "eks_cluster_role_arn" {
  value = module.iam.eks_cluster_role_arn
}

output "eks_node_role_arn" {
  value = module.iam.eks_node_role_arn
}

output "ec2_instance_profile_name" {
  value = module.iam.ec2_instance_profile_name
}

output "bastion_security_group_id" {
  value = module.bastion_sg.security_group_id
}

output "eks_cluster_name" {
  value = try(module.eks[0].cluster_name, null)
}

output "eks_cluster_endpoint" {
  value = try(module.eks[0].cluster_endpoint, null)
}

output "eks_cluster_security_group_id" {
  value = try(module.eks[0].cluster_security_group_id, null)
}

output "eks_node_group_name" {
  value = try(module.eks_node_group[0].node_group_name, null)
}

output "alb_dns_name" {
  value = try(module.alb[0].alb_dns_name, null)
}

output "alb_target_group_arn" {
  value = try(module.alb[0].target_group_arn, null)
}

output "bastion_instance_id" {
  value = try(module.bastion[0].instance_id, null)
}

output "bastion_public_ip" {
  value = try(module.bastion[0].public_ip, null)
}

output "app_instance_id" {
  value = try(module.app_ec2[0].instance_id, null)
}

output "app_private_ip" {
  value = try(module.app_ec2[0].private_ip, null)
}

output "rds_endpoint" {
  value = try(module.rds[0].endpoint, null)
}

output "rds_address" {
  value = try(module.rds[0].address, null)
}

output "efs_file_system_id" {
  value = try(module.efs[0].file_system_id, null)
}

output "efs_dns_name" {
  value = try(module.efs[0].dns_name, null)
}

output "redis_primary_endpoint" {
  value = try(module.elasticache[0].primary_endpoint_address, null)
}

output "kms_key_arn" {
  value = try(module.kms[0].key_arn, null)
}

output "ecr_repository_urls" {
  value = try(module.ecr[0].repository_urls, {})
}

output "artifacts_bucket_id" {
  value = module.artifacts_bucket.bucket_id
}

output "artifacts_bucket_arn" {
  value = module.artifacts_bucket.bucket_arn
}

output "gitlab_oidc_role_arn" {
  value = module.iam.gitlab_oidc_role_arn
}

output "gitlab_oidc_provider_arn" {
  value = module.iam.gitlab_oidc_provider_arn
}

output "gitlab_oidc_terraform_policy_arn" {
  value = module.iam.gitlab_oidc_terraform_policy_arn
}

output "cloudwatch_alarm_sns_topic_arn" {
  value = try(module.cloudwatch[0].sns_topic_arn, null)
}

output "cloudwatch_nat_alarm_names" {
  value = try(module.cloudwatch[0].nat_alarm_names, [])
}

output "cloudwatch_rds_cpu_alarm_name" {
  value = try(module.cloudwatch[0].rds_cpu_alarm_name, null)
}

output "acm_certificate_arn" {
  value = try(module.acm[0].certificate_arn, null)
}

output "route53_alias_record_fqdns" {
  value = try(module.route53[0].alias_record_fqdns, {})
}
