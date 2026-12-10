using Concre_Innova_API.Application.DTOs.Responses;
using Concre_Innova_API.Application.Interfaces.Repositories;
using Concre_Innova_API.Application.Services;
using Concre_Innova_API.Application.Validators;
using Xunit;
namespace Concre_Innova_API.Tests;
public class ChatPrivacyTests
{
    [Fact]
    public async Task Staff_cannot_read_reply_or_close_unshared_chat_even_with_known_id()
    {
        var repo=new PrivateChat();
        var service=new ChatAdminService(repo,new ChatRequestValidator(),null!);
        Assert.Empty(await service.ObtenerMensajesAsync(123,CancellationToken.None));
        Assert.Null(await service.ResponderAsync(123,new() {Mensaje="Private reply"},CancellationToken.None));
        Assert.False((await service.CerrarConversacionAsync(123,CancellationToken.None)).Exitoso);
        Assert.Equal(new[]{false,true,true},repo.ActiveChecks);
        // Every data access/write method below throws: none may be called on a denied chat.
    }
    private sealed class PrivateChat : IChatRepository
    {
        public List<bool> ActiveChecks {get;}=new();
        public Task<bool> PuedeAtenderAsync(int id,bool active,CancellationToken ct) { Assert.Equal(123,id);ActiveChecks.Add(active);return Task.FromResult(false); }
        public Task<int?> ObtenerOCrearChatAsync(int id,CancellationToken ct)=>throw new InvalidOperationException("Private access");
        public Task<ChatMensajeResponseDto?> RegistrarMensajeAsync(int id,string sender,string text,CancellationToken ct)=>throw new InvalidOperationException("Private write");
        public Task<ChatConversacionResponseDto> ObtenerConversacionAsync(int id,CancellationToken ct)=>throw new InvalidOperationException("Private access");
        public Task<ChatOperacionResponseDto> EscalarASoporteAsync(int id,string text,CancellationToken ct)=>throw new InvalidOperationException("Private write");
        public Task<ChatOperacionResponseDto> FinalizarAsync(int id,CancellationToken ct)=>throw new InvalidOperationException("Private close");
        public Task<IReadOnlyList<ChatAdminResponseDto>> ObtenerChatsAdminAsync(string? state,CancellationToken ct)=>throw new NotSupportedException();
        public Task<IReadOnlyList<ChatMensajeResponseDto>> ObtenerMensajesAsync(int id,CancellationToken ct)=>throw new InvalidOperationException("Private access");
        public Task<ChatAdminResumenResponseDto> ObtenerResumenAdminAsync(CancellationToken ct)=>throw new NotSupportedException();
    }
}
