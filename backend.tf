# Backend configuration for Terraform state
# Uncomment and configure after creating the S3 bucket manually

# terraform {
#   backend "s3" {
#     bucket         = "tacticore-terraform-state-UNIQUE-SUFFIX"
#     key            = "tacticore/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "tacticore-terraform-locks"
#   }
# }

# Note: You need to create the S3 bucket and DynamoDB table manually first:
# 
# 1. Create S3 bucket:
#    aws s3 mb s3://tacticore-terraform-state-UNIQUE-SUFFIX --region us-east-1
#    aws s3api put-bucket-versioning --bucket tacticore-terraform-state-UNIQUE-SUFFIX --versioning-configuration Status=Enabled
#    aws s3api put-bucket-encryption --bucket tacticore-terraform-state-UNIQUE-SUFFIX --server-side-encryption-configuration '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'
#
# 2. Create DynamoDB table for locking:
#    aws dynamodb create-table --table-name tacticore-terraform-locks --attribute-definitions AttributeName=LockID,AttributeType=S --key-schema AttributeName=LockID,KeyType=HASH --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 --region us-east-1
#
# 3. Uncomment the backend configuration above
# 4. Run: terraform init -migrate-state
