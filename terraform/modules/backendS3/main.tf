resource "aws_s3_bucket" "backend_data_S3" {
  bucket_prefix = "dev-backend-data-"
  force_destroy = true
  tags = {
    Name        = "Test"
    Environment = "Dev"
  }
}

resource "aws_s3_bucket_public_access_block" "test_bucket_access" {
  bucket = aws_s3_bucket.backend_data_S3.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}



