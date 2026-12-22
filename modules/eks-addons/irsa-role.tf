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
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-iam.git//modules/iam-role-for-service-accounts?ref=55514b7873c411040395e024a422684998da77c2"


  name                              = "${var.cluster_name}-alb-controller"
  attach_load_balancer_controller_policy = true

  iam_role_additional_policies = {
    alb_controller_additional = aws_iam_policy.alb_controller_additional.arn
  }

  oidc_providers = {
    main = {
      provider_arn               = local.oidc_provider.oidc_provider_arn
      namespace_service_accounts = ["kube-system:aws-loadbalancer-controller"]
    }
  }
}


resource "aws_iam_policy" "alb_controller_additional" {
  name        = "${var.cluster_name}-alb-controller-additional"
  description = "Additional permissions for AWS Load Balancer Controller"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowDescribeSecurityGroups"
        Effect = "Allow"

        Action = [
          "ec2:DescribeSecurityGroups"
        ]

        Resource = "*"
      },
      {
        Sid    = "AllowShieldSubscriptionCheck"
        Effect = "Allow"

        Action = [
          "shield:GetSubscriptionState"
        ]

        Resource = "*"
      },
      {
        Sid    = "AllowELBDescribePermissions"
        Effect = "Allow"

        Action = [
          "elasticloadbalancing:DescribeTargetGroups",
          "elasticloadbalancing:DescribeTags",
          "elasticloadbalancing:DescribeLoadBalancers"
        ]

        Resource = "*"
      },
      {
        Sid    = "AllowDeleteLoadBalancerSecurityGroup"
        Effect = "Allow"

        Action = [
          "ec2:DeleteSecurityGroup"
        ]

        Resource = "*"
      }
    ]
  })
}