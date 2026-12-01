/* ===========================================================================
   20260824 - Eliminacion definitiva de categorias

   Elimina una categoria solamente cuando no tiene productos ni relaciones
   dependientes. La categoria puede continuar siendo desactivada mediante el
   campo Estado desde la API.
   =========================================================================== */

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE [dbo].[sp_EliminarCategoria]
	@IdCategoria INT
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	DECLARE @CantidadProductos INT = 0;
	DECLARE @CantidadTipos INT = 0;
	DECLARE @CantidadCriterios INT = 0;

	BEGIN TRY
		BEGIN TRANSACTION;

		IF NOT EXISTS
		(
			SELECT 1
			FROM [dbo].[Categorias] WITH (UPDLOCK, HOLDLOCK)
			WHERE [IdCategoria] = @IdCategoria
		)
		BEGIN
			ROLLBACK TRANSACTION;

			SELECT
				CAST(0 AS BIT) AS Exito,
				404 AS CodigoHttp,
				'La categoria solicitada no existe.' AS Mensaje;
			RETURN;
		END;

		SELECT @CantidadProductos = COUNT(1)
		FROM [dbo].[Productos]
		WHERE [IdCategoria] = @IdCategoria;

		IF @CantidadProductos > 0
		BEGIN
			ROLLBACK TRANSACTION;

			SELECT
				CAST(0 AS BIT) AS Exito,
				409 AS CodigoHttp,
				CONCAT(
					'No se puede eliminar la categoria porque tiene ',
					@CantidadProductos,
					' producto(s) ligado(s).'
				) AS Mensaje;
			RETURN;
		END;

		SELECT @CantidadTipos = COUNT(1)
		FROM [dbo].[CategoriaTipo]
		WHERE [IdCategoria] = @IdCategoria;

		IF @CantidadTipos > 0
		BEGIN
			ROLLBACK TRANSACTION;

			SELECT
				CAST(0 AS BIT) AS Exito,
				409 AS CodigoHttp,
				CONCAT(
					'No se puede eliminar la categoria porque esta asociada a ',
					@CantidadTipos,
					' tipo(s) de producto.'
				) AS Mensaje;
			RETURN;
		END;

		SELECT @CantidadCriterios = COUNT(1)
		FROM [dbo].[AsesorCriterios]
		WHERE [IdCategoria] = @IdCategoria;

		IF @CantidadCriterios > 0
		BEGIN
			ROLLBACK TRANSACTION;

			SELECT
				CAST(0 AS BIT) AS Exito,
				409 AS CodigoHttp,
				CONCAT(
					'No se puede eliminar la categoria porque esta vinculada a ',
					@CantidadCriterios,
					' criterio(s) del asesor.'
				) AS Mensaje;
			RETURN;
		END;

		DELETE FROM [dbo].[Categorias]
		WHERE [IdCategoria] = @IdCategoria;

		IF @@ROWCOUNT = 0
		BEGIN
			THROW 50001, 'No se pudo eliminar la categoria.', 1;
		END;

		COMMIT TRANSACTION;

		SELECT
			CAST(1 AS BIT) AS Exito,
			200 AS CodigoHttp,
			@IdCategoria AS IdCategoria,
			'Categoria eliminada definitivamente.' AS Mensaje;
	END TRY
	BEGIN CATCH
		IF @@TRANCOUNT > 0
			ROLLBACK TRANSACTION;

		IF ERROR_NUMBER() = 547
		BEGIN
			SELECT
				CAST(0 AS BIT) AS Exito,
				409 AS CodigoHttp,
				'No se puede eliminar la categoria porque existen registros relacionados en el sistema.' AS Mensaje;
			RETURN;
		END;

		THROW;
	END CATCH;
END;
GO
