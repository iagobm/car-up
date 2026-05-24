namespace Carup.Infrastructure.Options;

public sealed class FipeApiOptions
{
    public const string SectionName = "FipeApi";

    public string BaseUrl { get; set; } = "https://fipe.parallelum.com.br/api/v2/";
}
