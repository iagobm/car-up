using Carup.Application.CarAds;

namespace Carup.Application.Abstractions;

public interface ICarImageService
{
    Task<ResolvedImageResult> ResolveForCarAdAsync(CarImageContext context, CancellationToken cancellationToken);
}
