using Carup.Application.Abstractions;
using Carup.Application.CarAds;
using Carup.Domain.Entities;
using Carup.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Carup.Infrastructure.Repositories;

public sealed class CarAdRepository : ICarAdRepository
{
    private readonly CarupDbContext _dbContext;

    public CarAdRepository(CarupDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task AddAsync(CarAd carAd, CancellationToken cancellationToken)
    {
        _dbContext.CarAds.Add(carAd);
        await _dbContext.SaveChangesAsync(cancellationToken);
    }

    public Task<CarAd?> GetByIdAsync(Guid id, CancellationToken cancellationToken) =>
        _dbContext.CarAds.FirstOrDefaultAsync(carAd => carAd.Id == id, cancellationToken);

    public async Task<IReadOnlyList<CarAd>> ListAvailableAsync(CarAdFilters filters, CancellationToken cancellationToken)
    {
        var query = _dbContext.CarAds
            .AsNoTracking()
            .Include(carAd => carAd.User)
            .Where(carAd => carAd.IsActive)
            .OrderByDescending(carAd => carAd.CreatedAt)
            .AsQueryable();

        if (!string.IsNullOrWhiteSpace(filters.State))
        {
            var state = filters.State.Trim().ToUpperInvariant();
            query = query.Where(carAd => carAd.State == state);
        }

        if (!string.IsNullOrWhiteSpace(filters.City))
        {
            var city = filters.City.Trim();
            query = query.Where(carAd => EF.Functions.ILike(carAd.City, $"%{city}%"));
        }

        if (!string.IsNullOrWhiteSpace(filters.Search))
        {
            var search = filters.Search.Trim();
            query = query.Where(carAd =>
                EF.Functions.ILike(carAd.Brand, $"%{search}%") ||
                EF.Functions.ILike(carAd.Model, $"%{search}%") ||
                EF.Functions.ILike(carAd.City, $"%{search}%"));
        }

        return await query.ToListAsync(cancellationToken);
    }
}
