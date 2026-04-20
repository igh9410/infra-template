resource "helm_release" "cluster_autoscaler" {
  name       = "cluster-autoscaler"
  repository = "https://kubernetes.github.io/autoscaler"
  chart      = "cluster-autoscaler"
  namespace  = "kube-system"
  version    = "9.54.1" # 앱 버전은 1.35.0

  values = [
    jsonencode({
      autoDiscovery = {
        clusterName = aws_eks_cluster.this.name
      }
      awsRegion = data.aws_region.current.region
      rbac = {
        serviceAccount = {
          name = "cluster-autoscaler"
          annotations = {
            "eks.amazonaws.com/role-arn" = aws_iam_role.cluster_autoscaler.arn
          }
        }
      }
    })
  ]

  depends_on = [
    aws_eks_node_group.this,
    aws_eks_fargate_profile.this
  ]
}
