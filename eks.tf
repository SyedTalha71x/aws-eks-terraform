module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name                   = local.name
  kubernetes_version     = "1.33"
  region                 = local.region
  endpoint_public_access = true

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.intra_subnets

  eks_managed_node_groups = {
    tws-cluster-node-group = {
      instance_types = ["t2.medium"]
      min_size       = 2
      max_size       = 3
      desired_size   = 2
      capacity_type  = "SPOT"
    }
  }

  tags = {
    Environment = local.env
    Terraform   = "true"
  }
}

resource "aws_eks_addon" "cluster_addons" {
  for_each = { for addon in var.eks_addons : addon.name => addon }

  cluster_name = module.eks.cluster_name
  addon_name   = each.value.name
  addon_version = each.value.version

  depends_on = [
    module.eks.eks_managed_node_groups
  ]
}