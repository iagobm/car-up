namespace Carup.Application.CarAds;

public sealed record CarAdListItemDto(
    Guid Id,
    string Brand,
    string Model,
    string Year,
    string Color,
    string State,
    string City,
    decimal DailyPrice,
    decimal WeeklyPrice,
    decimal MonthlyPrice,
    string ContractDescription,
    string AdvertiserName,
    string ImageUrl,
    DateTimeOffset CreatedAt);
