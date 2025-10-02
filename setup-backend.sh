#!/bin/bash

# Script para configurar backend S3 para Terraform state

set -e

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}🗄️  Configurando backend S3 para Terraform state...${NC}"

# Generar sufijo único
UNIQUE_SUFFIX=$(date +%s | tail -c 6)
BUCKET_NAME="tacticore-terraform-state-${UNIQUE_SUFFIX}"
DYNAMODB_TABLE="tacticore-terraform-locks"
REGION="us-east-1"

echo -e "${YELLOW}📦 Creando bucket S3: ${BUCKET_NAME}${NC}"

# Crear bucket S3
aws s3 mb s3://${BUCKET_NAME} --region ${REGION}

# Habilitar versionado
aws s3api put-bucket-versioning \
    --bucket ${BUCKET_NAME} \
    --versioning-configuration Status=Enabled

# Habilitar encriptación
aws s3api put-bucket-encryption \
    --bucket ${BUCKET_NAME} \
    --server-side-encryption-configuration '{
        "Rules": [{
            "ApplyServerSideEncryptionByDefault": {
                "SSEAlgorithm": "AES256"
            }
        }]
    }'

# Bloquear acceso público
aws s3api put-public-access-block \
    --bucket ${BUCKET_NAME} \
    --public-access-block-configuration \
    BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

echo -e "${GREEN}✅ Bucket S3 creado y configurado${NC}"

echo -e "${YELLOW}🔒 Creando tabla DynamoDB para locks: ${DYNAMODB_TABLE}${NC}"

# Crear tabla DynamoDB para locks
aws dynamodb create-table \
    --table-name ${DYNAMODB_TABLE} \
    --attribute-definitions AttributeName=LockID,AttributeType=S \
    --key-schema AttributeName=LockID,KeyType=HASH \
    --provisioned-throughput ReadCapacityUnits=5,WriteCapacityUnits=5 \
    --region ${REGION}

echo -e "${GREEN}✅ Tabla DynamoDB creada${NC}"

echo -e "${YELLOW}📝 Actualizando configuración de backend...${NC}"

# Actualizar backend.tf
cat > backend.tf << EOF
# Backend configuration for Terraform state
terraform {
  backend "s3" {
    bucket         = "${BUCKET_NAME}"
    key            = "tacticore/terraform.tfstate"
    region         = "${REGION}"
    encrypt        = true
    dynamodb_table = "${DYNAMODB_TABLE}"
  }
}
EOF

echo -e "${GREEN}✅ Configuración de backend actualizada${NC}"

echo -e "${BLUE}📋 Información del backend:${NC}"
echo -e "   • Bucket S3: ${BUCKET_NAME}"
echo -e "   • Tabla DynamoDB: ${DYNAMODB_TABLE}"
echo -e "   • Región: ${REGION}"

echo ""
echo -e "${YELLOW}🔄 Para migrar el state existente, ejecuta:${NC}"
echo -e "   terraform init -migrate-state"

echo ""
echo -e "${GREEN}🎉 ¡Backend S3 configurado exitosamente!${NC}"
