using Carup.Application.Abstractions;
using Carup.Domain.Entities;
using Carup.Shared.Exceptions;

namespace Carup.Application.CarAds;

public sealed class CarAdAppService
{
    private readonly ICarAdRepository _carAdRepository;
    private readonly ICarImageService _carImageService;

    public CarAdAppService(ICarAdRepository carAdRepository, ICarImageService carImageService)
    {
        _carAdRepository = carAdRepository;
        _carImageService = carImageService;
    }

    public async Task<IReadOnlyList<CarAdListItemDto>> ListAvailableAsync(CarAdFilters filters, CancellationToken cancellationToken)
    {
        var items = await _carAdRepository.ListAvailableAsync(filters, cancellationToken);

        return items
            .Select(carAd => new CarAdListItemDto(
                carAd.Id,
                carAd.Brand,
                carAd.Model,
                carAd.Year,
                carAd.Color,
                carAd.State,
                carAd.City,
                carAd.DailyPrice,
                carAd.WeeklyPrice,
                carAd.MonthlyPrice,
                carAd.ContractDescription,
                carAd.User?.Name ?? "Anunciante",
                $"/api/car-ads/{carAd.Id}/image",
                carAd.CreatedAt))
            .ToList();
    }

    public async Task CreateAsync(Guid userId, CreateCarAdRequest request, CancellationToken cancellationToken)
    {
        ValidateRequest(request);

        var resolvedImage = await _carImageService.ResolveForCarAdAsync(
            new CarImageContext(
                request.Brand,
                request.Model,
                request.Year,
                request.Color,
                request.ImageContent,
                request.ImageContentType),
            cancellationToken);

        var carAd = CarAd.Create(
            userId,
            request.Brand,
            request.Model,
            request.Year,
            request.Color,
            request.State,
            request.City,
            request.DailyPrice,
            request.WeeklyPrice,
            request.MonthlyPrice,
            request.ContractDescription,
            resolvedImage.Content,
            resolvedImage.ContentType);

        await _carAdRepository.AddAsync(carAd, cancellationToken);
    }

    public async Task<CarAdImageDto?> GetImageAsync(Guid id, CancellationToken cancellationToken)
    {
        var carAd = await _carAdRepository.GetByIdAsync(id, cancellationToken);
        return carAd is null
            ? null
            : new CarAdImageDto(carAd.Id, carAd.ImageContent, carAd.ImageContentType);
    }

    private static void ValidateRequest(CreateCarAdRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.State) ||
            string.IsNullOrWhiteSpace(request.City) ||
            string.IsNullOrWhiteSpace(request.Brand) ||
            string.IsNullOrWhiteSpace(request.Model) ||
            string.IsNullOrWhiteSpace(request.Year) ||
            string.IsNullOrWhiteSpace(request.Color))
        {
            throw AppException.BadRequest("Preencha os dados principais do veiculo.");
        }

        if (request.DailyPrice <= 0 || request.WeeklyPrice <= 0 || request.MonthlyPrice <= 0)
        {
            throw AppException.BadRequest("Os valores sugeridos precisam ser maiores que zero.");
        }

        if (string.IsNullOrWhiteSpace(request.ContractDescription) || request.ContractDescription.Trim().Length < 10)
        {
            throw AppException.BadRequest("Descreva as condicoes do contrato com pelo menos 10 caracteres.");
        }
    }
}
