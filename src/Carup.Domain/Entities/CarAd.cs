namespace Carup.Domain.Entities;

public sealed class CarAd
{
    private CarAd()
    {
    }

    public Guid Id { get; private set; }

    public Guid UserId { get; private set; }

    public string Brand { get; private set; } = string.Empty;

    public string Model { get; private set; } = string.Empty;

    public string Year { get; private set; } = string.Empty;

    public string Color { get; private set; } = string.Empty;

    public string State { get; private set; } = string.Empty;

    public string City { get; private set; } = string.Empty;

    public decimal DailyPrice { get; private set; }

    public decimal WeeklyPrice { get; private set; }

    public decimal MonthlyPrice { get; private set; }

    public string ContractDescription { get; private set; } = string.Empty;

    public byte[]? ImageContent { get; private set; }

    public string? ImageContentType { get; private set; }

    public DateTimeOffset CreatedAt { get; private set; }

    public bool IsActive { get; private set; }

    public User? User { get; private set; }

    public static CarAd Create(
        Guid userId,
        string brand,
        string model,
        string year,
        string color,
        string state,
        string city,
        decimal dailyPrice,
        decimal weeklyPrice,
        decimal monthlyPrice,
        string contractDescription,
        byte[]? imageContent,
        string? imageContentType)
    {
        return new CarAd
        {
            Id = Guid.NewGuid(),
            UserId = userId,
            Brand = brand.Trim(),
            Model = model.Trim(),
            Year = year.Trim(),
            Color = color.Trim(),
            State = state.Trim().ToUpperInvariant(),
            City = city.Trim(),
            DailyPrice = dailyPrice,
            WeeklyPrice = weeklyPrice,
            MonthlyPrice = monthlyPrice,
            ContractDescription = contractDescription.Trim(),
            ImageContent = imageContent,
            ImageContentType = imageContentType,
            CreatedAt = DateTimeOffset.UtcNow,
            IsActive = true
        };
    }
}
