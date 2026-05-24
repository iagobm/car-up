using Carup.Application.Fipe;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Carup.Api.Controllers;

[ApiController]
[Route("api/fipe")]
[AllowAnonymous]
public sealed class FipeController : ControllerBase
{
    private readonly VehicleCatalogAppService _vehicleCatalogAppService;

    public FipeController(VehicleCatalogAppService vehicleCatalogAppService)
    {
        _vehicleCatalogAppService = vehicleCatalogAppService;
    }

    [HttpGet("brands")]
    public async Task<IActionResult> GetBrands([FromQuery] string vehicleType = "cars", CancellationToken cancellationToken = default)
    {
        var response = await _vehicleCatalogAppService.GetBrandsAsync(vehicleType, cancellationToken);
        return Ok(response);
    }

    [HttpGet("brands/{brandCode}/models")]
    public async Task<IActionResult> GetModels(
        [FromRoute] string brandCode,
        [FromQuery] string vehicleType = "cars",
        CancellationToken cancellationToken = default)
    {
        var response = await _vehicleCatalogAppService.GetModelsAsync(vehicleType, brandCode, cancellationToken);
        return Ok(response);
    }

    [HttpGet("brands/{brandCode}/models/{modelCode}/years")]
    public async Task<IActionResult> GetYears(
        [FromRoute] string brandCode,
        [FromRoute] string modelCode,
        [FromQuery] string vehicleType = "cars",
        CancellationToken cancellationToken = default)
    {
        var response = await _vehicleCatalogAppService.GetYearsAsync(vehicleType, brandCode, modelCode, cancellationToken);
        return Ok(response);
    }
}
