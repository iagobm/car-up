namespace Carup.Domain.Entities;

public sealed class DriverRequest
{
    private DriverRequest()
    {
    }

    public Guid Id { get; private set; }

    public Guid UserId { get; private set; }

    public string DriverName { get; private set; } = string.Empty;

    public string State { get; private set; } = string.Empty;

    public string City { get; private set; } = string.Empty;

    public string AcceptedVehicleTypes { get; private set; } = string.Empty;

    public int MinimumYear { get; private set; }

    public decimal AcceptedDailyPrice { get; private set; }

    public decimal AcceptedWeeklyPrice { get; private set; }

    public decimal AcceptedMonthlyPrice { get; private set; }

    public string Notes { get; private set; } = string.Empty;

    public DateTimeOffset CreatedAt { get; private set; }

    public bool IsActive { get; private set; }

    public User? User { get; private set; }

    public static DriverRequest Create(
        Guid userId,
        string driverName,
        string state,
        string city,
        string acceptedVehicleTypes,
        int minimumYear,
        decimal acceptedDailyPrice,
        decimal acceptedWeeklyPrice,
        decimal acceptedMonthlyPrice,
        string notes)
    {
        return new DriverRequest
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            DriverName = driverName.Trim(),
            State = state.Trim().ToUpperInvariant(),
            City = city.Trim(),
            AcceptedVehicleTypes = acceptedVehicleTypes.Trim(),
            MinimumYear = minimumYear,
            AcceptedDailyPrice = acceptedDailyPrice,
            AcceptedWeeklyPrice = acceptedWeeklyPrice,
            AcceptedMonthlyPrice = acceptedMonthlyPrice,
            Notes = notes.Trim(),
            CreatedAt = DateTimeOffset.UtcNow,
            IsActive = true
        };
    }
}
