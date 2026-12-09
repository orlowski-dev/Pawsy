using System.ComponentModel.DataAnnotations;

namespace Pawsy.Areas.Admin.ViewModels;

public sealed class ProductSubcategoryCreateViewModel
{
    [Required]
    public string Name { get; set; } = string.Empty;

    [Required]
    public Guid ParentCategoryId { get; set; }
}
