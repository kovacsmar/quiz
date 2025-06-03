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

module "questionsLambda" {
  source = "./modules/questionsLambda"

  data_s3_name = module.data_s3.backend_data_S3end_bucket_name
  data_s3_arn  = module.data_s3.backend_bucket_arn
}

module "api_gateway" {
  source = "./modules/ApiGateway"

  lambda_invoke_arn    = module.questionsLambda.invoke_arn
  lambda_function_name = module.questionsLambda.function_name
}

module "frontend_s3" {
  source = "./modules/spaS3"
}

module "cloudfront" {
  source = "./modules/cloudfront"

  frontend_regional_bucket_name = module.frontend_s3.frontend_regional_bucket_name
  frontend_bucket_id            = module.frontend_s3.frontend_bucket_id
  frontend_bucket_arn           = module.frontend_s3.frontend_bucket_arn
}


output "api_endpoint" {
  value = module.api_gateway.api_endpoint
}

output "backendS3" {
  value = module.data_s3.backend_data_S3end_bucket_name
}

output "frontend_bucket" {
  value = module.frontend_s3.frontend_bucket_name
}

output "frontend_endpoint" {
  value = module.cloudfront.cloudfront_domain
}
