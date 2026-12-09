using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pawsy.Data;

namespace Pawsy.Areas.Admin.Controllers;

public sealed record DashboardVM(
    int ProductCategoriesCount,
    int ProductSubcategoriesCount,
    int ProductsCount
);

public sealed partial class DashboardController(ApplicationDbContext dbContext) : AdminController
{
    public async Task<IActionResult> Index()
    {
        var countCategories = await dbContext.ProductCategories.AsNoTracking().CountAsync();
        var countSubcategories = await dbContext.ProductSubcategories.AsNoTracking().CountAsync();

        return View(
            new DashboardVM(
                ProductCategoriesCount: countCategories,
                ProductSubcategoriesCount: countSubcategories,
                ProductsCount: await dbContext.Products.CountAsync()
            )
        );
    }
}
