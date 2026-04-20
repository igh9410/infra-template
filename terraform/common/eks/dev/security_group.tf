resource "aws_security_group" "alb_sg" {
  name        = "${local.name}-alb-sg"
  description = "Security group for EKS cluster ALB"
  vpc_id      = data.terraform_remote_state.vpc.outputs.vpc_id
}

resource "aws_vpc_security_group_ingress_rule" "alb_ingress_http" {
  security_group_id = aws_security_group.alb_sg.id
  description       = "Allow HTTP inbound traffic"
  cidr_ipv4         = "123.123.123.123/32" # 123.123.123.123 ip 제한 조건. NetworkPolicy 에서 막아보려고 했으나 ALB가 NAT 수행하는 과정에서 Client IP 보존이 불가능하여 SG 선에서 제한.
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}


resource "aws_vpc_security_group_egress_rule" "alb_egress_to_nodes" {
  security_group_id            = aws_security_group.alb_sg.id
  description                  = "Allow ALB egress traffic to nodes"
  referenced_security_group_id = module.eks.node_security_group_id
  ip_protocol                  = "-1"
  depends_on = [
    module.eks
  ]
}
