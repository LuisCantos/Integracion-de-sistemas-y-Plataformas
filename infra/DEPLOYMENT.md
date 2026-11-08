# 🚀 Guía de Despliegue - Taller Aspire

## Contenido

- [Configuración de Secrets](#configuración-de-secrets)
- [Despliegue Local con Docker Compose](#despliegue-local-con-docker-compose)
- [Despliegue en Kubernetes](#despliegue-en-kubernetes)

---

## Configuración de Secrets

### User Secrets (Desarrollo Local)

Los User Secrets se almacenan de forma segura en el equipo local sin ser comprometidos en el repositorio.

#### Opción 1: Usar el Script PowerShell

```powershell
# En PowerShell
cd infra
.\setup-secrets.ps1
```

#### Opción 2: Configuración Manual

```bash
cd Infraestructura.AppHost

# PostgreSQL
dotnet user-secrets set "ConnectionStrings:postgres" "Server=localhost;Port=5432;Database=db_integracion;User Id=postgres;Password=postgres"
dotnet user-secrets set "Postgres:Password" "your_password_here"

# Redis
dotnet user-secrets set "ConnectionStrings:redis" "localhost:6379"

# Listar todos los secrets
dotnet user-secrets list

# Eliminar un secret
dotnet user-secrets remove "Postgres:Password"

# Limpiar todos los secrets
dotnet user-secrets clear
```

### Variables de Entorno

Para despliegues en contenedores, crear un archivo `.env` en la carpeta `infra`:

```bash
# Copiar el archivo de ejemplo
cp .env.example .env

# Editar con las credenciales reales
# .env
DB_NAME=db_integracion
DB_USER=postgres
DB_PASSWORD=your_secure_password_here
REDIS_PASSWORD=
ENVIRONMENT=Production
LOG_LEVEL=Information
```

⚠️ **Importante**: Nunca agregar `.env` al repositorio. Ya está en `.gitignore`.

---

## Despliegue Local con Docker Compose

### Prerrequisitos

- Docker Desktop instalado
- Docker Compose v2 o superior

### Pasos

#### 1. Preparar variables de entorno

```bash
cd infra
cp .env.example .env
# Editar .env con credenciales reales
```

#### 2. Iniciar servicios

```bash
cd infra

# Iniciar todos los servicios en background
docker-compose up -d

# Ver logs en tiempo real
docker-compose logs -f

# Detener servicios
docker-compose down

# Limpiar volúmenes (⚠️ elimina datos)
docker-compose down -v
```

#### 3. Verificar estado

```bash
# Listar contenedores
docker-compose ps

# Conexión a PostgreSQL
psql -h localhost -U postgres -d db_integracion

# Conexión a Redis
redis-cli -h localhost ping
```

### Comandos útiles

```bash
# Ver logs de un servicio específico
docker-compose logs postgres
docker-compose logs redis

# Reiniciar un servicio
docker-compose restart postgres

# Reconstruir imágenes
docker-compose build --no-cache

# Parar servicios sin eliminarlos
docker-compose stop

# Reanudar servicios
docker-compose start
```

---

## Despliegue en Kubernetes

### Prerrequisitos

- Kubernetes cluster (minikube, AKS, GKE, etc.)
- `kubectl` configurado
- Acceso al cluster

### Pasos

#### 1. Crear el namespace y secrets

```bash
# Aplicar el manifesto (crea namespace, secrets, deployments, servicios)
kubectl apply -f k8s-manifest.yaml

# Verificar que se creó el namespace
kubectl get namespaces

# Verificar los secrets
kubectl get secrets -n taller-aspire
```

#### 2. Actualizar credenciales en el manifesto

Editar `k8s-manifest.yaml` y reemplazar:

```yaml
stringData:
  POSTGRES_PASSWORD: your_secure_password_here  # ← Cambiar esto
```

Luego aplicar el cambio:

```bash
kubectl apply -f k8s-manifest.yaml
```

#### 3. Monitorear despliegues

```bash
# Ver estado de los deployments
kubectl get deployments -n taller-aspire

# Ver pods
kubectl get pods -n taller-aspire

# Ver servicios
kubectl get services -n taller-aspire

# Ver logs de PostgreSQL
kubectl logs -n taller-aspire -l app=postgres

# Ver logs de Redis
kubectl logs -n taller-aspire -l app=redis
```

#### 4. Acceder a los servicios

```bash
# Port forwarding para PostgreSQL
kubectl port-forward -n taller-aspire svc/postgres-service 5432:5432

# Port forwarding para Redis
kubectl port-forward -n taller-aspire svc/redis-service 6379:6379

# Luego conectar localmente:
# psql -h localhost -U postgres -d db_integracion
# redis-cli -h localhost
```

#### 5. Eliminar despliegue

```bash
# Eliminar recursos (mantiene datos si usan storage)
kubectl delete -f k8s-manifest.yaml

# Eliminar TODO incluyendo volúmenes
kubectl delete namespace taller-aspire
```

### Personalizaciones para K8s

Para ambientes diferentes, crear variantes del manifesto:

- `k8s-manifest-dev.yaml` - Desarrollo
- `k8s-manifest-staging.yaml` - Staging
- `k8s-manifest-prod.yaml` - Producción

---

## Estructura de Archivos

```
infra/
├── Infraestructura.AppHost/
│   ├── AppHost.cs
│   ├── Infraestructura.AppHost.csproj
│   └── appsettings.json
├── docker-compose.yml          # Docker Compose para desarrollo/producción
├── .env.example                # Template de variables de entorno
├── k8s-manifest.yaml           # Kubernetes manifest
├── setup-secrets.ps1           # Script para configurar User Secrets
└── DEPLOYMENT.md               # Esta documentación
```

---

## Mejores Prácticas de Seguridad

### ✅ Hacer

- ✓ Usar User Secrets en desarrollo local
- ✓ Usar Azure Key Vault / AWS Secrets Manager en producción
- ✓ Rotar credenciales regularmente
- ✓ Usar HTTPS en producción
- ✓ Implementar network policies en K8s
- ✓ Usar secrets encriptados en CI/CD

### ❌ No hacer

- ✗ Nunca commitear `.env` o `secrets.json`
- ✗ Nunca hardcodear credenciales en el código
- ✗ Nunca usar la misma contraseña en todos los ambientes
- ✗ Nunca loguear información sensible
- ✗ Nunca compartir secrets por chat/email

---

## Troubleshooting

### Docker Compose

```bash
# Contenedor no inicia
docker-compose logs postgres

# Puerto ya en uso
# Cambiar en docker-compose.yml: "5432:5432" → "5433:5432"

# Eliminar volúmenes problemáticos
docker volume rm infra_aspire_postgres_datos
```

### Kubernetes

```bash
# Pod no inicia
kubectl describe pod -n taller-aspire <pod-name>

# Secret no se aplica
kubectl get secret -n taller-aspire postgres-secrets -o yaml

# PersistentVolume no monta
kubectl get pv,pvc -n taller-aspire
```

### User Secrets

```bash
# Ver ubicación de secrets
dotnet user-secrets path

# Verificar ID del proyecto
cat Infraestructura.AppHost/Infraestructura.AppHost.csproj | grep UserSecretsId
```

---

## Variables de Conexión

### ConnectionStrings

```
Server=servidor-postgres;Port=5432;Database=db_integracion;User Id=postgres;Password=password
```

### Redis

```
localhost:6379
```

---

## Contacto y Soporte

Para preguntas o problemas, revisar:
- [Documentación oficial de Aspire](https://learn.microsoft.com/en-us/dotnet/aspire)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Kubernetes Documentation](https://kubernetes.io/docs/)
