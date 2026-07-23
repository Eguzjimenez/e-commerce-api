-- Script para registrar pedidos.
-- Fecha: 2026-06-26
-- Actualizado: 2026-07-23
-- Descripcion: crea/actualiza SP_RegistrarPedido usando el esquema actual de ConcreInnovaDB.

CREATE OR ALTER PROCEDURE SP_RegistrarPedido
(
    @IdUsuario INT,
    @DireccionEntrega VARCHAR(255),
    @MetodoPago VARCHAR(50),
    @Carrito TVP_Carrito READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @IdCliente INT;
    DECLARE @IdPedido INT;
    DECLARE @Total DECIMAL(10,2);

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE IdUsuario = @IdUsuario
              AND Estado = 'Activo'
        )
        BEGIN
            RAISERROR('USUARIO_NO_EXISTE', 16, 1);
        END

        IF NOT EXISTS (SELECT 1 FROM @Carrito)
        BEGIN
            RAISERROR('CARRITO_VACIO', 16, 1);
        END

        SELECT TOP (1)
            @IdCliente = C.IdCliente
        FROM Clientes C
        WHERE C.IdUsuario = @IdUsuario
          AND ISNULL(C.Estado, 'Activo') = 'Activo'
        ORDER BY C.IdCliente DESC;

        IF @IdCliente IS NULL
        BEGIN
            INSERT INTO Clientes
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
            FROM Usuarios
            WHERE IdUsuario = @IdUsuario;

            SET @IdCliente = CONVERT(INT, SCOPE_IDENTITY());
        END

        IF EXISTS
        (
            SELECT 1
            FROM @Carrito C
            LEFT JOIN Productos P
                ON P.IdProducto = C.IdProducto
            WHERE
                P.IdProducto IS NULL
                OR C.Cantidad <= 0
                OR ISNULL(P.Stock, 0) < C.Cantidad
                OR ISNULL(P.Estado, 'Activo') <> 'Activo'
        )
        BEGIN
            RAISERROR('STOCK_INSUFICIENTE', 16, 1);
        END

        SELECT
            @Total = SUM(P.Precio * C.Cantidad)
        FROM @Carrito C
        INNER JOIN Productos P
            ON P.IdProducto = C.IdProducto;

        INSERT INTO Pedidos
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

        INSERT INTO DetallePedido
        (
            IdPedido,
            IdProducto,
            Cantidad,
            PrecioUnitario,
            Subtotal
        )
        SELECT
            @IdPedido,
            C.IdProducto,
            C.Cantidad,
            P.Precio,
            P.Precio * C.Cantidad
        FROM @Carrito C
        INNER JOIN Productos P
            ON P.IdProducto = C.IdProducto;

        UPDATE P
        SET P.Stock = P.Stock - C.Cantidad
        FROM Productos P
        INNER JOIN @Carrito C
            ON P.IdProducto = C.IdProducto;

        INSERT INTO Ventas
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

        INSERT INTO Bitacora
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
            CONCAT('Pedido #', @IdPedido, ' creado. Cliente: ', @IdCliente, '. Metodo de pago: ', @MetodoPago, '.'),
            GETDATE()
        );

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            'PEDIDO_REGISTRADO' AS Mensaje,
            @IdPedido AS IdPedido,
            @IdCliente AS IdCliente,
            @Total AS Total;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje;
    END CATCH
END;
GO

PRINT 'SP_RegistrarPedido creado/actualizado exitosamente.';
GO
