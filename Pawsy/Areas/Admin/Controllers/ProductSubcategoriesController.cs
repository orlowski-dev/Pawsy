using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.EntityFrameworkCore;
using Pawsy.Areas.Admin.ViewModels;
using Pawsy.Data;
using Pawsy.Models;

namespace Pawsy.Areas.Admin.Controllers;

public sealed class ProductSubcategoriesController(ApplicationDbContext _context) : AdminController
{
    public async Task<IActionResult> Index() =>
        View(
            await _context
                .ProductSubcategories.Include(s => s.ParentCategory)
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
        await LoadCategoriesAsync();
        return View(new ProductSubcategoryCreateViewModel());
    }

    [HttpPost]
    public async Task<IActionResult> Create(ProductSubcategoryCreateViewModel model)
    {
        var parent = await ValidateAsync(model);
        if (ModelState.IsValid && parent is not null)
        {
            _context.ProductSubcategories.Add(
                new ProductSubcategory
                {
                    Name = model.Name.Trim(),
                    ParentCategory = parent,
                    ParentCategoryId = parent.Id,
                }
            );
            if (await SaveAsync())
                return RedirectToAction(nameof(Index));
        }
        await LoadCategoriesAsync();
        return View(model);
    }

    [HttpGet]
    public async Task<IActionResult> Edit(Guid id)
    {
        var item = await FindAsync(id);
        if (item is null)
            return NotFound();
        ViewBag.Id = id;
        await LoadCategoriesAsync();
        return View(
            new ProductSubcategoryCreateViewModel
            {
                Name = item.Name,
                ParentCategoryId = item.ParentCategoryId,
            }
        );
    }

    [HttpPost]
    public async Task<IActionResult> Edit(Guid id, ProductSubcategoryCreateViewModel model)
    {
        var item = await FindAsync(id);
        if (item is null)
            return NotFound();
        var parent = await ValidateAsync(model, id);
        if (
            parent is not null
            && item.ParentCategoryId != parent.Id
            && await _context.Products.AnyAsync(p => p.Subcategory.Id == id)
        )
            ModelState.AddModelError(
                nameof(model.ParentCategoryId),
                "Najpierw przenieś produkty do innej podkategorii."
            );
        if (ModelState.IsValid && parent is not null)
        {
            item.Name = model.Name.Trim();
            item.ParentCategory = parent;
            item.ParentCategoryId = parent.Id;
            if (await SaveAsync())
                return RedirectToAction(nameof(Index));
        }
        ViewBag.Id = id;
        await LoadCategoriesAsync();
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
        if (await _context.Products.AnyAsync(p => p.Subcategory.Id == id))
            ModelState.AddModelError("", "Nie można usunąć podkategorii zawierającej produkty.");
        else
        {
            _context.ProductSubcategories.Remove(item);
            if (await SaveAsync())
                return RedirectToAction(nameof(Index));
        }
        return View("Delete", item);
    }

    private Task<ProductSubcategory?> FindAsync(Guid id) =>
        _context
            .ProductSubcategories.Include(s => s.ParentCategory)
            .FirstOrDefaultAsync(s => s.Id == id);

    private async Task LoadCategoriesAsync() =>
        ViewBag.Categories = new SelectList(
            await _context.ProductCategories.AsNoTracking().OrderBy(c => c.Name).ToListAsync(),
            "Id",
            "Name"
        );

    private async Task<ProductCategory?> ValidateAsync(
        ProductSubcategoryCreateViewModel model,
        Guid? id = null
    )
    {
        var parent = await _context.ProductCategories.FindAsync(model.ParentCategoryId);
        if (parent is null)
            ModelState.AddModelError(
                nameof(model.ParentCategoryId),
                "Wybierz istniejącą kategorię."
            );
        if (string.IsNullOrWhiteSpace(model.Name))
            ModelState.AddModelError(nameof(model.Name), "Podaj nazwę.");
        else if (
            await _context.ProductSubcategories.AnyAsync(s =>
                s.ParentCategoryId == model.ParentCategoryId
                && s.Name == model.Name.Trim()
                && (id == null || s.Id != id)
            )
        )
            ModelState.AddModelError(nameof(model.Name), "Podkategoria o tej nazwie już istnieje.");
        return parent;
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
