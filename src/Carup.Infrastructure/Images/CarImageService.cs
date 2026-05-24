using System.Text;
using System.Text.Json;
using Carup.Application.Abstractions;
using Carup.Application.CarAds;
using Carup.Infrastructure.Options;
using Microsoft.Extensions.Options;

namespace Carup.Infrastructure.Images;

public sealed class CarImageService : ICarImageService
{
    private readonly HttpClient _httpClient;
    private readonly ImageLookupOptions _options;

    public CarImageService(HttpClient httpClient, IOptions<ImageLookupOptions> options)
    {
        _httpClient = httpClient;
        _options = options.Value;
    }

    public async Task<ResolvedImageResult> ResolveForCarAdAsync(CarImageContext context, CancellationToken cancellationToken)
    {
        if (context.UploadedContent is { Length: > 0 })
        {
            return new ResolvedImageResult(
                context.UploadedContent,
                string.IsNullOrWhiteSpace(context.UploadedContentType) ? "application/octet-stream" : context.UploadedContentType);
        }

        var remoteImage = await TryDownloadFromWikimediaAsync(context, cancellationToken);
        if (remoteImage is not null)
        {
            return remoteImage;
        }

        return BuildPlaceholder(context);
    }

    private async Task<ResolvedImageResult?> TryDownloadFromWikimediaAsync(CarImageContext context, CancellationToken cancellationToken)
    {
        var searchTerm = $"{context.Brand} {context.Model} car";
        var query = string.Join(
            "&",
            new[]
            {
                "action=query",
                "format=json",
                "generator=search",
                $"gsrsearch={Uri.EscapeDataString(searchTerm)}",
                "gsrnamespace=6",
                "gsrlimit=1",
                "prop=imageinfo",
                "iiprop=url",
                "iiurlwidth=1200",
                "origin=*"
            });

        using var metadataResponse = await _httpClient.GetAsync($"{_options.WikimediaApiBaseUrl}?{query}", cancellationToken);
        if (!metadataResponse.IsSuccessStatusCode)
        {
            return null;
        }

        await using var stream = await metadataResponse.Content.ReadAsStreamAsync(cancellationToken);
        using var document = await JsonDocument.ParseAsync(stream, cancellationToken: cancellationToken);
        var imageUrl = TryReadThumbnailUrl(document.RootElement);

        if (string.IsNullOrWhiteSpace(imageUrl))
        {
            return null;
        }

        using var imageResponse = await _httpClient.GetAsync(imageUrl, cancellationToken);
        if (!imageResponse.IsSuccessStatusCode)
        {
            return null;
        }

        var bytes = await imageResponse.Content.ReadAsByteArrayAsync(cancellationToken);
        if (bytes.Length == 0)
        {
            return null;
        }

        var mediaType = imageResponse.Content.Headers.ContentType?.MediaType ?? "image/jpeg";
        return new ResolvedImageResult(bytes, mediaType);
    }

    private static string? TryReadThumbnailUrl(JsonElement root)
    {
        if (!root.TryGetProperty("query", out var query) ||
            !query.TryGetProperty("pages", out var pages) ||
            pages.ValueKind != JsonValueKind.Object)
        {
            return null;
        }

        foreach (var page in pages.EnumerateObject())
        {
            if (!page.Value.TryGetProperty("imageinfo", out var imageInfo) || imageInfo.ValueKind != JsonValueKind.Array)
            {
                continue;
            }

            foreach (var item in imageInfo.EnumerateArray())
            {
                if (item.TryGetProperty("thumburl", out var thumbUrl))
                {
                    return thumbUrl.GetString();
                }

                if (item.TryGetProperty("url", out var url))
                {
                    return url.GetString();
                }
            }
        }

        return null;
    }

    private static ResolvedImageResult BuildPlaceholder(CarImageContext context)
    {
        var title = $"{context.Brand} {context.Model}";
        var subtitle = $"{context.Year} • {context.Color}";
        var svg = $$"""
            <svg xmlns="http://www.w3.org/2000/svg" width="1200" height="700" viewBox="0 0 1200 700">
              <defs>
                <linearGradient id="bg" x1="0%" y1="0%" x2="100%" y2="100%">
                  <stop offset="0%" stop-color="#0f172a" />
                  <stop offset="100%" stop-color="#155e75" />
                </linearGradient>
              </defs>
              <rect width="1200" height="700" fill="url(#bg)" />
              <circle cx="1020" cy="120" r="160" fill="rgba(251,191,36,0.18)" />
              <circle cx="180" cy="560" r="220" fill="rgba(255,255,255,0.07)" />
              <g transform="translate(170 250)">
                <rect x="110" y="100" width="420" height="110" rx="36" fill="#f8fafc" opacity="0.92"/>
                <rect x="180" y="40" width="220" height="95" rx="30" fill="#e2e8f0" opacity="0.92"/>
                <circle cx="195" cy="230" r="52" fill="#0f172a"/>
                <circle cx="455" cy="230" r="52" fill="#0f172a"/>
                <circle cx="195" cy="230" r="22" fill="#f8fafc"/>
                <circle cx="455" cy="230" r="22" fill="#f8fafc"/>
              </g>
              <text x="650" y="280" fill="#f8fafc" font-size="58" font-family="Arial, Helvetica, sans-serif" font-weight="700">{{EscapeXml(title)}}</text>
              <text x="650" y="340" fill="#cbd5e1" font-size="34" font-family="Arial, Helvetica, sans-serif">{{EscapeXml(subtitle)}}</text>
              <text x="650" y="420" fill="#fde68a" font-size="24" font-family="Arial, Helvetica, sans-serif">Imagem ilustrativa gerada automaticamente pelo CarUp</text>
            </svg>
            """;

        return new ResolvedImageResult(Encoding.UTF8.GetBytes(svg), "image/svg+xml");
    }

    private static string EscapeXml(string value) =>
        value
            .Replace("&", "&amp;", StringComparison.Ordinal)
            .Replace("<", "&lt;", StringComparison.Ordinal)
            .Replace(">", "&gt;", StringComparison.Ordinal)
            .Replace("\"", "&quot;", StringComparison.Ordinal)
            .Replace("'", "&apos;", StringComparison.Ordinal);
}
