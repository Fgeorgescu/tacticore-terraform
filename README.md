# Tacti-Core Terraform Infrastructure

Este proyecto contiene la infraestructura como código (IaC) para desplegar el backend de Tacti-Core en AWS usando Terraform.

## 🏗️ Arquitectura

La infraestructura incluye:

- **AWS Lambda**: Función serverless con Spring Boot
- **API Gateway**: REST API público con proxy integration
- **S3 Bucket**: Almacenamiento del JAR de Lambda
- **CloudWatch**: Logs y monitoreo
- **IAM**: Roles y políticas de seguridad

## 📋 Prerrequisitos

1. **Terraform** >= 1.0 instalado
2. **AWS CLI** configurado con credenciales
3. **JAR del backend** compilado en `../tacticore-backend/target/tacticore-lambda-flat.jar`

## 🚀 Despliegue

### Opción 1: Script automatizado (Recomendado)

El proyecto incluye un script `deploy.sh` que automatiza todo el proceso de despliegue:

```bash
# Hacer ejecutable el script
chmod +x deploy.sh

# Ejecutar despliegue automatizado
./deploy.sh
```

**¿Qué hace el script `deploy.sh`?**

1. **Verificación de prerrequisitos**: Comprueba que Terraform y AWS CLI estén instalados
2. **Configuración de credenciales**: Si no están configuradas, solicita interactivamente las credenciales de AWS Lab y las configura como variables de entorno
3. **Compilación automática**: Si no encuentra el JAR del backend, lo compila automáticamente
4. **Configuración inicial**: Crea `terraform.tfvars` desde el ejemplo si no existe
5. **Inicialización**: Ejecuta `terraform init` y `terraform validate`
6. **Preview**: Muestra el plan de despliegue con `terraform plan`
7. **Confirmación**: Solicita confirmación antes de aplicar los cambios
8. **Despliegue**: Ejecuta `terraform apply -auto-approve`
9. **Resultados**: Muestra todas las URLs y endpoints generados para pruebas

### Opción 2: Despliegue manual

Si prefieres control manual sobre cada paso:

#### 1. Configurar variables

```bash
# Copiar archivo de ejemplo
cp terraform.tfvars.example terraform.tfvars

# Editar variables según tu entorno
nano terraform.tfvars
```

#### 2. Inicializar Terraform

```bash
terraform init
```

#### 3. Planificar despliegue

```bash
terraform plan
```

#### 4. Aplicar infraestructura

```bash
terraform apply
```

#### 5. Obtener URLs

```bash
# Ver todas las salidas
terraform output

# URL específica de la API
terraform output api_gateway_invoke_url
```

## 🧪 Probar la API

Una vez desplegada, puedes probar los endpoints:

```bash
# Health check
curl https://YOUR-API-ID.execute-api.us-east-1.amazonaws.com/prod/api/health

# Usuarios
curl https://YOUR-API-ID.execute-api.us-east-1.amazonaws.com/prod/api/users

# Usuario específico
curl https://YOUR-API-ID.execute-api.us-east-1.amazonaws.com/prod/api/users/flameZ

# Matches
curl https://YOUR-API-ID.execute-api.us-east-1.amazonaws.com/prod/api/matches

# Dashboard stats
curl https://YOUR-API-ID.execute-api.us-east-1.amazonaws.com/prod/api/dashboard/stats
```

## 📁 Estructura del proyecto

```
tacticore-terraform/
├── main.tf                    # Recursos principales
├── variables.tf               # Definición de variables
├── outputs.tf                 # Salidas del despliegue
├── terraform.tfvars.example   # Ejemplo de variables
└── README.md                  # Esta documentación
```

## 🔧 Variables principales

| Variable | Descripción | Valor por defecto |
|----------|-------------|-------------------|
| `aws_region` | Región de AWS | `us-east-1` |
| `project_name` | Nombre del proyecto | `tacticore` |
| `lambda_jar_path` | Ruta al JAR local | `../tacticore-backend/target/tacticore-lambda-flat.jar` |
| `lambda_memory_size` | Memoria de Lambda (MB) | `1024` |
| `lambda_timeout` | Timeout de Lambda (seg) | `30` |
| `api_stage_name` | Stage de API Gateway | `prod` |

## 📊 Outputs importantes

- `api_gateway_invoke_url`: URL base de la API
- `health_check_url`: Endpoint de health check
- `users_api_url`: Endpoint de usuarios
- `lambda_function_name`: Nombre de la función Lambda
- `s3_bucket_name`: Bucket de artefactos

## 🔄 Actualizar el backend

Para actualizar el JAR del backend:

1. Compilar nuevo JAR en el proyecto backend
2. Ejecutar `terraform apply` (detectará el cambio automáticamente)

## 🗄️ Gestión del State de Terraform

### Estado actual: Local
Por defecto, el estado se guarda localmente en `terraform.tfstate`. Esto es adecuado para desarrollo individual.

### Configurar backend S3 (Recomendado para producción)

Para un entorno más robusto y colaborativo:

```bash
# Configurar backend S3 automáticamente
./setup-backend.sh

# Migrar state existente (si ya tienes infraestructura desplegada)
terraform init -migrate-state
```

**Beneficios del backend S3:**
- ✅ **State compartido**: Múltiples desarrolladores pueden trabajar
- ✅ **Backup automático**: Versionado en S3
- ✅ **Locking**: Previene modificaciones concurrentes con DynamoDB
- ✅ **Encriptación**: State encriptado en reposo
- ✅ **Seguridad**: Acceso controlado via IAM

### Archivos de state (no versionar)
El `.gitignore` ya excluye:
- `*.tfstate`
- `*.tfstate.*`
- `.terraform/`

## 🧹 Limpiar recursos

```bash
terraform destroy
```

## 🔒 Seguridad

- El bucket S3 tiene encriptación habilitada
- IAM roles con permisos mínimos necesarios
- CORS configurado para desarrollo (ajustar para producción)

## 📝 Notas

- Los logs de Lambda se almacenan en CloudWatch con retención de 14 días
- El bucket S3 tiene versionado habilitado
- La API Gateway está configurada como regional
- CORS está habilitado para todos los orígenes (ajustar para producción)

## 🐛 Troubleshooting

### Error: JAR no encontrado
```bash
# Verificar que el JAR existe
ls -la ../tacticore-backend/target/tacticore-lambda-flat.jar

# Si no existe, compilar el backend
cd ../tacticore-backend && ./build-lambda-jar.sh
```

### Error: Credenciales AWS
```bash
# Verificar configuración
aws sts get-caller-identity

# Configurar si es necesario
aws configure
```

### Error: Terraform state
```bash
# Reinicializar si hay problemas
terraform init -reconfigure
```
# tacticore-terraform
