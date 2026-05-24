using System.Text.Json;
using Carup.Application.Abstractions;
using Carup.Shared.Contracts;
using Carup.Shared.Exceptions;

namespace Carup.Infrastructure.Fipe;

public sealed class FipeCatalogService : IFipeCatalogService
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);
    private readonly HttpClient _httpClient;

    public FipeCatalogService(HttpClient httpClient)
    {
        _httpClient = httpClient;
    }

    public Task<IReadOnlyList<VehicleOptionContract>> GetBrandsAsync(string vehicleType, CancellationToken cancellationToken) =>
        GetOptionsAsync($"{vehicleType}/brands", cancellationToken);

    public Task<IReadOnlyList<VehicleOptionContract>> GetModelsAsync(string vehicleType, string brandCode, CancellationToken cancellationToken) =>
        GetOptionsAsync($"{vehicleType}/brands/{Uri.EscapeDataString(brandCode)}/models", cancellationToken);

    public Task<IReadOnlyList<VehicleOptionContract>> GetYearsAsync(string vehicleType, string brandCode, string modelCode, CancellationToken cancellationToken) =>
        GetOptionsAsync(
            $"{vehicleType}/brands/{Uri.EscapeDataString(brandCode)}/models/{Uri.EscapeDataString(modelCode)}/years",
            cancellationToken);

    private async Task<IReadOnlyList<VehicleOptionContract>> GetOptionsAsync(string relativeUrl, CancellationToken cancellationToken)
    {
        using var response = await _httpClient.GetAsync(relativeUrl, cancellationToken);

        if (!response.IsSuccessStatusCode)
        {
            throw AppException.BadRequest("Nao foi possivel consultar os dados da FIPE agora.");
        }

        await using var stream = await response.Content.ReadAsStreamAsync(cancellationToken);
        var data = await JsonSerializer.DeserializeAsync<List<FipeOptionResponse>>(stream, JsonOptions, cancellationToken);

        return data?
            .Where(item => !string.IsNullOrWhiteSpace(item.Code) && !string.IsNullOrWhiteSpace(item.Name))
            .Select(item => new VehicleOptionContract(item.Code!, item.Name!))
            .ToList() ?? [];
    }

    private sealed record FipeOptionResponse(string? Code, string? Name);
}
