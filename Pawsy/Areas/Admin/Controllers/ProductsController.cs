using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using Pawsy.Data;
using Pawsy.Models;

namespace Pawsy.Areas.Admin.Controllers;

public sealed class ProductFormVM
{
    [Required]
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }

    [Range(typeof(decimal), "0.01", "999999999", ParseLimitsInInvariantCulture = true)]
    public decimal Price { get; set; }

    [Range(typeof(decimal), "0.01", "999999999", ParseLimitsInInvariantCulture = true)]
    public decimal? SalePrice { get; set; }

    [Required]
    public Guid? SubcategoryId { get; set; }
    public string? Images { get; set; }
}

public sealed class ProductsController(ApplicationDbContext _context) : AdminController
{
    public async Task<IActionResult> Index() =>
        View(
            await _context
                .Products.Include(p => p.Category)
                .Include(p => p.Subcategory)
                .AsNoTracking()
                .ToListAsync()
        );

    public async Task<IActionResult> Details(Guid id)
    {
        var item = await FindAsync(id);
        return item is null ? NotFound() : View(item);
    }

    [HttpGet]
    public async Task<IActionResult> Create()
    {
        await LoadSubcategoriesAsync();
        return View(new ProductFormVM());
    }

    [HttpPost]
    public async Task<IActionResult> Create(ProductFormVM model)
    {
        var sub = await ValidateAsync(model);
        if (ModelState.IsValid && sub is not null)
        {
            var item = new Product
            {
                Name = model.Name.Trim(),
                Category = sub.ParentCategory,
                Subcategory = sub,
            };
            Apply(item, model, sub);
            _context.Products.Add(item);
            if (await SaveAsync())
                return RedirectToAction(nameof(Index));
        }
        await LoadSubcategoriesAsync();
        return View(model);
    }

    [HttpGet]
    public async Task<IActionResult> Edit(Guid id)
    {
        var item = await FindAsync(id);
        if (item is null)
            return NotFound();
        ViewBag.Id = id;
        await LoadSubcategoriesAsync();
        return View(
            new ProductFormVM
            {
                Name = item.Name,
                Description = item.Description,
                Price = item.Price,
                SalePrice = item.SalePrice,
                SubcategoryId = item.Subcategory.Id,
                Images = string.Join("\n", item.Images),
            }
        );
    }

    [HttpPost]
    public async Task<IActionResult> Edit(Guid id, ProductFormVM model)
    {
        var item = await FindAsync(id);
        if (item is null)
            return NotFound();
        var sub = await ValidateAsync(model, id);
        if (ModelState.IsValid && sub is not null)
        {
            Apply(item, model, sub);
            if (await SaveAsync())
                return RedirectToAction(nameof(Index));
        }
        ViewBag.Id = id;
        await LoadSubcategoriesAsync();
        return View(model);
    }

    [HttpGet]
    public async Task<IActionResult> Delete(Guid id)
    {
        var item = await FindAsync(id);
        return item is null ? NotFound() : View(item);
    }

    [HttpPost, ActionName("Delete")]
    public async Task<IActionResult> DeleteConfirmed(Guid id)
    {
        var item = await FindAsync(id);
        if (item is null)
            return NotFound();
        _context.Products.Remove(item);
        if (await SaveAsync())
            return RedirectToAction(nameof(Index));
        return View("Delete", item);
    }

    private Task<Product?> FindAsync(Guid id) =>
        _context
            .Products.Include(p => p.Category)
            .Include(p => p.Subcategory)
            .FirstOrDefaultAsync(p => p.Id == id);

    private async Task LoadSubcategoriesAsync()
    {
        var items = await _context
            .ProductSubcategories.Include(s => s.ParentCategory)
            .AsNoTracking()
            .OrderBy(s => s.ParentCategory.Name)
            .ThenBy(s => s.Name)
            .ToListAsync();
        ViewBag.Subcategories = new SelectList(
            items.Select(s => new { s.Id, Name = s.ParentCategory.Name + " / " + s.Name }),
            "Id",
            "Name"
        );
    }

    private async Task<ProductSubcategory?> ValidateAsync(ProductFormVM model, Guid? id = null)
    {
        var sub = await _context
            .ProductSubcategories.Include(s => s.ParentCategory)
            .FirstOrDefaultAsync(s => s.Id == model.SubcategoryId);
        if (sub is null)
            ModelState.AddModelError(
                nameof(model.SubcategoryId),
                "Wybierz istniejącą podkategorię."
            );
        if (string.IsNullOrWhiteSpace(model.Name))
            ModelState.AddModelError(nameof(model.Name), "Podaj nazwę produktu.");
        else if (
            await _context.Products.AnyAsync(p =>
                p.Name == model.Name.Trim() && (id == null || p.Id != id)
            )
        )
            ModelState.AddModelError(nameof(model.Name), "Produkt o tej nazwie już istnieje.");
        if (model.SalePrice >= model.Price)
            ModelState.AddModelError(
                nameof(model.SalePrice),
                "Cena promocyjna musi być niższa od zwykłej."
            );
        return sub;
    }

    private static void Apply(Product item, ProductFormVM model, ProductSubcategory sub)
    {
        item.Name = model.Name.Trim();
        item.Description = model.Description;
        item.Price = model.Price;
        item.SalePrice = model.SalePrice;
        item.Category = sub.ParentCategory;
        item.Subcategory = sub;
        item.Images = (model.Images ?? "")
            .Split('\n', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries)
            .ToList();
    }

    private async Task<bool> SaveAsync()
    {
        try
        {
            await _context.SaveChangesAsync();
            return true;
        }
        catch (DbUpdateException)
        {
            ModelState.AddModelError("", "Nie udało się zapisać zmian.");
            return false;
        }
    }
}
