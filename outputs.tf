# Outputs for Tacti-Core Infrastructure

output "api_gateway_url" {
  description = "Base URL of the API Gateway"
  value       = "${aws_api_gateway_rest_api.tacticore_api.execution_arn}/${var.api_stage_name}"
}

output "api_gateway_invoke_url" {
  description = "Invoke URL of the API Gateway"
  value       = "https://${aws_api_gateway_rest_api.tacticore_api.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${var.api_stage_name}"
}

output "lambda_function_name" {
  description = "Name of the Lambda function"
  value       = aws_lambda_function.tacticore_backend.function_name
}

output "lambda_function_arn" {
  description = "ARN of the Lambda function"
  value       = aws_lambda_function.tacticore_backend.arn
}

output "s3_bucket_name" {
  description = "Name of the S3 bucket for Lambda artifacts"
  value       = aws_s3_bucket.lambda_artifacts.id
}

output "s3_bucket_arn" {
  description = "ARN of the S3 bucket for Lambda artifacts"
  value       = aws_s3_bucket.lambda_artifacts.arn
}

output "cloudwatch_log_group" {
  description = "CloudWatch log group for Lambda"
  value       = aws_cloudwatch_log_group.lambda_logs.name
}

# API Endpoints
output "health_check_url" {
  description = "Health check endpoint URL"
  value       = "https://${aws_api_gateway_rest_api.tacticore_api.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${var.api_stage_name}/api/health"
}

output "users_api_url" {
  description = "Users API endpoint URL"
  value       = "https://${aws_api_gateway_rest_api.tacticore_api.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${var.api_stage_name}/api/users"
}

output "matches_api_url" {
  description = "Matches API endpoint URL"
  value       = "https://${aws_api_gateway_rest_api.tacticore_api.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${var.api_stage_name}/api/matches"
}

output "dashboard_stats_url" {
  description = "Dashboard stats API endpoint URL"
  value       = "https://${aws_api_gateway_rest_api.tacticore_api.id}.execute-api.${data.aws_region.current.name}.amazonaws.com/${var.api_stage_name}/api/dashboard/stats"
}

# Resource Information
output "aws_region" {
  description = "AWS region where resources are deployed"
  value       = data.aws_region.current.name
}

output "aws_account_id" {
  description = "AWS account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "lambda_role_arn" {
  description = "ARN of the IAM role used by Lambda"
  value       = data.aws_iam_role.lab_role.arn
}
