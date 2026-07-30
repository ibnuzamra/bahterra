locals {
  default_data_kms_key_arn      = var.enable_kms ? module.kms[0].key_arn : null
  rds_kms_key_arn               = var.rds_kms_key_id != null ? var.rds_kms_key_id : local.default_data_kms_key_arn
  efs_kms_key_arn               = var.efs_kms_key_id != null ? var.efs_kms_key_id : local.default_data_kms_key_arn
  elasticache_kms_key_arn       = var.elasticache_kms_key_id != null ? var.elasticache_kms_key_id : local.default_data_kms_key_arn
  acm_domain_name_effective     = var.acm_domain_name != null ? var.acm_domain_name : var.route53_record_name
  alb_certificate_arn_effective = var.alb_certificate_arn != null ? var.alb_certificate_arn : (var.enable_acm ? module.acm[0].certificate_arn : null)
}

module "vpc" {
  source = "../../modules/vpc"

  project_name         = var.project_name
  environment          = var.environment
  cidr_block           = var.vpc_cidr
  azs                  = var.azs
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  db_subnet_cidrs      = var.db_subnet_cidrs
  enable_nat_gateway   = true
  single_nat_gateway   = true
  tags                 = var.common_tags
}

module "iam" {
  source = "../../modules/iam"

  project_name                             = var.project_name
  environment                              = var.environment
  enable_gitlab_oidc_role                  = var.enable_gitlab_oidc_role
  create_gitlab_oidc_provider              = var.create_gitlab_oidc_provider
  gitlab_oidc_provider_arn                 = var.gitlab_oidc_provider_arn
  gitlab_oidc_url                          = var.gitlab_oidc_url
  gitlab_oidc_client_ids                   = var.gitlab_oidc_client_ids
  gitlab_oidc_thumbprint_list              = var.gitlab_oidc_thumbprint_list
  gitlab_oidc_audiences                    = var.gitlab_oidc_audiences
  gitlab_oidc_subjects                     = var.gitlab_oidc_subjects
  gitlab_oidc_role_name                    = var.gitlab_oidc_role_name
  gitlab_oidc_policy_arns                  = var.gitlab_oidc_policy_arns
  enable_gitlab_oidc_terraform_policy      = var.enable_gitlab_oidc_terraform_policy
  gitlab_oidc_terraform_policy_name        = var.gitlab_oidc_terraform_policy_name
  gitlab_oidc_terraform_policy_description = var.gitlab_oidc_terraform_policy_description
  gitlab_oidc_terraform_policy_json        = var.gitlab_oidc_terraform_policy_json
  terraform_state_bucket_name              = var.terraform_state_bucket_name
  terraform_state_key_prefixes             = var.terraform_state_key_prefixes
  terraform_lock_table_name                = var.terraform_lock_table_name
  tags                                     = var.common_tags
}

module "kms" {
  count  = var.enable_kms ? 1 : 0
  source = "../../modules/kms"

  description             = "Shared KMS key for ${var.project_name}-${var.environment}"
  alias_name              = "${var.project_name}-${var.environment}-${var.kms_alias_name}"
  deletion_window_in_days = var.kms_deletion_window_in_days

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-kms"
  })
}

module "ecr" {
  count  = var.enable_ecr ? 1 : 0
  source = "../../modules/ecr"

  repository_names     = var.ecr_repository_names
  scan_on_push         = var.ecr_scan_on_push
  image_tag_mutability = var.ecr_image_tag_mutability
  kms_key_arn          = local.default_data_kms_key_arn

  lifecycle_policy_json = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images older than 14 days"
        selection = {
          tagStatus   = "untagged"
          countType   = "sinceImagePushed"
          countUnit   = "days"
          countNumber = 14
        }
        action = {
          type = "expire"
        }
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-ecr"
  })
}

module "artifacts_bucket" {
  source = "../../modules/s3"

  bucket_name = "${var.project_name}-${var.environment}-artifacts"

  lifecycle_rules = [{
    id              = "expire-old-artifacts"
    status          = "Enabled"
    prefix          = ""
    expiration_days = 30
  }]

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-artifacts"
  })
}

