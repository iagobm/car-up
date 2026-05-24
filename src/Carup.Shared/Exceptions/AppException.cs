using System.Net;

namespace Carup.Shared.Exceptions;

public sealed class AppException : Exception
{
    public AppException(HttpStatusCode statusCode, string message, IReadOnlyList<string>? errors = null)
        : base(message)
    {
        StatusCode = statusCode;
        Errors = errors;
    }

    public HttpStatusCode StatusCode { get; }

    public IReadOnlyList<string>? Errors { get; }

    public static AppException BadRequest(string message, params string[] errors) =>
        new(HttpStatusCode.BadRequest, message, errors.Length == 0 ? null : errors);

    public static AppException Unauthorized(string message) =>
        new(HttpStatusCode.Unauthorized, message);

    public static AppException NotFound(string message) =>
        new(HttpStatusCode.NotFound, message);
}
