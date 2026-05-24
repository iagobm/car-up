namespace Carup.Api.Models.DriverRequests;

public sealed class CreateDriverRequestApiRequest
{
    public string DriverName { get; set; } = string.Empty;

    public string State { get; set; } = string.Empty;

    public string City { get; set; } = string.Empty;

    public string AcceptedVehicleTypes { get; set; } = string.Empty;

    public int MinimumYear { get; set; }

    public decimal AcceptedDailyPrice { get; set; }

    public decimal AcceptedWeeklyPrice { get; set; }

    public decimal AcceptedMonthlyPrice { get; set; }

    public string Notes { get; set; } = string.Empty;
}
