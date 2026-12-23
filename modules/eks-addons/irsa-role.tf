module "ebs_csi_irsa_role" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-iam.git//modules/iam-role-for-service-accounts?ref=55514b7873c411040395e024a422684998da77c2"


  name             = "${var.env}-ebs-csi-role"
  attach_ebs_csi_policy = true

  oidc_providers = {
    main = {
      provider_arn               = local.oidc_provider.oidc_provider_arn
      namespace_service_accounts = ["kube-system:ebs-csi-controller-sa"]
    }
  }
}

module "aws_loadbalacer_controller_irsa_role" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-iam.git//modules/iam-role-for-service-accounts?ref=b14e67d712ffe778cee3e6861b39e6a9c0502fe7"


  name                              = "${var.cluster_name}-alb-controller"
  attach_load_balancer_controller_policy = true


  oidc_providers = {
    main = {
      provider_arn               = local.oidc_provider.oidc_provider_arn
      namespace_service_accounts = ["kube-system:aws-loadbalancer-controller"]
    }
  }
}

resource "aws_iam_role_policy_attachment" "alb_controller_additional" {
  role       = module.aws_loadbalacer_controller_irsa_role.name
  policy_arn = "arn:aws:iam::899042279834:policy/additional_policy_irsa_alb_enable_delete"
}


/*

resource "aws_iam_policy" "alb_controller_additional" {
  name        = "alb-controller-additional"
  description = "Additional permissions for AWS Load Balancer Controller"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      # EC2 security group discovery
      {
        Sid    = "AllowDescribeSecurityGroups"
        Effect = "Allow"

        Action = [
          "ec2:DescribeSecurityGroups"
        ]

        Resource = "*"
      },

      # Shield subscription check
      {
        Sid    = "AllowShieldSubscriptionCheck"
        Effect = "Allow"

        Action = [
          "shield:GetSubscriptionState"
        ]

        Resource = "*"
      },

      # ELB read permissions scoped to load balancers
      {
        Sid    = "AllowELBDescribeLoadBalancers"
        Effect = "Allow"

        Action = [
          "elasticloadbalancing:DescribeLoadBalancers"
        ]

        Resource = "arn:${data.aws_partition.current.partition}:elasticloadbalancing:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:loadbalancer/*"
      },

      # Target group discovery
      {
        Sid    = "AllowELBDescribeTargetGroups"
        Effect = "Allow"

        Action = [
          "elasticloadbalancing:DescribeTargetGroups"
        ]

        Resource = "arn:${data.aws_partition.current.partition}:elasticloadbalancing:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:targetgroup/*"
      },

      # ELB resource tag discovery
      {
        Sid    = "AllowELBDescribeTags"
        Effect = "Allow"

        Action = [
          "elasticloadbalancing:DescribeTags"
        ]

        Resource = [
          "arn:${data.aws_partition.current.partition}:elasticloadbalancing:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:loadbalancer/*",
          "arn:${data.aws_partition.current.partition}:elasticloadbalancing:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:targetgroup/*"
        ]
      },

      # Restrict security group deletion to this AWS account and region
      {
        Sid    = "AllowDeleteLoadBalancerSecurityGroup"
        Effect = "Allow"

        Action = [
          "ec2:DeleteSecurityGroup"
        ]

        Resource = "arn:${data.aws_partition.current.partition}:ec2:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:security-group/*"
      }
    ]
  })
}
*/