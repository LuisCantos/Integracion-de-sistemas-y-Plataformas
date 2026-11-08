var builder = DistributedApplication.CreateBuilder(args);

var cache = builder
        .AddRedis("cache-redis")
        .WithImageTag("7-alpine")
        .WithDataVolume("aspire_redis_datos");
var postgres = builder
        .AddPostgres("servidor-postgres")
        .WithImageTag("16-alpine")
        .WithDataVolume("aspire_postgres_datos");
var db = postgres.AddDatabase("db-integracion", "db_integracion");
var api = builder
    .AddProject<Projects.Laboratorio_Api>("api-laboratorio")
    .WithReference(db)
    .WithReference(cache)
    .WaitFor(db)
    .WaitFor(cache);

builder.Build().Run();
