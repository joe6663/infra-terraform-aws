resource "aws_iam_role" "deployer" {
  name = "${var.cluster_name}-deployer-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    /*
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"
        }
      }
    ]
    */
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
            "token.actions.githubusercontent.com:sub" = "repo:joe6663@*/infra-terraform-aws@*"
          }
        }
      }
    ]
  })
}


 resource "aws_iam_role_policy" "deployer_assume" {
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

         Resource = aws_iam_role.deployer.arn
       }
     ]
   })
 }


/*

// below upgrade for access to terraformVPCc

resource "aws_eks_access_entry" "eks_deployer" {
  cluster_name  = var.cluster_name
  principal_arn = var.eks_deployer_role_arn
  type          = "STANDARD"

  depends_on = [
    module.eks-cluster
  ]
}

resource "aws_eks_access_policy_association" "eks_deployer_admin" {
  cluster_name  = var.cluster_name
  principal_arn = aws_eks_access_entry.eks_deployer.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}
*/
// above upgrade for access to terraformVPCcreate

/*
// access entry mentioned in module "eks-cluster" for deployer-role and is not needed as this is already coded in eks cluster 

resource "aws_eks_access_entry" "eks_deployer" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.deployer.arn
  type          = "STANDARD"
  depends_on = [
    module.eks-cluster
  ]
}



resource "aws_eks_access_policy_association" "eks_deployer_admin" {
  cluster_name  = var.cluster_name
  principal_arn = aws_iam_role.deployer.arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
  depends_on = [
    aws_eks_access_entry.eks_deployer
  ]
}
*/