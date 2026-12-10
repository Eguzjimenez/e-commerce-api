using Concre_Innova_API.Shared.Constants;
using Microsoft.Data.SqlClient;

namespace Concre_Innova_API.Infrastructure.Data
{
    public class SqlConnectionFactory : ISqlConnectionFactory
    {
        private readonly string _connectionString;

        public SqlConnectionFactory(IConfiguration configuration)
        {
            _connectionString =
                configuration.GetConnectionString(ConfigurationKeys.DefaultConnection) ??
                string.Empty;
        }

        public bool HasConnectionString => !string.IsNullOrWhiteSpace(_connectionString);

        public SqlConnection CreateConnection()
        {
            if (!HasConnectionString) return new SqlConnection(_connectionString);
            var connection = new SqlConnectionStringBuilder(_connectionString);
            // Wait for Azure SQL serverless to wake without replaying application writes.
            connection.ConnectTimeout = Math.Max(connection.ConnectTimeout, 120);
            connection.ConnectRetryCount = Math.Max(connection.ConnectRetryCount, 3);
            connection.ConnectRetryInterval = 10;
            return new SqlConnection(connection.ConnectionString);
        }
    }
}
