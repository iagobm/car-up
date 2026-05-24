using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Carup.Shared.Exceptions;

namespace Carup.Api.Extensions;

public static class ClaimsPrincipalExtensions
{
    public static Guid GetRequiredUserId(this ClaimsPrincipal user)
    {
        var value = user.FindFirstValue(JwtRegisteredClaimNames.Sub);
        if (Guid.TryParse(value, out var userId))
        {
            return userId;
        }

        throw AppException.Unauthorized("Usuario nao autenticado.");
    }
}
