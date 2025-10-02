# Variables for Tacti-Core Infrastructure

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project (used for resource naming)"
  type        = string
  default     = "tacticore"
}

variable "lambda_jar_path" {
  description = "Local path to the Lambda JAR file"
  type        = string
  default     = "../tacticore-backend/target/tacticore-lambda-flat.jar"
}

variable "lambda_jar_name" {
  description = "Name of the JAR file in S3"
  type        = string
  default     = "tacticore-backend.jar"
}

variable "lambda_handler" {
  description = "Lambda function handler"
  type        = string
  default     = "com.tacticore.lambda.SpringBootLambdaHandler::handleRequest"
}

variable "lambda_runtime" {
  description = "Lambda runtime"
  type        = string
  default     = "java17"
}

variable "lambda_timeout" {
  description = "Lambda function timeout in seconds"
  type        = number
  default     = 30
}

variable "lambda_memory_size" {
  description = "Lambda function memory size in MB"
  type        = number
  default     = 1024
}

variable "api_stage_name" {
  description = "API Gateway stage name"
  type        = string
  default     = "prod"
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 14
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "lab_role_name" {
  description = "Name of the existing IAM role to use for Lambda (e.g., LabRole in AWS Labs)"
  type        = string
  default     = "LabRole"
}

# Optional: Custom domain configuration
variable "custom_domain_name" {
  description = "Custom domain name for API (optional)"
  type        = string
  default     = ""
}

variable "certificate_arn" {
  description = "ACM certificate ARN for custom domain (optional)"
  type        = string
  default     = ""
}

# Tags
variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Project     = "Tacti-Core"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
