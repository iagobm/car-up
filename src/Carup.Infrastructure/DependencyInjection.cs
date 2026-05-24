using Carup.Application.Abstractions;
using Carup.Infrastructure.Authentication;
using Carup.Infrastructure.Fipe;
using Carup.Infrastructure.Images;
using Carup.Infrastructure.Options;
using Carup.Infrastructure.Persistence;
using Carup.Infrastructure.Repositories;
using Carup.Shared.Configuration;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;

namespace Carup.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(this IServiceCollection services, IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("DefaultConnection")
            ?? configuration["CARUP_CONNECTION_STRING"];

        if (string.IsNullOrWhiteSpace(connectionString))
        {
            throw new InvalidOperationException("Connection string 'DefaultConnection' nao configurada.");
        }

        services.Configure<JwtOptions>(configuration.GetSection(JwtOptions.SectionName));
        services.Configure<FipeApiOptions>(configuration.GetSection(FipeApiOptions.SectionName));
        services.Configure<ImageLookupOptions>(configuration.GetSection(ImageLookupOptions.SectionName));

        services.AddDbContext<CarupDbContext>(options => options.UseNpgsql(connectionString));

        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<ICarAdRepository, CarAdRepository>();
        services.AddScoped<IDriverRequestRepository, DriverRequestRepository>();
        services.AddScoped<IPasswordHashService, PasswordHashService>();
        services.AddScoped<IJwtTokenService, JwtTokenService>();

        services
            .AddHttpClient<IFipeCatalogService, FipeCatalogService>((serviceProvider, client) =>
            {
                var options = serviceProvider.GetRequiredService<Microsoft.Extensions.Options.IOptions<FipeApiOptions>>().Value;
                client.BaseAddress = new Uri(options.BaseUrl);
                client.DefaultRequestHeaders.UserAgent.ParseAdd("CarUp/1.0");
            });

        services
            .AddHttpClient<ICarImageService, CarImageService>(client =>
            {
                client.DefaultRequestHeaders.UserAgent.ParseAdd("CarUp/1.0");
            });

        return services;
    }
}
