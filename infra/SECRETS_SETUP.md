# 🔐 Configuración de Secrets - Guía Rápida

## ¿Qué es User Secrets?

User Secrets es un mecanismo seguro en .NET para almacenar credenciales sensibles durante el desarrollo sin exponerlas en el código fuente. Los secrets se guardan encriptados en el perfil del usuario local.

---

## 🚀 Configuración Rápida

### Opción 1: Usar el Script (Recomendado)

#### En PowerShell (Windows)
```powershell
cd infra
.\setup-secrets.ps1
```

#### En Bash (Mac/Linux)
```bash
cd infra
chmod +x setup-secrets.sh
./setup-secrets.sh
```

### Opción 2: Configuración Manual

```bash
cd Infraestructura.AppHost

# PostgreSQL
dotnet user-secrets set "ConnectionStrings:postgres" "Server=localhost;Port=5432;Database=db_integracion;User Id=postgres;Password=postgres"
dotnet user-secrets set "Postgres:User" "postgres"
dotnet user-secrets set "Postgres:Password" "postgres"

# Redis
dotnet user-secrets set "ConnectionStrings:redis" "localhost:6379"
```

---

## 📋 Secrets por Ambiente

### Desarrollo (User Secrets)
- Almacenadas localmente en `%APPDATA%\Microsoft\UserSecrets\` (Windows)
- No se commitean en git
- Específicas por máquina

### Producción (Environment Variables / Key Vault)
```bash
# Docker Compose
export DB_PASSWORD="password_fuerte"
docker-compose up

# Kubernetes
kubectl create secret generic postgres-secrets \
  --from-literal=POSTGRES_PASSWORD="password_fuerte"
```

---

## ✅ Verificar Configuración

```bash
cd Infraestructura.AppHost

# Ver todos los secrets configurados
dotnet user-secrets list

# Ver ubicación del archivo de secrets
dotnet user-secrets path

# Ver un secret específico
dotnet user-secrets list | grep "ConnectionStrings"
```

---

## 🔧 Comandos Útiles

```bash
# Establecer un secret
dotnet user-secrets set "clave" "valor"

# Actualizar un secret
dotnet user-secrets set "clave" "nuevo_valor"

# Eliminar un secret
dotnet user-secrets remove "clave"

# Limpiar todos los secrets (⚠️ cuidado)
dotnet user-secrets clear

# Inicializar user secrets en un proyecto
dotnet user-secrets init --id <ID>
```

---

## 📍 Ubicación de los Archivos

### Windows
```
%APPDATA%\Microsoft\UserSecrets\509dfd36-b761-4eb5-a221-e5b47adcd21f\secrets.json
```

### Mac/Linux
```
~/.microsoft/usersecrets/509dfd36-b761-4eb5-a221-e5b47adcd21f/secrets.json
```

---

## 🔒 Mejores Prácticas

### ✅ Hacer
- ✓ Rotar contraseñas periódicamente
- ✓ Usar contraseñas fuertes en producción
- ✓ Usar diferentes credenciales por ambiente
- ✓ Usar Azure Key Vault en producción
- ✓ Loguear acceso a secrets en auditoría

### ❌ No hacer
- ✗ Hardcodear secrets en el código
- ✗ Commitear archivos `.env`
- ✗ Compartir secrets por chat/email
- ✗ Usar la misma contraseña en todos los ambientes
- ✗ Loguear valores de secrets

---

## 🛠️ Troubleshooting

### "No se encuentran los secrets"

```bash
# Verificar que User Secrets está inicializado
cat Infraestructura.AppHost/Infraestructura.AppHost.csproj | grep UserSecretsId

# Si no tiene UserSecretsId, agregar manualmente:
dotnet user-secrets init --id 509dfd36-b761-4eb5-a221-e5b47adcd21f
```

### "Invalid secrets file"

```bash
# Limpiar y reinicializar
dotnet user-secrets clear
dotnet user-secrets init --id 509dfd36-b761-4eb5-a221-e5b47adcd21f
```

### "Archivo de secrets no accesible"

```bash
# Verificar permisos
ls -la ~/.microsoft/usersecrets/  # Mac/Linux
dir %APPDATA%\Microsoft\UserSecrets\  # Windows

# Reinstalar User Secrets globalmente
dotnet tool update -g dotnet-user-secrets
```

---

## 🔑 Variables de Ambiente por Servicio

### PostgreSQL
- `ConnectionStrings:postgres` - Connection string completo
- `Postgres:User` - Usuario de la BD
- `Postgres:Password` - Contraseña
- `Postgres:Database` - Nombre de la BD
- `Postgres:Port` - Puerto (por defecto 5432)

### Redis
- `ConnectionStrings:redis` - Connection string
- `Redis:Host` - Host/IP
- `Redis:Port` - Puerto (por defecto 6379)
- `Redis:Password` - Contraseña (si aplica)

### Aplicación
- `ENVIRONMENT` - Ambiente (Development/Staging/Production)
- `LOG_LEVEL` - Nivel de logs

---

## 📚 Referencias

- [Microsoft: Safe storage of app secrets in development](https://learn.microsoft.com/en-us/aspnet/core/security/app-secrets)
- [Aspire Documentation](https://learn.microsoft.com/en-us/dotnet/aspire)
- [12 Factor App - Config](https://12factor.net/config)

---

## ❓ Preguntas Frecuentes

**P: ¿Dónde se almacenan los User Secrets?**
R: En una carpeta encriptada en el perfil del usuario local. No se pueden acceder desde otra máquina.

**P: ¿Puedo usar User Secrets en producción?**
R: No. User Secrets es solo para desarrollo. Para producción usa Key Vault, Secrets Manager, etc.

**P: ¿Qué pasa si pierdo mi máquina?**
R: Los secrets se pierden. Es por eso que en producción debes usar un servicio externo.

**P: ¿Se puede recuperar un secret olvidado?**
R: Si. Mirar en `dotnet user-secrets list` o en el archivo secrets.json.

**P: ¿Es seguro comitear el archivo `.env.example`?**
R: Sí, el archivo `.env.example` tiene valores de ejemplo. Nunca comitear el `.env` real.
