using Microsoft.AspNetCore.Http;

namespace Carup.Api.Models.CarAds;

public sealed class CreateCarAdFormRequest
{
    public string State { get; set; } = string.Empty;

    public string City { get; set; } = string.Empty;

    public string Brand { get; set; } = string.Empty;

    public string Model { get; set; } = string.Empty;

    public string Year { get; set; } = string.Empty;

    public string Color { get; set; } = string.Empty;

    public decimal DailyPrice { get; set; }

    public decimal WeeklyPrice { get; set; }

    public decimal MonthlyPrice { get; set; }

    public string ContractDescription { get; set; } = string.Empty;

    public IFormFile? Image { get; set; }
}
