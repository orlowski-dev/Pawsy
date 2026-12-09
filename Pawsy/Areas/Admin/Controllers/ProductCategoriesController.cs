using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Pawsy.Data;
using Pawsy.Models;

namespace Pawsy.Areas.Admin.Controllers
{
    [Area("Admin")]
    public class ProductCategoriesController : AdminController
    {
        private readonly ApplicationDbContext _context;

        public ProductCategoriesController(ApplicationDbContext context)
        {
            _context = context;
        }

        // GET: Admin/ProductCategories
        public async Task<IActionResult> Index()
        {
            return View(await _context.ProductCategories.ToListAsync());
        }

        // GET: Admin/ProductCategories/Details/5
        public async Task<IActionResult> Details(Guid? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var productCategory = await _context.ProductCategories.FirstOrDefaultAsync(m =>
                m.Id == id
            );
            if (productCategory == null)
            {
                return NotFound();
            }

            return View(productCategory);
        }

        // GET: Admin/ProductCategories/Create
        public IActionResult Create()
        {
            return View();
        }

        // POST: Admin/ProductCategories/Create
        // To protect from overposting attacks, enable the specific properties you want to bind to.
        // For more details, see http://go.microsoft.com/fwlink/?LinkId=317598.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Create([Bind("Name")] ProductCategory productCategory)
        {
            await ValidateNameAsync(productCategory);
            if (ModelState.IsValid)
            {
                _context.Add(productCategory);
                try
                {
                    await _context.SaveChangesAsync();
                }
                catch (DbUpdateException)
                {
                    ModelState.AddModelError("", "Nie udało się zapisać kategorii.");
                    return View(productCategory);
                }
                return RedirectToAction(nameof(Index));
            }
            return View(productCategory);
        }

        // GET: Admin/ProductCategories/Edit/5
        public async Task<IActionResult> Edit(Guid? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var productCategory = await _context.ProductCategories.FindAsync(id);
            if (productCategory == null)
            {
                return NotFound();
            }
            return View(productCategory);
        }

        // POST: Admin/ProductCategories/Edit/5
        // To protect from overposting attacks, enable the specific properties you want to bind to.
        // For more details, see http://go.microsoft.com/fwlink/?LinkId=317598.
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> Edit(
            Guid id,
            [Bind("Id,Name")] ProductCategory productCategory
        )
        {
            if (id != productCategory.Id)
            {
                return NotFound();
            }

            await ValidateNameAsync(productCategory);
            if (ModelState.IsValid)
            {
                try
                {
                    var existing = await _context.ProductCategories.FindAsync(id);
                    if (existing is null)
                        return NotFound();
                    existing.Name = productCategory.Name;
                    await _context.SaveChangesAsync();
                }
                catch (DbUpdateConcurrencyException)
                {
                    if (!ProductCategoryExists(productCategory.Id))
                    {
                        return NotFound();
                    }
                    else
                    {
                        throw;
                    }
                }
                catch (DbUpdateException)
                {
                    ModelState.AddModelError("", "Nie udało się zapisać kategorii.");
                    return View(productCategory);
                }
                return RedirectToAction(nameof(Index));
            }
            return View(productCategory);
        }

        // GET: Admin/ProductCategories/Delete/5
        public async Task<IActionResult> Delete(Guid? id)
        {
            if (id == null)
            {
                return NotFound();
            }

            var productCategory = await _context.ProductCategories.FirstOrDefaultAsync(m =>
                m.Id == id
            );
            if (productCategory == null)
            {
                return NotFound();
            }

            return View(productCategory);
        }

        // POST: Admin/ProductCategories/Delete/5
        [HttpPost, ActionName("Delete")]
        [ValidateAntiForgeryToken]
        public async Task<IActionResult> DeleteConfirmed(Guid id)
        {
            var productCategory = await _context.ProductCategories.FindAsync(id);
            if (productCategory != null)
            {
                if (
                    await _context.ProductSubcategories.AnyAsync(s => s.ParentCategoryId == id)
                    || await _context.Products.AnyAsync(p => p.Category.Id == id)
                )
                {
                    ModelState.AddModelError(
                        "",
                        "Nie można usunąć kategorii zawierającej podkategorie lub produkty."
                    );
                    return View("Delete", productCategory);
                }
                _context.ProductCategories.Remove(productCategory);
            }

            await _context.SaveChangesAsync();
            return RedirectToAction(nameof(Index));
        }

        private async Task ValidateNameAsync(ProductCategory category)
        {
            category.Name = category.Name?.Trim() ?? string.Empty;
            if (string.IsNullOrWhiteSpace(category.Name))
                ModelState.AddModelError(nameof(category.Name), "Podaj nazwę kategorii.");
            else if (
                await _context.ProductCategories.AnyAsync(c =>
                    c.Name == category.Name && c.Id != category.Id
                )
            )
                ModelState.AddModelError(
                    nameof(category.Name),
                    "Kategoria o tej nazwie już istnieje."
                );
        }

        private bool ProductCategoryExists(Guid id)
        {
            return _context.ProductCategories.Any(e => e.Id == id);
        }
    }
}
