using Carup.Shared.Contracts;

namespace Carup.Application.Abstractions;

public interface IFipeCatalogService
{
    Task<IReadOnlyList<VehicleOptionContract>> GetBrandsAsync(string vehicleType, CancellationToken cancellationToken);

    Task<IReadOnlyList<VehicleOptionContract>> GetModelsAsync(string vehicleType, string brandCode, CancellationToken cancellationToken);

    Task<IReadOnlyList<VehicleOptionContract>> GetYearsAsync(string vehicleType, string brandCode, string modelCode, CancellationToken cancellationToken);
}
