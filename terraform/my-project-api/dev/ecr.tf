module "ecr" {
  source                          = "terraform-aws-modules/ecr/aws"
  version                         = "3.1.0"
  repository_name                 = local.application
  repository_image_tag_mutability = "MUTABLE"


  repository_lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1,
        description  = "Keep last 30 images",
        selection = {
          tagStatus   = "any",
          countType   = "imageCountMoreThan",
          countNumber = 30
        },
        action = {
          type = "expire"
        }
      }
    ]
  })
  tags = {
    Application = local.application
  }
}