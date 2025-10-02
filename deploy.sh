#!/bin/bash

# Script de despliegue automatizado para Tacti-Core Infrastructure

set -e  # Exit on any error

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 Iniciando despliegue de Tacti-Core Infrastructure...${NC}"

# Verificar prerrequisitos
echo -e "${YELLOW}🔍 Verificando prerrequisitos...${NC}"

# Verificar Terraform
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}❌ Terraform no está instalado${NC}"
    exit 1
fi

# Verificar AWS CLI
if ! command -v aws &> /dev/null; then
    echo -e "${RED}❌ AWS CLI no está instalado${NC}"
    exit 1
fi

# Verificar credenciales AWS
if ! aws sts get-caller-identity &> /dev/null; then
    echo -e "${YELLOW}🔑 Configurando credenciales AWS...${NC}"
    echo -e "${BLUE}Por favor ingresa tus credenciales de AWS Lab:${NC}"
    
    read -p "AWS Access Key ID: " AWS_ACCESS_KEY_ID
    read -s -p "AWS Secret Access Key: " AWS_SECRET_ACCESS_KEY
    echo ""
    read -s -p "AWS Session Token: " AWS_SESSION_TOKEN
    echo ""
    read -p "AWS Region [us-east-1]: " AWS_REGION
    AWS_REGION=${AWS_REGION:-us-east-1}
    
    # Exportar variables de entorno
    export AWS_ACCESS_KEY_ID
    export AWS_SECRET_ACCESS_KEY
    export AWS_SESSION_TOKEN
    export AWS_DEFAULT_REGION=$AWS_REGION
    
    echo -e "${GREEN}✅ Credenciales configuradas como variables de entorno${NC}"
    
    # Verificar que las credenciales funcionen
    if ! aws sts get-caller-identity &> /dev/null; then
        echo -e "${RED}❌ Error: Credenciales inválidas${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ Credenciales verificadas exitosamente${NC}"
fi

# Verificar JAR del backend
JAR_PATH="../tacticore-backend/target/tacticore-lambda-flat.jar"
if [ ! -f "$JAR_PATH" ]; then
    echo -e "${YELLOW}⚠️  JAR no encontrado en $JAR_PATH${NC}"
    echo -e "${YELLOW}🔧 Compilando backend...${NC}"
    
    cd ../tacticore-backend
    if [ -f "build-lambda-jar.sh" ]; then
        ./build-lambda-jar.sh
    else
        echo -e "${RED}❌ Script build-lambda-jar.sh no encontrado${NC}"
        exit 1
    fi
    cd ../tacticore-terraform
    
    if [ ! -f "$JAR_PATH" ]; then
        echo -e "${RED}❌ Error compilando JAR${NC}"
        exit 1
    fi
fi

echo -e "${GREEN}✅ Prerrequisitos verificados${NC}"

# Verificar archivo de variables
if [ ! -f "terraform.tfvars" ]; then
    echo -e "${YELLOW}⚠️  terraform.tfvars no encontrado${NC}"
    echo -e "${YELLOW}📝 Creando desde ejemplo...${NC}"
    cp terraform.tfvars.example terraform.tfvars
    echo -e "${YELLOW}💡 Edita terraform.tfvars si necesitas personalizar la configuración${NC}"
fi

# Inicializar Terraform
echo -e "${YELLOW}🔧 Inicializando Terraform...${NC}"
terraform init

# Validar configuración
echo -e "${YELLOW}✅ Validando configuración...${NC}"
terraform validate

# Mostrar plan
echo -e "${YELLOW}📋 Generando plan de despliegue...${NC}"
terraform plan

# Confirmar despliegue
echo -e "${BLUE}❓ ¿Continuar con el despliegue? (y/N)${NC}"
read -r response
if [[ ! "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
    echo -e "${YELLOW}⏹️  Despliegue cancelado${NC}"
    exit 0
fi

# Aplicar infraestructura
echo -e "${YELLOW}🚀 Desplegando infraestructura...${NC}"
terraform apply -auto-approve

# Mostrar resultados
echo -e "${GREEN}🎉 ¡Despliegue completado exitosamente!${NC}"
echo ""
echo -e "${BLUE}📊 Información del despliegue:${NC}"
terraform output

echo ""
echo -e "${GREEN}🧪 URLs para probar:${NC}"
API_URL=$(terraform output -raw api_gateway_invoke_url)
echo -e "   • Health Check: ${API_URL}/api/health"
echo -e "   • Usuarios: ${API_URL}/api/users"
echo -e "   • Matches: ${API_URL}/api/matches"
echo -e "   • Dashboard: ${API_URL}/api/dashboard/stats"

echo ""
echo -e "${BLUE}📝 Ejemplo de prueba:${NC}"
echo -e "   curl ${API_URL}/api/health"

echo ""
echo -e "${GREEN}✅ Despliegue completado. ¡Tu API está lista!${NC}"
