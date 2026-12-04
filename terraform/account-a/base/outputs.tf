output "account_id" {
  value = local.account_id
}

output "vpc_id" {
  value = aws_vpc.main.id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "availability_zones" {
  value = local.azs
}

output "ecr_ui_url" {
  value = aws_ecr_repository.ui.repository_url
}