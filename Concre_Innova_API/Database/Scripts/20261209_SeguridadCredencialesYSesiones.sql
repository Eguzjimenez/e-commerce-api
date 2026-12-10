-- Apply before deploying the hardened API. No business records are deleted.
SET XACT_ABORT ON;
IF COL_LENGTH('dbo.Usuarios','SecurityStamp') IS NULL
    ALTER TABLE dbo.Usuarios ADD SecurityStamp UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_Usuarios_SecurityStamp DEFAULT NEWID();
ALTER TABLE dbo.Usuarios ALTER COLUMN ContrasenaHash VARCHAR(255) NOT NULL;
GO
CREATE OR ALTER FUNCTION dbo.HashCredential(@Password VARCHAR(255))
RETURNS VARCHAR(255)
AS
BEGIN
    RETURN CASE WHEN LEFT(@Password,8) = '$PBKDF2$' THEN @Password
        ELSE CONVERT(VARCHAR(64),HASHBYTES('SHA2_256',@Password),2) END;
END;
GO

CREATE OR ALTER PROCEDURE [dbo].[SP_ActualizarInformacionUsuario]
(
	@IdUsuario INT,
	@Nombre VARCHAR(100),
	@Apellido VARCHAR(100),
	@Correo VARCHAR(150),
	@Telefono VARCHAR(20),
	@Direccion VARCHAR(255),
	@Contrasena VARCHAR(255) = NULL
)
AS
BEGIN
	SET NOCOUNT ON;

	BEGIN TRY

		BEGIN TRANSACTION;

		-- Verificar que el usuario exista
		IF NOT EXISTS (
			SELECT 1
			FROM Usuarios
			WHERE IdUsuario = @IdUsuario
		)
		BEGIN
			SELECT
				0 AS Codigo,
				'El usuario no existe.' AS Mensaje;

			ROLLBACK TRANSACTION;
			RETURN;
		END;


		-- Verificar que el correo no pertenezca a otro usuario
		IF EXISTS (
			SELECT 1
			FROM Usuarios
			WHERE Correo = @Correo
			  AND IdUsuario <> @IdUsuario
		)
		BEGIN
			SELECT
				0 AS Codigo,
				'El correo ya se encuentra registrado por otro usuario.' AS Mensaje;

			ROLLBACK TRANSACTION;
			RETURN;
		END;


		/*
			Si @Contrasena es NULL:
			se mantiene la contraseÃ±a actual.

			Si @Contrasena tiene un valor:
			se almacena el hash de la credencial.
		*/

		IF @Contrasena IS NULL OR LTRIM(RTRIM(@Contrasena)) = ''
		BEGIN

			UPDATE Usuarios
			SET
				Nombre = @Nombre,
				Apellido = @Apellido,
				Correo = @Correo,
				Telefono = @Telefono
			WHERE IdUsuario = @IdUsuario;

		END
		ELSE
		BEGIN

			DECLARE @ContrasenaHash VARCHAR(255);

			SET @ContrasenaHash =
				dbo.HashCredential(@Contrasena);

			UPDATE Usuarios
			SET
				Nombre = @Nombre,
				Apellido = @Apellido,
				Correo = @Correo,
				Telefono = @Telefono,
				ContrasenaHash = @ContrasenaHash
			WHERE IdUsuario = @IdUsuario;

		END;


		-- Actualizar informaciÃ³n del cliente
		UPDATE Clientes
		SET
			Nombre = @Nombre,
			Apellido = @Apellido,
			Correo = @Correo,
			Telefono = @Telefono,
			Direccion = @Direccion
		WHERE IdUsuario = @IdUsuario;


		COMMIT TRANSACTION;


		SELECT
			1 AS Codigo,
			N'Información del usuario actualizada correctamente.' AS Mensaje,
			@IdUsuario AS IdUsuario;


	END TRY
	BEGIN CATCH

		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;

		SELECT
			-1 AS Codigo,
			ERROR_MESSAGE() AS Mensaje;

	END CATCH
END
GO

