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
  depends_on = [module.aws_loadbalacer_controller_irsa_role]
}