module "bastion_sg" {
  source = "../../modules/security"

  name        = "${var.project_name}-${var.environment}-bastion-sg"
  description = "Security group for bastion host"
  vpc_id      = module.vpc.vpc_id

  ingress_cidr_rules = [{
    description = "Allow SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ssh_cidrs
  }]

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-bastion-sg"
  })
}

module "eks_control_plane_sg" {
  count  = var.enable_eks ? 1 : 0
  source = "../../modules/security"

  name        = "${var.project_name}-${var.environment}-eks-control-plane-sg"
  description = "Security group for EKS control plane access"
  vpc_id      = module.vpc.vpc_id

  ingress_cidr_rules = [{
    description = "Allow Kubernetes API from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [module.vpc.vpc_cidr_block]
  }]

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-eks-control-plane-sg"
  })
}

module "eks" {
  count  = var.enable_eks ? 1 : 0
  source = "../../modules/eks"

  cluster_name            = "${var.project_name}-${var.environment}-eks"
  cluster_role_arn        = module.iam.eks_cluster_role_arn
  subnet_ids              = module.vpc.private_subnet_ids
  security_group_ids      = [module.eks_control_plane_sg[0].security_group_id]
  kubernetes_version      = var.kubernetes_version
  endpoint_public_access  = true
  endpoint_private_access = true

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-eks"
  })

  depends_on = [module.iam]
}

module "eks_node_group" {
  count  = var.enable_eks ? 1 : 0
  source = "../../modules/eks-node-group"

  cluster_name    = module.eks[0].cluster_name
  node_group_name = "${var.project_name}-${var.environment}-main-ng"
  node_role_arn   = module.iam.eks_node_role_arn
  subnet_ids      = module.vpc.private_subnet_ids

  desired_size   = var.node_desired_size
  min_size       = var.node_min_size
  max_size       = var.node_max_size
  instance_types = var.node_instance_types

  labels = {
    Environment = var.environment
    Workload    = "general"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-main-ng"
  })

  depends_on = [module.eks]
}

module "alb_sg" {
  count  = var.enable_alb ? 1 : 0
  source = "../../modules/security"

  name        = "${var.project_name}-${var.environment}-alb-sg"
  description = "Security group for ALB"
  vpc_id      = module.vpc.vpc_id

  ingress_cidr_rules = [
    {
      description = "Allow HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = var.alb_ingress_cidrs
    },
    {
      description = "Allow HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = var.alb_ingress_cidrs
    }
  ]

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-alb-sg"
  })
}

module "acm" {
  count  = var.enable_acm ? 1 : 0
  source = "../../modules/acm"

  domain_name               = local.acm_domain_name_effective
  subject_alternative_names = var.acm_subject_alternative_names
  zone_id                   = var.route53_zone_id

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-acm"
  })
}

module "alb" {
  count  = var.enable_alb ? 1 : 0
  source = "../../modules/alb"

  name               = substr("${var.project_name}-${var.environment}-alb", 0, 32)
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.public_subnet_ids
  security_group_ids = [module.alb_sg[0].security_group_id]
  internal           = var.alb_internal

  target_type       = "instance"
  target_port       = var.alb_target_port
  target_protocol   = var.alb_target_protocol
  health_check_path = "/"

  enable_https    = var.alb_enable_https
  certificate_arn = local.alb_certificate_arn_effective

  target_instance_ids = var.enable_app_ec2 ? [module.app_ec2[0].instance_id] : []

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-alb"
  })
}

module "route53" {
  count  = var.enable_route53_alias && var.enable_alb ? 1 : 0
  source = "../../modules/route53"

  zone_id = var.route53_zone_id
  alias_records = var.route53_record_name != null ? [
    {
      name                   = var.route53_record_name
      type                   = var.route53_record_type
      alias_name             = module.alb[0].alb_dns_name
      alias_zone_id          = module.alb[0].alb_zone_id
      evaluate_target_health = true
    }
  ] : []
}

