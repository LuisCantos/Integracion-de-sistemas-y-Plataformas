# Script para configurar User Secrets para el proyecto Aspire
# Este script guarda las credenciales de forma segura en el almacén de secrets local

$projectPath = "$PSScriptRoot\Infraestructura.AppHost"
$userSecretsId = "509dfd36-b761-4eb5-a221-e5b47adcd21f"

Write-Host "🔐 Configurando User Secrets para Taller Aspire..." -ForegroundColor Cyan

# Navegar a la carpeta del proyecto
Push-Location $projectPath

try {
    # Inicializar user secrets si no existen
    Write-Host "📝 Inicializando user secrets..." -ForegroundColor Yellow
    dotnet user-secrets init --id $userSecretsId --force

    # Configurar credenciales de PostgreSQL
    Write-Host "🐘 Configurando credenciales de PostgreSQL..." -ForegroundColor Yellow
    dotnet user-secrets set "ConnectionStrings:postgres" "Server=localhost;Port=5432;Database=db_integracion;User Id=postgres;Password=postgres"
    dotnet user-secrets set "Postgres:User" "postgres"
    dotnet user-secrets set "Postgres:Password" "postgres"
    dotnet user-secrets set "Postgres:Database" "db_integracion"

    # Configurar credenciales de Redis
    Write-Host "🔴 Configurando credenciales de Redis..." -ForegroundColor Yellow
    dotnet user-secrets set "ConnectionStrings:redis" "localhost:6379"
    dotnet user-secrets set "Redis:Host" "localhost"
    dotnet user-secrets set "Redis:Port" "6379"

    # Listar los secrets configurados
    Write-Host "`n✅ Secrets configurados:" -ForegroundColor Green
    dotnet user-secrets list

    Write-Host "`n✅ User Secrets configurados correctamente!" -ForegroundColor Green
    Write-Host "`n📌 Notas importantes:" -ForegroundColor Cyan
    Write-Host "  - Los secrets se almacenan de forma segura en el equipo local"
    Write-Host "  - Para producción, usar Azure Key Vault o similar"
    Write-Host "  - No comprometer los secrets en el repositorio"
}
catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
    exit 1
}
finally {
    Pop-Location
}
