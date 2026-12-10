-- Correcciones funcionales. No borra pedidos, pagos ni comprobantes.
SET NOCOUNT ON;
SET QUOTED_IDENTIFIER ON;
GO
CREATE OR ALTER PROCEDURE dbo.SP_ObtenerFacturasAdmin
(
    @Busqueda     NVARCHAR(120) = NULL,
    @Estado       VARCHAR(30)   = NULL,  -- pagada | pendiente | vencida | revision
    @Desde        DATE          = NULL,
    @Hasta        DATE          = NULL,
    @Pagina       INT           = 1,
    @TamanoPagina INT           = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Offset INT = (@Pagina - 1) * @TamanoPagina;
    DECLARE @Filtro NVARCHAR(140) =
        CASE WHEN NULLIF(LTRIM(RTRIM(@Busqueda)), '') IS NULL THEN NULL
             ELSE '%' + LTRIM(RTRIM(@Busqueda)) + '%' END;

    ;WITH Base AS (
        SELECT
            V.IdVenta,
            V.IdPedido,
            V.FechaVenta,
            V.FechaVencimiento,
            V.MetodoPago,
            V.EstadoPago,
            V.Total,
            V.Observaciones,
            P.Estado                        AS EstadoPedido,
            P.IdCliente,
            LTRIM(RTRIM(ISNULL(C.Nombre, '') + ' ' + ISNULL(C.Apellido, ''))) AS Cliente,
            C.Correo                        AS CorreoCliente,
            (SELECT COUNT(1) FROM dbo.Pagos PG WHERE PG.IdVenta = V.IdVenta) AS TotalPagos,
            (SELECT SUM(PG.Monto) FROM dbo.Pagos PG WHERE PG.IdVenta = V.IdVenta) AS MontoPagado
        FROM dbo.Ventas V
        INNER JOIN dbo.Pedidos P  ON P.IdPedido = V.IdPedido
        LEFT  JOIN dbo.Clientes C ON C.IdCliente = P.IdCliente
    ),
    Clasificada AS (
        SELECT
            Base.*,
            CASE
                WHEN EstadoPago = 'Anulada' THEN 'anulada'
                WHEN EstadoPago = 'Pagada' THEN 'pagada'
                WHEN EstadoPedido = 'Cancelado' THEN 'anulada'
                WHEN EstadoPago = 'En verificacion' THEN 'revision'
                WHEN FechaVencimiento IS NOT NULL
                     AND FechaVencimiento < GETDATE() THEN 'vencida'
                ELSE 'pendiente'
            END AS EstadoFactura,
            DATEDIFF(DAY, GETDATE(), FechaVencimiento) AS DiasParaVencer
        FROM Base
    ),
    Filtrada AS (
        SELECT *
        FROM Clasificada
        WHERE (@Filtro IS NULL
               OR Cliente LIKE @Filtro
               OR CorreoCliente LIKE @Filtro
               OR CAST(IdVenta AS VARCHAR(20)) LIKE @Filtro
               OR CAST(IdPedido AS VARCHAR(20)) LIKE @Filtro
               OR CONCAT('PED-', RIGHT(CONCAT('000', IdPedido), CASE WHEN IdPedido < 1000 THEN 3 ELSE LEN(IdPedido) END)) LIKE @Filtro)
          AND (NULLIF(@Estado, '') IS NULL OR EstadoFactura = @Estado)
          AND (@Desde IS NULL OR FechaVenta >= DATEADD(HOUR, 6, CAST(@Desde AS DATETIME)))
          AND (@Hasta IS NULL OR FechaVenta < DATEADD(HOUR, 6, DATEADD(DAY, 1, CAST(@Hasta AS DATETIME))))
    )
    SELECT
        IdVenta, IdPedido, FechaVenta, FechaVencimiento, MetodoPago, EstadoPago,
        Total, Observaciones, EstadoPedido, IdCliente, Cliente, CorreoCliente,
        TotalPagos, ISNULL(MontoPagado, 0) AS MontoPagado,
        EstadoFactura, DiasParaVencer,
        COUNT(1) OVER ()                                       AS TotalItems,
        SUM(CASE WHEN EstadoFactura = 'pagada'    THEN 1 ELSE 0 END) OVER () AS TotalPagadas,
        SUM(CASE WHEN EstadoFactura = 'pendiente' THEN 1 ELSE 0 END) OVER () AS TotalPendientes,
        SUM(CASE WHEN EstadoFactura = 'vencida'   THEN 1 ELSE 0 END) OVER () AS TotalVencidas,
        SUM(CASE WHEN EstadoFactura = 'revision'  THEN 1 ELSE 0 END) OVER () AS TotalEnRevision,
        SUM(CASE WHEN EstadoFactura NOT IN ('pagada', 'anulada') THEN Total ELSE 0 END) OVER () AS MontoPorCobrar
    FROM Filtrada
    ORDER BY
        CASE EstadoFactura
            WHEN 'vencida' THEN 0 WHEN 'revision' THEN 1
            WHEN 'pendiente' THEN 2 ELSE 3 END,
        FechaVenta DESC
    OFFSET @Offset ROWS FETCH NEXT @TamanoPagina ROWS ONLY;
END;
GO

/* 4. Detalle -------------------------------------------------------------- */
CREATE OR ALTER PROCEDURE dbo.SP_ObtenerFacturaDetalle
(
    @IdVenta INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        V.IdVenta, V.IdPedido, V.FechaVenta, V.FechaVencimiento,
        V.MetodoPago, V.EstadoPago, V.Total, V.Observaciones,
        P.Estado           AS EstadoPedido,
        P.FechaPedido,
        P.DireccionEntrega,
        LTRIM(RTRIM(ISNULL(C.Nombre, '') + ' ' + ISNULL(C.Apellido, ''))) AS Cliente,
        C.Correo           AS CorreoCliente,
        C.Telefono         AS TelefonoCliente,
        CASE
            WHEN V.EstadoPago = 'Anulada' THEN 'anulada'
            WHEN V.EstadoPago = 'Pagada' THEN 'pagada'
            WHEN P.Estado = 'Cancelado' THEN 'anulada'
            WHEN V.EstadoPago = 'En verificacion' THEN 'revision'
            WHEN V.FechaVencimiento IS NOT NULL
                 AND V.FechaVencimiento < GETDATE() THEN 'vencida'
            ELSE 'pendiente'
        END AS EstadoFactura
    FROM dbo.Ventas V
    INNER JOIN dbo.Pedidos P  ON P.IdPedido = V.IdPedido
    LEFT  JOIN dbo.Clientes C ON C.IdCliente = P.IdCliente
    WHERE V.IdVenta = @IdVenta;

    SELECT
        D.IdDetallePedido AS IdDetalle,
        D.IdProducto,
        ISNULL(PR.Nombre, CONCAT('Producto #', D.IdProducto)) AS NombreProducto,
        D.NombreVariante,
        D.Cantidad,
        D.PrecioUnitario,
        D.Subtotal
    FROM dbo.DetallePedido D
    INNER JOIN dbo.Ventas V     ON V.IdPedido = D.IdPedido
    LEFT  JOIN dbo.Productos PR ON PR.IdProducto = D.IdProducto
    WHERE V.IdVenta = @IdVenta
    ORDER BY D.IdDetallePedido;

    SELECT
        PG.IdPago, PG.Monto, PG.FechaPago, PG.MetodoPago,
        PG.Referencia, PG.ComprobanteArchivo
    FROM dbo.Pagos PG
    WHERE PG.IdVenta = @IdVenta
    ORDER BY PG.FechaPago DESC;
END;
GO

/* 5. Cambio de estado ----------------------------------------------------- */
CREATE OR ALTER PROCEDURE dbo.SP_ActualizarEstadoFactura
(
    @IdVenta       INT,
    @EstadoPago    VARCHAR(30),
    @Observaciones VARCHAR(400) = NULL,
    @IdUsuario     INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @EstadoPago NOT IN ('Pagada', 'Pendiente', 'En verificacion', 'Anulada')
        BEGIN
            SELECT 0 AS Codigo, 'ESTADO_INVALIDO' AS Mensaje;
            RETURN;
        END

        IF @EstadoPago <> 'Anulada' AND EXISTS (
            SELECT 1 FROM dbo.Ventas V JOIN dbo.Pedidos P ON P.IdPedido=V.IdPedido
            WHERE V.IdVenta=@IdVenta AND P.Estado='Cancelado')
        BEGIN
            SELECT 0 AS Codigo, 'PEDIDO_CANCELADO' AS Mensaje;
            RETURN;
        END;
        IF NOT EXISTS (SELECT 1 FROM dbo.Ventas WHERE IdVenta = @IdVenta)
        BEGIN
            SELECT 0 AS Codigo, 'FACTURA_NO_ENCONTRADA' AS Mensaje;
            RETURN;
        END

        DECLARE @Anterior VARCHAR(30) =
            (SELECT EstadoPago FROM dbo.Ventas WHERE IdVenta = @IdVenta);

        BEGIN TRANSACTION;

        UPDATE dbo.Ventas
        SET EstadoPago    = @EstadoPago,
            Observaciones = NULLIF(LTRIM(RTRIM(ISNULL(@Observaciones, ''))), '')
        WHERE IdVenta = @IdVenta;

        INSERT INTO dbo.Bitacora (IdUsuario, TablaAfectada, Operacion, Descripcion, FechaHora)
        VALUES (@IdUsuario, 'Ventas', 'UPDATE',
                CONCAT('Factura #', @IdVenta, ' paso de ', @Anterior, ' a ', @EstadoPago, '.'),
                GETDATE());

        COMMIT TRANSACTION;

        SELECT 1 AS Codigo, 'FACTURA_ACTUALIZADA' AS Mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje;
    END CATCH
END;
GO


CREATE OR ALTER PROCEDURE dbo.SP_CancelarPedido
(
    @IdPedido INT,
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @EstadoActual VARCHAR(50);

    BEGIN TRY
        BEGIN TRANSACTION;

        SELECT @EstadoActual = Estado
        FROM dbo.Pedidos WITH (UPDLOCK, HOLDLOCK)
        WHERE IdPedido = @IdPedido;

        IF @EstadoActual IS NULL
        BEGIN
            THROW 51004, 'PEDIDO_NO_ENCONTRADO', 1;
        END;

        IF @EstadoActual IN ('Cancelado', 'Entregado')
        BEGIN
            THROW 51005, 'PEDIDO_NO_CANCELABLE', 1;
        END;

        SELECT
            IdProducto,
            SUM(Cantidad) AS Cantidad
        INTO #ProductosDevueltos
        FROM dbo.DetallePedido
        WHERE IdPedido = @IdPedido
        GROUP BY IdProducto;

        SELECT
            IdVariante,
            SUM(Cantidad) AS Cantidad
        INTO #VariantesDevueltas
        FROM dbo.DetallePedido
        WHERE IdPedido = @IdPedido
          AND IdVariante IS NOT NULL
        GROUP BY IdVariante;

        UPDATE P
        SET P.Stock = ISNULL(P.Stock, 0) + D.Cantidad
        FROM dbo.Productos P
        INNER JOIN #ProductosDevueltos D
            ON D.IdProducto = P.IdProducto;

        UPDATE V
        SET V.Stock = V.Stock + D.Cantidad
        FROM dbo.ProductoVariantes V
        INNER JOIN #VariantesDevueltas D
            ON D.IdVariante = V.IdVariante;

        UPDATE dbo.Pedidos
        SET Estado = 'Cancelado'
        WHERE IdPedido = @IdPedido;

        UPDATE dbo.Ventas SET EstadoPago='Anulada'
        WHERE IdPedido=@IdPedido AND EstadoPago <> 'Pagada';

        INSERT dbo.Bitacora
        (
            IdUsuario,
            TablaAfectada,
            Operacion,
            Descripcion,
            FechaHora
        )
        VALUES
        (
            @IdUsuario,
            'Pedidos',
            'CANCEL',
            CONCAT(
                'Pedido #',
                @IdPedido,
                ' cancelado. Estado previo: "',
                @EstadoActual,
                '".'),
            GETDATE()
        );

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            'PEDIDO_CANCELADO' AS Mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje;
    END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.SP_RegistrarPedido
(
    @IdUsuario INT,
    @DireccionEntrega VARCHAR(255),
    @MetodoPago VARCHAR(50),
    @Carrito dbo.TVP_PedidoItem READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @IdCliente INT;
    DECLARE @IdPedido INT;
    DECLARE @Total DECIMAL(10,2);
    DECLARE @ProductosEsperados INT;
    DECLARE @VariantesEsperadas INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Usuarios
            WHERE IdUsuario = @IdUsuario
              AND Estado = 'Activo'
        )
        BEGIN
            THROW 50001, 'USUARIO_NO_EXISTE', 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM @Carrito)
        BEGIN
            THROW 50002, 'CARRITO_VACIO', 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM @Carrito
            WHERE IdProducto <= 0
               OR Cantidad <= 0
        )
        BEGIN
            THROW 50003, 'ITEM_INVALIDO', 1;
        END;

        IF EXISTS (SELECT 1 FROM @Carrito C WHERE C.IdVariante IS NULL AND EXISTS (
            SELECT 1 FROM dbo.ProductoVariantes V WITH (UPDLOCK, HOLDLOCK)
            WHERE V.IdProducto=C.IdProducto AND V.Estado='Activo'))
            THROW 50007, 'VARIANTE_REQUERIDA', 1;

        SELECT
            C.IdProducto,
            C.IdVariante,
            SUM(C.Cantidad) AS Cantidad,
            MAX(NULLIF(C.NombreVariante, '')) AS NombreVariante,
            MAX(NULLIF(C.Tamano, '')) AS Tamano,
            MAX(NULLIF(C.Material, '')) AS Material,
            MAX(NULLIF(C.Color, '')) AS Color
        INTO #ItemsPedido
        FROM @Carrito C
        GROUP BY
            C.IdProducto,
            C.IdVariante;

        SELECT
            I.IdProducto,
            SUM(I.Cantidad) AS Cantidad
        INTO #ProductosRequeridos
        FROM #ItemsPedido I
        GROUP BY I.IdProducto;

        SELECT
            I.IdProducto,
            I.IdVariante,
            SUM(I.Cantidad) AS Cantidad
        INTO #VariantesRequeridas
        FROM #ItemsPedido I
        WHERE I.IdVariante IS NOT NULL
        GROUP BY
            I.IdProducto,
            I.IdVariante;

        SELECT
            @ProductosEsperados = COUNT(*)
        FROM #ProductosRequeridos;

        SELECT
            @VariantesEsperadas = COUNT(*)
        FROM #VariantesRequeridas;

        SELECT TOP (1)
            @IdCliente = IdCliente
        FROM dbo.Clientes
        WHERE IdUsuario = @IdUsuario
          AND ISNULL(Estado, 'Activo') = 'Activo'
        ORDER BY IdCliente DESC;

        IF @IdCliente IS NULL
        BEGIN
            INSERT dbo.Clientes
            (
                IdUsuario,
                Nombre,
                Apellido,
                Correo,
                Telefono,
                Direccion,
                Estado,
                FechaRegistro
            )
            SELECT
                IdUsuario,
                Nombre,
                Apellido,
                Correo,
                Telefono,
                @DireccionEntrega,
                'Activo',
                GETDATE()
            FROM dbo.Usuarios
            WHERE IdUsuario = @IdUsuario;

            SET @IdCliente = CONVERT(INT, SCOPE_IDENTITY());
        END;

        SELECT
            @Total = SUM(COALESCE(V.Precio, P.Precio) * I.Cantidad)
        FROM #ItemsPedido I
        INNER JOIN dbo.Productos P
            ON P.IdProducto = I.IdProducto
        LEFT JOIN dbo.ProductoVariantes V
            ON V.IdVariante = I.IdVariante
           AND V.IdProducto = I.IdProducto
           AND V.Estado = 'Activo'
        WHERE P.Estado = 'Activo';

        IF @Total IS NULL
        BEGIN
            THROW 50004, 'STOCK_INSUFICIENTE', 1;
        END;

        UPDATE P WITH (UPDLOCK, HOLDLOCK)
        SET P.Stock = P.Stock - R.Cantidad
        FROM dbo.Productos P
        INNER JOIN #ProductosRequeridos R
            ON R.IdProducto = P.IdProducto
        WHERE P.Estado = 'Activo'
          AND ISNULL(P.Stock, 0) >= R.Cantidad;

        IF @@ROWCOUNT <> @ProductosEsperados
        BEGIN
            THROW 50004, 'STOCK_INSUFICIENTE', 1;
        END;

        UPDATE V WITH (UPDLOCK, HOLDLOCK)
        SET V.Stock = V.Stock - R.Cantidad
        FROM dbo.ProductoVariantes V
        INNER JOIN #VariantesRequeridas R
            ON R.IdVariante = V.IdVariante
           AND R.IdProducto = V.IdProducto
        WHERE V.Estado = 'Activo'
          AND V.Stock >= R.Cantidad;

        IF @@ROWCOUNT <> @VariantesEsperadas
        BEGIN
            THROW 50004, 'STOCK_INSUFICIENTE', 1;
        END;

        INSERT dbo.Pedidos
        (
            IdCliente,
            FechaPedido,
            Estado,
            DireccionEntrega,
            Total
        )
        VALUES
        (
            @IdCliente,
            GETDATE(),
            'Pendiente',
            @DireccionEntrega,
            @Total
        );

        SET @IdPedido = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.DetallePedido
        (
            IdPedido,
            IdProducto,
            IdVariante,
            NombreVariante,
            Tamano,
            Material,
            Color,
            Cantidad,
            PrecioUnitario,
            Subtotal
        )
        SELECT
            @IdPedido,
            I.IdProducto,
            I.IdVariante,
            COALESCE(V.NombreVariante, I.NombreVariante),
            COALESCE(V.Tamano, I.Tamano, P.Tamano),
            COALESCE(V.Material, I.Material, P.Material),
            I.Color,
            I.Cantidad,
            COALESCE(V.Precio, P.Precio),
            COALESCE(V.Precio, P.Precio) * I.Cantidad
        FROM #ItemsPedido I
        INNER JOIN dbo.Productos P
            ON P.IdProducto = I.IdProducto
        LEFT JOIN dbo.ProductoVariantes V
            ON V.IdVariante = I.IdVariante
           AND V.IdProducto = I.IdProducto;

        INSERT dbo.Ventas
        (
            IdPedido,
            FechaVenta,
            MetodoPago,
            EstadoPago,
            Total
        )
        VALUES
        (
            @IdPedido,
            GETDATE(),
            @MetodoPago,
            'Pendiente',
            @Total
        );

        INSERT dbo.Bitacora
        (
            IdUsuario,
            TablaAfectada,
            Operacion,
            Descripcion,
            FechaHora
        )
        VALUES
        (
            @IdUsuario,
            'Pedidos',
            'INSERT',
            CONCAT(
                'Pedido #',
                @IdPedido,
                ' creado. Cliente: ',
                @IdCliente,
                '. Metodo de pago: ',
                @MetodoPago,
                '.'),
            GETDATE()
        );

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            'PEDIDO_REGISTRADO' AS Mensaje,
            @IdPedido AS IdPedido,
            @IdCliente AS IdCliente,
            @Total AS Total,
            (SELECT FechaPedido FROM dbo.Pedidos WHERE IdPedido=@IdPedido) AS FechaPedido;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje;
    END CATCH;
END;
GO
CREATE OR ALTER PROCEDURE dbo.SP_ValidarStockCarrito
(
    @Carrito dbo.TVP_PedidoItem READONLY
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        C.IdProducto,
        C.IdVariante,
        SUM(C.Cantidad) AS Cantidad
    INTO #ItemsCarrito
    FROM @Carrito C
    GROUP BY
        C.IdProducto,
        C.IdVariante;

    SELECT
        C.IdProducto,
        SUM(C.Cantidad) AS Cantidad
    INTO #ProductosCarrito
    FROM #ItemsCarrito C
    GROUP BY C.IdProducto;

    SELECT
        C.IdProducto,
        C.IdVariante,
        CASE
            WHEN C.IdVariante IS NULL THEN P.Nombre
            ELSE CONCAT(P.Nombre, ' - ', V.NombreVariante)
        END AS Nombre,
        C.Cantidad AS CantidadSolicitada,
        CASE
            WHEN C.IdVariante IS NULL THEN ISNULL(P.Stock, 0)
            WHEN ISNULL(P.Stock, 0) < ISNULL(V.Stock, 0)
                THEN ISNULL(P.Stock, 0)
            ELSE ISNULL(V.Stock, 0)
        END AS StockDisponible,
        CONVERT
        (
            DECIMAL(10,2),
            CASE
                WHEN C.IdVariante IS NULL THEN ISNULL(P.Precio, 0)
                ELSE COALESCE(V.Precio, P.Precio, 0)
            END
        ) AS PrecioUnitario,
        CONVERT
        (
            DECIMAL(28,2),
            C.Cantidad *
            CASE
                WHEN C.IdVariante IS NULL THEN ISNULL(P.Precio, 0)
                ELSE COALESCE(V.Precio, P.Precio, 0)
            END
        ) AS Subtotal,
        CASE
            WHEN P.IdProducto IS NULL THEN 'PRODUCTO_NO_EXISTE'
            WHEN C.Cantidad <= 0 THEN 'CANTIDAD_INVALIDA'
            WHEN C.IdVariante IS NULL AND EXISTS (SELECT 1 FROM dbo.ProductoVariantes PV
                WHERE PV.IdProducto=C.IdProducto AND PV.Estado='Activo') THEN 'VARIANTE_REQUERIDA'
            WHEN ISNULL(P.Estado, 'Activo') <> 'Activo'
                THEN 'PRODUCTO_NO_DISPONIBLE'
            WHEN C.IdVariante IS NOT NULL AND V.IdVariante IS NULL
                THEN 'VARIANTE_NO_EXISTE'
            WHEN C.IdVariante IS NOT NULL AND V.Estado <> 'Activo'
                THEN 'VARIANTE_NO_DISPONIBLE'
            WHEN ISNULL(P.Stock, 0) <= 0 THEN 'SIN_STOCK'
            WHEN ISNULL(P.Stock, 0) < T.Cantidad THEN 'STOCK_INSUFICIENTE'
            WHEN C.IdVariante IS NOT NULL AND ISNULL(V.Stock, 0) <= 0
                THEN 'SIN_STOCK'
            WHEN C.IdVariante IS NOT NULL AND ISNULL(V.Stock, 0) < C.Cantidad
                THEN 'STOCK_INSUFICIENTE'
            ELSE 'DISPONIBLE'
        END AS Estado
    FROM #ItemsCarrito C
    INNER JOIN #ProductosCarrito T
        ON T.IdProducto = C.IdProducto
    LEFT JOIN dbo.Productos P
        ON P.IdProducto = C.IdProducto
    LEFT JOIN dbo.ProductoVariantes V
        ON V.IdVariante = C.IdVariante
       AND V.IdProducto = C.IdProducto;
END;
GO
CREATE OR ALTER PROCEDURE dbo.SP_ObtenerMisPedidos
(
    @IdUsuario INT,
    @FechaDesde DATE = NULL,
    @FechaHasta DATE = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM Usuarios
        WHERE IdUsuario = @IdUsuario
          AND Estado = 'Activo'
    )
    BEGIN
        SELECT
            0 AS Exitoso,
            'USUARIO_NO_EXISTE' AS Mensaje;

        RETURN;
    END

    SELECT
        P.IdPedido,
        P.FechaPedido,
        ISNULL(P.Estado, 'Pendiente') AS Estado,
        ISNULL(P.DireccionEntrega, '') AS DireccionEntrega,
        ISNULL(V.MetodoPago, '') AS MetodoPago,
        ISNULL(V.EstadoPago, '') AS EstadoPago,
        P.Total,
        DP.IdDetallePedido,
        DP.IdProducto,
        DP.IdVariante,
        COALESCE(PR.Nombre, CONCAT('Producto #', DP.IdProducto)) AS Nombre,
        ISNULL(DP.NombreVariante, '') AS NombreVariante,
        COALESCE(NULLIF(DP.Tamano, ''), PR.Tamano, '') AS Tamano,
        COALESCE(NULLIF(DP.Material, ''), PR.Material, '') AS Material,
        ISNULL(DP.Color, '') AS Color,
        COALESCE(NULLIF(TP.NombreTipo, ''), CA.NombreCategoria, '') AS NombreTipo,
        CASE
            WHEN ISNULL(CC.Clasificacion, '') = 'Macetero'
                THEN COALESCE(PR.Nombre, '')
            ELSE ''
        END AS Macetero,
        ISNULL(PV.Imagen, PR.Imagen) AS Imagen,
        DP.Cantidad,
        DP.PrecioUnitario,
        DP.Subtotal
    FROM Pedidos P
    INNER JOIN Clientes C
        ON C.IdCliente = P.IdCliente
       AND C.IdUsuario = @IdUsuario
    INNER JOIN DetallePedido DP
        ON P.IdPedido = DP.IdPedido
    LEFT JOIN Productos PR
        ON DP.IdProducto = PR.IdProducto
    LEFT JOIN Categorias CA
        ON CA.IdCategoria = PR.IdCategoria
    LEFT JOIN CategoriaClasificacion CC
        ON CC.IdCategoria = PR.IdCategoria
    LEFT JOIN TiposProducto TP
        ON TP.IdTipo = PR.IdTipo
    LEFT JOIN ProductoVariantes PV
        ON PV.IdVariante = DP.IdVariante
       AND PV.IdProducto = DP.IdProducto
    OUTER APPLY
    (
        SELECT TOP (1)
            VE.MetodoPago,
            VE.EstadoPago
        FROM Ventas VE
        WHERE VE.IdPedido = P.IdPedido
        ORDER BY VE.IdVenta DESC
    ) V
    WHERE
        (@FechaDesde IS NULL OR P.FechaPedido >= DATEADD(HOUR, 6, CAST(@FechaDesde AS DATETIME)))
        AND
        (
            @FechaHasta IS NULL
            OR P.FechaPedido < DATEADD(HOUR, 6, DATEADD(DAY, 1, CAST(@FechaHasta AS DATETIME)))
        )
    ORDER BY
        P.FechaPedido DESC,
        P.IdPedido DESC,
        DP.IdDetallePedido ASC;
END;
GO