module "app_sg" {
  count  = var.enable_app_ec2 ? 1 : 0
  source = "../../modules/security"

  name        = "${var.project_name}-${var.environment}-app-sg"
  description = "Security group for app EC2"
  vpc_id      = module.vpc.vpc_id

  ingress_sg_rules = concat(
    [
      {
        description              = "Allow SSH from bastion"
        from_port                = 22
        to_port                  = 22
        protocol                 = "tcp"
        source_security_group_id = module.bastion_sg.security_group_id
      }
    ],
    var.enable_alb ? [
      {
        description              = "Allow app port from ALB"
        from_port                = var.app_port
        to_port                  = var.app_port
        protocol                 = "tcp"
        source_security_group_id = module.alb_sg[0].security_group_id
      }
    ] : []
  )

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-sg"
  })
}

module "app_ec2" {
  count  = var.enable_app_ec2 ? 1 : 0
  source = "../../modules/ec2"

  name               = "${var.project_name}-${var.environment}-app-1"
  ami_id             = var.app_ami_id
  instance_type      = var.app_instance_type
  subnet_id          = module.vpc.private_subnet_ids[0]
  security_group_ids = [module.app_sg[0].security_group_id]

  iam_instance_profile = module.iam.ec2_instance_profile_name
  kms_key_id           = local.default_data_kms_key_arn

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-1"
  })
}

module "bastion" {
  count  = var.enable_bastion_instance ? 1 : 0
  source = "../../modules/bastion"

  name                 = "${var.project_name}-${var.environment}-bastion"
  ami_id               = var.bastion_ami_id
  instance_type        = var.bastion_instance_type
  subnet_id            = module.vpc.public_subnet_ids[0]
  security_group_ids   = [module.bastion_sg.security_group_id]
  iam_instance_profile = module.iam.ec2_instance_profile_name
  key_name             = var.bastion_key_name
  associate_eip        = var.bastion_associate_eip

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-bastion"
  })
}

module "rds_sg" {
  count  = var.enable_rds ? 1 : 0
  source = "../../modules/security"

  name        = "${var.project_name}-${var.environment}-rds-sg"
  description = "Security group for RDS"
  vpc_id      = module.vpc.vpc_id

  ingress_sg_rules = concat(
    var.enable_app_ec2 ? [
      {
        description              = "Allow DB access from app EC2"
        from_port                = var.rds_port
        to_port                  = var.rds_port
        protocol                 = "tcp"
        source_security_group_id = module.app_sg[0].security_group_id
      }
    ] : [],
    var.enable_bastion_instance ? [
      {
        description              = "Allow DB access from bastion"
        from_port                = var.rds_port
        to_port                  = var.rds_port
        protocol                 = "tcp"
        source_security_group_id = module.bastion_sg.security_group_id
      }
    ] : []
  )

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-rds-sg"
  })
}

module "rds" {
  count  = var.enable_rds ? 1 : 0
  source = "../../modules/rds"

  identifier                    = "${var.project_name}-${var.environment}-rds"
  engine                        = var.rds_engine
  engine_version                = var.rds_engine_version
  instance_class                = var.rds_instance_class
  allocated_storage             = var.rds_allocated_storage
  max_allocated_storage         = var.rds_max_allocated_storage
  db_name                       = var.rds_db_name
  username                      = var.rds_username
  password                      = var.rds_password
  manage_master_user_password   = var.rds_manage_master_user_password
  master_user_secret_kms_key_id = local.rds_kms_key_arn
  port                          = var.rds_port
  db_subnet_group_name          = module.vpc.database_subnet_group_name
  vpc_security_group_ids        = [module.rds_sg[0].security_group_id]
  kms_key_id                    = local.rds_kms_key_arn
  multi_az                      = var.rds_multi_az
  deletion_protection           = var.rds_deletion_protection
  skip_final_snapshot           = var.rds_skip_final_snapshot
  apply_immediately             = var.rds_apply_immediately
  monitoring_role_arn           = module.iam.rds_monitoring_role_arn

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-rds"
  })
}

module "efs_sg" {
  count  = var.enable_efs ? 1 : 0
  source = "../../modules/security"

