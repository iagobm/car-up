using System.Net;
using System.Text.Json;
using Carup.Shared.Contracts;
using Carup.Shared.Exceptions;

namespace Carup.Api.Middleware;

public sealed class ExceptionHandlingMiddleware
{
    private readonly RequestDelegate _next;
    private readonly ILogger<ExceptionHandlingMiddleware> _logger;

    public ExceptionHandlingMiddleware(RequestDelegate next, ILogger<ExceptionHandlingMiddleware> logger)
    {
        _next = next;
        _logger = logger;
    }

    public async Task InvokeAsync(HttpContext context)
    {
        try
        {
            await _next(context);
        }
        catch (AppException exception)
        {
            await WriteResponseAsync(context, (int)exception.StatusCode, exception.Message, exception.Errors);
        }
        catch (Exception exception)
        {
            _logger.LogError(exception, "Unhandled error while processing request.");
            await WriteResponseAsync(context, (int)HttpStatusCode.InternalServerError, "Ocorreu um erro interno.");
        }
    }

    private static async Task WriteResponseAsync(HttpContext context, int statusCode, string message, IReadOnlyList<string>? errors = null)
    {
        context.Response.StatusCode = statusCode;
        context.Response.ContentType = "application/json";

        var payload = JsonSerializer.Serialize(new ApiErrorResponse(message, errors));
        await context.Response.WriteAsync(payload);
    }
}
