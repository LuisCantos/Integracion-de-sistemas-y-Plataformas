using Microsoft.EntityFrameworkCore;
using Microsoft.AspNetCore.OpenApi;

var builder = WebApplication.CreateBuilder(args);

// Agregar servicios de Aspire
builder.AddServiceDefaults();
builder.AddNpgsqlDbContext<LaboratorioDb>("db-integracion");
builder.AddRedisClient("cache-redis");

// Configurar OpenAPI
builder.Services.AddOpenApi();

var app = builder.Build();

// Mapear servicios de Aspire
app.MapDefaultEndpoints();

// Mapear OpenAPI
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

// Mapear endpoints de la API
app.MapGet("/", () => "Hello World!")
    .WithName("Hello");

app.Run();

class LaboratorioDb(DbContextOptions<LaboratorioDb> options) : DbContext(options)
{
}
