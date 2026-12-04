output "account_id" {
  value = local.account_id
}

output "carts_table_name" {
  value = aws_dynamodb_table.carts.name
}

output "incidents_table_name" {
  value = aws_dynamodb_table.incidents.name
}

output "incidents_bucket_name" {
  value = "shopops-incidents-${local.account_id}"
}