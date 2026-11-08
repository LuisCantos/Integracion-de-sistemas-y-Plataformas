# Build stage
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS builder

WORKDIR /build

# Copiar archivos de proyecto
COPY ["Infraestructura.AppHost/Infraestructura.AppHost.csproj", "Infraestructura.AppHost/"]

# Restaurar dependencias
RUN dotnet restore "Infraestructura.AppHost/Infraestructura.AppHost.csproj"

# Copiar código fuente
COPY . .

# Publicar aplicación
RUN dotnet publish "Infraestructura.AppHost/Infraestructura.AppHost.csproj" -c Release -o /app/publish

# Runtime stage
FROM mcr.microsoft.com/dotnet/runtime:10.0

WORKDIR /app

# Copiar aplicación publicada desde build stage
COPY --from=builder /app/publish .

# Exponer puerto (ajustar según necesidad)
EXPOSE 80

# Configurar health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD dotnet /app/Infraestructura.AppHost.dll --health || exit 1

# Punto de entrada
ENTRYPOINT ["dotnet", "Infraestructura.AppHost.dll"]
