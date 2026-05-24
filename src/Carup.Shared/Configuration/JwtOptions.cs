namespace Carup.Shared.Configuration;

public sealed class JwtOptions
{
    public const string SectionName = "Jwt";

    public string Issuer { get; set; } = "CarUp";

    public string Audience { get; set; } = "CarUp.Web";

    public string SecretKey { get; set; } = "carup-super-secret-key-change-in-production-2026";

    public int ExpirationMinutes { get; set; } = 60 * 24 * 7;
}
