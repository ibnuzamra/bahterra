locals {
  name_prefix                       = "${var.project_name}-${var.environment}"
  gitlab_oidc_provider_hostpath     = replace(var.gitlab_oidc_url, "https://", "")
  gitlab_oidc_role_name             = var.gitlab_oidc_role_name != null ? var.gitlab_oidc_role_name : "${local.name_prefix}-gitlab-oidc-role"
  gitlab_oidc_provider_arn          = var.create_gitlab_oidc_provider ? aws_iam_openid_connect_provider.gitlab[0].arn : var.gitlab_oidc_provider_arn
  gitlab_oidc_terraform_policy_name = var.gitlab_oidc_terraform_policy_name != null ? var.gitlab_oidc_terraform_policy_name : "${local.name_prefix}-terraform-policy"
  terraform_state_bucket_arn        = var.terraform_state_bucket_name != null ? "arn:aws:s3:::${var.terraform_state_bucket_name}" : null
  terraform_state_object_prefixes   = length(var.terraform_state_key_prefixes) > 0 ? var.terraform_state_key_prefixes : [""]
  terraform_state_object_arns = var.terraform_state_bucket_name != null ? [
    for prefix in local.terraform_state_object_prefixes : "arn:aws:s3:::${var.terraform_state_bucket_name}/${prefix}*"
  ] : ["*"]
  terraform_state_list_prefixes = length(var.terraform_state_key_prefixes) > 0 ? concat(var.terraform_state_key_prefixes, [for prefix in var.terraform_state_key_prefixes : "${prefix}*"]) : ["*"]
  terraform_state_bucket_arns   = var.terraform_state_bucket_name != null ? [local.terraform_state_bucket_arn] : ["*"]
  terraform_lock_table_arns = var.terraform_lock_table_name != null ? [
    "arn:aws:dynamodb:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:table/${var.terraform_lock_table_name}"
  ] : ["*"]

  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
  })
}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

data "aws_iam_policy_document" "gitlab_oidc_terraform" {
  count = var.enable_gitlab_oidc_role && var.enable_gitlab_oidc_terraform_policy && var.gitlab_oidc_terraform_policy_json == null ? 1 : 0

  statement {
    sid    = "TerraformStateObjectAccess"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:GetObjectVersion",
      "s3:GetObjectTagging",
      "s3:PutObjectTagging"
    ]
    resources = local.terraform_state_object_arns
  }

  statement {
    sid    = "TerraformStateBucketAccess"
    effect = "Allow"
    actions = [
      "s3:ListBucket",
      "s3:GetBucketLocation"
    ]
    resources = local.terraform_state_bucket_arns

    dynamic "condition" {
      for_each = var.terraform_state_bucket_name != null ? [1] : []
      content {
        test     = "StringLike"
        variable = "s3:prefix"
        values   = local.terraform_state_list_prefixes
      }
    }
  }

  statement {
    sid    = "TerraformStateLockAccess"
    effect = "Allow"
    actions = [
      "dynamodb:DescribeTable",
      "dynamodb:GetItem",
      "dynamodb:PutItem",
      "dynamodb:DeleteItem",
      "dynamodb:UpdateItem"
    ]
    resources = local.terraform_lock_table_arns
  }

  statement {
    sid    = "TerraformInfrastructureManage"
    effect = "Allow"
    actions = [
      "acm:*",
      "autoscaling:*",
      "cloudwatch:*",
      "ec2:*",
      "ecr:*",
      "efs:*",
      "eks:*",
      "elasticache:*",
      "elasticloadbalancing:*",
      "iam:CreateOpenIDConnectProvider",
      "iam:DeleteOpenIDConnectProvider",
      "iam:UpdateOpenIDConnectProviderThumbprint",
      "iam:AddClientIDToOpenIDConnectProvider",
      "iam:RemoveClientIDFromOpenIDConnectProvider",
      "iam:TagOpenIDConnectProvider",
      "iam:UntagOpenIDConnectProvider",
      "iam:Get*",
      "iam:List*",
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:UpdateRole",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:AttachRolePolicy",
      "iam:DetachRolePolicy",
      "iam:PutRolePolicy",
      "iam:DeleteRolePolicy",
      "iam:CreatePolicy",
      "iam:DeletePolicy",
      "iam:CreatePolicyVersion",
      "iam:DeletePolicyVersion",
      "iam:SetDefaultPolicyVersion",
      "iam:CreateInstanceProfile",
      "iam:DeleteInstanceProfile",
      "iam:AddRoleToInstanceProfile",
      "iam:RemoveRoleFromInstanceProfile",
      "iam:TagInstanceProfile",
      "iam:UntagInstanceProfile",
      "kms:*",
      "logs:*",
      "rds:*",
      "route53:*",
      "sns:*",
      "sts:GetCallerIdentity"
    ]
    resources = ["*"]
  }

  statement {
    sid    = "TerraformPassRole"
    effect = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = [
      aws_iam_role.eks_cluster.arn,
      aws_iam_role.eks_node.arn,
      aws_iam_role.ec2.arn,
      aws_iam_role.rds_monitoring.arn
    ]

    condition {
      test     = "StringLike"
      variable = "iam:PassedToService"
      values = [
        "ec2.amazonaws.com",
        "eks.amazonaws.com",
        "monitoring.rds.amazonaws.com",
        "rds.amazonaws.com"
      ]
    }
  }
}

