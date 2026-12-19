resource "aws_iam_role" "eks_deployer" {
  name = "${local.cluster_access.cluster_name}-deployer-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Sid    = "AllowTerraformCreateVPC"
      Effect = "Allow"

      Principal = {
        AWS = "arn:aws:iam::899042279834:role/TerraformCreateVPC"
      }

      Action = "sts:AssumeRole"
    }]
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
  cluster_name  = local.cluster_access.cluster_name
  principal_arn = aws_iam_role.eks_deployer.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "eks_deployer_admin" {
  cluster_name  = local.cluster_access.cluster_name
  principal_arn = aws_iam_role.eks_deployer.arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}