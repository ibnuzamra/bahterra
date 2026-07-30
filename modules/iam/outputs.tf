output "eks_cluster_role_arn" {
  value = aws_iam_role.eks_cluster.arn
}

output "eks_node_role_arn" {
  value = aws_iam_role.eks_node.arn
}

output "ec2_role_arn" {
  value = aws_iam_role.ec2.arn
}

output "ec2_instance_profile_name" {
  value = aws_iam_instance_profile.ec2.name
}

output "rds_monitoring_role_arn" {
  value = aws_iam_role.rds_monitoring.arn
}

output "gitlab_oidc_role_arn" {
  value = try(aws_iam_role.gitlab_oidc[0].arn, null)
}

output "gitlab_oidc_provider_arn" {
  value = try(aws_iam_openid_connect_provider.gitlab[0].arn, var.gitlab_oidc_provider_arn)
}

output "gitlab_oidc_terraform_policy_arn" {
  value = try(aws_iam_policy.gitlab_oidc_terraform[0].arn, null)
}
