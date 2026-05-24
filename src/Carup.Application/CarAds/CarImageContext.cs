namespace Carup.Application.CarAds;

public sealed record CarImageContext(
    string Brand,
    string Model,
    string Year,
    string Color,
    byte[]? UploadedContent,
    string? UploadedContentType);
