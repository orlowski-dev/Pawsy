using Microsoft.AspNetCore.Mvc;

namespace Pawsy.Controllers;

public class CheckoutController : Controller
{
    [HttpGet]
    public IActionResult Index() => View();

    [HttpGet]
    public IActionResult Confirmation() => View();

    [HttpGet]
    public IActionResult Details() => View();
}
