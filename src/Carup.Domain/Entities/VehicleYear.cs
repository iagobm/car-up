namespace Carup.Domain.Entities;

public sealed class VehicleYear
{
    private VehicleYear()
    {
    }

    public Guid Id { get; private set; }

    public Guid VehicleModelId { get; private set; }

    public string FipeCode { get; private set; } = string.Empty;

    public string Name { get; private set; } = string.Empty;

    public int NumericYear { get; private set; }

    public DateTimeOffset CreatedAt { get; private set; }

    public VehicleModel? VehicleModel { get; private set; }
}
