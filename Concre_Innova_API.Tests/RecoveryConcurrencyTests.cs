using Concre_Innova_API.Infrastructure.Repositories.Login;
using Xunit;

namespace Concre_Innova_API.Tests;

public class RecoveryConcurrencyTests
{
    [Fact]
    public async Task Recovery_codes_and_reset_tokens_can_only_be_used_once_concurrently()
    {
        var repository = new RecoveryRepository(null!);
        var email = $"{Guid.NewGuid():N}@example.test";
        var generated = await repository.GenerateRecoveryTokenAsync(87654, email);
        var verified = await Task.WhenAll(Enumerable.Range(0, 12).Select(_ => Task.Run(() =>
            repository.ValidateRecoveryCodeAsync(email, generated.CodigoRecuperacion!))));
        var token = Assert.Single(verified, result => result.Codigo == 1).RecoveryToken!;
        var consumed = await Task.WhenAll(Enumerable.Range(0, 12).Select(_ => Task.Run(() =>
            repository.ConsumeRecoveryTokenAsync(token))));
        Assert.Single(consumed, result => result.Codigo == 1);
    }

    [Fact]
    public async Task Parallel_incorrect_codes_exhaust_the_attempt_limit()
    {
        var repository = new RecoveryRepository(null!);
        var email = $"{Guid.NewGuid():N}@example.test";
        var generated = await repository.GenerateRecoveryTokenAsync(87655, email);
        await Task.WhenAll(Enumerable.Range(0, 5).Select(_ => Task.Run(() =>
            repository.ValidateRecoveryCodeAsync(email, "000000"))));
        Assert.Equal(0, (await repository.ValidateRecoveryCodeAsync(email, generated.CodigoRecuperacion!)).Codigo);
        Assert.Equal(0, (await repository.GenerateRecoveryTokenAsync(87655, email)).Codigo);
    }
}
