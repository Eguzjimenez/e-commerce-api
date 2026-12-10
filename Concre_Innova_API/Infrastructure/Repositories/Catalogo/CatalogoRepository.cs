using Concre_Innova_API.Application.DTOs.Requests;
using Concre_Innova_API.Application.DTOs.Responses;
using Concre_Innova_API.Application.Interfaces.Repositories;
using Concre_Innova_API.Infrastructure.Data;
using Concre_Innova_API.Shared.Helpers;
using Microsoft.Data.SqlClient;
using System.Data;

namespace Concre_Innova_API.Infrastructure.Repositories.Catalogo
{
    public class CatalogoRepository : ICatalogoRepository
    {
        private readonly ISqlConnectionFactory _connectionFactory;

        public CatalogoRepository(ISqlConnectionFactory connectionFactory)
        {
            _connectionFactory = connectionFactory;
        }

        public async Task<IEnumerable<CatalogoProductoResponseDto>> ObtenerCatalogoProductosAsync()
        {
            return await BuscarCatalogoProductosAsync(new CatalogoProductoQuery());
        }

        public async Task<IEnumerable<CatalogoProductoResponseDto>> BuscarCatalogoProductosAsync(CatalogoProductoQuery query)
        {
            var productos = new List<CatalogoProductoResponseDto>();

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = CreateCatalogQueryCommand(conn, query);

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                productos.Add(MapCatalogProduct(reader));
            }

            return productos;
        }

        public async Task<PaginatedResponseDto<CatalogoProductoResponseDto>> BuscarCatalogoProductosPaginadoAsync(
            CatalogoProductoQuery query,
            PaginationQuery pagination)
        {
            var productos = new List<CatalogoProductoResponseDto>();
            var totalItems = 0;

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = CreatePaginatedCatalogQueryCommand(conn, query, pagination);

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                productos.Add(MapCatalogProduct(reader));
                totalItems = GetInt32(reader, "TotalItems");
            }

