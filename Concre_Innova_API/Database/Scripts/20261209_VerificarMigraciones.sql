-- Verificacion de solo lectura de datos de negocio. Solo escribe tablas temporales.
SET NOCOUNT ON;
SET XACT_ABORT ON;

IF OBJECT_ID('dbo.sp_EliminarCategoria', 'P') IS NULL
    THROW 50100, 'No existe sp_EliminarCategoria.', 1;
IF NOT EXISTS (SELECT 1 FROM sys.parameters
    WHERE object_id = OBJECT_ID('dbo.SP_EstadisticasClientesFrecuentes') AND name = '@IdCategoria')
    THROW 50101, 'Faltan los parametros de clientes frecuentes.', 1;

DECLARE @IdInexistente INT = -2147483648;
IF EXISTS (SELECT 1 FROM dbo.Categorias WHERE IdCategoria = @IdInexistente)
    THROW 50102, 'El identificador reservado de verificacion existe; no se ejecutara ninguna eliminacion.', 1;

CREATE TABLE #Categoria (Exito BIT, CodigoHttp INT, Mensaje NVARCHAR(4000));
INSERT INTO #Categoria EXEC dbo.sp_EliminarCategoria @IdCategoria = @IdInexistente;
IF NOT EXISTS (SELECT 1 FROM #Categoria WHERE Exito = 0 AND CodigoHttp = 404)
    THROW 50103, 'La eliminacion no devuelve 404 para una categoria inexistente.', 1;

DECLARE @Desde DATE = (SELECT MIN(CAST(FechaPedido AS DATE)) FROM dbo.Pedidos);
DECLARE @Hasta DATE = @Desde;
DECLARE @Categoria INT = (SELECT MIN(IdCategoria) FROM dbo.Productos);
DECLARE @Casos TABLE (Id INT IDENTITY, Desde DATE, Hasta DATE, Categoria INT);
INSERT INTO @Casos (Desde, Hasta, Categoria) VALUES
    (NULL, NULL, NULL), (@Desde, @Hasta, NULL), (NULL, NULL, @Categoria),
    (@Desde, @Hasta, @Categoria), (NULL, NULL, @IdInexistente),
    (@Desde, NULL, NULL), (NULL, @Hasta, NULL);

CREATE TABLE #Actual (IdCliente INT, NombreCliente NVARCHAR(1000), CantidadPedidos INT, TotalComprado DECIMAL(38, 4));
CREATE TABLE #Esperado (IdCliente INT, NombreCliente NVARCHAR(1000), CantidadPedidos INT, TotalComprado DECIMAL(38, 4));
DECLARE @Caso INT = 1;
WHILE @Caso <= (SELECT COUNT(*) FROM @Casos)
BEGIN
    SELECT @Desde = Desde, @Hasta = Hasta, @Categoria = Categoria FROM @Casos WHERE Id = @Caso;
    TRUNCATE TABLE #Actual;
    TRUNCATE TABLE #Esperado;
    INSERT INTO #Actual EXEC dbo.SP_EstadisticasClientesFrecuentes
        @Top = 10, @FechaDesde = @Desde, @FechaHasta = @Hasta, @IdCategoria = @Categoria;

    ;WITH Importes AS
    (
        SELECT DP.IdPedido, SUM(DP.Subtotal) AS Total
        FROM dbo.DetallePedido DP
        INNER JOIN dbo.Productos PR ON PR.IdProducto = DP.IdProducto
        WHERE PR.IdCategoria = @Categoria
        GROUP BY DP.IdPedido
    )
    INSERT INTO #Esperado
    SELECT TOP (10) C.IdCliente,
        LTRIM(RTRIM(CONCAT(ISNULL(C.Nombre, ''), ' ', ISNULL(C.Apellido, '')))),
        COUNT(DISTINCT P.IdPedido),
        SUM(CASE WHEN @Categoria IS NULL THEN P.Total ELSE I.Total END)
    FROM dbo.Pedidos P
    INNER JOIN dbo.Clientes C ON C.IdCliente = P.IdCliente
    LEFT JOIN Importes I ON I.IdPedido = P.IdPedido
    WHERE P.Estado <> 'Cancelado'
        AND (@Desde IS NULL OR CAST(P.FechaPedido AS DATE) >= @Desde)
        AND (@Hasta IS NULL OR CAST(P.FechaPedido AS DATE) <= @Hasta)
        AND (@Categoria IS NULL OR I.Total IS NOT NULL)
    GROUP BY C.IdCliente, C.Nombre, C.Apellido
    HAVING COUNT(DISTINCT P.IdPedido) > 1
    ORDER BY COUNT(DISTINCT P.IdPedido) DESC,
        SUM(CASE WHEN @Categoria IS NULL THEN P.Total ELSE I.Total END) DESC, C.IdCliente;

    IF EXISTS (SELECT * FROM #Actual EXCEPT SELECT * FROM #Esperado)
        OR EXISTS (SELECT * FROM #Esperado EXCEPT SELECT * FROM #Actual)
        THROW 50104, 'El resultado de clientes frecuentes no coincide con los filtros solicitados.', 1;
    SET @Caso += 1;
END;

DROP TABLE #Actual, #Esperado, #Categoria;
PRINT 'MIGRACIONES_OK: categorias y siete escenarios de clientes frecuentes verificados.';
GO
