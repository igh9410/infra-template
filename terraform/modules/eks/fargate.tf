resource "aws_eks_fargate_profile" "this" {
  for_each = merge(
    {
      kube-system = {
        fargate_profile_name = "system-components"
        selectors = [
          {
            namespace = "kube-system"
            labels    = { "k8s-app" = "kube-dns" }
          },
          {
            namespace = "kube-system"
            labels    = { "app.kubernetes.io/name" = "aws-load-balancer-controller" }
          },
          { namespace = "karpenter" } # Karpenter는 이 과제에선 안 쓰지만 혹시 쓸 경우 대비하여 추가. Karpenter는 최근 버전부터는 kube-system 네임스페이스에 설치되나 
          # karpenter 컨트롤러 아닌 리소스들은 karpenter 네임스페이스에서 구동하는 것 고려
        ]
      }
    },
    var.fargate_profiles
  )

  cluster_name           = aws_eks_cluster.this.name
  fargate_profile_name   = try(each.value.fargate_profile_name, null) != null ? each.value.fargate_profile_name : each.key
  pod_execution_role_arn = aws_iam_role.fargate.arn
  subnet_ids             = try(each.value.subnet_ids, null) != null ? each.value.subnet_ids : var.private_subnet_ids

  dynamic "selector" {
    for_each = each.value.selectors
    content {
      namespace = selector.value.namespace
      labels    = try(selector.value.labels, null)
    }
  }

  tags = var.tags
}