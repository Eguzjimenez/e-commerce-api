namespace Concre_Innova_API.Application.DTOs.Responses
{
    public class UpdateUserInfoResponseDto
    {
        public int Codigo { get; set; }
        public string? Mensaje { get; set; }
        public int? IdUsuario { get; set; }
        public bool ReautenticacionRequerida { get; set; }
    }
}
