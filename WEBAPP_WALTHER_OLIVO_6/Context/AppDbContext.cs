using Microsoft.EntityFrameworkCore;
using WEBAPP_WALTHER_OLIVO_6.Models;

namespace WEBAPP_WALTHER_OLIVO_6.Context
{
    public class AppDbContext: DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options): base(options)
        { }
        public DbSet<Cliente> Cliente { get; set; }
        public DbSet<Cuenta> Cuenta { get; set; }
        public DbSet<Transaccion> Transaccion { get; set; }
    }
}
