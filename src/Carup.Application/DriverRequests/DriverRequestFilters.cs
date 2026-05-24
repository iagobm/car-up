namespace Carup.Application.DriverRequests;

public sealed record DriverRequestFilters(string? State = null, string? City = null, string? Search = null);
