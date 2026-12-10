using System.Text.Json.Serialization;
namespace Concre_Innova_API.Application.DTOs.Requests
{
    [JsonUnmappedMemberHandling(JsonUnmappedMemberHandling.Disallow)]
    public class UpdateUserRequest
    {
        public int IdUsuario { get; set; }
        public int IdRol { get; set; }
    }
}
