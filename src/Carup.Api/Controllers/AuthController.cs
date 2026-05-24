using Carup.Api.Models.Auth;
using Carup.Application.Auth;
using Microsoft.AspNetCore.Mvc;

namespace Carup.Api.Controllers;

[ApiController]
[Route("api/auth")]
public sealed class AuthController : ControllerBase
{
    private readonly AuthService _authService;

    public AuthController(AuthService authService)
    {
        _authService = authService;
    }

    [HttpPost("register")]
    public async Task<IActionResult> Register([FromBody] RegisterApiRequest request, CancellationToken cancellationToken)
    {
        var response = await _authService.RegisterAsync(
            new RegisterRequest(request.Name, request.Email, request.Password),
            cancellationToken);

        return Ok(response);
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginApiRequest request, CancellationToken cancellationToken)
    {
        var response = await _authService.LoginAsync(
            new LoginRequest(request.Email, request.Password),
            cancellationToken);

        return Ok(response);
    }
}
