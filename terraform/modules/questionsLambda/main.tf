resource "aws_iam_role" "lambda_role" {
  name = "lambda_data_s3_read_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy" "lambda_data_s3_policy" {
  name = "lambda_data_s3_read_policy"
  role = aws_iam_role.lambda_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          var.data_s3_arn,
          "${var.data_s3_arn}/*"
        ]
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name              = "/aws/lambda/QuestionsAPI"
  retention_in_days = 1
}

resource "aws_iam_policy" "lambda_logging_policy" {
  name = "lambda_logging_policy"
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "${aws_cloudwatch_log_group.lambda_log_group.arn}:*"
      }
    ]
  })
}

# Attach custom logging policy to Lambda role
resource "aws_iam_role_policy_attachment" "lambda_logging" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = aws_iam_policy.lambda_logging_policy.arn
}


data "archive_file" "lambda" {
  type        = "zip"
  source_file = "../backend/questions/build/bootstrap"
  output_path = "archive/lambda_function_payload.zip"
}


resource "aws_lambda_function" "function" {
  function_name = "QuestionsAPI"
  description   = "Quiz Game questions API handler"
  role          = aws_iam_role.lambda_role.arn
  handler       = "bootstrap"
  memory_size   = 128

  filename         = data.archive_file.lambda.output_path
  source_code_hash = data.archive_file.lambda.output_base64sha256
  environment {
    variables = {
      BUCKET_NAME = var.data_s3_name
    }
  }

  runtime       = "provided.al2023"
  architectures = ["arm64"]

  depends_on = [aws_cloudwatch_log_group.lambda_log_group]
}

variable "data_s3_name" {
  description = "Backend data S3 bucket name"
  type        = string
}

variable "data_s3_arn" {
  description = "Backend data S3 arn"
  type        = string
}

output "invoke_arn" {
  value = aws_lambda_function.function.invoke_arn
}

output "function_name" {
  value = aws_lambda_function.function.function_name
}

