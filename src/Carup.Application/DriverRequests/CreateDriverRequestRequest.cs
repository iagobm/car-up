namespace Carup.Application.DriverRequests;

public sealed record CreateDriverRequestRequest(
    string DriverName,
    string State,
    string City,
    string AcceptedVehicleTypes,
    int MinimumYear,
    decimal AcceptedDailyPrice,
    decimal AcceptedWeeklyPrice,
    decimal AcceptedMonthlyPrice,
    string Notes);
