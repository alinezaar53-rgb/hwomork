using EjaryApi.Data;
using EjaryApi.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace EjaryApi.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class RentalItemsController : ControllerBase
{
    private readonly ApplicationDbContext _context;

    public RentalItemsController(ApplicationDbContext context)
    {
        _context = context;
    }

    // GET: api/RentalItems
    [HttpGet]
    public async Task<ActionResult<IEnumerable<RentalItem>>> GetAll()
    {
        var items = await _context.RentalItems.ToListAsync();
        return Ok(items);
    }

    // GET: api/RentalItems/5
    [HttpGet("{id:int}")]
    public async Task<ActionResult<RentalItem>> GetById(int id)
    {
        var item = await _context.RentalItems.FindAsync(id);
        if (item == null)
            return NotFound(new { message = "العنصر غير موجود." });

        return Ok(item);
    }

    // POST: api/RentalItems
    [HttpPost]
    public async Task<ActionResult<RentalItem>> Create([FromBody] RentalItem item)
    {
        item.Id = 0;
        _context.RentalItems.Add(item);
        await _context.SaveChangesAsync();

        return CreatedAtAction(nameof(GetById), new { id = item.Id }, item);
    }

    // PUT: api/RentalItems/5
    [HttpPut("{id:int}")]
    public async Task<IActionResult> Update(int id, [FromBody] RentalItem updatedItem)
    {
        var item = await _context.RentalItems.FindAsync(id);
        if (item == null)
            return NotFound(new { message = "العنصر غير موجود." });

        item.Title = updatedItem.Title;
        item.Category = updatedItem.Category;
        item.DailyPrice = updatedItem.DailyPrice;
        item.IsAvailable = updatedItem.IsAvailable;

        await _context.SaveChangesAsync();
        return NoContent();
    }

    // DELETE: api/RentalItems/5
    [HttpDelete("{id:int}")]
    public async Task<IActionResult> Delete(int id)
    {
        var item = await _context.RentalItems.FindAsync(id);
        if (item == null)
            return NotFound(new { message = "العنصر غير موجود." });

        _context.RentalItems.Remove(item);
        await _context.SaveChangesAsync();
        return NoContent();
    }
}
