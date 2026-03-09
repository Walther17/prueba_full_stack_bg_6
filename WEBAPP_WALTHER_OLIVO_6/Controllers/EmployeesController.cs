using System.Net.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WEBAPP_WALTHER_OLIVO_6.Context;
using WEBAPP_WALTHER_OLIVO_6.Models;

namespace WEBAPP_WALTHER_OLIVO_6.Controllers
{
    public class EmployeesController : Controller
    {
        public AppDbContext _appDbContext;

        public EmployeesController(AppDbContext appDbContext)
        {
            _appDbContext = appDbContext;
        }
        public IActionResult Index()
        {
            return View();
        }

        //[HttpGet("api/employees")]
        //public async Task<ActionResult<Employees>> GetEmployees()
        //{
        //    //var usuarios = await _appDbContext.Database
        //    //  .SqlQuery<Employees>($"EXEC sp_GetAllEmployees")
        //    //  .ToListAsync();
        //    var lista = await _appDbContext.Employees.ToListAsync();
        //    return View(lista);
        //}
    }
}
