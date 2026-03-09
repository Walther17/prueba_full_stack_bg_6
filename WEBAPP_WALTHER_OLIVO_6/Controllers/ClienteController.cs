using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;
using WEBAPP_WALTHER_OLIVO_6.Context;
using WEBAPP_WALTHER_OLIVO_6.Models;

namespace WEBAPP_WALTHER_OLIVO_6.Controllers
{
    public class ClienteController : Controller
    {

        public AppDbContext _appDbContext;

        public ClienteController(AppDbContext appContext)
        {
            _appDbContext = appContext;
        }
        public IActionResult Index()
        {
            return View();
        }

        [HttpGet("api/clientes")]
        public async Task<ActionResult<Cliente>> Get()
        {
            var accionParam = new SqlParameter("@Accion","L");
            List<Cliente> clientes = new();
            clientes = await _appDbContext.Database
            .SqlQueryRaw<Cliente>("EXEC GestionarCliente @Accion", accionParam)
            .ToListAsync();
            //var clientes = await _appDbContext.Employees.ToListAsync();
            return Ok(clientes);
            return Ok(clientes);
        }

        [HttpGet("api/cliente/{id}")]
        public async Task<ActionResult<Cliente>> GetById(int id)
        {
            Cliente cliente = await _appDbContext.Cliente.FindAsync(id);
            return Ok(cliente);
        }

        [HttpPost("api/cliente")]
        public async Task<ActionResult<Cliente>> Add(Cliente cliente)
        {
            if (cliente == null)
                return BadRequest();
            var resp = await _appDbContext.Cliente.AddAsync(cliente);
            return Ok(cliente);
        }
    }
}
