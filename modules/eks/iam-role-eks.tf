/*
resource "aws_iam_role" "eks_deployer" {
  name = "${var.cluster_name}-deployer-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      # Allow TerraformCreateVPC to assume the deployer role
      {
        Sid    = "AllowTerraformCreateVPC"
        Effect = "Allow"

        Principal = {
          AWS = "arn:aws:iam::899042279834:role/TerraformCreateVPC"
        }

        Action = "sts:AssumeRole"
      },

      # Allow GitHub Actions OIDC authentication
      {
        Sid    = "AllowGitHubActionsOIDC"
        Effect = "Allow"

        Principal = {
          Federated = "arn:aws:iam::899042279834:oidc-provider/token.actions.githubusercontent.com"
        }

        Action = "sts:AssumeRoleWithWebIdentity"

        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }

          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:joe6663@/infra-terraform-aws@*"
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "eks_deployer_assume" {
  name = "AllowAssumeEKSDeployerRole"
  role = "TerraformCreateVPC"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowAssumeEKSDeployerRole"
        Effect = "Allow"

        Action = [
          "sts:AssumeRole"
        ]

        Resource = aws_iam_role.eks_deployer.arn
      }
    ]
  })
}

resource "aws_eks_access_entry" "eks_deployer" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.eks_deployer.arn
  type          = "STANDARD"
  depends_on = [
    module.eks-cluster
  ]
}

resource "aws_eks_access_policy_association" "eks_deployer_admin" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.eks_deployer.arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
  depends_on = [
    aws_eks_access_entry.eks_deployer
  ]
}
*/