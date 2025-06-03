resource "aws_s3_bucket" "quizgame_frontend" {
  bucket_prefix = "quizgame-frontend"
  force_destroy = true
  tags = {
    Name        = "Test"
    Environment = "Dev"
  }
}

resource "aws_s3_bucket_website_configuration" "website_config" {
  bucket = aws_s3_bucket.quizgame_frontend.id

  index_document {
    suffix = "index.html"
  }
}

resource "aws_s3_bucket_ownership_controls" "website_bucket_ownership" {
  bucket = aws_s3_bucket.quizgame_frontend.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_public_access_block" "quizgame_frontend_access_block" {
  bucket = aws_s3_bucket.quizgame_frontend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "frontend_bucket_name" {
  value = aws_s3_bucket.quizgame_frontend.bucket
}

output "frontend_regional_bucket_name" {
  value = aws_s3_bucket.quizgame_frontend.bucket_regional_domain_name
}

output "frontend_bucket_id" {
  value = aws_s3_bucket.quizgame_frontend.id
}

output "frontend_bucket_arn" {
  value = aws_s3_bucket.quizgame_frontend.arn
}
