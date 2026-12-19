resource "aws_eks_access_policy_association" "eks_deployer_admin" {
  cluster_name  = local.cluster_access.cluster_name
  principal_arn = aws_iam_role.eks_deployer.arn

  policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}