namespace Carup.Application.CarAds;

public sealed record CarAdImageDto(Guid Id, byte[]? ImageContent, string? ImageContentType);