CREATE OR ALTER PROCEDURE [dbo].[SP_ActualizarUsuario]
(
    @IdUsuario INT,
    @Nombre VARCHAR(100),
    @Apellido VARCHAR(100),
    @Correo VARCHAR(150),
    @Contrasena VARCHAR(255) = NULL,
    @Telefono VARCHAR(20),
    @IdRol INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        -- Validar existencia del usuario
        IF NOT EXISTS (
            SELECT 1
            FROM Usuarios
            WHERE IdUsuario = @IdUsuario
        )
        BEGIN
            SELECT
                0 AS Codigo,
                'El usuario no existe.' AS Mensaje;

            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Validar correo duplicado
        IF EXISTS (
            SELECT 1
            FROM Usuarios
            WHERE Correo = @Correo
              AND IdUsuario <> @IdUsuario
        )
        BEGIN
            SELECT
                0 AS Codigo,
                'El correo ya pertenece a otro usuario.' AS Mensaje;

            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Validar rol
        IF NOT EXISTS (
            SELECT 1
            FROM Roles
            WHERE IdRol = @IdRol
        )
        BEGIN
            SELECT
                0 AS Codigo,
                'El rol indicado no existe.' AS Mensaje;

            ROLLBACK TRANSACTION;
            RETURN;
        END

        -- Actualizar incluyendo contraseña
        IF @Contrasena IS NOT NULL AND LTRIM(RTRIM(@Contrasena)) <> ''
        BEGIN
            DECLARE @ContrasenaHash VARCHAR(255);

            SET @ContrasenaHash =
                dbo.HashCredential(@Contrasena);

            UPDATE Usuarios
            SET
                Nombre = @Nombre,
                Apellido = @Apellido,
                Correo = @Correo,
                ContrasenaHash = @ContrasenaHash,
                Telefono = @Telefono,
                IdRol = @IdRol
            WHERE IdUsuario = @IdUsuario;
        END
        ELSE
        BEGIN
            UPDATE Usuarios
            SET
                Nombre = @Nombre,
                Apellido = @Apellido,
                Correo = @Correo,
                Telefono = @Telefono,
                IdRol = @IdRol
            WHERE IdUsuario = @IdUsuario;
        END

        COMMIT TRANSACTION;

        SELECT
            1 AS Codigo,
            'Usuario actualizado correctamente.' AS Mensaje;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

CREATE OR ALTER PROCEDURE [dbo].[SP_InsertarUsuario]
(
    @Nombre VARCHAR(100),
    @Apellido VARCHAR(100),
    @Correo VARCHAR(150),
    @Contrasena VARCHAR(255),
    @Telefono VARCHAR(20),
    @IdRol INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        IF EXISTS (
            SELECT 1
            FROM Usuarios
            WHERE Correo = @Correo
        )
        BEGIN
            SELECT
                0 AS Codigo,
                'El correo ya se encuentra registrado.' AS Mensaje;

            ROLLBACK TRANSACTION;
            RETURN;
        END

        IF NOT EXISTS (
            SELECT 1
            FROM Roles
            WHERE IdRol = @IdRol
        )
        BEGIN
            SELECT
                0 AS Codigo,
                'El rol indicado no existe.' AS Mensaje;

            ROLLBACK TRANSACTION;
            RETURN;
        END

        DECLARE @ContrasenaHash VARCHAR(255);

        SET @ContrasenaHash =
            dbo.HashCredential(@Contrasena);

        INSERT INTO Usuarios
        (
            Nombre,
            Apellido,
            Correo,
            ContrasenaHash,
            Telefono,
            IdRol
        )
        VALUES
        (
            @Nombre,
            @Apellido,
            @Correo,
            @ContrasenaHash,
            @Telefono,
            @IdRol
        );

        DECLARE @IdUsuario INT = SCOPE_IDENTITY();

        COMMIT TRANSACTION;

        SELECT
            1 AS Codigo,
            'Usuario registrado correctamente.' AS Mensaje,
            @IdUsuario AS IdUsuario;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

-- Alta de cliente: crea la cuenta y su ficha en una sola transaccion, de modo
-- que la direccion queda asociada desde el primer momento.
CREATE OR ALTER PROCEDURE dbo.SP_RegistrarCliente
(
    @Nombre VARCHAR(100),
    @Apellido VARCHAR(100),
    @Correo VARCHAR(150),
    @Contrasena VARCHAR(255),
    @Telefono VARCHAR(20),
    @Direccion VARCHAR(255)
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF EXISTS (SELECT 1 FROM dbo.Usuarios WHERE Correo = @Correo)
        BEGIN
            SELECT 0 AS Codigo, 'El correo ya se encuentra registrado.' AS Mensaje,
                   CAST(NULL AS INT) AS IdUsuario;
            RETURN;
        END

        BEGIN TRANSACTION;

        DECLARE @ContrasenaHash VARCHAR(255) =
            dbo.HashCredential(@Contrasena);

        INSERT INTO dbo.Usuarios (Nombre, Apellido, Correo, ContrasenaHash, Telefono, IdRol)
        VALUES (@Nombre, @Apellido, @Correo, @ContrasenaHash, @Telefono, 3);

        DECLARE @IdUsuario INT = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO dbo.Clientes
            (IdUsuario, Nombre, Apellido, Correo, Telefono, Direccion, Estado, FechaRegistro)
        VALUES
            (@IdUsuario, @Nombre, @Apellido, @Correo, @Telefono, @Direccion, 'Activo', GETDATE());

        COMMIT TRANSACTION;

        SELECT 1 AS Codigo, 'Cuenta creada correctamente.' AS Mensaje, @IdUsuario AS IdUsuario;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT -1 AS Codigo, ERROR_MESSAGE() AS Mensaje, CAST(NULL AS INT) AS IdUsuario;
    END CATCH
END;
GO

CREATE OR ALTER PROCEDURE [dbo].[SP_RestablecerContrasena]
(
    @IdUsuario INT,
    @NuevaContrasena VARCHAR(255)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

        IF NOT EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE IdUsuario = @IdUsuario
        )
        BEGIN

            SELECT
                0 AS Codigo,
                'El usuario no existe.' AS Mensaje;

            ROLLBACK TRANSACTION;
            RETURN;

        END

        DECLARE @ContrasenaHash VARCHAR(255);

        SET @ContrasenaHash =
            dbo.HashCredential(@NuevaContrasena);

        UPDATE Usuarios
        SET
            ContrasenaHash = @ContrasenaHash,
            Estado = 'Activo'
        WHERE IdUsuario = @IdUsuario;

        -- Reiniciar intentos fallidos
        DELETE FROM IntentosLogin
        WHERE IdUsuario = @IdUsuario;

        COMMIT TRANSACTION;

        SELECT
            1 AS Codigo,
            'Contraseña actualizada correctamente. La cuenta ha sido reactivada.' AS Mensaje;

    END TRY
    BEGIN CATCH

        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

CREATE OR ALTER TRIGGER dbo.TR_Usuarios_RevokeSessions ON dbo.Usuarios AFTER UPDATE AS
BEGIN
    SET NOCOUNT ON;
    UPDATE U SET SecurityStamp=NEWID()
    FROM dbo.Usuarios U JOIN inserted I ON U.IdUsuario=I.IdUsuario
    JOIN deleted D ON D.IdUsuario=I.IdUsuario
    WHERE I.ContrasenaHash<>D.ContrasenaHash OR I.IdRol<>D.IdRol OR I.Correo<>D.Correo;
END;
GO
