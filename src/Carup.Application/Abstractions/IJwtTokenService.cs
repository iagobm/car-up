using Carup.Domain.Entities;
using Carup.Shared.Contracts;

namespace Carup.Application.Abstractions;

public interface IJwtTokenService
{
    AuthResponseContract Generate(User user);
}
