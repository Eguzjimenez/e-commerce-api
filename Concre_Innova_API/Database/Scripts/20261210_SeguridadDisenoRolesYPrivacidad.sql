-- Apply before deploying the API/frontend versions for role/privacy corrections.
SET XACT_ABORT ON;
GO
CREATE OR ALTER PROCEDURE dbo.SP_AdministrarRolUsuario
    @IdUsuario INT, @IdRol INT, @ActorId INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;
        -- Serialize administrative changes so concurrent demotions cannot remove all admins.
        DECLARE @LockResult INT;
        EXEC @LockResult = sys.sp_getapplock @Resource=N'ConcreInnova.AdminRoles', @LockMode='Exclusive', @LockOwner='Transaction', @LockTimeout=10000;
        IF @LockResult < 0 THROW 51000, 'No fue posible bloquear la administración de roles.', 1;
        IF @IdRol NOT BETWEEN 1 AND 4 OR @ActorId=@IdUsuario
            THROW 51001, 'No puedes modificar tu propio rol o estado.', 1;
        IF NOT EXISTS(SELECT 1 FROM dbo.Usuarios WITH(UPDLOCK,HOLDLOCK) WHERE IdUsuario=@ActorId AND IdRol=1 AND Estado='Activo')
            THROW 51002, 'Se requiere un administrador activo.', 1;
        IF NOT EXISTS(SELECT 1 FROM dbo.Usuarios WITH(UPDLOCK,HOLDLOCK) WHERE IdUsuario=@IdUsuario)
            THROW 51003, 'El usuario no existe.', 1;
        IF NOT EXISTS(SELECT 1 FROM dbo.Roles WHERE IdRol=@IdRol)
            THROW 51004, 'El rol no existe.', 1;
        IF @IdRol<>1 AND EXISTS(SELECT 1 FROM dbo.Usuarios WHERE IdUsuario=@IdUsuario AND IdRol=1 AND Estado='Activo')
           AND (SELECT COUNT(*) FROM dbo.Usuarios WITH(UPDLOCK,HOLDLOCK) WHERE IdRol=1 AND Estado='Activo')<=1
            THROW 51005, 'Debe conservarse al menos un administrador activo.', 1;
        UPDATE dbo.Usuarios SET IdRol=@IdRol, Estado=CASE WHEN @IdRol=4 THEN 'Inactivo' ELSE 'Activo' END WHERE IdUsuario=@IdUsuario;
        UPDATE dbo.Clientes SET Estado=CASE WHEN @IdRol=4 THEN 'Inactivo' ELSE 'Activo' END WHERE IdUsuario=@IdUsuario;
        COMMIT;
        SELECT 1 AS Codigo, N'Rol y estado actualizados correctamente.' AS Mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT>0 ROLLBACK;
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje;
    END CATCH
END;
GO
IF COL_LENGTH('dbo.Chats','CompartidaConSoporte') IS NULL
BEGIN
    ALTER TABLE dbo.Chats ADD CompartidaConSoporte BIT NOT NULL CONSTRAINT DF_Chats_CompartidaConSoporte DEFAULT(0);
END;
GO
-- Backfill only conversations with evidence of support escalation; bot-only history stays private.
UPDATE CH SET CompartidaConSoporte=1
FROM dbo.Chats CH
WHERE CH.Estado='Escalado' OR CH.IdUsuario IS NOT NULL
   OR EXISTS(SELECT 1 FROM dbo.MensajesChat M WHERE M.IdChat=CH.IdChat AND M.Remitente='Soporte');
GO
CREATE OR ALTER PROCEDURE dbo.SP_EscalarChatASoporte
(
    @IdChat INT,
    @MensajeNotificacion NVARCHAR(500)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @IdUsuarioSoporte INT;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Chats WHERE IdChat = @IdChat)
        BEGIN
            THROW 51002, 'CHAT_NO_EXISTE', 1;
        END

        IF EXISTS
        (
            SELECT 1
            FROM dbo.Chats
            WHERE IdChat = @IdChat
              AND ISNULL(Estado, 'Abierto') = 'Finalizado'
        )
        BEGIN
            THROW 51003, 'CHAT_FINALIZADO', 1;
        END

        -- Se asigna la persona de soporte con menos conversaciones escaladas.
        -- IdRol = 1 corresponde a Administrador, el rol que atiende el chat.
        SELECT TOP (1)
            @IdUsuarioSoporte = U.IdUsuario
        FROM dbo.Usuarios U
        WHERE U.Estado = 'Activo'
          AND U.IdRol = 1
        ORDER BY
            (
                SELECT COUNT(*)
                FROM dbo.Chats C
                WHERE C.IdUsuario = U.IdUsuario
                  AND ISNULL(C.Estado, 'Abierto') = 'Escalado'
            ) ASC,
            U.IdUsuario ASC;

        UPDATE dbo.Chats
        SET
            Estado = 'Escalado',
            CompartidaConSoporte = 1,
            IdUsuario = @IdUsuarioSoporte
        WHERE IdChat = @IdChat;

        IF @IdUsuarioSoporte IS NOT NULL
        BEGIN
            INSERT INTO dbo.Notificaciones (IdUsuario, Mensaje, Leida, FechaEnvio)
            VALUES (@IdUsuarioSoporte, @MensajeNotificacion, 0, GETDATE());
        END

        COMMIT TRANSACTION;

        SELECT
            1 AS Codigo,
            'CHAT_ESCALADO' AS Mensaje,
            @IdUsuarioSoporte AS IdUsuarioSoporte;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            0 AS Codigo,
            ERROR_MESSAGE() AS Mensaje,
            NULL AS IdUsuarioSoporte;
    END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.SP_ObtenerChatsAdmin
