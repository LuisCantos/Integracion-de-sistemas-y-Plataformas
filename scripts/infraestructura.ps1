#Descarga de imagenes
docker pull redis:7-alpine
docker pull postgres:16-alpine
docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.ID}}\t{{.Size}}"

#volumenes
docker volume create vol_redis_datos
docker volume ls
docker volume inspect vol_redis_datos

#eliminacion y ejecucion de contenedores
docker run -d --name infra-redis -p 6379:6379 -v vol_redis_datos:/data --restart unless-stopped redis:7-alpine redis-server --appendonly yes
docker logs -f --tail 30 infra-redis
docker cp infra-redis:/data/appendonlydir/ .backup_redis
docker rm -f infra-redis
docker run -d --name infra-redis-recuperado -p 6379:6379 -v vol_redis_datos:/data --restart unless-stopped redis:7-alpine redis-server --appendonly yes
docker rm -f infra-redis-recuperado

#validicacion de conectividad a la red y persistencia de datos (exec)
docker exec -it infra-redis sh
docker exec infra-redis-recuperado redis-cli GET asignatura
docker exec infra-redis-recuperado redis-cli GET estudiante

# Estado de los conetenedores activos
docker ps
docker ps -a
docker ps -q
