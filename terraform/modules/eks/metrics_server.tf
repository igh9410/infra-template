resource "helm_release" "metrics_server" {
  name       = "metrics-server"
  repository = "https://kubernetes-sigs.github.io/metrics-server/"
  chart      = "metrics-server"
  namespace  = "kube-system"
  version    = "3.12.2" # 최신버전은 3.13.0 이나 안정성 고려하여 3.12.2 사용

  values = [
    jsonencode({
      args = [
        "--kubelet-insecure-tls"
      ]
    })
  ]

  depends_on = [
    aws_eks_node_group.this,
    aws_eks_fargate_profile.this
  ]
}
