namespace Carup.Domain.Entities;

public sealed class VehicleBrand
{
    private VehicleBrand()
    {
    }

    public Guid Id { get; private set; }

    public string FipeCode { get; private set; } = string.Empty;

    public string Name { get; private set; } = string.Empty;

    public string VehicleType { get; private set; } = "cars";

    public DateTimeOffset CreatedAt { get; private set; }
}
