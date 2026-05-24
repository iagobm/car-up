namespace Carup.Domain.Entities;

public sealed class VehicleModel
{
    private VehicleModel()
    {
    }

    public Guid Id { get; private set; }

    public Guid VehicleBrandId { get; private set; }

    public string FipeCode { get; private set; } = string.Empty;

    public string Name { get; private set; } = string.Empty;

    public DateTimeOffset CreatedAt { get; private set; }

    public VehicleBrand? VehicleBrand { get; private set; }
}
