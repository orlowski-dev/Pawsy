using System.ComponentModel.DataAnnotations;

namespace Pawsy.Models;

public sealed class Order
{
    [Key]
    public Guid Id { get; set; } = Guid.NewGuid();

    public required string UserId { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public List<OrderItem> Items { get; set; } = [];
}
