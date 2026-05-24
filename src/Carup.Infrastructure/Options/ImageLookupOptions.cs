namespace Carup.Infrastructure.Options;

public sealed class ImageLookupOptions
{
    public const string SectionName = "ImageLookup";

    public string WikimediaApiBaseUrl { get; set; } = "https://commons.wikimedia.org/w/api.php";
}
