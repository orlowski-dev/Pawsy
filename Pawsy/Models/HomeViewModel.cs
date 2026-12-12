namespace Pawsy.Models;

public sealed class HomeViewModel
{
    public List<Product> Promotions { get; set; } = [];

    public List<Product> RecommendedProducts { get; set; } = [];
}
