using Carup.Application.Abstractions;
using Carup.Domain.Entities;
using Carup.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;

namespace Carup.Infrastructure.Repositories;

public sealed class UserRepository : IUserRepository
{
    private readonly CarupDbContext _dbContext;

    public UserRepository(CarupDbContext dbContext)
    {
        _dbContext = dbContext;
    }

    public async Task AddAsync(User user, CancellationToken cancellationToken)
    {
        _dbContext.Users.Add(user);
        await _dbContext.SaveChangesAsync(cancellationToken);
    }

    public Task<bool> ExistsByEmailAsync(string email, CancellationToken cancellationToken) =>
        _dbContext.Users.AnyAsync(
            user => user.Email == email.Trim().ToLowerInvariant(),
            cancellationToken);

    public Task<User?> GetByEmailAsync(string email, CancellationToken cancellationToken) =>
        _dbContext.Users.FirstOrDefaultAsync(
            user => user.Email == email.Trim().ToLowerInvariant(),
            cancellationToken);
}