(
    @Estado VARCHAR(30) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Estado = NULLIF(LTRIM(RTRIM(@Estado)), '');

    SELECT
        CH.IdChat,
        CH.IdCliente,
        LTRIM(RTRIM(CONCAT(CL.Nombre, ' ', CL.Apellido))) AS Cliente,
        ISNULL(CL.Correo, '') AS CorreoCliente,
        ISNULL(CH.Estado, 'Abierto') AS Estado,
        CH.FechaInicio,
        CH.FechaCierre,
        CH.IdUsuario AS IdUsuarioSoporte,
        ISNULL(U.Ultimo, '') AS UltimoMensaje,
        U.FechaUltimoMensaje,
        ISNULL(U.TotalMensajes, 0) AS TotalMensajes,
        CASE
            WHEN ISNULL(CH.Estado, 'Abierto') = 'Finalizado' THEN 0
            ELSE ISNULL(P.MensajesSinLeer, 0)
        END AS MensajesSinLeer
    FROM dbo.Chats CH
    INNER JOIN dbo.Clientes CL
        ON CL.IdCliente = CH.IdCliente
    OUTER APPLY
    (
        SELECT
            MAX(M.FechaHora) AS FechaUltimoMensaje,
            COUNT(*) AS TotalMensajes,
            (
                SELECT TOP (1) M2.Mensaje
                FROM dbo.MensajesChat M2
                WHERE M2.IdChat = CH.IdChat
                ORDER BY M2.FechaHora DESC, M2.IdMensaje DESC
            ) AS Ultimo
        FROM dbo.MensajesChat M
        WHERE M.IdChat = CH.IdChat
    ) U
    OUTER APPLY
    (
        SELECT MAX(R.FechaHora) AS UltimaRespuesta
        FROM dbo.MensajesChat R
        WHERE R.IdChat = CH.IdChat AND R.Remitente = 'Soporte'
    ) S
    OUTER APPLY
    (
        SELECT COUNT(1) AS MensajesSinLeer
        FROM dbo.MensajesChat M
        WHERE M.IdChat = CH.IdChat
          AND M.Remitente = 'Cliente'
          AND M.FechaHora > ISNULL(S.UltimaRespuesta, CONVERT(DATETIME, '1900-01-01'))
    ) P
    WHERE CH.CompartidaConSoporte=1 AND (@Estado IS NULL OR ISNULL(CH.Estado, 'Abierto') = @Estado)
    ORDER BY
        CASE WHEN ISNULL(CH.Estado, 'Abierto') = 'Escalado' THEN 0 ELSE 1 END,
        ISNULL(U.FechaUltimoMensaje, CH.FechaInicio) DESC,
        CH.IdChat DESC;
END;
GO
CREATE OR ALTER PROCEDURE dbo.SP_ObtenerResumenChatsAdmin
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH ConversacionesPendientes AS
    (
        SELECT
            CH.IdChat,
            ISNULL(CH.Estado, 'Abierto') AS Estado,
            (
                SELECT COUNT(1)
                FROM dbo.MensajesChat M
                WHERE M.IdChat = CH.IdChat
                  AND M.Remitente = 'Cliente'
                  AND M.FechaHora > ISNULL
                  (
                      (
                          SELECT MAX(S.FechaHora)
                          FROM dbo.MensajesChat S
                          WHERE S.IdChat = CH.IdChat AND S.Remitente = 'Soporte'
                      ),
                      CONVERT(DATETIME, '1900-01-01')
                  )
            ) AS MensajesSinLeer
        FROM dbo.Chats CH
        WHERE CH.CompartidaConSoporte=1
    )
    SELECT
        ISNULL(SUM(CASE WHEN Estado <> 'Finalizado' THEN 1 ELSE 0 END), 0) AS Activas,
        ISNULL(SUM(CASE WHEN Estado = 'Escalado' THEN 1 ELSE 0 END), 0) AS Escaladas,
        ISNULL(SUM(CASE WHEN Estado = 'Finalizado' THEN 1 ELSE 0 END), 0) AS Finalizadas,
        ISNULL(SUM(CASE WHEN Estado <> 'Finalizado' AND MensajesSinLeer > 0 THEN 1 ELSE 0 END), 0) AS Pendientes
    FROM ConversacionesPendientes;
END;
GO

CREATE OR ALTER PROCEDURE dbo.SP_RegistrarMensajeChat
    @IdChat INT, @Remitente VARCHAR(100), @Mensaje NVARCHAR(1000)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;
    INSERT INTO dbo.MensajesChat(IdChat,Remitente,Mensaje,FechaHora)
    SELECT IdChat,@Remitente,@Mensaje,GETDATE()
    FROM dbo.Chats WITH(UPDLOCK,HOLDLOCK)
    WHERE IdChat=@IdChat AND Estado<>'Finalizado'
      AND (@Remitente<>'Soporte' OR (CompartidaConSoporte=1 AND Estado='Escalado'));
    DECLARE @Inserted INT=@@ROWCOUNT, @IdMensaje INT=CONVERT(INT,SCOPE_IDENTITY());
    COMMIT;
    SELECT @Inserted AS Codigo, CASE WHEN @Inserted=1 THEN 'MENSAJE_REGISTRADO' ELSE 'CHAT_NO_DISPONIBLE' END AS Mensaje,
        @IdMensaje AS IdMensaje;
END;
GO
