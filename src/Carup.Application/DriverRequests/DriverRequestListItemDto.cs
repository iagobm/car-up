namespace Carup.Application.DriverRequests;

public sealed record DriverRequestListItemDto(
    Guid Id,
    string DriverName,
    string State,
    string City,
    string AcceptedVehicleTypes,
    int MinimumYear,
    decimal AcceptedDailyPrice,
    decimal AcceptedWeeklyPrice,
    decimal AcceptedMonthlyPrice,
    string Notes,
    DateTimeOffset CreatedAt);
