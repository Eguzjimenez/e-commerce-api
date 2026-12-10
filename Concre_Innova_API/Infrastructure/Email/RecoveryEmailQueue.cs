using System.Threading.Channels;
using Concre_Innova_API.Application.Interfaces.Services;

namespace Concre_Innova_API.Infrastructure.Email;

public class RecoveryEmailQueue(IServiceScopeFactory scopes, ILogger<RecoveryEmailQueue> logger)
    : BackgroundService, IRecoveryEmailQueue
{
    private readonly Channel<(string Email, string Code, DateTime Expires)> _queue =
        Channel.CreateBounded<(string, string, DateTime)>(100);

    public bool TryEnqueue(string email, string code, DateTime expires) => _queue.Writer.TryWrite((email, code, expires));

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        await foreach (var item in _queue.Reader.ReadAllAsync(stoppingToken))
        {
            if (item.Expires <= DateTime.UtcNow) continue;
            try
            {
                using var scope = scopes.CreateScope();
                await scope.ServiceProvider.GetRequiredService<IEmailService>()
                    .SendPasswordRecoveryCodeAsync(item.Email, item.Code, item.Expires);
            }
            catch (Exception ex) { logger.LogError(ex, "No se pudo enviar un correo de recuperación."); }
        }
    }
}
