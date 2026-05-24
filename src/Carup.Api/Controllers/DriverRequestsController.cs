using Carup.Api.Extensions;
using Carup.Api.Models.DriverRequests;
using Carup.Application.DriverRequests;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Carup.Api.Controllers;

[ApiController]
[Route("api/driver-requests")]
public sealed class DriverRequestsController : ControllerBase
{
    private readonly DriverRequestAppService _driverRequestAppService;

    public DriverRequestsController(DriverRequestAppService driverRequestAppService)
    {
        _driverRequestAppService = driverRequestAppService;
    }

    [HttpGet]
    [AllowAnonymous]
    public async Task<IActionResult> List(
        [FromQuery] string? state,
        [FromQuery] string? city,
        [FromQuery] string? search,
        CancellationToken cancellationToken)
    {
        var response = await _driverRequestAppService.ListAvailableAsync(
            new DriverRequestFilters(state, city, search),
            cancellationToken);

        return Ok(response);
    }

    [HttpPost]
    [Authorize]
    public async Task<IActionResult> Create([FromBody] CreateDriverRequestApiRequest request, CancellationToken cancellationToken)
    {
        await _driverRequestAppService.CreateAsync(
            User.GetRequiredUserId(),
            new CreateDriverRequestRequest(
                request.DriverName,
                request.State,
                request.City,
                request.AcceptedVehicleTypes,
                request.MinimumYear,
                request.AcceptedDailyPrice,
                request.AcceptedWeeklyPrice,
                request.AcceptedMonthlyPrice,
                request.Notes),
            cancellationToken);

        return Created(string.Empty, new { message = "Busca cadastrada com sucesso." });
    }
}
