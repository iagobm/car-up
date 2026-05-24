namespace Carup.Shared.Contracts;

public sealed record AuthenticatedUserContract(Guid Id, string Name, string Email);

public sealed record AuthResponseContract(
    string AccessToken,
    DateTimeOffset ExpiresAt,
    AuthenticatedUserContract User);
