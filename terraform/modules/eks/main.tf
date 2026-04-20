data "aws_caller_identity" "current" {}

resource "aws_eks_cluster" "this" {
  name     = "${var.name}-cluster"
  role_arn = aws_iam_role.eks_cluster.arn
  version  = var.eks_version

  vpc_config {
    subnet_ids              = var.private_subnet_ids
    endpoint_private_access = true
    endpoint_public_access  = true
    security_group_ids      = [aws_security_group.eks_cluster.id]
  }

  access_config {
    authentication_mode                         = var.authentication_mode
    bootstrap_cluster_creator_admin_permissions = false # 클러스터 생성하는 IAM User가 default로 클러스터 어드민 권한 부여되기에 비활성화 및 admin_users 변수에 명시된 IAM User에게만 어드민 권한 부여
  }

  tags = merge(var.tags, {
    Project = var.name
  })
}

resource "aws_iam_openid_connect_provider" "this" {
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.this.certificates[0].sha1_fingerprint]
  url             = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

data "tls_certificate" "this" {
  url = aws_eks_cluster.this.identity[0].oidc[0].issuer
}

resource "aws_launch_template" "this" {
  name_prefix = "${var.name}-node-"
  description = "Default launch template for EKS managed node groups"

  vpc_security_group_ids = [aws_security_group.node.id]

  update_default_version = true

  tag_specifications {
    resource_type = "instance"
    tags = merge(var.tags, {
      Name = "${var.name}-node"
    })
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_eks_access_entry" "this" {
  for_each = var.access_entries

  cluster_name      = aws_eks_cluster.this.name
  principal_arn     = each.value.principal_arn
  kubernetes_groups = each.value.kubernetes_groups
  type              = each.value.type

  tags = var.tags
}

resource "aws_eks_access_entry" "admin" {
  for_each = toset(var.admin_users)

  cluster_name  = aws_eks_cluster.this.name
  principal_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:user/${each.value}"
  type          = "STANDARD"

  tags = var.tags
}

resource "aws_eks_access_policy_association" "admin" {
  for_each = toset(var.admin_users)

  cluster_name  = aws_eks_cluster.this.name
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
  principal_arn = aws_eks_access_entry.admin[each.value].principal_arn

  access_scope {
    type = "cluster"
  }
}

resource "aws_eks_access_policy_association" "this" {
  for_each = {
    for pair in flatten([
      for entry_key, entry in var.access_entries : [
        for policy_key, policy in entry.policy_associations : {
          entry_key  = entry_key
          policy_key = policy_key
          policy     = policy
        }
      ]
    ]) : "${pair.entry_key}-${pair.policy_key}" => pair
  }

  cluster_name  = aws_eks_cluster.this.name
  policy_arn    = each.value.policy.policy_arn
  principal_arn = var.access_entries[each.value.entry_key].principal_arn

  access_scope {
    type       = each.value.policy.access_scope.type
    namespaces = each.value.policy.access_scope.namespaces
  }
}

resource "aws_eks_addon" "this" {
  for_each = var.addons

  cluster_name                = aws_eks_cluster.this.name
  addon_name                  = each.key
  addon_version               = each.value.addon_version
  resolve_conflicts_on_update = each.value.resolve_conflicts
  service_account_role_arn    = each.value.service_account_role_arn
  configuration_values        = each.value.configuration_values
  depends_on = [
    aws_eks_fargate_profile.this # CoreDNS는 Fargate 프로필에 의존하므로 먼저 생성되어야 함
  ]
  tags = var.tags
}

# Managed Node Groups
resource "aws_iam_instance_profile" "this" {
  count = length(var.node_groups) > 0 ? 1 : 0
  name  = "${var.name}-node-instance-profile"
  role  = aws_iam_role.eks_node.name

  tags = var.tags
}

resource "aws_eks_node_group" "this" {
  for_each = var.node_groups

  cluster_name    = aws_eks_cluster.this.name
  node_group_name = try(each.value.node_group_name, null) != null ? each.value.node_group_name : each.key
  node_role_arn   = aws_iam_role.eks_node.arn
  subnet_ids      = try(each.value.subnet_ids, null) != null ? each.value.subnet_ids : var.private_subnet_ids
  version         = var.eks_version
  ami_type = try(each.value.ami_type, null) != null ? each.value.ami_type : (
    length(regexall("^[a-z][0-9]g\\.", try(each.value.instance_types[0], ""))) > 0 ? "AL2023_ARM_64_STANDARD" : "AL2023_x86_64_STANDARD"
  )
  instance_types = each.value.instance_types
  capacity_type  = each.value.capacity_type

  scaling_config {
    desired_size = each.value.desired_size
    min_size     = each.value.min_size
    max_size     = each.value.max_size
  }

  launch_template {
    id      = aws_launch_template.this.id
    version = aws_launch_template.this.latest_version
  }

  update_config {
    max_unavailable = each.value.max_unavailable
  }

  labels = each.value.labels

  dynamic "taint" {
    for_each = each.value.taints != null ? each.value.taints : []
    content {
      key    = taint.value.key
      value  = taint.value.value
      effect = taint.value.effect
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.node_AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.node_AmazonEC2ContainerRegistryReadOnly,
    aws_iam_role_policy_attachment.node_AmazonEKS_CNI_Policy
  ]

  tags = merge(var.tags, {
    "k8s.io/cluster-autoscaler/enabled" : "true",
    "k8s.io/cluster-autoscaler/${aws_eks_cluster.this.name}" : "owned"
  })
}
