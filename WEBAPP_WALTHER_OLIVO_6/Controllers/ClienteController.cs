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

        [HttpGet("api/cliente/{id}")]
        public async Task<ActionResult<Cliente>> GetByIdentification(int id)
        {
            Cliente cliente = await _appDbContext.Cliente.FindAsync(id);
            return Ok(cliente);
        }

        [HttpPost("api/cliente")]
        public async Task<ActionResult<Cliente>> Add(Cliente cliente)
        {
            var accionParam = new SqlParameter("@Accion", "C");
            var identificacion = new SqlParameter("@Identificacion", cliente.Identificacion);
            var nombres = new SqlParameter("@Nombres", cliente.Nombres);
            var apellidos = new SqlParameter("@Apellidos", cliente.Apellidos);
            var correo = new SqlParameter("@Correo", cliente.Correo);
            var telefono = new SqlParameter("@Telefono", cliente.Telefono);
            //Cliente client = await _appDbContext.Database.SqlQueryRaw<Cliente>("EXEC ObtenerClientePorIdentificacion @Identificacion", identificacion).ToListAsync();

            List<Cliente> clientes = new();
            clientes = await _appDbContext.Database
            .SqlQueryRaw<Cliente>("EXEC GestionarCliente @Accion, @Identificacion, @Nombres, @Apellidos, @Correo, @Telefono",
                accionParam, identificacion, nombres, apellidos, correo, telefono)
            .ToListAsync();
            return Ok(clientes);
        }
    }
}
