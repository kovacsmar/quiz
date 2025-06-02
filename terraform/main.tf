terraform {
  backend "s3" {
    # goblininahat-quizgame-tf-state
    bucket       = "goblininahat-quizgame-tf-state"
    key          = "quizgame.tfstate"
    use_lockfile = true
    region       = "eu-central-1"
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.98"
    }
    archive = {
      source = "hashicorp/archive"
    }
  }

  required_version = ">= 1.12.1"
}

provider "aws" {
  region = "eu-central-1"
}

module "data_s3" {
  source = "./modules/backendS3"
}

module "backend_lambda_iam" {
  source = "./modules/lambdaIAM"

  data_s3_arn = module.data_s3.backend_bucket_arn
}

module "questionsLambda" {
  source = "./modules/questionsLambda"

  data_s3_name   = module.data_s3.backend_data_S3end_bucket_name
  lambda_iam_arn = module.backend_lambda_iam.lambda_role_arn
}

module "api_gateway" {
  source = "./modules/ApiGateway"

  lambda_invoke_arn    = module.questionsLambda.invoke_arn
  lambda_function_name = module.questionsLambda.function_name
}


output "api_endpoint" {
  value = module.api_gateway.api_endpoint
}

output "backendS3" {
  value = module.data_s3.backend_data_S3end_bucket_name
}
