using Concre_Innova_API.Configuration.Settings;
using Concre_Innova_API.Infrastructure.Email;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;
using Xunit;

namespace Concre_Innova_API.Tests;

public class EmailDeliveryTests
{
    [Theory]
    [InlineData(null, "sender@example.test")]
    [InlineData("smtp.gmail.com", null)]
    public async Task Missing_configuration_does_not_report_a_recovery_email_as_delivered(string? host, string? sender)
    {
        var service = new EmailService(Options.Create(new EmailSettings { Host=host, SenderEmail=sender }),
            NullLogger<EmailService>.Instance);
        await Assert.ThrowsAsync<InvalidOperationException>(() => service.SendPasswordRecoveryCodeAsync(
            "recipient@example.test", "123456", DateTime.UtcNow.AddMinutes(10)));
    }
}
