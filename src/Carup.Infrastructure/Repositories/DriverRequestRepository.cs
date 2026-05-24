using Carup.Application.Abstractions;
using Carup.Application.DriverRequests;
using Carup.Domain.Entities;
using Carup.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Carup.Infrastructure.Repositories;

public sealed class DriverRequestRepository : IDriverRequestRepository
{
    private readonly CarupDbContext _dbContext;

    public DriverRequestRepository(CarupDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task AddAsync(DriverRequest driverRequest, CancellationToken cancellationToken)
    {
        _dbContext.DriverRequests.Add(driverRequest);
        await _dbContext.SaveChangesAsync(cancellationToken);
    }

    public async Task<IReadOnlyList<DriverRequest>> ListAvailableAsync(DriverRequestFilters filters, CancellationToken cancellationToken)
    {
        var query = _dbContext.DriverRequests
            .AsNoTracking()
            .Where(driverRequest => driverRequest.IsActive)
            .OrderByDescending(driverRequest => driverRequest.CreatedAt)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(filters.State))
        {
            var state = filters.State.Trim().ToUpperInvariant();
            query = query.Where(driverRequest => driverRequest.State == state);
        }

        if (!string.IsNullOrWhiteSpace(filters.City))
        {
            var city = filters.City.Trim();
            query = query.Where(driverRequest => EF.Functions.ILike(driverRequest.City, $"%{city}%"));
        }

        if (!string.IsNullOrWhiteSpace(filters.Search))
        {
            var search = filters.Search.Trim();
            query = query.Where(driverRequest =>
                EF.Functions.ILike(driverRequest.DriverName, $"%{search}%") ||
                EF.Functions.ILike(driverRequest.City, $"%{search}%") ||
                EF.Functions.ILike(driverRequest.AcceptedVehicleTypes, $"%{search}%"));
        }

        return await query.ToListAsync(cancellationToken);
    }
}
