using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using WEBAPP_WALTHER_OLIVO_6.Context;
using WEBAPP_WALTHER_OLIVO_6.Models;

namespace WEBAPP_WALTHER_OLIVO_6.Controllers
{
    public class UserController : Controller
    {
        public readonly HttpClient _httpClient;
        public AppDbContext _appDbContext;
        public readonly String _url;
        public static List<User> _usersDeleted = new List<User>();
        public IActionResult Index()
        {
            return View();
        }

        public UserController(HttpClient httpClient, IConfiguration configuration, AppDbContext appDbContext)
        {
            _httpClient = httpClient;
            _url = configuration["MyApp:UrlUsers"];
            _appDbContext = appDbContext;
        }

        [HttpGet("api/users")]
        public async Task<ActionResult<List<User>>> Get()
        {
            HttpResponseMessage resp = await _httpClient.GetAsync(_url);
            if(!resp.IsSuccessStatusCode)
                return Problem();
            List<User> users = await resp.Content.ReadFromJsonAsync<List<User>>();
            List<User> usersFiltrados = new List<User>();
            usersFiltrados = users.Where(x => !_usersDeleted.Any(d => d.Id == x.Id)).ToList();
            if (usersFiltrados == null)
                return Problem();
            return Ok(usersFiltrados);
        }

        [HttpDelete("api/users")]
        public ActionResult<User> Delete(User user)
        {
            _usersDeleted.Add(user);
            return Ok();
        }
               
    }
}