  name        = "${var.project_name}-${var.environment}-efs-sg"
  description = "Security group for EFS"
  vpc_id      = module.vpc.vpc_id

  ingress_sg_rules = concat(
    var.enable_app_ec2 ? [
      {
        description              = "Allow NFS from app EC2"
        from_port                = 2049
        to_port                  = 2049
        protocol                 = "tcp"
        source_security_group_id = module.app_sg[0].security_group_id
      }
    ] : [],
    var.enable_eks ? [
      {
        description              = "Allow NFS from EKS"
        from_port                = 2049
        to_port                  = 2049
        protocol                 = "tcp"
        source_security_group_id = module.eks[0].cluster_security_group_id
      }
    ] : []
  )

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-efs-sg"
  })
}

module "efs" {
  count  = var.enable_efs ? 1 : 0
  source = "../../modules/efs"

  name               = "${var.project_name}-${var.environment}-efs"
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_ids = [module.efs_sg[0].security_group_id]
  kms_key_id         = local.efs_kms_key_arn

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-efs"
  })
}

module "elasticache_sg" {
  count  = var.enable_elasticache ? 1 : 0
  source = "../../modules/security"

  name        = "${var.project_name}-${var.environment}-elasticache-sg"
  description = "Security group for ElastiCache"
  vpc_id      = module.vpc.vpc_id

  ingress_sg_rules = concat(
    var.enable_app_ec2 ? [
      {
        description              = "Allow Redis from app EC2"
        from_port                = var.elasticache_port
        to_port                  = var.elasticache_port
        protocol                 = "tcp"
        source_security_group_id = module.app_sg[0].security_group_id
      }
    ] : [],
    var.enable_eks ? [
      {
        description              = "Allow Redis from EKS"
        from_port                = var.elasticache_port
        to_port                  = var.elasticache_port
        protocol                 = "tcp"
        source_security_group_id = module.eks[0].cluster_security_group_id
      }
    ] : []
  )

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-elasticache-sg"
  })
}

module "elasticache" {
  count  = var.enable_elasticache ? 1 : 0
  source = "../../modules/elasticache"

  replication_group_id       = "${var.project_name}-${var.environment}-redis"
  description                = "Redis for ${var.project_name} ${var.environment}"
  node_type                  = var.elasticache_node_type
  num_cache_clusters         = var.elasticache_num_cache_clusters
  port                       = var.elasticache_port
  subnet_ids                 = module.vpc.private_subnet_ids
  security_group_ids         = [module.elasticache_sg[0].security_group_id]
  multi_az_enabled           = var.elasticache_multi_az_enabled
  automatic_failover_enabled = var.elasticache_num_cache_clusters > 1
  kms_key_id                 = local.elasticache_kms_key_arn

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-redis"
  })
}

module "cloudwatch" {
  count  = var.enable_cloudwatch_alarms ? 1 : 0
  source = "../../modules/cloudwatch"

  name_prefix                      = "${var.project_name}-${var.environment}"
  create_sns_topic                 = var.cloudwatch_create_sns_topic
  sns_topic_name                   = var.cloudwatch_sns_topic_name
  alarm_actions                    = var.cloudwatch_alarm_actions
  ok_actions                       = var.cloudwatch_ok_actions
  nat_gateway_ids                  = module.vpc.nat_gateway_ids
  nat_bytes_out_threshold          = var.cloudwatch_nat_bytes_out_threshold
  rds_instance_id                  = var.enable_rds ? module.rds[0].db_instance_id : null
  rds_cpu_threshold                = var.cloudwatch_rds_cpu_threshold
  rds_free_storage_threshold_bytes = var.cloudwatch_rds_free_storage_threshold_bytes
  ec2_instance_ids = compact([
    var.enable_app_ec2 ? module.app_ec2[0].instance_id : null,
    var.enable_bastion_instance ? module.bastion[0].instance_id : null
  ])
  ec2_cpu_threshold = var.cloudwatch_ec2_cpu_threshold

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-cloudwatch"
  })
}
