using System.Diagnostics;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pawsy.Data;
using Pawsy.Models;

namespace Pawsy.Controllers;

public class HomeController : Controller
{
    private readonly ApplicationDbContext _context;

    public HomeController(ApplicationDbContext context)
    {
        _context = context;
    }

    [AllowAnonymous]
    public async Task<IActionResult> Index()
    {
        var promotions = await _context
            .Products.AsNoTracking()
            .Include(p => p.Category)
            .Include(p => p.Subcategory)
            .Where(p =>
                p.SalePrice.HasValue && p.SalePrice.Value > 0 && p.SalePrice.Value < p.Price
            )
            .OrderBy(p => p.Name)
            .Take(4)
            .ToListAsync();

        var recommendedProducts = await _context
            .Products.AsNoTracking()
            .Include(p => p.Category)
            .Include(p => p.Subcategory)
            .OrderBy(p => p.Name)
            .Take(4)
            .ToListAsync();

        var model = new HomeViewModel
        {
            Promotions = promotions,
            RecommendedProducts = recommendedProducts,
        };

        return View(model);
    }

    public IActionResult Privacy()
    {
        return View();
    }

    [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
    public IActionResult Error()
    {
        return View(
            new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier }
        );
    }
}
