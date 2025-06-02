data "archive_file" "lambda" {
  type        = "zip"
  source_file = "../backend/questions/build/bootstrap"
  output_path = "lambda_function_payload.zip"
}


resource "aws_lambda_function" "function" {
  function_name = "QuestionsAPI"
  description   = "Quiz Game questions API handler"
  role          = var.lambda_iam_arn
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

resource "aws_cloudwatch_log_group" "lambda_log_group" {
  name              = "/aws/lambda/QuestionsApi"
  retention_in_days = 1
}

variable "lambda_iam_arn" {
  description = "IAM role arn"
  type        = string
}

variable "data_s3_name" {
  description = "Backend data S3 bucket name"
  type        = string
}

output "invoke_arn" {
  value = aws_lambda_function.function.invoke_arn
}

output "function_name" {
  value = aws_lambda_function.function.function_name
}

