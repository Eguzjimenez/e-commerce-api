namespace Concre_Innova_API.Application.Interfaces.Services;

public interface IRecoveryEmailQueue
{
    bool TryEnqueue(string email, string code, DateTime expires);
}
