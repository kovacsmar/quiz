output "backend_data_S3end_bucket_name" {
  value = aws_s3_bucket.backend_data_S3.bucket
}

output "backend_bucket_id" {
  value = aws_s3_bucket.backend_data_S3.id
}


output "backend_bucket_arn" {
  value = aws_s3_bucket.backend_data_S3.arn
}
