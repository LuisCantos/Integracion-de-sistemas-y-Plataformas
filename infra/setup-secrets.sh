#!/bin/bash
# Script para configurar User Secrets en sistemas Unix/Linux/Mac

PROJECT_PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/Infraestructura.AppHost"
USER_SECRETS_ID="509dfd36-b761-4eb5-a221-e5b47adcd21f"

echo "🔐 Configurando User Secrets para Taller Aspire..."

# Navegar a la carpeta del proyecto
cd "$PROJECT_PATH" || exit 1

# Inicializar user secrets
echo "📝 Inicializando user secrets..."
dotnet user-secrets init --id "$USER_SECRETS_ID" --force

# Configurar PostgreSQL
echo "🐘 Configurando credenciales de PostgreSQL..."
dotnet user-secrets set "ConnectionStrings:postgres" "Server=localhost;Port=5432;Database=db_integracion;User Id=postgres;Password=postgres"
dotnet user-secrets set "Postgres:User" "postgres"
dotnet user-secrets set "Postgres:Password" "postgres"
dotnet user-secrets set "Postgres:Database" "db_integracion"

# Configurar Redis
echo "🔴 Configurando credenciales de Redis..."
dotnet user-secrets set "ConnectionStrings:redis" "localhost:6379"
dotnet user-secrets set "Redis:Host" "localhost"
dotnet user-secrets set "Redis:Port" "6379"

# Listar secrets
echo ""
echo "✅ Secrets configurados:"
dotnet user-secrets list

echo ""
echo "✅ User Secrets configurados correctamente!"
echo ""
echo "📌 Notas importantes:"
echo "  - Los secrets se almacenan de forma segura en el equipo local"
echo "  - Para producción, usar Azure Key Vault o similar"
echo "  - No comprometer los secrets en el repositorio"
