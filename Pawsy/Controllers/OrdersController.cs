using System.Security.Claims;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pawsy.Data;
using Pawsy.Models;

namespace Pawsy.Controllers;

[Authorize]
[Route("Orders")]
public sealed class OrdersController : Controller
{
    private readonly ApplicationDbContext _context;

    public OrdersController(ApplicationDbContext context)
    {
        _context = context;
    }

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Create([FromBody] CreateOrderRequest request)
    {
        // 1. Pobranie ID zalogowanego użytkownika
        string? userId = User.FindFirstValue(ClaimTypes.NameIdentifier);

        if (string.IsNullOrEmpty(userId))
        {
            return Unauthorized();
        }

        // 2. Walidacja koszyka
        if (request?.Items == null || request.Items.Count == 0)
        {
            return BadRequest("Koszyk jest pusty.");
        }

        if (
            request.Items.Count > 100
            || request.Items.Any(item =>
                item.ProductId == Guid.Empty || item.Quantity < 1 || item.Quantity > 100
            )
        )
        {
            return BadRequest("Nieprawidłowe dane koszyka.");
        }

        // 3. Zsumowanie ilości powtarzających się produktów
        var quantities = request
            .Items.GroupBy(item => item.ProductId)
            .ToDictionary(group => group.Key, group => group.Sum(item => (long)item.Quantity));

        if (quantities.Values.Any(quantity => quantity > 100))
        {
            return BadRequest("Przekroczono limit ilości.");
        }

        // 4. Pobranie produktów z bazy danych
        var productIds = quantities.Keys.ToList();

        var products = await _context
            .Products.AsNoTracking()
            .Where(product => productIds.Contains(product.Id))
            .ToListAsync();

        if (products.Count != productIds.Count)
        {
            return BadRequest("Jeden lub więcej produktów nie istnieje.");
        }

        // 5. Utworzenie zamówienia
        var order = new Order { UserId = userId, CreatedAt = DateTime.UtcNow };

        // 6. Utworzenie pozycji ze snapshotem nazw i cen
        foreach (var product in products)
        {
            decimal currentPrice = product.SalePrice ?? product.Price;

            if (currentPrice < 0)
            {
                return BadRequest("Nieprawidłowa cena produktu.");
            }

            order.Items.Add(
                new OrderItem
                {
                    OrderId = order.Id,
                    ProductName = product.Name,
                    UnitPrice = currentPrice,
                    Quantity = (int)quantities[product.Id],
                }
            );
        }

        // 7. Zapis zamówienia i wszystkich pozycji
        _context.Orders.Add(order);

        await _context.SaveChangesAsync();

        // 8. Zwrot GUID zapisanego zamówienia
        return Ok(new { orderId = order.Id });
    }
}
