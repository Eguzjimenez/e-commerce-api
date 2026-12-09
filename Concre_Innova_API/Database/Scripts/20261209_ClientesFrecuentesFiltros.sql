-- Parametros opcionales: las versiones anteriores de la API siguen funcionando.
-- Los importes por categoria incluyen solo sus lineas, sin multiplicar pedidos.
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.SP_EstadisticasClientesFrecuentes
    @Top INT = 10,
    @FechaDesde DATE = NULL,
    @FechaHasta DATE = NULL,
    @IdCategoria INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @Top <= 0 SET @Top = 10;
    IF @FechaDesde > @FechaHasta
        THROW 50001, 'La fecha inicial no puede ser posterior a la fecha final.', 1;
    IF @FechaHasta = '99991231'
        THROW 50002, 'La fecha final debe ser anterior al 31/12/9999.', 1;

    DECLARE @Limite DATE = DATEADD(DAY, 1, @FechaHasta);

    ;WITH PedidosFiltrados AS
    (
        SELECT P.IdPedido, P.IdCliente,
            CASE WHEN @IdCategoria IS NULL THEN P.Total ELSE Categoria.Total END AS Total
        FROM dbo.Pedidos P
        OUTER APPLY
        (
            SELECT SUM(DP.Subtotal) AS Total
            FROM dbo.DetallePedido DP
            INNER JOIN dbo.Productos PR ON PR.IdProducto = DP.IdProducto
            WHERE DP.IdPedido = P.IdPedido AND PR.IdCategoria = @IdCategoria
        ) Categoria
        WHERE P.Estado <> 'Cancelado'
            AND (@FechaDesde IS NULL OR P.FechaPedido >= @FechaDesde)
            AND (@Limite IS NULL OR P.FechaPedido < @Limite)
            AND (@IdCategoria IS NULL OR Categoria.Total IS NOT NULL)
    )
    SELECT TOP (@Top)
        C.IdCliente,
        LTRIM(RTRIM(CONCAT(ISNULL(C.Nombre, ''), ' ', ISNULL(C.Apellido, '')))) AS NombreCliente,
        COUNT(1) AS CantidadPedidos,
        SUM(P.Total) AS TotalComprado
    FROM PedidosFiltrados P
    INNER JOIN dbo.Clientes C ON C.IdCliente = P.IdCliente
    GROUP BY C.IdCliente, C.Nombre, C.Apellido
    HAVING COUNT(1) > 1
    ORDER BY COUNT(1) DESC, SUM(P.Total) DESC, C.IdCliente;
END;
GO
