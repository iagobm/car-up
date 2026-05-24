namespace Carup.Application.CarAds;

public sealed record CreateCarAdRequest(
    string State,
    string City,
    string Brand,
    string Model,
    string Year,
    string Color,
    decimal DailyPrice,
    decimal WeeklyPrice,
    decimal MonthlyPrice,
    string ContractDescription,
    byte[]? ImageContent,
    string? ImageContentType);
