using Carup.Application.CarAds;
using Carup.Domain.Entities;

namespace Carup.Application.Abstractions;

public interface ICarAdRepository
{
    Task AddAsync(CarAd carAd, CancellationToken cancellationToken);

    Task<CarAd?> GetByIdAsync(Guid id, CancellationToken cancellationToken);

    Task<IReadOnlyList<CarAd>> ListAvailableAsync(CarAdFilters filters, CancellationToken cancellationToken);
}
