output "state_bucket_name" {
  value = aws_s3_bucket.tf_state.id
}

output "lock_table_name" {
  value = try(aws_dynamodb_table.tf_lock[0].name, null)
}
