resource "aws_ecr_repository" "ui" {
  name                 = "retail-ui"
  image_tag_mutability = "MUTABLE"
  force_delete         = true

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = merge(local.common_tags, {
    Name = "shopops-retail-ui"
  })
}