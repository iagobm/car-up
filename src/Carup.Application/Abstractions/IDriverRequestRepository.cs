using Carup.Application.DriverRequests;
using Carup.Domain.Entities;

namespace Carup.Application.Abstractions;

public interface IDriverRequestRepository
{
    Task AddAsync(DriverRequest driverRequest, CancellationToken cancellationToken);

    Task<IReadOnlyList<DriverRequest>> ListAvailableAsync(DriverRequestFilters filters, CancellationToken cancellationToken);
}
