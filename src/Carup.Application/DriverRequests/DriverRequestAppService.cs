using Carup.Application.Abstractions;
using Carup.Domain.Entities;
using Carup.Shared.Exceptions;

namespace Carup.Application.DriverRequests;

public sealed class DriverRequestAppService
{
    private readonly IDriverRequestRepository _driverRequestRepository;

    public DriverRequestAppService(IDriverRequestRepository driverRequestRepository)
    {
        _driverRequestRepository = driverRequestRepository;
    }

    public async Task<IReadOnlyList<DriverRequestListItemDto>> ListAvailableAsync(DriverRequestFilters filters, CancellationToken cancellationToken)
    {
        var items = await _driverRequestRepository.ListAvailableAsync(filters, cancellationToken);

        return items
            .Select(item => new DriverRequestListItemDto(
                item.Id,
                item.DriverName,
                item.State,
                item.City,
                item.AcceptedVehicleTypes,
                item.MinimumYear,
                item.AcceptedDailyPrice,
                item.AcceptedWeeklyPrice,
                item.AcceptedMonthlyPrice,
                item.Notes,
                item.CreatedAt))
            .ToList();
    }

    public async Task CreateAsync(Guid userId, CreateDriverRequestRequest request, CancellationToken cancellationToken)
    {
        ValidateRequest(request);

        var driverRequest = DriverRequest.Create(
            userId,
            request.DriverName,
            request.State,
            request.City,
            request.AcceptedVehicleTypes,
            request.MinimumYear,
            request.AcceptedDailyPrice,
            request.AcceptedWeeklyPrice,
            request.AcceptedMonthlyPrice,
            request.Notes);

        await _driverRequestRepository.AddAsync(driverRequest, cancellationToken);
    }

    private static void ValidateRequest(CreateDriverRequestRequest request)
    {
        if (string.IsNullOrWhiteSpace(request.DriverName) ||
            string.IsNullOrWhiteSpace(request.State) ||
            string.IsNullOrWhiteSpace(request.City) ||
            string.IsNullOrWhiteSpace(request.AcceptedVehicleTypes))
        {
            throw AppException.BadRequest("Preencha os dados principais da busca.");
        }

        if (request.MinimumYear < 1990 || request.MinimumYear > DateTime.UtcNow.Year + 1)
        {
            throw AppException.BadRequest("Informe um ano minimo valido.");
        }

        if (request.AcceptedDailyPrice <= 0 || request.AcceptedWeeklyPrice <= 0 || request.AcceptedMonthlyPrice <= 0)
        {
            throw AppException.BadRequest("Os valores aceitos precisam ser maiores que zero.");
        }

        if (string.IsNullOrWhiteSpace(request.Notes) || request.Notes.Trim().Length < 8)
        {
            throw AppException.BadRequest("Adicione observacoes com pelo menos 8 caracteres.");
        }
    }
}
