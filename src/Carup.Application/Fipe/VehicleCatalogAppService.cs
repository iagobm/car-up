using Carup.Application.Abstractions;
using Carup.Shared.Contracts;
using Carup.Shared.Exceptions;

namespace Carup.Application.Fipe;

public sealed class VehicleCatalogAppService
{
    private readonly IFipeCatalogService _fipeCatalogService;

    public VehicleCatalogAppService(IFipeCatalogService fipeCatalogService)
    {
        _fipeCatalogService = fipeCatalogService;
    }

    public Task<IReadOnlyList<VehicleOptionContract>> GetBrandsAsync(string vehicleType, CancellationToken cancellationToken) =>
        _fipeCatalogService.GetBrandsAsync(NormalizeVehicleType(vehicleType), cancellationToken);

    public Task<IReadOnlyList<VehicleOptionContract>> GetModelsAsync(string vehicleType, string brandCode, CancellationToken cancellationToken) =>
        _fipeCatalogService.GetModelsAsync(NormalizeVehicleType(vehicleType), brandCode, cancellationToken);

    public Task<IReadOnlyList<VehicleOptionContract>> GetYearsAsync(string vehicleType, string brandCode, string modelCode, CancellationToken cancellationToken) =>
        _fipeCatalogService.GetYearsAsync(NormalizeVehicleType(vehicleType), brandCode, modelCode, cancellationToken);

    private static string NormalizeVehicleType(string? vehicleType)
    {
        var normalized = string.IsNullOrWhiteSpace(vehicleType)
            ? "cars"
            : vehicleType.Trim().ToLowerInvariant();

        if (normalized is not ("cars" or "motorcycles" or "trucks"))
        {
            throw AppException.BadRequest("Tipo de veiculo invalido.");
        }

        return normalized;
    }
}
