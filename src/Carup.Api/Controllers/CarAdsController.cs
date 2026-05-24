using System.Text;
using Carup.Api.Extensions;
using Carup.Api.Models.CarAds;
using Carup.Application.CarAds;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Carup.Api.Controllers;

[ApiController]
[Route("api/car-ads")]
public sealed class CarAdsController : ControllerBase
{
    private readonly CarAdAppService _carAdAppService;

    public CarAdsController(CarAdAppService carAdAppService)
    {
        _carAdAppService = carAdAppService;
    }

    [HttpGet]
    [AllowAnonymous]
    public async Task<IActionResult> List(
        [FromQuery] string? state,
        [FromQuery] string? city,
        [FromQuery] string? search,
        CancellationToken cancellationToken)
    {
        var response = await _carAdAppService.ListAvailableAsync(
            new CarAdFilters(state, city, search),
            cancellationToken);

        return Ok(response);
    }

    [HttpGet("{id:guid}/image")]
    [AllowAnonymous]
    public async Task<IActionResult> GetImage(Guid id, CancellationToken cancellationToken)
    {
        var image = await _carAdAppService.GetImageAsync(id, cancellationToken);
        if (image is null)
        {
            return NotFound();
        }

        if (image.ImageContent is { Length: > 0 })
        {
            return File(image.ImageContent, image.ImageContentType ?? "application/octet-stream");
        }

        var fallback = Encoding.UTF8.GetBytes(
            "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"800\" height=\"480\"><rect width=\"100%\" height=\"100%\" fill=\"#0f172a\"/><text x=\"50%\" y=\"50%\" dominant-baseline=\"middle\" text-anchor=\"middle\" fill=\"#f8fafc\" font-family=\"Arial\" font-size=\"28\">CarUp</text></svg>");

        return File(fallback, "image/svg+xml");
    }

    [HttpPost]
    [Authorize]
    [Consumes("multipart/form-data")]
    [RequestSizeLimit(10 * 1024 * 1024)]
    public async Task<IActionResult> Create([FromForm] CreateCarAdFormRequest request, CancellationToken cancellationToken)
    {
        byte[]? imageBytes = null;
        string? contentType = null;

        if (request.Image is not null && request.Image.Length > 0)
        {
            await using var memoryStream = new MemoryStream();
            await request.Image.CopyToAsync(memoryStream, cancellationToken);
            imageBytes = memoryStream.ToArray();
            contentType = request.Image.ContentType;
        }

        await _carAdAppService.CreateAsync(
            User.GetRequiredUserId(),
            new CreateCarAdRequest(
                request.State,
                request.City,
                request.Brand,
                request.Model,
                request.Year,
                request.Color,
                request.DailyPrice,
                request.WeeklyPrice,
                request.MonthlyPrice,
                request.ContractDescription,
                imageBytes,
                contentType),
            cancellationToken);

        return Created(string.Empty, new { message = "Anuncio criado com sucesso." });
    }
}
