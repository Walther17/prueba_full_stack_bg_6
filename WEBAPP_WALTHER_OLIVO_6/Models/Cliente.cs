namespace WEBAPP_WALTHER_OLIVO_6.Models
{
    public class Cliente
    {
        public int ClienteId {  get; set; }
        public string Identificacion  {  get; set; }
        public string Nombres  {  get; set; }
        public string Apellidos  {  get; set; }
        public string Correo {  get; set; }
        public string? Telefono {  get; set; }
        public bool Estado  {  get; set; }
        public DateTime? FechaCreacion  { get; set; }
        public DateTime? FechaActualizacion  {  get; set; }
    }

    public class Cuenta
    {
        public int CuentaId { get; set; }
        public int ClienteId { get; set; }
        public string NumeroCuenta { get; set; }
        public decimal Saldo { get; set; }
        public bool Estado { get; set; }
        public DateTime FechaCreacion { get; set; }
        public DateTime FechaActualizacion { get; set; }
    }

    public class Transaccion
    {
        public int TransaccionId { get; set; }
        public int CuentaId { get; set; }
        public decimal Monto { get; set; }
        public decimal SaldoAnterior { get; set; }
        public decimal SaldoNuevo { get; set; }
        public string Descripcion { get; set; }
        public bool Estado { get; set; }
        public DateTime FechaCreacion { get; set; }
        public DateTime FechaActualizacion { get; set; }
    }
}
