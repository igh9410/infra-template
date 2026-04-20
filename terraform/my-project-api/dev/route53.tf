# resource "aws_route53_record" "alb_record" {
#   zone_id = data.aws_route53_zone.zone.id
#   name    = "${local.env}-api.my-project.com"
#   type    = "A"
#   alias {
#     name                   = module.alb.dns_name
#     zone_id                = module.alb.zone_id
#     evaluate_target_health = true
#   }
# }