resource "aws_iam_policy" "gitlab_oidc_terraform" {
  count = var.enable_gitlab_oidc_role && var.enable_gitlab_oidc_terraform_policy ? 1 : 0

  name        = local.gitlab_oidc_terraform_policy_name
  description = var.gitlab_oidc_terraform_policy_description
  policy      = var.gitlab_oidc_terraform_policy_json != null ? var.gitlab_oidc_terraform_policy_json : data.aws_iam_policy_document.gitlab_oidc_terraform[0].json

  tags = local.common_tags
}

resource "aws_iam_openid_connect_provider" "gitlab" {
  count = var.create_gitlab_oidc_provider ? 1 : 0

  url             = var.gitlab_oidc_url
  client_id_list  = var.gitlab_oidc_client_ids
  thumbprint_list = var.gitlab_oidc_thumbprint_list

  tags = local.common_tags
}

resource "aws_iam_role" "eks_cluster" {
  name = "${local.name_prefix}-eks-cluster-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "eks.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "eks_cluster_policy" {
  role       = aws_iam_role.eks_cluster.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
}

resource "aws_iam_role" "eks_node" {
  name = "${local.name_prefix}-eks-node-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "eks_node_worker" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "eks_node_cni" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "eks_node_ecr" {
  role       = aws_iam_role.eks_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_role" "ec2" {
  name = "${local.name_prefix}-ec2-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "ec2" {
  name = "${local.name_prefix}-ec2-instance-profile"
  role = aws_iam_role.ec2.name
}

resource "aws_iam_role" "rds_monitoring" {
  name = "${local.name_prefix}-rds-monitoring-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "monitoring.rds.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

resource "aws_iam_role" "gitlab_oidc" {
  count = var.enable_gitlab_oidc_role ? 1 : 0

  name = local.gitlab_oidc_role_name

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = local.gitlab_oidc_provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${local.gitlab_oidc_provider_hostpath}:aud" = var.gitlab_oidc_audiences
        }
        StringLike = {
          "${local.gitlab_oidc_provider_hostpath}:sub" = var.gitlab_oidc_subjects
        }
      }
    }]
  })

  tags = local.common_tags

  lifecycle {
    precondition {
      condition     = var.create_gitlab_oidc_provider || var.gitlab_oidc_provider_arn != null
      error_message = "Set create_gitlab_oidc_provider=true or provide gitlab_oidc_provider_arn when enable_gitlab_oidc_role is true."
    }

    precondition {
      condition     = length(var.gitlab_oidc_subjects) > 0
      error_message = "Set at least one gitlab_oidc_subjects entry when enable_gitlab_oidc_role is true."
    }

    precondition {
      condition     = length(var.gitlab_oidc_policy_arns) > 0 || var.enable_gitlab_oidc_terraform_policy
      error_message = "Set at least one gitlab_oidc_policy_arns entry or enable_gitlab_oidc_terraform_policy when enable_gitlab_oidc_role is true."
    }
  }
}

resource "aws_iam_role_policy_attachment" "gitlab_oidc" {
  for_each = var.enable_gitlab_oidc_role ? toset(var.gitlab_oidc_policy_arns) : toset([])

  role       = aws_iam_role.gitlab_oidc[0].name
  policy_arn = each.value
}

resource "aws_iam_role_policy_attachment" "gitlab_oidc_terraform" {
  count = var.enable_gitlab_oidc_role && var.enable_gitlab_oidc_terraform_policy ? 1 : 0

  role       = aws_iam_role.gitlab_oidc[0].name
  policy_arn = aws_iam_policy.gitlab_oidc_terraform[0].arn
}