            return new PaginatedResponseDto<CatalogoProductoResponseDto>
            {
                Items = productos,
                TotalItems = totalItems,
                PageNumber = pagination.PageNumber,
                PageSize = pagination.PageSize
            };
        }

        public async Task<CatalogoFiltrosResponseDto> ObtenerFiltrosCatalogoAsync()
        {
            var categorias = new List<CategoriaResponseDto>();
            var tiposProducto = new List<TipoProductoResponseDto>();
            decimal precioMinimo = 0;
            decimal precioMaximo = 0;

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                SELECT
                    IdCategoria,
                    NombreCategoria,
                    ISNULL(Descripcion, '') AS Descripcion,
                    ISNULL(Estado, 'Activo') AS Estado
                FROM Categorias
                WHERE ISNULL(Estado, 'Activo') = 'Activo'
                ORDER BY NombreCategoria;

                SELECT
                    IdTipo,
                    NombreTipo,
                    ISNULL(Descripcion, '') AS Descripcion,
                    ISNULL(Estado, 'Activo') AS Estado
                FROM TiposProducto
                WHERE ISNULL(Estado, 'Activo') = 'Activo'
                ORDER BY NombreTipo;

                SELECT
                    ISNULL(MIN(Precio), 0) AS PrecioMinimo,
                    ISNULL(MAX(Precio), 0) AS PrecioMaximo
                FROM Productos
                WHERE Estado = 'Activo';
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
                categorias.Add(MapCategoria(reader));

            if (await reader.NextResultAsync())
            {
                while (await reader.ReadAsync())
                    tiposProducto.Add(MapTipoProducto(reader));
            }

            if (await reader.NextResultAsync() && await reader.ReadAsync())
            {
                precioMinimo = GetDecimal(reader, "PrecioMinimo");
                precioMaximo = GetDecimal(reader, "PrecioMaximo");
            }

            return new CatalogoFiltrosResponseDto
            {
                Categorias = categorias,
                TiposProducto = tiposProducto,
                PrecioMinimo = precioMinimo,
                PrecioMaximo = precioMaximo
            };
        }

        public async Task<CatalogoProductoResponseDto?> ObtenerProductoPorIdAsync(int idProducto)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = CreateCatalogQueryCommand(conn, new CatalogoProductoQuery());

            cmd.Parameters["@IdProducto"].Value = idProducto;

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            return await reader.ReadAsync() ? MapCatalogProduct(reader) : null;
        }

        public async Task<IEnumerable<ProductoVarianteResponseDto>> ObtenerProductoVariantesAsync(int idProducto)
        {
            var variantes = new List<ProductoVarianteResponseDto>();

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                SELECT
                    v.IdVariante,
                    v.IdProducto,
                    v.NombreVariante,
                    v.Tamano,
                    v.Material,
                    v.Precio,
                    CASE
                        WHEN ISNULL(p.Stock, 0) < v.Stock THEN ISNULL(p.Stock, 0)
                        ELSE v.Stock
                    END AS Stock,
                    ISNULL(v.Imagen, '') AS Imagen,
                    CAST(
                        CASE
                            WHEN v.Estado = 'Activo'
                                AND ISNULL(p.Stock, 0) > 0
                                AND v.Stock > 0
                            THEN 1
                            ELSE 0
                        END
                        AS BIT
                    ) AS EstaDisponible
                FROM ProductoVariantes v
                INNER JOIN Productos p ON p.IdProducto = v.IdProducto
                WHERE v.IdProducto = @IdProducto
                    AND v.Estado = 'Activo'
                    AND p.Estado = 'Activo'
                ORDER BY v.IdVariante;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            cmd.Parameters.Add("@IdProducto", SqlDbType.Int).Value = idProducto;

            await conn.OpenAsync();
            await using var reader = await cmd.ExecuteReaderAsync();

            while (await reader.ReadAsync())
            {
                variantes.Add(new ProductoVarianteResponseDto
                {
                    IdVariante = GetInt32(reader, "IdVariante"),
                    IdProducto = GetInt32(reader, "IdProducto"),
                    NombreVariante = GetString(reader, "NombreVariante"),
                    Tamano = GetString(reader, "Tamano"),
                    Material = GetString(reader, "Material"),
                    Precio = GetDecimal(reader, "Precio"),
                    Stock = GetInt32(reader, "Stock"),
                    Imagen = GetString(reader, "Imagen"),
                    EstaDisponible = reader.GetBoolean(reader.GetOrdinal("EstaDisponible"))
                });
            }

            return variantes;
        }

        public async Task<IEnumerable<CatalogoProductoResponseDto>> ObtenerProductosRelacionadosAsync(
            int idProducto,
            int limite)
        {
            var productos = new List<CatalogoProductoResponseDto>();

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = CreateRelatedProductsCommand(conn, idProducto, limite);

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                productos.Add(MapCatalogProduct(reader));
            }

            return productos;
        }

        public async Task<IEnumerable<CategoriaResponseDto>> ObtenerCategoriasAsync()
        {
            var categorias = new List<CategoriaResponseDto>();

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                SELECT
                    IdCategoria,
                    NombreCategoria,
                    ISNULL(Descripcion, '') AS Descripcion,
                    ISNULL(Estado, 'Activo') AS Estado
                FROM Categorias
                WHERE ISNULL(Estado, 'Activo') = 'Activo'
                ORDER BY NombreCategoria;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                categorias.Add(new CategoriaResponseDto
                {
                    IdCategoria = GetInt32(reader, "IdCategoria"),
                    NombreCategoria = GetString(reader, "NombreCategoria"),
                    Descripcion = GetString(reader, "Descripcion"),
                    Estado = GetString(reader, "Estado")
                });
            }

            return categorias;
        }

        public async Task<IEnumerable<CategoriaResponseDto>> ObtenerCategoriasAdministracionAsync()
        {
            var categorias = new List<CategoriaResponseDto>();

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                SELECT
                    IdCategoria,
                    NombreCategoria,
                    ISNULL(Descripcion, '') AS Descripcion,
                    ISNULL(Estado, 'Activo') AS Estado
                FROM Categorias
                ORDER BY NombreCategoria;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                categorias.Add(new CategoriaResponseDto
                {
                    IdCategoria = GetInt32(reader, "IdCategoria"),
                    NombreCategoria = GetString(reader, "NombreCategoria"),
                    Descripcion = GetString(reader, "Descripcion"),
                    Estado = GetString(reader, "Estado")
                });
            }

            return categorias;
        }

        public async Task<CategoriaOperacionResponseDto> InsertarCategoriaAsync(CreateCategoriaRequest request)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await conn.OpenAsync();

            await using var duplicateCheckCommand = new SqlCommand(
                """
                SELECT COUNT(1)
                FROM Categorias
                WHERE NombreCategoria COLLATE Latin1_General_CI_AI = @NombreCategoria COLLATE Latin1_General_CI_AI;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            duplicateCheckCommand.Parameters.Add("@NombreCategoria", SqlDbType.VarChar, 100).Value = NombreCatalogoNormalizer.Normalizar(request.NombreCategoria);

            var existingCount = Convert.ToInt32(await duplicateCheckCommand.ExecuteScalarAsync());
            if (existingCount > 0)
            {
                return new CategoriaOperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "Ya existe una categoría con ese nombre."
                };
            }

            await using var insertCommand = new SqlCommand(
                """
                INSERT INTO Categorias (NombreCategoria, Descripcion, Estado)
                OUTPUT INSERTED.IdCategoria
                VALUES (@NombreCategoria, @Descripcion, 'Activo');
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            insertCommand.Parameters.Add("@NombreCategoria", SqlDbType.VarChar, 100).Value = NombreCatalogoNormalizer.Normalizar(request.NombreCategoria);
            insertCommand.Parameters.Add("@Descripcion", SqlDbType.VarChar, 255).Value =
                string.IsNullOrWhiteSpace(request.Descripcion) ? string.Empty : request.Descripcion.Trim();

            var categoryId = Convert.ToInt32(await insertCommand.ExecuteScalarAsync());

            return new CategoriaOperacionResponseDto
            {
                Codigo = 1,
                Mensaje = "Categoría creada exitosamente.",
                IdCategoria = categoryId
            };
        }

        public async Task<CategoriaOperacionResponseDto> ActualizarCategoriaAsync(UpdateCategoriaRequest request)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await conn.OpenAsync();

            await using var duplicateCheckCommand = new SqlCommand(
                """
                SELECT COUNT(1)
                FROM Categorias
                WHERE NombreCategoria COLLATE Latin1_General_CI_AI = @NombreCategoria COLLATE Latin1_General_CI_AI
                    AND IdCategoria <> @IdCategoria;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            duplicateCheckCommand.Parameters.Add("@NombreCategoria", SqlDbType.VarChar, 100).Value = NombreCatalogoNormalizer.Normalizar(request.NombreCategoria);
            duplicateCheckCommand.Parameters.Add("@IdCategoria", SqlDbType.Int).Value = request.IdCategoria;

            var existingCount = Convert.ToInt32(await duplicateCheckCommand.ExecuteScalarAsync());
            if (existingCount > 0)
            {
                return new CategoriaOperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "Ya existe una categoría con ese nombre."
                };
            }

            await using var updateCommand = new SqlCommand(
                """
                UPDATE Categorias
                SET
                    NombreCategoria = @NombreCategoria,
                    Descripcion = @Descripcion,
                    Estado = @Estado
                WHERE IdCategoria = @IdCategoria;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            updateCommand.Parameters.Add("@NombreCategoria", SqlDbType.VarChar, 100).Value = NombreCatalogoNormalizer.Normalizar(request.NombreCategoria);
            updateCommand.Parameters.Add("@Descripcion", SqlDbType.VarChar, 255).Value =
                string.IsNullOrWhiteSpace(request.Descripcion) ? string.Empty : request.Descripcion.Trim();
            updateCommand.Parameters.Add("@Estado", SqlDbType.VarChar, 20).Value = request.Estado;
            updateCommand.Parameters.Add("@IdCategoria", SqlDbType.Int).Value = request.IdCategoria;

            var affectedRows = await updateCommand.ExecuteNonQueryAsync();
            if (affectedRows == 0)
            {
                return new CategoriaOperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "Categoría no encontrada."
                };
            }

            return new CategoriaOperacionResponseDto
            {
                Codigo = 1,
                Mensaje = "Categoría actualizada exitosamente.",
                IdCategoria = request.IdCategoria
            };
        }

        public async Task<CategoriaOperacionResponseDto> EliminarCategoriaAsync(int idCategoria)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand("sp_EliminarCategoria", conn)
            {
                CommandType = CommandType.StoredProcedure
            };

            cmd.Parameters.Add("@IdCategoria", SqlDbType.Int).Value = idCategoria;

            await conn.OpenAsync();
            await using var reader = await cmd.ExecuteReaderAsync();
            if (!await reader.ReadAsync())
            {
                throw new InvalidOperationException("El procedimiento sp_EliminarCategoria no devolvió un resultado.");
            }

            return new CategoriaOperacionResponseDto
            {
                Codigo = GetBoolean(reader, "Exito") ? 1 : 0,
                CodigoHttp = GetInt32(reader, "CodigoHttp"),
                Mensaje = GetString(reader, "Mensaje"),
                IdCategoria = idCategoria
            };
        }

        public async Task<IEnumerable<TipoProductoResponseDto>> ObtenerTiposProductoAsync()
        {
            var tipos = new List<TipoProductoResponseDto>();

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                SELECT IdTipo, NombreTipo, ISNULL(Descripcion, '') AS Descripcion, ISNULL(Estado, 'Activo') AS Estado
                FROM TiposProducto
                WHERE ISNULL(Estado, 'Activo') = 'Activo'
                ORDER BY NombreTipo;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                tipos.Add(MapTipoProducto(reader));
            }

            return tipos;
        }

        public async Task<IEnumerable<TipoProductoResponseDto>> ObtenerTiposProductoAdministracionAsync()
        {
            var tipos = new List<TipoProductoResponseDto>();

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                SELECT IdTipo, NombreTipo, ISNULL(Descripcion, '') AS Descripcion, ISNULL(Estado, 'Activo') AS Estado
                FROM TiposProducto
                ORDER BY NombreTipo;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                tipos.Add(MapTipoProducto(reader));
            }

            return tipos;
        }

        public async Task<TipoProductoOperacionResponseDto> InsertarTipoProductoAsync(CreateTipoProductoRequest request)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await conn.OpenAsync();

            await using var duplicateCheckCommand = new SqlCommand(
                """
                SELECT COUNT(1)
                FROM TiposProducto
                WHERE NombreTipo COLLATE Latin1_General_CI_AI = @NombreTipo COLLATE Latin1_General_CI_AI;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            duplicateCheckCommand.Parameters.Add("@NombreTipo", SqlDbType.VarChar, 100).Value = NombreCatalogoNormalizer.Normalizar(request.NombreTipo);

            var existingCount = Convert.ToInt32(await duplicateCheckCommand.ExecuteScalarAsync());
            if (existingCount > 0)
            {
                return new TipoProductoOperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "Ya existe un tipo de producto con ese nombre."
                };
            }

            await using var insertCommand = new SqlCommand(
                """
                INSERT INTO TiposProducto (NombreTipo, Descripcion, Estado)
                OUTPUT INSERTED.IdTipo
                VALUES (@NombreTipo, @Descripcion, 'Activo');
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            insertCommand.Parameters.Add("@NombreTipo", SqlDbType.VarChar, 100).Value = NombreCatalogoNormalizer.Normalizar(request.NombreTipo);
            insertCommand.Parameters.Add("@Descripcion", SqlDbType.VarChar, 255).Value =
                string.IsNullOrWhiteSpace(request.Descripcion) ? string.Empty : request.Descripcion.Trim();

            var tipoId = Convert.ToInt32(await insertCommand.ExecuteScalarAsync());

            return new TipoProductoOperacionResponseDto
            {
                Codigo = 1,
                Mensaje = "Tipo de producto creado exitosamente.",
                IdTipo = tipoId
            };
        }

        public async Task<TipoProductoOperacionResponseDto> ActualizarTipoProductoAsync(UpdateTipoProductoRequest request)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await conn.OpenAsync();

            await using var duplicateCheckCommand = new SqlCommand(
                """
                SELECT COUNT(1)
                FROM TiposProducto
                WHERE NombreTipo COLLATE Latin1_General_CI_AI = @NombreTipo COLLATE Latin1_General_CI_AI
                    AND IdTipo <> @IdTipo;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            duplicateCheckCommand.Parameters.Add("@NombreTipo", SqlDbType.VarChar, 100).Value = NombreCatalogoNormalizer.Normalizar(request.NombreTipo);
            duplicateCheckCommand.Parameters.Add("@IdTipo", SqlDbType.Int).Value = request.IdTipo;

            var existingCount = Convert.ToInt32(await duplicateCheckCommand.ExecuteScalarAsync());
            if (existingCount > 0)
            {
                return new TipoProductoOperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "Ya existe un tipo de producto con ese nombre."
                };
            }

            await using var updateCommand = new SqlCommand(
                """
                UPDATE TiposProducto
                SET
                    NombreTipo = @NombreTipo,
                    Descripcion = @Descripcion,
                    Estado = @Estado
                WHERE IdTipo = @IdTipo;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            updateCommand.Parameters.Add("@NombreTipo", SqlDbType.VarChar, 100).Value = NombreCatalogoNormalizer.Normalizar(request.NombreTipo);
            updateCommand.Parameters.Add("@Descripcion", SqlDbType.VarChar, 255).Value =
                string.IsNullOrWhiteSpace(request.Descripcion) ? string.Empty : request.Descripcion.Trim();
            updateCommand.Parameters.Add("@Estado", SqlDbType.VarChar, 20).Value = request.Estado;
            updateCommand.Parameters.Add("@IdTipo", SqlDbType.Int).Value = request.IdTipo;

            var affectedRows = await updateCommand.ExecuteNonQueryAsync();
            if (affectedRows == 0)
            {
                return new TipoProductoOperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "Tipo de producto no encontrado."
                };
            }

            return new TipoProductoOperacionResponseDto
            {
                Codigo = 1,
                Mensaje = "Tipo de producto actualizado exitosamente.",
                IdTipo = request.IdTipo
            };
        }

        public async Task<TipoProductoOperacionResponseDto> EliminarTipoProductoAsync(int idTipo)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                UPDATE TiposProducto
                SET Estado = 'Inactivo'
                WHERE IdTipo = @IdTipo;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            cmd.Parameters.Add("@IdTipo", SqlDbType.Int).Value = idTipo;

            await conn.OpenAsync();
            var affectedRows = await cmd.ExecuteNonQueryAsync();

            if (affectedRows == 0)
            {
                return new TipoProductoOperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "Tipo de producto no encontrado."
                };
            }

            return new TipoProductoOperacionResponseDto
            {
                Codigo = 1,
                Mensaje = "Tipo de producto eliminado exitosamente.",
                IdTipo = idTipo
            };
        }

        public async Task<bool> EsCombinacionTipoCategoriaValidaAsync(int idCategoria, int idTipo)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                SELECT
                    CASE WHEN EXISTS (SELECT 1 FROM CategoriaTipo WHERE IdCategoria = @IdCategoria) THEN 1 ELSE 0 END,
                    CASE WHEN EXISTS (
                        SELECT 1 FROM CategoriaTipo WHERE IdCategoria = @IdCategoria AND IdTipo = @IdTipo
                    ) THEN 1 ELSE 0 END;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            cmd.Parameters.Add("@IdCategoria", SqlDbType.Int).Value = idCategoria;
            cmd.Parameters.Add("@IdTipo", SqlDbType.Int).Value = idTipo;

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();
            if (!await reader.ReadAsync())
                return true;

            var tieneReglas = reader.GetInt32(0) == 1;
            var combinacionValida = reader.GetInt32(1) == 1;

            return !tieneReglas || combinacionValida;
        }

        public async Task<OperacionResponseDto> InsertarProductoAsync(CreateProductoRequest request)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await conn.OpenAsync();
            await using var transaction = await conn.BeginTransactionAsync();

            try
            {
                await using var insertProductCommand = new SqlCommand(
                    """
                    INSERT INTO Productos
                        (Nombre, Descripcion, Precio, Stock, Imagen, Estado, IdCategoria, IdTipo, Tamano, Material, Caracteristicas)
                    OUTPUT INSERTED.IdProducto
                    VALUES
                        (@Nombre, @Descripcion, @Precio, @CantidadDisponible, @Imagen, 'Activo', @IdCategoria, @IdTipo, @Tamano, @Material, @Caracteristicas);
                    """,
                    conn,
                    (SqlTransaction)transaction)
                {
                    CommandType = CommandType.Text
                };

                AddProductParameters(insertProductCommand, request);
                var productId = Convert.ToInt32(await insertProductCommand.ExecuteScalarAsync());

                await using var insertInventoryCommand = new SqlCommand(
                    """
                    INSERT INTO Inventario
                        (IdProducto, CantidadDisponible, CantidadMinima)
                    VALUES
                        (@IdProducto, @CantidadDisponible, @CantidadMinima);
                    """,
                    conn,
                    (SqlTransaction)transaction)
                {
                    CommandType = CommandType.Text
                };

                insertInventoryCommand.Parameters.Add("@IdProducto", SqlDbType.Int).Value = productId;
                insertInventoryCommand.Parameters.Add("@CantidadDisponible", SqlDbType.Int).Value = request.CantidadDisponible;
                insertInventoryCommand.Parameters.Add("@CantidadMinima", SqlDbType.Int).Value = request.CantidadMinima;

                await insertInventoryCommand.ExecuteNonQueryAsync();
                await transaction.CommitAsync();

                return new OperacionResponseDto
                {
                    Codigo = 1,
                    Mensaje = "Producto creado exitosamente.",
                    IdProducto = productId
                };
            }
            catch
            {
                await transaction.RollbackAsync();
                throw;
            }

        }

        public async Task<OperacionResponseDto> ActualizarProductoAsync(UpdateProductoRequest request)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await conn.OpenAsync();
            await using var transaction = await conn.BeginTransactionAsync();

            try
            {
                await using var updateProductCommand = new SqlCommand(
                    """
                    UPDATE Productos
                    SET
                        Nombre = @Nombre,
                        Descripcion = @Descripcion,
                        Precio = @Precio,
                        Imagen = COALESCE(@Imagen, Imagen),
                        IdCategoria = @IdCategoria,
                        IdTipo = @IdTipo,
                        Tamano = COALESCE(@Tamano, Tamano),
                        Material = COALESCE(@Material, Material),
                        Caracteristicas = @Caracteristicas,
                        Stock = @CantidadDisponible,
                        Estado = @Estado
                    WHERE IdProducto = @IdProducto;
                    """,
                    conn,
                    (SqlTransaction)transaction)
                {
                    CommandType = CommandType.Text
                };

                AddProductParameters(updateProductCommand, request);
                updateProductCommand.Parameters.Add("@IdProducto", SqlDbType.Int).Value = request.IdProducto;
                updateProductCommand.Parameters.Add("@Estado", SqlDbType.VarChar, 20).Value = request.Estado;

                var affectedProducts = await updateProductCommand.ExecuteNonQueryAsync();
                if (affectedProducts == 0)
                {
                    await transaction.RollbackAsync();
                    return new OperacionResponseDto
                    {
                        Codigo = 0,
                        Mensaje = "Producto no encontrado."
                    };
                }

                await using var updateInventoryCommand = new SqlCommand(
                    """
                    UPDATE Inventario
                    SET
                        CantidadDisponible = @CantidadDisponible,
                        CantidadMinima = @CantidadMinima,
                        FechaActualizacion = GETDATE()
                    WHERE IdProducto = @IdProducto;

                    IF @@ROWCOUNT = 0
                    BEGIN
                        INSERT INTO Inventario
                            (IdProducto, CantidadDisponible, CantidadMinima)
                        VALUES
                            (@IdProducto, @CantidadDisponible, @CantidadMinima);
                    END
                    """,
                    conn,
                    (SqlTransaction)transaction)
                {
                    CommandType = CommandType.Text
                };

                updateInventoryCommand.Parameters.Add("@IdProducto", SqlDbType.Int).Value = request.IdProducto;
                updateInventoryCommand.Parameters.Add("@CantidadDisponible", SqlDbType.Int).Value = request.CantidadDisponible;
                updateInventoryCommand.Parameters.Add("@CantidadMinima", SqlDbType.Int).Value = request.CantidadMinima;

                await updateInventoryCommand.ExecuteNonQueryAsync();
                await transaction.CommitAsync();

                return new OperacionResponseDto
                {
                    Codigo = 1,
                    Mensaje = "Producto actualizado exitosamente.",
                    IdProducto = request.IdProducto
                };
            }
            catch
            {
                await transaction.RollbackAsync();
                throw;
            }
        }

        public async Task<OperacionResponseDto> EliminarProductoAsync(int idProducto)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                """
                UPDATE Productos
                SET Estado = 'Inactivo'
                WHERE IdProducto = @IdProducto;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            cmd.Parameters.Add("@IdProducto", SqlDbType.Int).Value = idProducto;

            await conn.OpenAsync();
            var affectedProducts = await cmd.ExecuteNonQueryAsync();

            if (affectedProducts == 0)
            {
                return new OperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "Producto no encontrado."
                };
            }

            return new OperacionResponseDto
            {
                Codigo = 1,
                Mensaje = "Producto eliminado exitosamente.",
                IdProducto = idProducto
            };
        }

        public Task<bool> ExisteCategoriaAsync(int idCategoria)
        {
            return ExisteRegistroAsync(
                "SELECT TOP (1) 1 FROM Categorias WHERE IdCategoria = @Id;",
                idCategoria);
        }

        public Task<bool> ExisteTipoProductoAsync(int idTipo)
        {
            return ExisteRegistroAsync(
                "SELECT TOP (1) 1 FROM TiposProducto WHERE IdTipo = @Id;",
                idTipo);
        }

        private async Task<bool> ExisteRegistroAsync(string sql, int id)
        {
            if (id <= 0)
            {
                return false;
            }

            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(sql, conn) { CommandType = CommandType.Text };

            cmd.Parameters.Add("@Id", SqlDbType.Int).Value = id;

            await conn.OpenAsync();
            var resultado = await cmd.ExecuteScalarAsync();

            return resultado is not null && resultado != DBNull.Value;
        }

        public async Task<OperacionResponseDto> DuplicarProductoAsync(int idProducto, int? idUsuario)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand("SP_DuplicarProducto", conn)
            {
                CommandType = CommandType.StoredProcedure
            };

            cmd.Parameters.Add("@IdProducto", SqlDbType.Int).Value = idProducto;
            cmd.Parameters.Add("@IdUsuario", SqlDbType.Int).Value =
                idUsuario.HasValue ? idUsuario.Value : DBNull.Value;

            await conn.OpenAsync();

            await using var reader = await cmd.ExecuteReaderAsync();

            if (!await reader.ReadAsync())
            {
                return new OperacionResponseDto
                {
                    Codigo = 0,
                    Mensaje = "No fue posible duplicar el producto."
                };
            }

            return new OperacionResponseDto
            {
                Codigo = GetInt32(reader, "Codigo"),
                Mensaje = GetString(reader, "Mensaje"),
                IdProducto = GetNullableInt32(reader, "IdProducto")
            };
        }

        public async Task<string?> ObtenerEstadoProductoAsync(int idProducto)
        {
            await using var conn = _connectionFactory.CreateConnection();
            await using var cmd = new SqlCommand(
                "SELECT Estado FROM Productos WHERE IdProducto = @IdProducto;",
                conn)
            {
                CommandType = CommandType.Text
            };

            cmd.Parameters.Add("@IdProducto", SqlDbType.Int).Value = idProducto;

            await conn.OpenAsync();
            var estado = await cmd.ExecuteScalarAsync();

            return estado is null || estado == DBNull.Value ? null : Convert.ToString(estado);
        }

        private const string CatalogColumns =
            """
                p.IdProducto,
                p.Nombre,
                ISNULL(CONVERT(NVARCHAR(MAX), p.Descripcion), '') AS Descripcion,
                p.Precio,
                CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.ProductoVariantes pv WHERE pv.IdProducto = p.IdProducto AND pv.Estado = 'Activo') THEN 1 ELSE 0 END AS BIT) AS TieneVariantes,
                (SELECT MIN(pv.Precio) FROM dbo.ProductoVariantes pv WHERE pv.IdProducto = p.IdProducto AND pv.Estado = 'Activo') AS PrecioDesde,
                ISNULL(p.Imagen, '') AS Imagen,
                p.IdCategoria,
                c.NombreCategoria,
                p.IdTipo,
                ISNULL(t.NombreTipo, '') AS NombreTipo,
                ISNULL(p.Tamano, '') AS Tamano,
                ISNULL(p.Material, '') AS Material,
                ISNULL(p.Caracteristicas, '') AS Caracteristicas,
                ISNULL(p.Stock, 0) AS Stock,
                ISNULL(p.Estado, 'Activo') AS Estado,
                CASE
                    WHEN ISNULL(p.Stock, 0) <= 0 THEN 'Agotado'
                    ELSE 'Disponible'
                END AS Disponibilidad
            """;

        private const string CatalogSourceAndFilters =
            """
            FROM Productos p
            INNER JOIN Categorias c ON c.IdCategoria = p.IdCategoria
            LEFT JOIN TiposProducto t ON t.IdTipo = p.IdTipo
            WHERE (p.Estado = 'Activo'
                    OR (@IncluirBorradores = 1 AND p.Estado = 'Borrador'))
                AND (@Busqueda IS NULL
                    OR p.Nombre COLLATE Latin1_General_CI_AI LIKE @BusquedaPattern ESCAPE '\'
                    OR CONVERT(NVARCHAR(MAX), p.Descripcion) COLLATE Latin1_General_CI_AI LIKE @BusquedaPattern ESCAPE '\'
                    OR p.Tamano COLLATE Latin1_General_CI_AI LIKE @BusquedaPattern ESCAPE '\'
                    OR p.Material COLLATE Latin1_General_CI_AI LIKE @BusquedaPattern ESCAPE '\'
                    OR c.NombreCategoria COLLATE Latin1_General_CI_AI LIKE @BusquedaPattern ESCAPE '\')
                AND (@IdCategoria IS NULL OR p.IdCategoria = @IdCategoria)
                AND (@IdTipo IS NULL OR p.IdTipo = @IdTipo)
                AND (@PrecioMinimo IS NULL OR p.Precio >= @PrecioMinimo)
                AND (@PrecioMaximo IS NULL OR p.Precio <= @PrecioMaximo)
                AND (@Disponibilidad IS NULL
                    OR (@Disponibilidad = 'disponible' AND ISNULL(p.Stock, 0) > 0)
                    OR (@Disponibilidad = 'agotado' AND ISNULL(p.Stock, 0) <= 0))
                AND (@Tamano IS NULL
                    OR p.Tamano COLLATE Latin1_General_CI_AI = @Tamano)
                AND (@Material IS NULL
                    OR p.Material COLLATE Latin1_General_CI_AI = @Material)
                AND (@Tipo IS NULL
                    OR p.Nombre COLLATE Latin1_General_CI_AI LIKE @TipoPattern ESCAPE '\'
                    OR CONVERT(NVARCHAR(MAX), p.Descripcion) COLLATE Latin1_General_CI_AI LIKE @TipoPattern ESCAPE '\'
                    OR t.NombreTipo COLLATE Latin1_General_CI_AI LIKE @TipoPattern ESCAPE '\'
                    OR c.NombreCategoria COLLATE Latin1_General_CI_AI LIKE @TipoPattern ESCAPE '\')
                AND (@IdProducto IS NULL OR p.IdProducto = @IdProducto)
            ORDER BY
                CASE WHEN @OrdenarPor = 'precio' AND @DireccionOrden = 'asc' THEN p.Precio END ASC,
                CASE WHEN @OrdenarPor = 'precio' AND @DireccionOrden = 'desc' THEN p.Precio END DESC,
                p.IdProducto DESC
            """;

        private static SqlCommand CreateCatalogQueryCommand(SqlConnection conn, CatalogoProductoQuery query)
        {
            var cmd = new SqlCommand(
                $"SELECT{Environment.NewLine}{CatalogColumns}{Environment.NewLine}{CatalogSourceAndFilters}",
                conn)
            {
                CommandType = CommandType.Text
            };

            AddCatalogQueryParameters(cmd, query);
            return cmd;
        }

        private static SqlCommand CreatePaginatedCatalogQueryCommand(
            SqlConnection conn,
            CatalogoProductoQuery query,
            PaginationQuery pagination)
        {
            var cmd = new SqlCommand(
                $"SELECT{Environment.NewLine}{CatalogColumns},{Environment.NewLine}" +
                $"    COUNT(1) OVER() AS TotalItems{Environment.NewLine}" +
                $"{CatalogSourceAndFilters}{Environment.NewLine}" +
                "OFFSET @Offset ROWS FETCH NEXT @PageSize ROWS ONLY",
                conn)
            {
                CommandType = CommandType.Text
            };

            AddCatalogQueryParameters(cmd, query);
            cmd.Parameters.Add("@Offset", SqlDbType.Int).Value = pagination.Offset;
            cmd.Parameters.Add("@PageSize", SqlDbType.Int).Value = pagination.PageSize;
            return cmd;
        }

        private static SqlCommand CreateRelatedProductsCommand(
            SqlConnection conn,
            int productId,
            int limit)
        {
            var cmd = new SqlCommand(
                """
                DECLARE
                    @BaseCategoryId INT,
                    @BaseSize VARCHAR(80),
                    @BaseMaterial VARCHAR(80),
                    @BasePrice DECIMAL(18, 2);

                SELECT
                    @BaseCategoryId = p.IdCategoria,
                    @BaseSize = NULLIF(p.Tamano, 'No especificado'),
                    @BaseMaterial = NULLIF(p.Material, 'No especificado'),
                    @BasePrice = p.Precio
                FROM Productos p
                WHERE p.IdProducto = @IdProducto
                    AND p.Estado = 'Activo';

                SELECT TOP (@Limite)
                    p.IdProducto,
                    p.Nombre,
                    ISNULL(CONVERT(NVARCHAR(MAX), p.Descripcion), '') AS Descripcion,
                    p.Precio,
                CAST(CASE WHEN EXISTS (SELECT 1 FROM dbo.ProductoVariantes pv WHERE pv.IdProducto = p.IdProducto AND pv.Estado = 'Activo') THEN 1 ELSE 0 END AS BIT) AS TieneVariantes,
                (SELECT MIN(pv.Precio) FROM dbo.ProductoVariantes pv WHERE pv.IdProducto = p.IdProducto AND pv.Estado = 'Activo') AS PrecioDesde,
                    ISNULL(p.Imagen, '') AS Imagen,
                    p.IdCategoria,
                    c.NombreCategoria,
                    p.IdTipo,
                    ISNULL(t.NombreTipo, '') AS NombreTipo,
                    ISNULL(p.Tamano, '') AS Tamano,
                    ISNULL(p.Material, '') AS Material,
                    ISNULL(p.Caracteristicas, '') AS Caracteristicas,
                    ISNULL(p.Stock, 0) AS Stock,
                    ISNULL(p.Estado, 'Activo') AS Estado,
                    CASE
                        WHEN ISNULL(p.Stock, 0) <= 0 THEN 'Agotado'
                        ELSE 'Disponible'
                    END AS Disponibilidad
                FROM Productos p
                INNER JOIN Categorias c ON c.IdCategoria = p.IdCategoria
                LEFT JOIN TiposProducto t ON t.IdTipo = p.IdTipo
                WHERE p.Estado = 'Activo'
                    AND p.IdProducto <> @IdProducto
                    AND @BaseCategoryId IS NOT NULL
                    AND (
                        p.IdCategoria = @BaseCategoryId
                        OR (@BaseMaterial IS NOT NULL
                            AND p.Material COLLATE Latin1_General_CI_AI = @BaseMaterial)
                        OR (@BaseSize IS NOT NULL
                            AND p.Tamano COLLATE Latin1_General_CI_AI = @BaseSize)
                    )
                ORDER BY
                    (
                        CASE WHEN p.IdCategoria = @BaseCategoryId THEN 4 ELSE 0 END +
                        CASE WHEN @BaseMaterial IS NOT NULL
                            AND p.Material COLLATE Latin1_General_CI_AI = @BaseMaterial THEN 2 ELSE 0 END +
                        CASE WHEN @BaseSize IS NOT NULL
                            AND p.Tamano COLLATE Latin1_General_CI_AI = @BaseSize THEN 1 ELSE 0 END
                    ) DESC,
                    ABS(p.Precio - @BasePrice) ASC,
                    p.IdProducto DESC;
                """,
                conn)
            {
                CommandType = CommandType.Text
            };

            cmd.Parameters.Add("@IdProducto", SqlDbType.Int).Value = productId;
            cmd.Parameters.Add("@Limite", SqlDbType.Int).Value = limit;
            return cmd;
        }

        private static void AddCatalogQueryParameters(SqlCommand cmd, CatalogoProductoQuery query)
        {
            var searchTerm = query.NormalizedSearchTerm;
            var searchPattern = searchTerm is null ? null : $"%{EscapeLikeValue(searchTerm)}%";

            AddNullableTextParameter(cmd, "@Busqueda", searchTerm);
            AddNullableTextParameter(cmd, "@BusquedaPattern", searchPattern, -1);
            cmd.Parameters.Add("@IdCategoria", SqlDbType.Int).Value =
                query.HasCategoryFilter ? query.IdCategoria!.Value : DBNull.Value;
            cmd.Parameters.Add("@IdTipo", SqlDbType.Int).Value =
                query.HasTypeIdFilter ? query.IdTipo!.Value : DBNull.Value;
            AddNullableDecimalParameter(cmd, "@PrecioMinimo", query.NormalizedMinimumPrice);
            AddNullableDecimalParameter(cmd, "@PrecioMaximo", query.NormalizedMaximumPrice);
            AddNullableTextParameter(cmd, "@Disponibilidad", query.NormalizedAvailability, 20);
            AddNullableTextParameter(cmd, "@Tamano", query.NormalizedSize, 80);
            AddNullableTextParameter(cmd, "@Material", query.NormalizedMaterial, 80);
            AddTextFilterParameters(cmd, "@Tipo", "@TipoPattern", query.NormalizedType);
            cmd.Parameters.Add("@IdProducto", SqlDbType.Int).Value = DBNull.Value;
            cmd.Parameters.Add("@IncluirBorradores", SqlDbType.Bit).Value = query.IncluirBorradores;
            AddNullableTextParameter(cmd, "@OrdenarPor", query.NormalizedSortField, 20);
            AddNullableTextParameter(cmd, "@DireccionOrden", query.NormalizedSortDirection, 10);
        }

        private static void AddTextFilterParameters(
            SqlCommand cmd,
            string valueParameterName,
            string patternParameterName,
            string? value)
        {
            var pattern = value is null ? null : $"%{EscapeLikeValue(value)}%";
            AddNullableTextParameter(cmd, valueParameterName, value);
            AddNullableTextParameter(cmd, patternParameterName, pattern, -1);
        }

        private static void AddNullableTextParameter(
            SqlCommand cmd,
            string parameterName,
            string? value,
            int size = 255)
        {
            cmd.Parameters.Add(parameterName, SqlDbType.NVarChar, size).Value =
                value is null ? DBNull.Value : value;
        }

        private static void AddNullableDecimalParameter(
            SqlCommand cmd,
            string parameterName,
            decimal? value)
        {
            var parameter = cmd.Parameters.Add(parameterName, SqlDbType.Decimal);
            parameter.Precision = 18;
            parameter.Scale = 2;
            parameter.Value = value.HasValue ? value.Value : (object)DBNull.Value;
        }

        private static string EscapeLikeValue(string value)
        {
            return value
                .Replace(@"\", @"\\")
                .Replace("%", @"\%")
                .Replace("_", @"\_")
                .Replace("[", @"\[");
        }

        private static void AddProductParameters(SqlCommand cmd, CreateProductoRequest request)
        {
            cmd.Parameters.Add("@Nombre", SqlDbType.VarChar, 150).Value = request.Nombre;
            cmd.Parameters.Add("@Descripcion", SqlDbType.VarChar, -1).Value = request.Descripcion;
            cmd.Parameters.Add("@Precio", SqlDbType.Decimal).Value = request.Precio;
            cmd.Parameters.Add("@Imagen", SqlDbType.VarChar, 255).Value = request.Imagen;
            cmd.Parameters.Add("@IdCategoria", SqlDbType.Int).Value = request.IdCategoria;
            cmd.Parameters.Add("@IdTipo", SqlDbType.Int).Value =
                request.IdTipo.HasValue ? request.IdTipo.Value : DBNull.Value;
            cmd.Parameters.Add("@Tamano", SqlDbType.VarChar, 80).Value = GetProductAttributeValue(request.Tamano);
            cmd.Parameters.Add("@Material", SqlDbType.VarChar, 80).Value = GetProductAttributeValue(request.Material);
            cmd.Parameters.Add("@Caracteristicas", SqlDbType.VarChar, 500).Value =
                string.IsNullOrWhiteSpace(request.Caracteristicas) ? string.Empty : request.Caracteristicas.Trim();
            cmd.Parameters.Add("@CantidadDisponible", SqlDbType.Int).Value = request.CantidadDisponible;
            cmd.Parameters.Add("@CantidadMinima", SqlDbType.Int).Value = request.CantidadMinima;
        }

        private static void AddProductParameters(SqlCommand cmd, UpdateProductoRequest request)
        {
            cmd.Parameters.Add("@Nombre", SqlDbType.VarChar, 150).Value = request.Nombre;
            cmd.Parameters.Add("@Descripcion", SqlDbType.VarChar, -1).Value = request.Descripcion;
            cmd.Parameters.Add("@Precio", SqlDbType.Decimal).Value = request.Precio;
            cmd.Parameters.Add("@Imagen", SqlDbType.VarChar, 255).Value =
                string.IsNullOrWhiteSpace(request.Imagen) ? DBNull.Value : request.Imagen;
            cmd.Parameters.Add("@IdCategoria", SqlDbType.Int).Value = request.IdCategoria;
            cmd.Parameters.Add("@IdTipo", SqlDbType.Int).Value =
                request.IdTipo.HasValue ? request.IdTipo.Value : DBNull.Value;
            cmd.Parameters.Add("@Tamano", SqlDbType.VarChar, 80).Value = GetNullableProductAttributeValue(request.Tamano);
            cmd.Parameters.Add("@Material", SqlDbType.VarChar, 80).Value = GetNullableProductAttributeValue(request.Material);
            cmd.Parameters.Add("@Caracteristicas", SqlDbType.VarChar, 500).Value =
                string.IsNullOrWhiteSpace(request.Caracteristicas) ? string.Empty : request.Caracteristicas.Trim();
            cmd.Parameters.Add("@CantidadDisponible", SqlDbType.Int).Value = request.CantidadDisponible;
            cmd.Parameters.Add("@CantidadMinima", SqlDbType.Int).Value = request.CantidadMinima;
        }

        private static string GetProductAttributeValue(string? value)
        {
            return string.IsNullOrWhiteSpace(value) ? "No especificado" : value.Trim();
        }

        private static object GetNullableProductAttributeValue(string? value)
        {
            return string.IsNullOrWhiteSpace(value) ? DBNull.Value : value.Trim();
        }

        private static TipoProductoResponseDto MapTipoProducto(SqlDataReader reader)
        {
            return new TipoProductoResponseDto
            {
                IdTipo = GetInt32(reader, "IdTipo"),
                NombreTipo = GetString(reader, "NombreTipo"),
                Descripcion = GetString(reader, "Descripcion"),
                Estado = GetString(reader, "Estado")
            };
        }

        private static CategoriaResponseDto MapCategoria(SqlDataReader reader)
        {
            return new CategoriaResponseDto
            {
                IdCategoria = GetInt32(reader, "IdCategoria"),
                NombreCategoria = GetString(reader, "NombreCategoria"),
                Descripcion = GetString(reader, "Descripcion"),
                Estado = GetString(reader, "Estado")
            };
        }

        private static CatalogoProductoResponseDto MapCatalogProduct(SqlDataReader reader)
        {
            return new CatalogoProductoResponseDto
            {
                IdProducto = GetInt32(reader, "IdProducto"),
                Nombre = GetString(reader, "Nombre"),
                Descripcion = GetString(reader, "Descripcion"),
                Precio = GetDecimal(reader, "Precio"),
                TieneVariantes = reader.GetBoolean(reader.GetOrdinal("TieneVariantes")),
                PrecioDesde = reader.IsDBNull(reader.GetOrdinal("PrecioDesde")) ? null : reader.GetDecimal(reader.GetOrdinal("PrecioDesde")),
                Imagen = GetString(reader, "Imagen"),
                IdCategoria = GetInt32(reader, "IdCategoria"),
                NombreCategoria = GetString(reader, "NombreCategoria"),
                IdTipo = GetNullableInt32(reader, "IdTipo"),
                NombreTipo = GetString(reader, "NombreTipo"),
                Tamano = GetString(reader, "Tamano"),
                Material = GetString(reader, "Material"),
                Caracteristicas = GetString(reader, "Caracteristicas"),
                Stock = GetInt32(reader, "Stock"),
                Disponibilidad = GetString(reader, "Disponibilidad"),
                Estado = GetString(reader, "Estado")
            };
        }

        private static string GetString(SqlDataReader reader, string columnName)
        {
            var ordinal = reader.GetOrdinal(columnName);
            return reader.IsDBNull(ordinal) ? string.Empty : reader.GetString(ordinal);
        }

        private static int GetInt32(SqlDataReader reader, string columnName)
        {
            var ordinal = reader.GetOrdinal(columnName);
            return reader.IsDBNull(ordinal) ? 0 : reader.GetInt32(ordinal);
        }

        private static int? GetNullableInt32(SqlDataReader reader, string columnName)
        {
            var ordinal = reader.GetOrdinal(columnName);
            return reader.IsDBNull(ordinal) ? null : reader.GetInt32(ordinal);
        }

        private static bool GetBoolean(SqlDataReader reader, string columnName)
        {
            var ordinal = reader.GetOrdinal(columnName);
            return !reader.IsDBNull(ordinal) && reader.GetBoolean(ordinal);
        }

        private static decimal GetDecimal(SqlDataReader reader, string columnName)
        {
            var ordinal = reader.GetOrdinal(columnName);
            return reader.IsDBNull(ordinal) ? 0 : reader.GetDecimal(ordinal);
        }
    }
}
