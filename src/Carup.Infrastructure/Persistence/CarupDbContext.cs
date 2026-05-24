using Carup.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace Carup.Infrastructure.Persistence;

public sealed class CarupDbContext : DbContext
{
    public CarupDbContext(DbContextOptions<CarupDbContext> options)
        : base(options)
    {
    }

    public DbSet<User> Users => Set<User>();

    public DbSet<CarAd> CarAds => Set<CarAd>();

    public DbSet<DriverRequest> DriverRequests => Set<DriverRequest>();

    public DbSet<VehicleBrand> VehicleBrands => Set<VehicleBrand>();

    public DbSet<VehicleModel> VehicleModels => Set<VehicleModel>();

    public DbSet<VehicleYear> VehicleYears => Set<VehicleYear>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<User>(entity =>
        {
            entity.ToTable("users");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.Name).HasColumnName("name").HasMaxLength(120).IsRequired();
            entity.Property(x => x.Email).HasColumnName("email").HasMaxLength(180).IsRequired();
            entity.Property(x => x.PasswordHash).HasColumnName("password_hash").HasMaxLength(512).IsRequired();
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamp with time zone");
            entity.HasMany(x => x.CarAds).WithOne(x => x.User).HasForeignKey(x => x.UserId);
            entity.HasMany(x => x.DriverRequests).WithOne(x => x.User).HasForeignKey(x => x.UserId);
        });

        modelBuilder.Entity<CarAd>(entity =>
        {
            entity.ToTable("car_ads");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.UserId).HasColumnName("user_id");
            entity.Property(x => x.Brand).HasColumnName("brand").HasMaxLength(80).IsRequired();
            entity.Property(x => x.Model).HasColumnName("model").HasMaxLength(120).IsRequired();
            entity.Property(x => x.Year).HasColumnName("year").HasMaxLength(30).IsRequired();
            entity.Property(x => x.Color).HasColumnName("color").HasMaxLength(60).IsRequired();
            entity.Property(x => x.State).HasColumnName("state").HasMaxLength(2).IsRequired();
            entity.Property(x => x.City).HasColumnName("city").HasMaxLength(120).IsRequired();
            entity.Property(x => x.DailyPrice).HasColumnName("daily_price").HasColumnType("numeric(10,2)");
            entity.Property(x => x.WeeklyPrice).HasColumnName("weekly_price").HasColumnType("numeric(10,2)");
            entity.Property(x => x.MonthlyPrice).HasColumnName("monthly_price").HasColumnType("numeric(10,2)");
            entity.Property(x => x.ContractDescription).HasColumnName("contract_description").HasMaxLength(1000).IsRequired();
            entity.Property(x => x.ImageContent).HasColumnName("image_content");
            entity.Property(x => x.ImageContentType).HasColumnName("image_content_type").HasMaxLength(120);
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamp with time zone");
            entity.Property(x => x.IsActive).HasColumnName("is_active");
        });

        modelBuilder.Entity<DriverRequest>(entity =>
        {
            entity.ToTable("driver_requests");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.UserId).HasColumnName("user_id");
            entity.Property(x => x.DriverName).HasColumnName("driver_name").HasMaxLength(120).IsRequired();
            entity.Property(x => x.State).HasColumnName("state").HasMaxLength(2).IsRequired();
            entity.Property(x => x.City).HasColumnName("city").HasMaxLength(120).IsRequired();
            entity.Property(x => x.AcceptedVehicleTypes).HasColumnName("accepted_vehicle_types").HasMaxLength(250).IsRequired();
            entity.Property(x => x.MinimumYear).HasColumnName("minimum_year");
            entity.Property(x => x.AcceptedDailyPrice).HasColumnName("accepted_daily_price").HasColumnType("numeric(10,2)");
            entity.Property(x => x.AcceptedWeeklyPrice).HasColumnName("accepted_weekly_price").HasColumnType("numeric(10,2)");
            entity.Property(x => x.AcceptedMonthlyPrice).HasColumnName("accepted_monthly_price").HasColumnType("numeric(10,2)");
            entity.Property(x => x.Notes).HasColumnName("notes").HasMaxLength(1000).IsRequired();
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamp with time zone");
            entity.Property(x => x.IsActive).HasColumnName("is_active");
        });

        modelBuilder.Entity<VehicleBrand>(entity =>
        {
            entity.ToTable("vehicle_brands");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.FipeCode).HasColumnName("fipe_code").HasMaxLength(50).IsRequired();
            entity.Property(x => x.Name).HasColumnName("name").HasMaxLength(150).IsRequired();
            entity.Property(x => x.VehicleType).HasColumnName("vehicle_type").HasMaxLength(30).IsRequired();
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamp with time zone");
        });

        modelBuilder.Entity<VehicleModel>(entity =>
        {
            entity.ToTable("vehicle_models");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.VehicleBrandId).HasColumnName("vehicle_brand_id");
            entity.Property(x => x.FipeCode).HasColumnName("fipe_code").HasMaxLength(50).IsRequired();
            entity.Property(x => x.Name).HasColumnName("name").HasMaxLength(180).IsRequired();
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamp with time zone");
            entity.HasOne(x => x.VehicleBrand).WithMany().HasForeignKey(x => x.VehicleBrandId);
        });

        modelBuilder.Entity<VehicleYear>(entity =>
        {
            entity.ToTable("vehicle_years");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.VehicleModelId).HasColumnName("vehicle_model_id");
            entity.Property(x => x.FipeCode).HasColumnName("fipe_code").HasMaxLength(50).IsRequired();
            entity.Property(x => x.Name).HasColumnName("name").HasMaxLength(100).IsRequired();
            entity.Property(x => x.NumericYear).HasColumnName("numeric_year");
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamp with time zone");
            entity.HasOne(x => x.VehicleModel).WithMany().HasForeignKey(x => x.VehicleModelId);
        });
    }
}
