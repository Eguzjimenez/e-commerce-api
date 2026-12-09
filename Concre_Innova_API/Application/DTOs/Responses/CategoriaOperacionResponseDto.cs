namespace Concre_Innova_API.Application.DTOs.Responses
{
    public class CategoriaOperacionResponseDto
    {
        public int Codigo { get; set; }
        public int? CodigoHttp { get; set; }
        public string Mensaje { get; set; } = string.Empty;
        public int? IdCategoria { get; set; }
    }
}
