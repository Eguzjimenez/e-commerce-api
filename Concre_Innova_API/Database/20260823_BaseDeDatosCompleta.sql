/*
    Concre Innova - base de datos completa
    Origen: ConcreInnovaDB (copia anonimizada)
    Generado: 2026-08-23 11:32:13

    Contenido:
      - tablas, columnas, claves, restricciones e indices;
      - tipos de tabla definidos por el usuario;
      - roles y permisos de referencia, sin datos transaccionales;
      - procedimientos almacenados y triggers.

    Datos: no incluye cuentas, credenciales ni informacion transaccional.

    Ejecute este archivo sobre una instancia de SQL Server con permisos para
    crear bases de datos. Por seguridad, el archivo no elimina ni reemplaza
    una base existente. Se recomienda ejecutarlo sobre una instancia limpia.
*/

-- ============================================================================
-- Creacion y seleccion de la base de datos
-- ============================================================================

USE [master];
GO

IF DB_ID(N'ConcreInnovaDB') IS NULL
BEGIN
    CREATE DATABASE [ConcreInnovaDB] COLLATE SQL_Latin1_General_CP1_CI_AS;
END;
GO

USE [ConcreInnovaDB];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;
GO

-- ============================================================================
-- Tipos definidos por el usuario
-- ============================================================================

CREATE TYPE [dbo].[TVP_AsesorOpcion] AS TABLE(
	[IdOpcion] [int] NOT NULL,
	PRIMARY KEY CLUSTERED
(
	[IdOpcion] ASC
)WITH (IGNORE_DUP_KEY = OFF)
)
GO

CREATE TYPE [dbo].[TVP_Carrito] AS TABLE(
	[IdProducto] [int] NULL,
	[Cantidad] [int] NULL
)
GO

CREATE TYPE [dbo].[TVP_CotizacionImagen] AS TABLE(
	[RutaArchivo] [varchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[NombreOriginal] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[TipoContenido] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[TamanoBytes] [bigint] NOT NULL
)
GO

CREATE TYPE [dbo].[TVP_CotizacionProducto] AS TABLE(
	[IdProducto] [int] NOT NULL,
	[Cantidad] [int] NOT NULL,
	[PrecioUnitario] [decimal](10, 2) NOT NULL
)
GO

CREATE TYPE [dbo].[TVP_PedidoItem] AS TABLE(
	[IdProducto] [int] NOT NULL,
	[IdVariante] [int] NULL,
	[Cantidad] [int] NOT NULL,
	[NombreVariante] [varchar](120) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tamano] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Material] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Color] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL
)
GO

CREATE TYPE [dbo].[TVP_SolicitudCotizacionProducto] AS TABLE(
	[IdProducto] [int] NOT NULL,
	[Cantidad] [int] NOT NULL
)
GO

CREATE TYPE [dbo].[TVP_VisualizacionProducto] AS TABLE(
	[IdProducto] [int] NOT NULL,
	[IdVariante] [int] NULL,
	[Cantidad] [int] NOT NULL,
	[Color] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Macetero] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[PosicionX] [decimal](9, 2) NOT NULL,
	[PosicionY] [decimal](9, 2) NOT NULL,
	[Ancho] [decimal](9, 2) NOT NULL,
	[Alto] [decimal](9, 2) NOT NULL,
	[Rotacion] [decimal](9, 2) NOT NULL,
	[Orden] [int] NOT NULL
)
GO

-- ============================================================================
-- Secuencias
-- ============================================================================

-- ============================================================================
-- Tablas, restricciones locales e indices
-- ============================================================================

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[AsesorCriterios](
	[IdCriterio] [int] IDENTITY(1,1) NOT NULL,
	[IdOpcion] [int] NOT NULL,
	[IdCategoria] [int] NULL,
	[IdTipo] [int] NULL,
	[PalabraClave] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Peso] [int] NOT NULL,
 CONSTRAINT [PK_AsesorCriterios] PRIMARY KEY CLUSTERED
(
	[IdCriterio] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[AsesorOpciones](
	[IdOpcion] [int] IDENTITY(1,1) NOT NULL,
	[IdPregunta] [int] NOT NULL,
	[Codigo] [varchar](40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Etiqueta] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Descripcion] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Orden] [int] NOT NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_AsesorOpciones] PRIMARY KEY CLUSTERED
(
	[IdOpcion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [UQ_AsesorOpciones_PreguntaCodigo] UNIQUE NONCLUSTERED
(
	[IdPregunta] ASC,
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[AsesorPreguntas](
	[IdPregunta] [int] IDENTITY(1,1) NOT NULL,
	[Codigo] [varchar](40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Texto] [varchar](200) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Ayuda] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Orden] [int] NOT NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_AsesorPreguntas] PRIMARY KEY CLUSTERED
(
	[IdPregunta] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [UQ_AsesorPreguntas_Codigo] UNIQUE NONCLUSTERED
(
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[AsesorRespuestas](
	[IdRespuesta] [int] IDENTITY(1,1) NOT NULL,
	[IdUsuario] [int] NOT NULL,
	[IdPregunta] [int] NOT NULL,
	[IdOpcion] [int] NOT NULL,
	[FechaRegistro] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_AsesorRespuestas] PRIMARY KEY CLUSTERED
(
	[IdRespuesta] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [UQ_AsesorRespuestas_UsuarioPregunta] UNIQUE NONCLUSTERED
(
	[IdUsuario] ASC,
	[IdPregunta] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Bitacora](
	[IdBitacora] [int] IDENTITY(1,1) NOT NULL,
	[IdUsuario] [int] NULL,
	[TablaAfectada] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Operacion] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Descripcion] [varchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FechaHora] [datetime] NULL,
	[IpUsuario] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
PRIMARY KEY CLUSTERED
(
	[IdBitacora] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[BotIntenciones](
	[IdIntencion] [int] IDENTITY(1,1) NOT NULL,
	[Codigo] [varchar](40) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Respuesta] [nvarchar](600) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[SugiereProductos] [bit] NOT NULL,
	[SugiereEscalamiento] [bit] NOT NULL,
	[Orden] [int] NOT NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_BotIntenciones] PRIMARY KEY CLUSTERED
(
	[IdIntencion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [UQ_BotIntenciones_Codigo] UNIQUE NONCLUSTERED
(
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[BotIntencionPalabras](
	[IdPalabra] [int] IDENTITY(1,1) NOT NULL,
	[IdIntencion] [int] NOT NULL,
	[PalabraClave] [nvarchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_BotIntencionPalabras] PRIMARY KEY CLUSTERED
(
	[IdPalabra] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [UQ_BotIntencionPalabras_IntencionPalabra] UNIQUE NONCLUSTERED
(
	[IdIntencion] ASC,
	[PalabraClave] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[CategoriaClasificacion](
	[IdCategoria] [int] NOT NULL,
	[Clasificacion] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_CategoriaClasificacion] PRIMARY KEY CLUSTERED
(
	[IdCategoria] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Categorias](
	[IdCategoria] [int] IDENTITY(1,1) NOT NULL,
	[NombreCategoria] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Descripcion] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
PRIMARY KEY CLUSTERED
(
	[IdCategoria] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[CategoriaTipo](
	[IdCategoria] [int] NOT NULL,
	[IdTipo] [int] NOT NULL,
 CONSTRAINT [PK_CategoriaTipo] PRIMARY KEY CLUSTERED
(
	[IdCategoria] ASC,
	[IdTipo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Chats](
	[IdChat] [int] IDENTITY(1,1) NOT NULL,
	[IdCliente] [int] NOT NULL,
	[IdUsuario] [int] NULL,
	[FechaInicio] [datetime] NULL,
	[Estado] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FechaCierre] [datetime] NULL,
PRIMARY KEY CLUSTERED
(
	[IdChat] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Clientes](
	[IdCliente] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Apellido] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Correo] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Telefono] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Direccion] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FechaRegistro] [datetime] NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IdUsuario] [int] NULL,
PRIMARY KEY CLUSTERED
(
	[IdCliente] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED
(
	[Correo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Cotizaciones](
	[IdCotizacion] [int] IDENTITY(1,1) NOT NULL,
	[IdCliente] [int] NOT NULL,
	[FechaCotizacion] [datetime] NULL,
	[Estado] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Total] [decimal](18, 2) NOT NULL,
	[Descripcion] [varchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Respuesta] [varchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FechaRespuesta] [datetime] NULL,
	[Preferencias] [varchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[NumeroSeguimiento] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
PRIMARY KEY CLUSTERED
(
	[IdCotizacion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[CotizacionEstadoHistorial](
	[IdCotizacionEstadoHistorial] [int] IDENTITY(1,1) NOT NULL,
	[IdCotizacion] [int] NOT NULL,
	[EstadoAnterior] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[EstadoNuevo] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[FechaCambio] [datetime2](0) NOT NULL,
 CONSTRAINT [PK_CotizacionEstadoHistorial] PRIMARY KEY CLUSTERED
(
	[IdCotizacionEstadoHistorial] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[CotizacionImagenes](
	[IdCotizacionImagen] [int] IDENTITY(1,1) NOT NULL,
	[IdCotizacion] [int] NOT NULL,
	[RutaArchivo] [varchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[NombreOriginal] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[TipoContenido] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[TamanoBytes] [bigint] NOT NULL,
	[FechaCarga] [datetime] NOT NULL,
 CONSTRAINT [PK_CotizacionImagenes] PRIMARY KEY CLUSTERED
(
	[IdCotizacionImagen] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[CotizacionNotificaciones](
	[IdCotizacionNotificacion] [int] IDENTITY(1,1) NOT NULL,
	[IdCotizacion] [int] NOT NULL,
	[EstadoAnterior] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[EstadoNuevo] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[FechaCambio] [datetime2](0) NOT NULL,
	[FechaEnvio] [datetime2](0) NULL,
	[Intentos] [smallint] NOT NULL,
	[UltimoIntento] [datetime2](0) NULL,
 CONSTRAINT [PK_CotizacionNotificaciones] PRIMARY KEY CLUSTERED
(
	[IdCotizacionNotificacion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[DetalleCotizacion](
	[IdDetalleCotizacion] [int] IDENTITY(1,1) NOT NULL,
	[IdCotizacion] [int] NOT NULL,
	[IdProducto] [int] NOT NULL,
	[Cantidad] [int] NOT NULL,
	[PrecioUnitario] [decimal](10, 2) NOT NULL,
	[Subtotal] [decimal](18, 2) NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdDetalleCotizacion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[DetallePedido](
	[IdDetallePedido] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[IdProducto] [int] NOT NULL,
	[Cantidad] [int] NOT NULL,
	[PrecioUnitario] [decimal](10, 2) NOT NULL,
	[Subtotal] [decimal](10, 2) NOT NULL,
	[IdVariante] [int] NULL,
	[NombreVariante] [varchar](120) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Tamano] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Material] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Color] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
PRIMARY KEY CLUSTERED
(
	[IdDetallePedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Favoritos](
	[IdFavorito] [int] IDENTITY(1,1) NOT NULL,
	[IdUsuario] [int] NOT NULL,
	[IdProducto] [int] NOT NULL,
	[FechaRegistro] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdFavorito] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[InformacionEmpresa](
	[IdInformacion] [int] IDENTITY(1,1) NOT NULL,
	[NombreEmpresa] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Descripcion] [varchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Correo] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Telefono] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[WhatsApp] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Direccion] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Horario] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Facebook] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Instagram] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[TikTok] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[FechaActualizacion] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdInformacion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[IntentosLogin](
	[IdUsuario] [int] NOT NULL,
	[CantidadIntentos] [int] NOT NULL,
	[FechaUltimoIntento] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdUsuario] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Inventario](
	[IdInventario] [int] IDENTITY(1,1) NOT NULL,
	[IdProducto] [int] NOT NULL,
	[CantidadDisponible] [int] NOT NULL,
	[CantidadMinima] [int] NULL,
	[FechaActualizacion] [datetime] NULL,
PRIMARY KEY CLUSTERED
(
	[IdInventario] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MensajesChat](
	[IdMensaje] [int] IDENTITY(1,1) NOT NULL,
	[IdChat] [int] NOT NULL,
	[Remitente] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Mensaje] [nvarchar](1000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FechaHora] [datetime] NULL,
PRIMARY KEY CLUSTERED
(
	[IdMensaje] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[MensajesContacto](
	[IdMensaje] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Correo] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Telefono] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Asunto] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Mensaje] [varchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[FechaEnvio] [datetime] NOT NULL,
	[IdUsuario] [int] NULL,
	[Respuesta] [varchar](2000) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FechaRespuesta] [datetime] NULL,
	[IdUsuarioRespuesta] [int] NULL,
PRIMARY KEY CLUSTERED
(
	[IdMensaje] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Notificaciones](
	[IdNotificacion] [int] IDENTITY(1,1) NOT NULL,
	[IdUsuario] [int] NOT NULL,
	[Mensaje] [varchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Leida] [bit] NULL,
	[FechaEnvio] [datetime] NULL,
	[Tipo] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Titulo] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Enlace] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Referencia] [int] NULL,
	[FechaLectura] [datetime] NULL,
PRIMARY KEY CLUSTERED
(
	[IdNotificacion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Pagos](
	[IdPago] [int] IDENTITY(1,1) NOT NULL,
	[IdVenta] [int] NOT NULL,
	[Monto] [decimal](10, 2) NOT NULL,
	[FechaPago] [datetime] NULL,
	[MetodoPago] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Referencia] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[ComprobanteArchivo] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[IdUsuarioRegistro] [int] NULL,
PRIMARY KEY CLUSTERED
(
	[IdPago] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Pedidos](
	[IdPedido] [int] IDENTITY(1,1) NOT NULL,
	[IdCliente] [int] NOT NULL,
	[FechaPedido] [datetime] NULL,
	[Estado] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[DireccionEntrega] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Total] [decimal](10, 2) NOT NULL,
	[IdCotizacion] [int] NULL,
PRIMARY KEY CLUSTERED
(
	[IdPedido] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Permisos](
	[IdPermiso] [int] IDENTITY(1,1) NOT NULL,
	[Codigo] [varchar](120) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Nombre] [varchar](120) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Modulo] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Descripcion] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdPermiso] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[PreferenciasUsuario](
	[IdUsuario] [int] NOT NULL,
	[NotificacionesActivas] [bit] NOT NULL,
	[NotificacionesCorreo] [bit] NOT NULL,
	[Tema] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[FechaActualizacion] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdUsuario] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Productos](
	[IdProducto] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Descripcion] [text] COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Precio] [decimal](10, 2) NOT NULL,
	[Stock] [int] NULL,
	[Imagen] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FechaRegistro] [datetime] NULL,
	[IdCategoria] [int] NOT NULL,
	[Tamano] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Material] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[IdTipo] [int] NULL,
	[Caracteristicas] [varchar](500) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[ProductoVariantes](
	[IdVariante] [int] IDENTITY(1,1) NOT NULL,
	[IdProducto] [int] NOT NULL,
	[NombreVariante] [varchar](120) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Tamano] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Material] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Precio] [decimal](18, 2) NOT NULL,
	[Stock] [int] NOT NULL,
	[Imagen] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[FechaRegistro] [datetime] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdVariante] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Roles](
	[IdRol] [int] IDENTITY(1,1) NOT NULL,
	[NombreRol] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdRol] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[RolPermisos](
	[IdRol] [int] NOT NULL,
	[IdPermiso] [int] NOT NULL,
 CONSTRAINT [PK_RolPermisos] PRIMARY KEY CLUSTERED
(
	[IdRol] ASC,
	[IdPermiso] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[SolicitudCotizacionProductos](
	[IdSolicitudCotizacionProducto] [int] IDENTITY(1,1) NOT NULL,
	[IdCotizacion] [int] NOT NULL,
	[IdProducto] [int] NOT NULL,
	[Cantidad] [int] NOT NULL,
 CONSTRAINT [PK_SolicitudCotizacionProductos] PRIMARY KEY CLUSTERED
(
	[IdSolicitudCotizacionProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
 CONSTRAINT [UQ_SolicitudCotizacionProductos_CotizacionProducto] UNIQUE NONCLUSTERED
(
	[IdCotizacion] ASC,
	[IdProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[TiposProducto](
	[IdTipo] [int] IDENTITY(1,1) NOT NULL,
	[NombreTipo] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Descripcion] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdTipo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Usuarios](
	[IdUsuario] [int] IDENTITY(1,1) NOT NULL,
	[Nombre] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Apellido] [varchar](100) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Correo] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[ContrasenaHash] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Telefono] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[FechaRegistro] [datetime] NULL,
	[IdRol] [int] NOT NULL,
PRIMARY KEY CLUSTERED
(
	[IdUsuario] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY],
UNIQUE NONCLUSTERED
(
	[Correo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Ventas](
	[IdVenta] [int] IDENTITY(1,1) NOT NULL,
	[IdPedido] [int] NOT NULL,
	[FechaVenta] [datetime] NULL,
	[MetodoPago] [varchar](50) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[EstadoPago] [varchar](30) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
	[Total] [decimal](10, 2) NOT NULL,
	[FechaVencimiento] [datetime] NULL,
	[Observaciones] [varchar](400) COLLATE SQL_Latin1_General_CP1_CI_AS NULL,
PRIMARY KEY CLUSTERED
(
	[IdVenta] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[Visualizaciones](
	[IdVisualizacion] [int] IDENTITY(1,1) NOT NULL,
	[IdUsuario] [int] NOT NULL,
	[Nombre] [varchar](120) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[RutaImagenEspacio] [varchar](255) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[AnchoLienzo] [int] NOT NULL,
	[AltoLienzo] [int] NOT NULL,
	[FechaCreacion] [datetime2](0) NOT NULL,
	[FechaActualizacion] [datetime2](0) NOT NULL,
	[Estado] [varchar](20) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
 CONSTRAINT [PK_Visualizaciones] PRIMARY KEY CLUSTERED
(
	[IdVisualizacion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

CREATE TABLE [dbo].[VisualizacionProductos](
	[IdVisualizacionProducto] [int] IDENTITY(1,1) NOT NULL,
	[IdVisualizacion] [int] NOT NULL,
	[IdProducto] [int] NOT NULL,
	[IdVariante] [int] NULL,
	[Cantidad] [int] NOT NULL,
	[Color] [varchar](80) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[Macetero] [varchar](150) COLLATE SQL_Latin1_General_CP1_CI_AS NOT NULL,
	[PosicionX] [decimal](9, 2) NOT NULL,
	[PosicionY] [decimal](9, 2) NOT NULL,
	[Ancho] [decimal](9, 2) NOT NULL,
	[Alto] [decimal](9, 2) NOT NULL,
	[Rotacion] [decimal](9, 2) NOT NULL,
	[Orden] [int] NOT NULL,
 CONSTRAINT [PK_VisualizacionProductos] PRIMARY KEY CLUSTERED
(
	[IdVisualizacionProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_AsesorCriterios_Opcion] ON [dbo].[AsesorCriterios]
(
	[IdOpcion] ASC
)
INCLUDE([IdCategoria],[IdTipo],[PalabraClave],[Peso]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO

CREATE NONCLUSTERED INDEX [IX_Chats_EstadoFechaInicio] ON [dbo].[Chats]
(
	[Estado] ASC,
	[FechaInicio] DESC,
	[IdChat] DESC
)
INCLUDE([IdCliente],[IdUsuario]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Clientes_IdUsuario] ON [dbo].[Clientes]
(
	[IdUsuario] ASC
)
WHERE ([IdUsuario] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_Clientes_IdUsuario] ON [dbo].[Clientes]
(
	[IdUsuario] ASC
)
WHERE ([IdUsuario] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO

CREATE NONCLUSTERED INDEX [IX_Cotizaciones_ClienteEstadoFecha] ON [dbo].[Cotizaciones]
(
	[IdCliente] ASC,
	[Estado] ASC,
	[FechaCotizacion] DESC,
	[IdCotizacion] DESC
)
INCLUDE([NumeroSeguimiento]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO

CREATE NONCLUSTERED INDEX [IX_Cotizaciones_EstadoFecha] ON [dbo].[Cotizaciones]
(
	[Estado] ASC,
	[FechaCotizacion] DESC,
	[IdCotizacion] DESC
)
INCLUDE([IdCliente],[NumeroSeguimiento],[Total],[FechaRespuesta]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Cotizaciones_IdCliente_FechaCotizacion] ON [dbo].[Cotizaciones]
(
	[IdCliente] ASC,
	[FechaCotizacion] DESC
)
INCLUDE([Estado],[Total]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_Cotizaciones_NumeroSeguimiento] ON [dbo].[Cotizaciones]
(
	[NumeroSeguimiento] ASC
)
WHERE ([NumeroSeguimiento] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_CotizacionEstadoHistorial_CotizacionFecha] ON [dbo].[CotizacionEstadoHistorial]
(
	[IdCotizacion] ASC,
	[FechaCambio] ASC,
	[IdCotizacionEstadoHistorial] ASC
)
INCLUDE([EstadoAnterior],[EstadoNuevo]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_CotizacionImagenes_IdCotizacion] ON [dbo].[CotizacionImagenes]
(
	[IdCotizacion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_CotizacionNotificaciones_Pendientes] ON [dbo].[CotizacionNotificaciones]
(
	[IdCotizacion] ASC,
	[Intentos] ASC,
	[IdCotizacionNotificacion] ASC
)
INCLUDE([EstadoAnterior],[EstadoNuevo],[FechaCambio])
WHERE ([FechaEnvio] IS NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_DetalleCotizacion_IdCotizacion] ON [dbo].[DetalleCotizacion]
(
	[IdCotizacion] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_DetallePedido_IdVariante] ON [dbo].[DetallePedido]
(
	[IdVariante] ASC
)
WHERE ([IdVariante] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE UNIQUE NONCLUSTERED INDEX [UQ_Favoritos_UsuarioProducto] ON [dbo].[Favoritos]
(
	[IdUsuario] ASC,
	[IdProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_MensajesChat_ChatFecha] ON [dbo].[MensajesChat]
(
	[IdChat] ASC,
	[FechaHora] ASC,
	[IdMensaje] ASC
)
INCLUDE([Remitente],[Mensaje]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO

CREATE NONCLUSTERED INDEX [IX_MensajesContacto_Estado_Fecha] ON [dbo].[MensajesContacto]
(
	[Estado] ASC,
	[FechaEnvio] DESC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Notificaciones_Usuario_Fecha] ON [dbo].[Notificaciones]
(
	[IdUsuario] ASC,
	[FechaEnvio] DESC
)
INCLUDE([Leida]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Pedidos_IdCliente_FechaPedido] ON [dbo].[Pedidos]
(
	[IdCliente] ASC,
	[FechaPedido] DESC
)
INCLUDE([Estado],[DireccionEntrega],[Total]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE UNIQUE NONCLUSTERED INDEX [UX_Pedidos_IdCotizacion] ON [dbo].[Pedidos]
(
	[IdCotizacion] ASC
)
WHERE ([IdCotizacion] IS NOT NULL)
WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO

CREATE UNIQUE NONCLUSTERED INDEX [UQ_Permisos_Codigo] ON [dbo].[Permisos]
(
	[Codigo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_ProductoVariantes_IdProducto] ON [dbo].[ProductoVariantes]
(
	[IdProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_SolicitudCotizacionProductos_IdCotizacion] ON [dbo].[SolicitudCotizacionProductos]
(
	[IdCotizacion] ASC
)
INCLUDE([IdProducto],[Cantidad]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

SET ANSI_PADDING ON
GO

CREATE UNIQUE NONCLUSTERED INDEX [UQ_TiposProducto_NombreTipo] ON [dbo].[TiposProducto]
(
	[NombreTipo] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_Visualizaciones_UsuarioFecha] ON [dbo].[Visualizaciones]
(
	[IdUsuario] ASC,
	[FechaActualizacion] DESC,
	[IdVisualizacion] DESC
)
INCLUDE([Nombre],[RutaImagenEspacio],[Estado]) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

CREATE NONCLUSTERED INDEX [IX_VisualizacionProductos_Visualizacion] ON [dbo].[VisualizacionProductos]
(
	[IdVisualizacion] ASC,
	[Orden] ASC,
	[IdVisualizacionProducto] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO

ALTER TABLE [dbo].[AsesorCriterios] ADD  CONSTRAINT [DF_AsesorCriterios_Peso]  DEFAULT ((1)) FOR [Peso]
GO

ALTER TABLE [dbo].[AsesorOpciones] ADD  CONSTRAINT [DF_AsesorOpciones_Descripcion]  DEFAULT ('') FOR [Descripcion]
GO

ALTER TABLE [dbo].[AsesorOpciones] ADD  CONSTRAINT [DF_AsesorOpciones_Orden]  DEFAULT ((1)) FOR [Orden]
GO

ALTER TABLE [dbo].[AsesorOpciones] ADD  CONSTRAINT [DF_AsesorOpciones_Estado]  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[AsesorPreguntas] ADD  CONSTRAINT [DF_AsesorPreguntas_Ayuda]  DEFAULT ('') FOR [Ayuda]
GO

ALTER TABLE [dbo].[AsesorPreguntas] ADD  CONSTRAINT [DF_AsesorPreguntas_Orden]  DEFAULT ((1)) FOR [Orden]
GO

ALTER TABLE [dbo].[AsesorPreguntas] ADD  CONSTRAINT [DF_AsesorPreguntas_Estado]  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[AsesorRespuestas] ADD  CONSTRAINT [DF_AsesorRespuestas_FechaRegistro]  DEFAULT (sysdatetime()) FOR [FechaRegistro]
GO

ALTER TABLE [dbo].[Bitacora] ADD  DEFAULT (getdate()) FOR [FechaHora]
GO

ALTER TABLE [dbo].[BotIntenciones] ADD  CONSTRAINT [DF_BotIntenciones_SugiereProductos]  DEFAULT ((0)) FOR [SugiereProductos]
GO

ALTER TABLE [dbo].[BotIntenciones] ADD  CONSTRAINT [DF_BotIntenciones_SugiereEscalamiento]  DEFAULT ((0)) FOR [SugiereEscalamiento]
GO

ALTER TABLE [dbo].[BotIntenciones] ADD  CONSTRAINT [DF_BotIntenciones_Orden]  DEFAULT ((1)) FOR [Orden]
GO

ALTER TABLE [dbo].[BotIntenciones] ADD  CONSTRAINT [DF_BotIntenciones_Estado]  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[Categorias] ADD  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[Chats] ADD  DEFAULT (getdate()) FOR [FechaInicio]
GO

ALTER TABLE [dbo].[Clientes] ADD  DEFAULT (getdate()) FOR [FechaRegistro]
GO

ALTER TABLE [dbo].[Clientes] ADD  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[Cotizaciones] ADD  DEFAULT (getdate()) FOR [FechaCotizacion]
GO

ALTER TABLE [dbo].[Cotizaciones] ADD  DEFAULT ('Pendiente') FOR [Estado]
GO

ALTER TABLE [dbo].[CotizacionEstadoHistorial] ADD  CONSTRAINT [DF_CotizacionEstadoHistorial_FechaCambio]  DEFAULT (sysdatetime()) FOR [FechaCambio]
GO

ALTER TABLE [dbo].[CotizacionImagenes] ADD  CONSTRAINT [DF_CotizacionImagenes_FechaCarga]  DEFAULT (getdate()) FOR [FechaCarga]
GO

ALTER TABLE [dbo].[CotizacionNotificaciones] ADD  CONSTRAINT [DF_CotizacionNotificaciones_Intentos]  DEFAULT ((0)) FOR [Intentos]
GO

ALTER TABLE [dbo].[Favoritos] ADD  CONSTRAINT [DF_Favoritos_FechaRegistro]  DEFAULT (getdate()) FOR [FechaRegistro]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_Descripcion]  DEFAULT ('') FOR [Descripcion]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_Correo]  DEFAULT ('') FOR [Correo]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_Telefono]  DEFAULT ('') FOR [Telefono]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_WhatsApp]  DEFAULT ('') FOR [WhatsApp]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_Direccion]  DEFAULT ('') FOR [Direccion]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_Horario]  DEFAULT ('') FOR [Horario]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_Facebook]  DEFAULT ('') FOR [Facebook]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_Instagram]  DEFAULT ('') FOR [Instagram]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_TikTok]  DEFAULT ('') FOR [TikTok]
GO

ALTER TABLE [dbo].[InformacionEmpresa] ADD  CONSTRAINT [DF_InformacionEmpresa_Fecha]  DEFAULT (getdate()) FOR [FechaActualizacion]
GO

ALTER TABLE [dbo].[IntentosLogin] ADD  DEFAULT ((0)) FOR [CantidadIntentos]
GO

ALTER TABLE [dbo].[IntentosLogin] ADD  DEFAULT (getdate()) FOR [FechaUltimoIntento]
GO

ALTER TABLE [dbo].[Inventario] ADD  DEFAULT ((0)) FOR [CantidadMinima]
GO

ALTER TABLE [dbo].[Inventario] ADD  DEFAULT (getdate()) FOR [FechaActualizacion]
GO

ALTER TABLE [dbo].[MensajesChat] ADD  DEFAULT (getdate()) FOR [FechaHora]
GO

ALTER TABLE [dbo].[MensajesContacto] ADD  CONSTRAINT [DF_MensajesContacto_Telefono]  DEFAULT ('') FOR [Telefono]
GO

ALTER TABLE [dbo].[MensajesContacto] ADD  CONSTRAINT [DF_MensajesContacto_Estado]  DEFAULT ('Nuevo') FOR [Estado]
GO

ALTER TABLE [dbo].[MensajesContacto] ADD  CONSTRAINT [DF_MensajesContacto_Fecha]  DEFAULT (getdate()) FOR [FechaEnvio]
GO

ALTER TABLE [dbo].[Notificaciones] ADD  DEFAULT ((0)) FOR [Leida]
GO

ALTER TABLE [dbo].[Notificaciones] ADD  DEFAULT (getdate()) FOR [FechaEnvio]
GO

ALTER TABLE [dbo].[Notificaciones] ADD  CONSTRAINT [DF_Notificaciones_Tipo]  DEFAULT ('General') FOR [Tipo]
GO

ALTER TABLE [dbo].[Notificaciones] ADD  CONSTRAINT [DF_Notificaciones_Titulo]  DEFAULT ('Notificacion') FOR [Titulo]
GO

ALTER TABLE [dbo].[Pagos] ADD  DEFAULT (getdate()) FOR [FechaPago]
GO

ALTER TABLE [dbo].[Pedidos] ADD  DEFAULT (getdate()) FOR [FechaPedido]
GO

ALTER TABLE [dbo].[Pedidos] ADD  DEFAULT ('Pendiente') FOR [Estado]
GO

ALTER TABLE [dbo].[Permisos] ADD  CONSTRAINT [DF_Permisos_Descripcion]  DEFAULT ('') FOR [Descripcion]
GO

ALTER TABLE [dbo].[Permisos] ADD  CONSTRAINT [DF_Permisos_Estado]  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[PreferenciasUsuario] ADD  CONSTRAINT [DF_PreferenciasUsuario_Notificaciones]  DEFAULT ((1)) FOR [NotificacionesActivas]
GO

ALTER TABLE [dbo].[PreferenciasUsuario] ADD  CONSTRAINT [DF_PreferenciasUsuario_Correo]  DEFAULT ((1)) FOR [NotificacionesCorreo]
GO

ALTER TABLE [dbo].[PreferenciasUsuario] ADD  CONSTRAINT [DF_PreferenciasUsuario_Tema]  DEFAULT ('claro') FOR [Tema]
GO

ALTER TABLE [dbo].[PreferenciasUsuario] ADD  CONSTRAINT [DF_PreferenciasUsuario_Fecha]  DEFAULT (getdate()) FOR [FechaActualizacion]
GO

ALTER TABLE [dbo].[Productos] ADD  DEFAULT ((0)) FOR [Stock]
GO

ALTER TABLE [dbo].[Productos] ADD  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[Productos] ADD  DEFAULT (getdate()) FOR [FechaRegistro]
GO

ALTER TABLE [dbo].[Productos] ADD  CONSTRAINT [DF_Productos_Tamano]  DEFAULT ('No especificado') FOR [Tamano]
GO

ALTER TABLE [dbo].[Productos] ADD  CONSTRAINT [DF_Productos_Material]  DEFAULT ('No especificado') FOR [Material]
GO

ALTER TABLE [dbo].[Productos] ADD  CONSTRAINT [DF_Productos_Caracteristicas]  DEFAULT ('') FOR [Caracteristicas]
GO

ALTER TABLE [dbo].[ProductoVariantes] ADD  CONSTRAINT [DF_ProductoVariantes_Tamano]  DEFAULT ('No especificado') FOR [Tamano]
GO

ALTER TABLE [dbo].[ProductoVariantes] ADD  CONSTRAINT [DF_ProductoVariantes_Material]  DEFAULT ('No especificado') FOR [Material]
GO

ALTER TABLE [dbo].[ProductoVariantes] ADD  CONSTRAINT [DF_ProductoVariantes_Stock]  DEFAULT ((0)) FOR [Stock]
GO

ALTER TABLE [dbo].[ProductoVariantes] ADD  CONSTRAINT [DF_ProductoVariantes_Estado]  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[ProductoVariantes] ADD  CONSTRAINT [DF_ProductoVariantes_FechaRegistro]  DEFAULT (getdate()) FOR [FechaRegistro]
GO

ALTER TABLE [dbo].[TiposProducto] ADD  CONSTRAINT [DF_TiposProducto_Descripcion]  DEFAULT ('') FOR [Descripcion]
GO

ALTER TABLE [dbo].[TiposProducto] ADD  CONSTRAINT [DF_TiposProducto_Estado]  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[Usuarios] ADD  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[Usuarios] ADD  DEFAULT (getdate()) FOR [FechaRegistro]
GO

ALTER TABLE [dbo].[Ventas] ADD  DEFAULT (getdate()) FOR [FechaVenta]
GO

ALTER TABLE [dbo].[Visualizaciones] ADD  CONSTRAINT [DF_Visualizaciones_FechaCreacion]  DEFAULT (sysdatetime()) FOR [FechaCreacion]
GO

ALTER TABLE [dbo].[Visualizaciones] ADD  CONSTRAINT [DF_Visualizaciones_FechaActualizacion]  DEFAULT (sysdatetime()) FOR [FechaActualizacion]
GO

ALTER TABLE [dbo].[Visualizaciones] ADD  CONSTRAINT [DF_Visualizaciones_Estado]  DEFAULT ('Activo') FOR [Estado]
GO

ALTER TABLE [dbo].[VisualizacionProductos] ADD  CONSTRAINT [DF_VisualizacionProductos_Cantidad]  DEFAULT ((1)) FOR [Cantidad]
GO

ALTER TABLE [dbo].[VisualizacionProductos] ADD  CONSTRAINT [DF_VisualizacionProductos_Color]  DEFAULT ('') FOR [Color]
GO

ALTER TABLE [dbo].[VisualizacionProductos] ADD  CONSTRAINT [DF_VisualizacionProductos_Macetero]  DEFAULT ('') FOR [Macetero]
GO

ALTER TABLE [dbo].[VisualizacionProductos] ADD  CONSTRAINT [DF_VisualizacionProductos_Rotacion]  DEFAULT ((0)) FOR [Rotacion]
GO

ALTER TABLE [dbo].[VisualizacionProductos] ADD  CONSTRAINT [DF_VisualizacionProductos_Orden]  DEFAULT ((1)) FOR [Orden]
GO

ALTER TABLE [dbo].[AsesorCriterios]  WITH CHECK ADD  CONSTRAINT [CK_AsesorCriterios_Peso] CHECK  (([Peso]>(0)))
GO

ALTER TABLE [dbo].[AsesorCriterios] CHECK CONSTRAINT [CK_AsesorCriterios_Peso]
GO

ALTER TABLE [dbo].[AsesorCriterios]  WITH CHECK ADD  CONSTRAINT [CK_AsesorCriterios_TieneCondicion] CHECK  (([IdCategoria] IS NOT NULL OR [IdTipo] IS NOT NULL OR [PalabraClave] IS NOT NULL))
GO

ALTER TABLE [dbo].[AsesorCriterios] CHECK CONSTRAINT [CK_AsesorCriterios_TieneCondicion]
GO

ALTER TABLE [dbo].[CategoriaClasificacion]  WITH CHECK ADD  CONSTRAINT [CK_CategoriaClasificacion_Clasificacion] CHECK  (([Clasificacion]='Otro' OR [Clasificacion]='Macetero' OR [Clasificacion]='Planta'))
GO

ALTER TABLE [dbo].[CategoriaClasificacion] CHECK CONSTRAINT [CK_CategoriaClasificacion_Clasificacion]
GO

ALTER TABLE [dbo].[CotizacionNotificaciones]  WITH CHECK ADD  CONSTRAINT [CK_CotizacionNotificaciones_Intentos] CHECK  (([Intentos]>=(0)))
GO

ALTER TABLE [dbo].[CotizacionNotificaciones] CHECK CONSTRAINT [CK_CotizacionNotificaciones_Intentos]
GO

ALTER TABLE [dbo].[SolicitudCotizacionProductos]  WITH CHECK ADD  CONSTRAINT [CK_SolicitudCotizacionProductos_Cantidad] CHECK  (([Cantidad]>(0)))
GO

ALTER TABLE [dbo].[SolicitudCotizacionProductos] CHECK CONSTRAINT [CK_SolicitudCotizacionProductos_Cantidad]
GO

ALTER TABLE [dbo].[Visualizaciones]  WITH CHECK ADD  CONSTRAINT [CK_Visualizaciones_Lienzo] CHECK  (([AnchoLienzo]>(0) AND [AltoLienzo]>(0)))
GO

ALTER TABLE [dbo].[Visualizaciones] CHECK CONSTRAINT [CK_Visualizaciones_Lienzo]
GO

ALTER TABLE [dbo].[VisualizacionProductos]  WITH CHECK ADD  CONSTRAINT [CK_VisualizacionProductos_Cantidad] CHECK  (([Cantidad]>(0)))
GO

ALTER TABLE [dbo].[VisualizacionProductos] CHECK CONSTRAINT [CK_VisualizacionProductos_Cantidad]
GO

ALTER TABLE [dbo].[VisualizacionProductos]  WITH CHECK ADD  CONSTRAINT [CK_VisualizacionProductos_Dimensiones] CHECK  (([Ancho]>(0) AND [Alto]>(0)))
GO

ALTER TABLE [dbo].[VisualizacionProductos] CHECK CONSTRAINT [CK_VisualizacionProductos_Dimensiones]
GO

-- ============================================================================
-- Datos
-- ============================================================================

SET IDENTITY_INSERT [dbo].[AsesorCriterios] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[AsesorCriterios] OFF
GO

SET IDENTITY_INSERT [dbo].[AsesorOpciones] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[AsesorOpciones] OFF
GO

SET IDENTITY_INSERT [dbo].[AsesorPreguntas] ON
GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[AsesorPreguntas] OFF
GO

SET IDENTITY_INSERT [dbo].[Bitacora] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Bitacora] OFF
GO

SET IDENTITY_INSERT [dbo].[BotIntenciones] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[BotIntenciones] OFF
GO

SET IDENTITY_INSERT [dbo].[BotIntencionPalabras] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[BotIntencionPalabras] OFF
GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Categorias] ON
GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Categorias] OFF
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Chats] ON
GO

GO

SET IDENTITY_INSERT [dbo].[Chats] OFF
GO

SET IDENTITY_INSERT [dbo].[Clientes] ON
GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Clientes] OFF
GO

SET IDENTITY_INSERT [dbo].[Cotizaciones] ON
GO

GO

GO

SET IDENTITY_INSERT [dbo].[Cotizaciones] OFF
GO

SET IDENTITY_INSERT [dbo].[CotizacionEstadoHistorial] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[CotizacionEstadoHistorial] OFF
GO

SET IDENTITY_INSERT [dbo].[CotizacionImagenes] ON
GO

GO

GO

SET IDENTITY_INSERT [dbo].[CotizacionImagenes] OFF
GO

SET IDENTITY_INSERT [dbo].[CotizacionNotificaciones] ON
GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[CotizacionNotificaciones] OFF
GO

SET IDENTITY_INSERT [dbo].[DetalleCotizacion] ON
GO

GO

GO

SET IDENTITY_INSERT [dbo].[DetalleCotizacion] OFF
GO

SET IDENTITY_INSERT [dbo].[DetallePedido] ON
GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[DetallePedido] OFF
GO

SET IDENTITY_INSERT [dbo].[InformacionEmpresa] ON
GO

GO

SET IDENTITY_INSERT [dbo].[InformacionEmpresa] OFF
GO

GO

SET IDENTITY_INSERT [dbo].[Inventario] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Inventario] OFF
GO

SET IDENTITY_INSERT [dbo].[MensajesChat] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[MensajesChat] OFF
GO

SET IDENTITY_INSERT [dbo].[Notificaciones] ON
GO

GO

SET IDENTITY_INSERT [dbo].[Notificaciones] OFF
GO

SET IDENTITY_INSERT [dbo].[Pedidos] ON
GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Pedidos] OFF
GO

SET IDENTITY_INSERT [dbo].[Permisos] ON
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (1, N'usuarios.ver', N'Ver usuarios', N'Usuarios', N'Consultar lista y detalle de usuarios.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (2, N'usuarios.crear', N'Crear usuarios', N'Usuarios', N'Crear usuarios desde administracion.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (3, N'usuarios.actualizar', N'Actualizar usuarios', N'Usuarios', N'Modificar informacion y estado de usuarios.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (4, N'usuarios.eliminar', N'Eliminar usuarios', N'Usuarios', N'Inactivar usuarios.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (5, N'roles.ver', N'Ver roles', N'Roles', N'Consultar catalogo de roles.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (6, N'permisos.gestionar', N'Gestionar permisos', N'Permisos', N'Asignar y retirar permisos por rol.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (7, N'bitacora.ver', N'Ver bitacora', N'Bitacora', N'Consultar auditoria del sistema.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (8, N'productos.crear', N'Crear productos', N'Productos', N'Crear productos y cargar imagenes.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (9, N'productos.actualizar', N'Actualizar productos', N'Productos', N'Modificar productos existentes.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (10, N'productos.eliminar', N'Eliminar productos', N'Productos', N'Inactivar productos.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (11, N'categorias.leer', N'Ver categorias', N'Categorias', N'Consultar categorias de administracion.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (12, N'categorias.crear', N'Crear categorias', N'Categorias', N'Crear categorias.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (13, N'categorias.actualizar', N'Actualizar categorias', N'Categorias', N'Modificar categorias.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (14, N'categorias.eliminar', N'Eliminar categorias', N'Categorias', N'Inactivar categorias.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (15, N'tipos-producto.leer', N'Ver tipos de producto', N'Tipos de producto', N'Consultar tipos de producto de administracion.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (16, N'tipos-producto.crear', N'Crear tipos de producto', N'Tipos de producto', N'Crear tipos de producto.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (17, N'tipos-producto.actualizar', N'Actualizar tipos de producto', N'Tipos de producto', N'Modificar tipos de producto.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (18, N'tipos-producto.eliminar', N'Eliminar tipos de producto', N'Tipos de producto', N'Inactivar tipos de producto.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (19, N'pedidos.ver', N'Ver pedidos', N'Pedidos', N'Consultar listado y detalle de pedidos.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (20, N'pedidos.actualizar', N'Actualizar estado de pedidos', N'Pedidos', N'Cambiar el estado de un pedido.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (21, N'pedidos.cancelar', N'Cancelar pedidos', N'Pedidos', N'Cancelar pedidos y restaurar el stock.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (22, N'estadisticas.ver', N'Ver estadisticas', N'Estadisticas', N'Consultar estadisticas del negocio.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (23, N'reportes.ver', N'Ver reportes de ventas', N'Reportes', N'Consultar reportes de ventas por periodo y productos mas vendidos.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (24, N'empresa.gestionar', N'Gestionar informacion de la empresa', N'Empresa', N'Actualizar datos de contacto, redes sociales y mensajes recibidos.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (25, N'productos.duplicar', N'Duplicar productos', N'Productos', N'Duplicar un producto existente y ajustar la copia mientras esta en estado Borrador.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (26, N'consultas.ver', N'Ver consultas', N'Consultas', N'Consultar los mensajes de contacto enviados por los clientes.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (27, N'consultas.responder', N'Responder consultas', N'Consultas', N'Responder los mensajes de contacto y marcarlos como atendidos.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (28, N'inventario.ver', N'Ver inventario', N'Inventario', N'Consultar existencias y minimos de los productos.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (29, N'inventario.actualizar', N'Actualizar inventario', N'Inventario', N'Ajustar existencias disponibles y cantidad minima.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (30, N'facturas.ver', N'Ver facturas', N'Facturas', N'Consultar las facturas y su estado de cobro.', N'Activo')
GO

INSERT [dbo].[Permisos] ([IdPermiso], [Codigo], [Nombre], [Modulo], [Descripcion], [Estado]) VALUES (31, N'facturas.gestionar', N'Gestionar facturas', N'Facturas', N'Marcar facturas como pagadas, pendientes o en revision.', N'Activo')
GO

SET IDENTITY_INSERT [dbo].[Permisos] OFF
GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Productos] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Productos] OFF
GO

SET IDENTITY_INSERT [dbo].[ProductoVariantes] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[ProductoVariantes] OFF
GO

SET IDENTITY_INSERT [dbo].[Roles] ON
GO

INSERT [dbo].[Roles] ([IdRol], [NombreRol]) VALUES (1, N'Administrador')
GO

INSERT [dbo].[Roles] ([IdRol], [NombreRol]) VALUES (2, N'Vendedor')
GO

INSERT [dbo].[Roles] ([IdRol], [NombreRol]) VALUES (3, N'Cliente')
GO

INSERT [dbo].[Roles] ([IdRol], [NombreRol]) VALUES (4, N'Inactivo')
GO

SET IDENTITY_INSERT [dbo].[Roles] OFF
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 1)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 2)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 3)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 4)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 5)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 6)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 7)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 8)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 9)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 10)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 11)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 12)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 13)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 14)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 15)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 16)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 17)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 18)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 19)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 20)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 21)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 22)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 23)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 24)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 25)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 26)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 27)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 28)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 29)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 30)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (1, 31)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 8)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 9)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 10)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 11)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 12)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 13)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 14)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 25)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 26)
GO

INSERT [dbo].[RolPermisos] ([IdRol], [IdPermiso]) VALUES (2, 27)
GO

SET IDENTITY_INSERT [dbo].[SolicitudCotizacionProductos] ON
GO

GO

GO

SET IDENTITY_INSERT [dbo].[SolicitudCotizacionProductos] OFF
GO

SET IDENTITY_INSERT [dbo].[TiposProducto] ON
GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[TiposProducto] OFF
GO

SET IDENTITY_INSERT [dbo].[Usuarios] ON
GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

GO

SET IDENTITY_INSERT [dbo].[Usuarios] OFF
GO

SET IDENTITY_INSERT [dbo].[Ventas] ON
GO

GO

GO

SET IDENTITY_INSERT [dbo].[Ventas] OFF
GO

-- ============================================================================
-- Estado de columnas identity
-- ============================================================================

DBCC CHECKIDENT (N'[dbo].[AsesorCriterios]', RESEED, 37) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[AsesorOpciones]', RESEED, 11) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[AsesorPreguntas]', RESEED, 4) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Bitacora]', RESEED, 9610) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[BotIntenciones]', RESEED, 20) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[BotIntencionPalabras]', RESEED, 110) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Categorias]', RESEED, 1007) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Chats]', RESEED, 2) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Clientes]', RESEED, 3009) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Cotizaciones]', RESEED, 20) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[CotizacionEstadoHistorial]', RESEED, 47) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[CotizacionImagenes]', RESEED, 11) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[CotizacionNotificaciones]', RESEED, 30) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[DetalleCotizacion]', RESEED, 19) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[DetallePedido]', RESEED, 1019) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[InformacionEmpresa]', RESEED, 1) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Inventario]', RESEED, 2050) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[MensajesChat]', RESEED, 22) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Notificaciones]', RESEED, 1003) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Pedidos]', RESEED, 1017) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Permisos]', RESEED, 31) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Productos]', RESEED, 3056) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[ProductoVariantes]', RESEED, 2047) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Roles]', RESEED, 4) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[SolicitudCotizacionProductos]', RESEED, 9) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[TiposProducto]', RESEED, 3) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Usuarios]', RESEED, 3034) WITH NO_INFOMSGS;
GO

DBCC CHECKIDENT (N'[dbo].[Ventas]', RESEED, 1008) WITH NO_INFOMSGS;
GO

-- ============================================================================
-- Claves foraneas
-- ============================================================================

ALTER TABLE [dbo].[AsesorCriterios]  WITH CHECK ADD  CONSTRAINT [FK_AsesorCriterios_AsesorOpciones] FOREIGN KEY([IdOpcion])
REFERENCES [dbo].[AsesorOpciones] ([IdOpcion])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[AsesorCriterios] CHECK CONSTRAINT [FK_AsesorCriterios_AsesorOpciones]
GO

ALTER TABLE [dbo].[AsesorCriterios]  WITH CHECK ADD  CONSTRAINT [FK_AsesorCriterios_Categorias] FOREIGN KEY([IdCategoria])
REFERENCES [dbo].[Categorias] ([IdCategoria])
GO

ALTER TABLE [dbo].[AsesorCriterios] CHECK CONSTRAINT [FK_AsesorCriterios_Categorias]
GO

ALTER TABLE [dbo].[AsesorCriterios]  WITH CHECK ADD  CONSTRAINT [FK_AsesorCriterios_TiposProducto] FOREIGN KEY([IdTipo])
REFERENCES [dbo].[TiposProducto] ([IdTipo])
GO

ALTER TABLE [dbo].[AsesorCriterios] CHECK CONSTRAINT [FK_AsesorCriterios_TiposProducto]
GO

ALTER TABLE [dbo].[AsesorOpciones]  WITH CHECK ADD  CONSTRAINT [FK_AsesorOpciones_AsesorPreguntas] FOREIGN KEY([IdPregunta])
REFERENCES [dbo].[AsesorPreguntas] ([IdPregunta])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[AsesorOpciones] CHECK CONSTRAINT [FK_AsesorOpciones_AsesorPreguntas]
GO

ALTER TABLE [dbo].[AsesorRespuestas]  WITH CHECK ADD  CONSTRAINT [FK_AsesorRespuestas_AsesorOpciones] FOREIGN KEY([IdOpcion])
REFERENCES [dbo].[AsesorOpciones] ([IdOpcion])
GO

ALTER TABLE [dbo].[AsesorRespuestas] CHECK CONSTRAINT [FK_AsesorRespuestas_AsesorOpciones]
GO

ALTER TABLE [dbo].[AsesorRespuestas]  WITH CHECK ADD  CONSTRAINT [FK_AsesorRespuestas_AsesorPreguntas] FOREIGN KEY([IdPregunta])
REFERENCES [dbo].[AsesorPreguntas] ([IdPregunta])
GO

ALTER TABLE [dbo].[AsesorRespuestas] CHECK CONSTRAINT [FK_AsesorRespuestas_AsesorPreguntas]
GO

ALTER TABLE [dbo].[AsesorRespuestas]  WITH CHECK ADD  CONSTRAINT [FK_AsesorRespuestas_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[AsesorRespuestas] CHECK CONSTRAINT [FK_AsesorRespuestas_Usuarios]
GO

ALTER TABLE [dbo].[Bitacora]  WITH CHECK ADD  CONSTRAINT [FK_Bitacora_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[Bitacora] CHECK CONSTRAINT [FK_Bitacora_Usuarios]
GO

ALTER TABLE [dbo].[BotIntencionPalabras]  WITH CHECK ADD  CONSTRAINT [FK_BotIntencionPalabras_BotIntenciones] FOREIGN KEY([IdIntencion])
REFERENCES [dbo].[BotIntenciones] ([IdIntencion])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[BotIntencionPalabras] CHECK CONSTRAINT [FK_BotIntencionPalabras_BotIntenciones]
GO

ALTER TABLE [dbo].[CategoriaClasificacion]  WITH CHECK ADD  CONSTRAINT [FK_CategoriaClasificacion_Categorias] FOREIGN KEY([IdCategoria])
REFERENCES [dbo].[Categorias] ([IdCategoria])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[CategoriaClasificacion] CHECK CONSTRAINT [FK_CategoriaClasificacion_Categorias]
GO

ALTER TABLE [dbo].[CategoriaTipo]  WITH CHECK ADD  CONSTRAINT [FK_CategoriaTipo_Categorias] FOREIGN KEY([IdCategoria])
REFERENCES [dbo].[Categorias] ([IdCategoria])
GO

ALTER TABLE [dbo].[CategoriaTipo] CHECK CONSTRAINT [FK_CategoriaTipo_Categorias]
GO

ALTER TABLE [dbo].[CategoriaTipo]  WITH CHECK ADD  CONSTRAINT [FK_CategoriaTipo_TiposProducto] FOREIGN KEY([IdTipo])
REFERENCES [dbo].[TiposProducto] ([IdTipo])
GO

ALTER TABLE [dbo].[CategoriaTipo] CHECK CONSTRAINT [FK_CategoriaTipo_TiposProducto]
GO

ALTER TABLE [dbo].[Chats]  WITH CHECK ADD  CONSTRAINT [FK_Chats_Clientes] FOREIGN KEY([IdCliente])
REFERENCES [dbo].[Clientes] ([IdCliente])
GO

ALTER TABLE [dbo].[Chats] CHECK CONSTRAINT [FK_Chats_Clientes]
GO

ALTER TABLE [dbo].[Chats]  WITH CHECK ADD  CONSTRAINT [FK_Chats_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[Chats] CHECK CONSTRAINT [FK_Chats_Usuarios]
GO

ALTER TABLE [dbo].[Clientes]  WITH CHECK ADD  CONSTRAINT [FK_Clientes_Usuarios_IdUsuario] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[Clientes] CHECK CONSTRAINT [FK_Clientes_Usuarios_IdUsuario]
GO

ALTER TABLE [dbo].[Cotizaciones]  WITH CHECK ADD  CONSTRAINT [FK_Cotizaciones_Clientes] FOREIGN KEY([IdCliente])
REFERENCES [dbo].[Clientes] ([IdCliente])
GO

ALTER TABLE [dbo].[Cotizaciones] CHECK CONSTRAINT [FK_Cotizaciones_Clientes]
GO

ALTER TABLE [dbo].[CotizacionEstadoHistorial]  WITH CHECK ADD  CONSTRAINT [FK_CotizacionEstadoHistorial_Cotizaciones] FOREIGN KEY([IdCotizacion])
REFERENCES [dbo].[Cotizaciones] ([IdCotizacion])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[CotizacionEstadoHistorial] CHECK CONSTRAINT [FK_CotizacionEstadoHistorial_Cotizaciones]
GO

ALTER TABLE [dbo].[CotizacionImagenes]  WITH CHECK ADD  CONSTRAINT [FK_CotizacionImagenes_Cotizaciones] FOREIGN KEY([IdCotizacion])
REFERENCES [dbo].[Cotizaciones] ([IdCotizacion])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[CotizacionImagenes] CHECK CONSTRAINT [FK_CotizacionImagenes_Cotizaciones]
GO

ALTER TABLE [dbo].[CotizacionNotificaciones]  WITH CHECK ADD  CONSTRAINT [FK_CotizacionNotificaciones_Cotizaciones] FOREIGN KEY([IdCotizacion])
REFERENCES [dbo].[Cotizaciones] ([IdCotizacion])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[CotizacionNotificaciones] CHECK CONSTRAINT [FK_CotizacionNotificaciones_Cotizaciones]
GO

ALTER TABLE [dbo].[DetalleCotizacion]  WITH CHECK ADD  CONSTRAINT [FK_DetalleCotizacion_Cotizacion] FOREIGN KEY([IdCotizacion])
REFERENCES [dbo].[Cotizaciones] ([IdCotizacion])
GO

ALTER TABLE [dbo].[DetalleCotizacion] CHECK CONSTRAINT [FK_DetalleCotizacion_Cotizacion]
GO

ALTER TABLE [dbo].[DetalleCotizacion]  WITH CHECK ADD  CONSTRAINT [FK_DetalleCotizacion_Producto] FOREIGN KEY([IdProducto])
REFERENCES [dbo].[Productos] ([IdProducto])
GO

ALTER TABLE [dbo].[DetalleCotizacion] CHECK CONSTRAINT [FK_DetalleCotizacion_Producto]
GO

ALTER TABLE [dbo].[DetallePedido]  WITH CHECK ADD  CONSTRAINT [FK_DetallePedido_Pedido] FOREIGN KEY([IdPedido])
REFERENCES [dbo].[Pedidos] ([IdPedido])
GO

ALTER TABLE [dbo].[DetallePedido] CHECK CONSTRAINT [FK_DetallePedido_Pedido]
GO

ALTER TABLE [dbo].[DetallePedido]  WITH CHECK ADD  CONSTRAINT [FK_DetallePedido_Producto] FOREIGN KEY([IdProducto])
REFERENCES [dbo].[Productos] ([IdProducto])
GO

ALTER TABLE [dbo].[DetallePedido] CHECK CONSTRAINT [FK_DetallePedido_Producto]
GO

ALTER TABLE [dbo].[Favoritos]  WITH CHECK ADD  CONSTRAINT [FK_Favoritos_Productos] FOREIGN KEY([IdProducto])
REFERENCES [dbo].[Productos] ([IdProducto])
GO

ALTER TABLE [dbo].[Favoritos] CHECK CONSTRAINT [FK_Favoritos_Productos]
GO

ALTER TABLE [dbo].[Favoritos]  WITH CHECK ADD  CONSTRAINT [FK_Favoritos_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[Favoritos] CHECK CONSTRAINT [FK_Favoritos_Usuarios]
GO

ALTER TABLE [dbo].[IntentosLogin]  WITH CHECK ADD  CONSTRAINT [FK_IntentosLogin_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[IntentosLogin] CHECK CONSTRAINT [FK_IntentosLogin_Usuarios]
GO

ALTER TABLE [dbo].[Inventario]  WITH CHECK ADD  CONSTRAINT [FK_Inventario_Productos] FOREIGN KEY([IdProducto])
REFERENCES [dbo].[Productos] ([IdProducto])
GO

ALTER TABLE [dbo].[Inventario] CHECK CONSTRAINT [FK_Inventario_Productos]
GO

ALTER TABLE [dbo].[MensajesChat]  WITH CHECK ADD  CONSTRAINT [FK_MensajesChat_Chats] FOREIGN KEY([IdChat])
REFERENCES [dbo].[Chats] ([IdChat])
GO

ALTER TABLE [dbo].[MensajesChat] CHECK CONSTRAINT [FK_MensajesChat_Chats]
GO

ALTER TABLE [dbo].[MensajesContacto]  WITH CHECK ADD  CONSTRAINT [FK_MensajesContacto_UsuarioRespuesta] FOREIGN KEY([IdUsuarioRespuesta])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[MensajesContacto] CHECK CONSTRAINT [FK_MensajesContacto_UsuarioRespuesta]
GO

ALTER TABLE [dbo].[MensajesContacto]  WITH CHECK ADD  CONSTRAINT [FK_MensajesContacto_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[MensajesContacto] CHECK CONSTRAINT [FK_MensajesContacto_Usuarios]
GO

ALTER TABLE [dbo].[Notificaciones]  WITH CHECK ADD  CONSTRAINT [FK_Notificaciones_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[Notificaciones] CHECK CONSTRAINT [FK_Notificaciones_Usuarios]
GO

ALTER TABLE [dbo].[Pagos]  WITH CHECK ADD  CONSTRAINT [FK_Pagos_UsuarioRegistro] FOREIGN KEY([IdUsuarioRegistro])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[Pagos] CHECK CONSTRAINT [FK_Pagos_UsuarioRegistro]
GO

ALTER TABLE [dbo].[Pagos]  WITH CHECK ADD  CONSTRAINT [FK_Pagos_Ventas] FOREIGN KEY([IdVenta])
REFERENCES [dbo].[Ventas] ([IdVenta])
GO

ALTER TABLE [dbo].[Pagos] CHECK CONSTRAINT [FK_Pagos_Ventas]
GO

ALTER TABLE [dbo].[Pedidos]  WITH CHECK ADD  CONSTRAINT [FK_Pedidos_Clientes] FOREIGN KEY([IdCliente])
REFERENCES [dbo].[Clientes] ([IdCliente])
GO

ALTER TABLE [dbo].[Pedidos] CHECK CONSTRAINT [FK_Pedidos_Clientes]
GO

ALTER TABLE [dbo].[Pedidos]  WITH CHECK ADD  CONSTRAINT [FK_Pedidos_Cotizaciones] FOREIGN KEY([IdCotizacion])
REFERENCES [dbo].[Cotizaciones] ([IdCotizacion])
GO

ALTER TABLE [dbo].[Pedidos] CHECK CONSTRAINT [FK_Pedidos_Cotizaciones]
GO

ALTER TABLE [dbo].[PreferenciasUsuario]  WITH CHECK ADD  CONSTRAINT [FK_PreferenciasUsuario_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
GO

ALTER TABLE [dbo].[PreferenciasUsuario] CHECK CONSTRAINT [FK_PreferenciasUsuario_Usuarios]
GO

ALTER TABLE [dbo].[Productos]  WITH CHECK ADD  CONSTRAINT [FK_Productos_Categorias] FOREIGN KEY([IdCategoria])
REFERENCES [dbo].[Categorias] ([IdCategoria])
GO

ALTER TABLE [dbo].[Productos] CHECK CONSTRAINT [FK_Productos_Categorias]
GO

ALTER TABLE [dbo].[Productos]  WITH CHECK ADD  CONSTRAINT [FK_Productos_TiposProducto] FOREIGN KEY([IdTipo])
REFERENCES [dbo].[TiposProducto] ([IdTipo])
GO

ALTER TABLE [dbo].[Productos] CHECK CONSTRAINT [FK_Productos_TiposProducto]
GO

ALTER TABLE [dbo].[ProductoVariantes]  WITH CHECK ADD  CONSTRAINT [FK_ProductoVariantes_Productos] FOREIGN KEY([IdProducto])
REFERENCES [dbo].[Productos] ([IdProducto])
GO

ALTER TABLE [dbo].[ProductoVariantes] CHECK CONSTRAINT [FK_ProductoVariantes_Productos]
GO

ALTER TABLE [dbo].[RolPermisos]  WITH CHECK ADD  CONSTRAINT [FK_RolPermisos_Permisos] FOREIGN KEY([IdPermiso])
REFERENCES [dbo].[Permisos] ([IdPermiso])
GO

ALTER TABLE [dbo].[RolPermisos] CHECK CONSTRAINT [FK_RolPermisos_Permisos]
GO

ALTER TABLE [dbo].[RolPermisos]  WITH CHECK ADD  CONSTRAINT [FK_RolPermisos_Roles] FOREIGN KEY([IdRol])
REFERENCES [dbo].[Roles] ([IdRol])
GO

ALTER TABLE [dbo].[RolPermisos] CHECK CONSTRAINT [FK_RolPermisos_Roles]
GO

ALTER TABLE [dbo].[SolicitudCotizacionProductos]  WITH CHECK ADD  CONSTRAINT [FK_SolicitudCotizacionProductos_Cotizaciones] FOREIGN KEY([IdCotizacion])
REFERENCES [dbo].[Cotizaciones] ([IdCotizacion])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[SolicitudCotizacionProductos] CHECK CONSTRAINT [FK_SolicitudCotizacionProductos_Cotizaciones]
GO

ALTER TABLE [dbo].[SolicitudCotizacionProductos]  WITH CHECK ADD  CONSTRAINT [FK_SolicitudCotizacionProductos_Productos] FOREIGN KEY([IdProducto])
REFERENCES [dbo].[Productos] ([IdProducto])
GO

ALTER TABLE [dbo].[SolicitudCotizacionProductos] CHECK CONSTRAINT [FK_SolicitudCotizacionProductos_Productos]
GO

ALTER TABLE [dbo].[Usuarios]  WITH CHECK ADD  CONSTRAINT [FK_Usuarios_Roles] FOREIGN KEY([IdRol])
REFERENCES [dbo].[Roles] ([IdRol])
GO

ALTER TABLE [dbo].[Usuarios] CHECK CONSTRAINT [FK_Usuarios_Roles]
GO

ALTER TABLE [dbo].[Ventas]  WITH CHECK ADD  CONSTRAINT [FK_Ventas_Pedidos] FOREIGN KEY([IdPedido])
REFERENCES [dbo].[Pedidos] ([IdPedido])
GO

ALTER TABLE [dbo].[Ventas] CHECK CONSTRAINT [FK_Ventas_Pedidos]
GO

ALTER TABLE [dbo].[Visualizaciones]  WITH CHECK ADD  CONSTRAINT [FK_Visualizaciones_Usuarios] FOREIGN KEY([IdUsuario])
REFERENCES [dbo].[Usuarios] ([IdUsuario])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[Visualizaciones] CHECK CONSTRAINT [FK_Visualizaciones_Usuarios]
GO

ALTER TABLE [dbo].[VisualizacionProductos]  WITH CHECK ADD  CONSTRAINT [FK_VisualizacionProductos_Productos] FOREIGN KEY([IdProducto])
REFERENCES [dbo].[Productos] ([IdProducto])
GO

ALTER TABLE [dbo].[VisualizacionProductos] CHECK CONSTRAINT [FK_VisualizacionProductos_Productos]
GO

ALTER TABLE [dbo].[VisualizacionProductos]  WITH CHECK ADD  CONSTRAINT [FK_VisualizacionProductos_ProductoVariantes] FOREIGN KEY([IdVariante])
REFERENCES [dbo].[ProductoVariantes] ([IdVariante])
GO

ALTER TABLE [dbo].[VisualizacionProductos] CHECK CONSTRAINT [FK_VisualizacionProductos_ProductoVariantes]
GO

ALTER TABLE [dbo].[VisualizacionProductos]  WITH CHECK ADD  CONSTRAINT [FK_VisualizacionProductos_Visualizaciones] FOREIGN KEY([IdVisualizacion])
REFERENCES [dbo].[Visualizaciones] ([IdVisualizacion])
ON DELETE CASCADE
GO

ALTER TABLE [dbo].[VisualizacionProductos] CHECK CONSTRAINT [FK_VisualizacionProductos_Visualizaciones]
GO

-- ============================================================================
-- Funciones y vistas
-- ============================================================================

-- ============================================================================
-- Procedimientos almacenados
-- ============================================================================

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Mantiene al dia la direccion del cliente cuando confirma una entrega distinta.
CREATE   PROCEDURE dbo.SP_ActualizarDireccionCliente
(
    @IdUsuario INT,
    @Direccion VARCHAR(255)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        UPDATE dbo.Clientes
        SET Direccion = @Direccion
        WHERE IdUsuario = @IdUsuario;

        SELECT 1 AS Codigo, 'DIRECCION_ACTUALIZADA' AS Mensaje;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/* 5. Cambio de estado ----------------------------------------------------- */
CREATE   PROCEDURE dbo.SP_ActualizarEstadoFactura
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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ActualizarEstadoPedido
(
    @IdPedido INT,
    @NuevoEstado VARCHAR(50),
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
        FROM Pedidos WITH (UPDLOCK, ROWLOCK)
        WHERE IdPedido = @IdPedido;

        IF @EstadoActual IS NULL
        BEGIN
            THROW 51001, 'PEDIDO_NO_ENCONTRADO', 1;
        END

        IF @EstadoActual IN ('Cancelado', 'Entregado')
        BEGIN
            THROW 51002, 'PEDIDO_NO_MODIFICABLE', 1;
        END

        IF @NuevoEstado NOT IN ('Pendiente', 'En proceso', 'Enviado', 'Entregado')
        BEGIN
            THROW 51003, 'ESTADO_INVALIDO', 1;
        END

        UPDATE Pedidos
        SET Estado = @NuevoEstado
        WHERE IdPedido = @IdPedido;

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
            'UPDATE',
            CONCAT('Pedido #', @IdPedido, ' actualizado de "', @EstadoActual, '" a "', @NuevoEstado, '".'),
            GETDATE()
        );

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            'ESTADO_ACTUALIZADO' AS Mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje;
    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ActualizarInformacionEmpresa
(
    @NombreEmpresa VARCHAR(150),
    @Descripcion VARCHAR(1000),
    @Correo VARCHAR(150),
    @Telefono VARCHAR(50),
    @WhatsApp VARCHAR(50),
    @Direccion VARCHAR(255),
    @Horario VARCHAR(255),
    @Facebook VARCHAR(255),
    @Instagram VARCHAR(255),
    @TikTok VARCHAR(255),
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        DECLARE @IdInformacion INT = (SELECT TOP (1) IdInformacion FROM InformacionEmpresa ORDER BY IdInformacion);

        IF @IdInformacion IS NULL
        BEGIN
            INSERT INTO InformacionEmpresa
            (NombreEmpresa, Descripcion, Correo, Telefono, WhatsApp, Direccion, Horario, Facebook, Instagram, TikTok)
            VALUES
            (@NombreEmpresa, @Descripcion, @Correo, @Telefono, @WhatsApp, @Direccion, @Horario, @Facebook, @Instagram, @TikTok);
        END
        ELSE
        BEGIN
            UPDATE InformacionEmpresa
            SET NombreEmpresa = @NombreEmpresa,
                Descripcion = @Descripcion,
                Correo = @Correo,
                Telefono = @Telefono,
                WhatsApp = @WhatsApp,
                Direccion = @Direccion,
                Horario = @Horario,
                Facebook = @Facebook,
                Instagram = @Instagram,
                TikTok = @TikTok,
                FechaActualizacion = GETDATE()
            WHERE IdInformacion = @IdInformacion;
        END

        INSERT INTO Bitacora (IdUsuario, TablaAfectada, Operacion, Descripcion, FechaHora)
        VALUES (@IdUsuario, 'InformacionEmpresa', 'UPDATE', 'Actualizacion de la informacion de la empresa.', GETDATE());

        SELECT 1 AS Codigo, 'INFORMACION_ACTUALIZADA' AS Mensaje;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje;
    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE [dbo].[SP_ActualizarInformacionUsuario]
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
			se genera un nuevo hash SHA2_256.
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

			DECLARE @ContrasenaHash VARCHAR(64);

			SET @ContrasenaHash =
				CONVERT(
					VARCHAR(64),
					HASHBYTES('SHA2_256', @Contrasena),
					2
				);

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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/* --------------------------------------------------------------------------
   4. Ajuste de existencias
   -------------------------------------------------------------------------- */
CREATE   PROCEDURE dbo.SP_ActualizarInventario
(
    @IdProducto         INT,
    @CantidadDisponible INT,
    @CantidadMinima     INT,
    @IdUsuario          INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @CantidadDisponible < 0 OR @CantidadMinima < 0
        BEGIN
            SELECT 0 AS Codigo, 'CANTIDAD_INVALIDA' AS Mensaje;
            RETURN;
        END

        IF NOT EXISTS (SELECT 1 FROM dbo.Productos WHERE IdProducto = @IdProducto)
        BEGIN
            SELECT 0 AS Codigo, 'PRODUCTO_NO_ENCONTRADO' AS Mensaje;
            RETURN;
        END

        DECLARE @Anterior INT =
            (SELECT ISNULL(CantidadDisponible, 0) FROM dbo.Inventario WHERE IdProducto = @IdProducto);

        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM dbo.Inventario WHERE IdProducto = @IdProducto)
        BEGIN
            UPDATE dbo.Inventario
            SET CantidadDisponible = @CantidadDisponible,
                CantidadMinima     = @CantidadMinima,
                FechaActualizacion = GETDATE()
            WHERE IdProducto = @IdProducto;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Inventario (IdProducto, CantidadDisponible, CantidadMinima, FechaActualizacion)
            VALUES (@IdProducto, @CantidadDisponible, @CantidadMinima, GETDATE());
        END

        -- El resumen del producto y el inventario deben contar lo mismo: el
        -- catalogo y la validacion del carrito leen Productos.Stock.
        UPDATE dbo.Productos
        SET Stock = @CantidadDisponible
        WHERE IdProducto = @IdProducto;

        INSERT INTO dbo.Bitacora (IdUsuario, TablaAfectada, Operacion, Descripcion, FechaHora)
        VALUES (@IdUsuario, 'Inventario', 'UPDATE',
                CONCAT('Existencias del producto #', @IdProducto, ' ajustadas de ',
                       ISNULL(@Anterior, 0), ' a ', @CantidadDisponible,
                       ' (minimo ', @CantidadMinima, ').'),
                GETDATE());

        COMMIT TRANSACTION;

        SELECT 1 AS Codigo, 'INVENTARIO_ACTUALIZADO' AS Mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ActualizarPreferenciasUsuario
(
    @IdUsuario INT,
    @NotificacionesActivas BIT,
    @NotificacionesCorreo BIT,
    @Tema VARCHAR(20)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF @Tema NOT IN ('claro', 'oscuro')
        BEGIN
            SELECT 0 AS Codigo, 'TEMA_INVALIDO' AS Mensaje;
            RETURN;
        END

        IF EXISTS (SELECT 1 FROM PreferenciasUsuario WHERE IdUsuario = @IdUsuario)
        BEGIN
            UPDATE PreferenciasUsuario
            SET NotificacionesActivas = @NotificacionesActivas,
                NotificacionesCorreo = @NotificacionesCorreo,
                Tema = @Tema,
                FechaActualizacion = GETDATE()
            WHERE IdUsuario = @IdUsuario;
        END
        ELSE
        BEGIN
            INSERT INTO PreferenciasUsuario (IdUsuario, NotificacionesActivas, NotificacionesCorreo, Tema)
            VALUES (@IdUsuario, @NotificacionesActivas, @NotificacionesCorreo, @Tema);
        END

        SELECT 1 AS Codigo, 'PREFERENCIAS_ACTUALIZADAS' AS Mensaje;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje;
    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[SP_ActualizarProducto]
(
    @IdProducto INT,
    @Nombre VARCHAR(150),
    @Descripcion VARCHAR(MAX),
    @Precio DECIMAL(10,2),
    @Imagen VARCHAR(255) = NULL,
    @IdCategoria INT,
    @CantidadDisponible INT,
    @CantidadMinima INT,
    @Estado VARCHAR(20)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Validar que exista el producto
        IF NOT EXISTS
        (
            SELECT 1
            FROM Productos
            WHERE IdProducto = @IdProducto
        )
        BEGIN
            RAISERROR('El producto no existe.',16,1);
            RETURN;
        END

        -- Validar categoría
        IF NOT EXISTS
        (
            SELECT 1
            FROM Categorias
            WHERE IdCategoria = @IdCategoria
        )
        BEGIN
            RAISERROR('La categoría indicada no existe.',16,1);
            RETURN;
        END

        -- Actualizar producto
        UPDATE Productos
        SET
            Nombre = @Nombre,
            Descripcion = @Descripcion,
            Precio = @Precio,
            IdCategoria = @IdCategoria,
            Estado = @Estado,
            Stock = @CantidadDisponible,
            Imagen = CASE
                        WHEN @Imagen IS NULL OR @Imagen = ''
                        THEN Imagen
                        ELSE @Imagen
                     END
        WHERE IdProducto = @IdProducto;

        -- Actualizar inventario
        UPDATE Inventario
        SET
            CantidadDisponible = @CantidadDisponible,
            CantidadMinima = @CantidadMinima,
            FechaActualizacion = GETDATE()
        WHERE IdProducto = @IdProducto;

        SELECT
            1 AS Codigo,
            'Producto actualizado correctamente.' AS Mensaje;

    END TRY
    BEGIN CATCH

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SP_ActualizarUsuario]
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
            DECLARE @ContrasenaHash VARCHAR(64);

            SET @ContrasenaHash =
                CONVERT(VARCHAR(64),
                        HASHBYTES('SHA2_256', @Contrasena),
                        2);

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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_CancelarPedido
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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ConvertirCotizacionEnPedido
(
    @IdCotizacion INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @IdCliente INT;
        DECLARE @Estado VARCHAR(30);
        DECLARE @Total DECIMAL(18,2);
        DECLARE @IdPedido INT;
        DECLARE @DireccionEntrega VARCHAR(255);
        DECLARE @ProductosEsperados INT;

        SELECT
            @IdCliente = C.IdCliente,
            @Estado = C.Estado,
            @Total = C.Total,
            @DireccionEntrega = ISNULL(
                NULLIF(LTRIM(RTRIM(CL.Direccion)), ''),
                'Pendiente de confirmar')
        FROM dbo.Cotizaciones C WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.Clientes CL
            ON CL.IdCliente = C.IdCliente
        WHERE C.IdCotizacion = @IdCotizacion;

        IF @IdCliente IS NULL
        BEGIN
            THROW 50031, 'COTIZACION_NO_EXISTE', 1;
        END;

        IF @Estado <> 'Aprobada'
        BEGIN
            THROW 50032, 'COTIZACION_NO_APROBADA', 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.Pedidos
            WHERE IdCotizacion = @IdCotizacion
        )
        BEGIN
            THROW 50035, 'COTIZACION_YA_PROCESADA', 1;
        END;

        SELECT
            D.IdProducto,
            SUM(D.Cantidad) AS Cantidad
        INTO #ProductosReservados
        FROM dbo.DetalleCotizacion D
        WHERE D.IdCotizacion = @IdCotizacion
        GROUP BY D.IdProducto;

        IF NOT EXISTS (SELECT 1 FROM #ProductosReservados)
        BEGIN
            THROW 50033, 'COTIZACION_SIN_PRODUCTOS', 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM #ProductosReservados
            WHERE Cantidad <= 0
        )
        BEGIN
            THROW 50036, 'CANTIDAD_INVALIDA', 1;
        END;

        SELECT @ProductosEsperados = COUNT(*)
        FROM #ProductosReservados;

        UPDATE P WITH (UPDLOCK, HOLDLOCK)
        SET P.Stock = P.Stock - R.Cantidad
        FROM dbo.Productos P
        INNER JOIN #ProductosReservados R
            ON R.IdProducto = P.IdProducto
        WHERE P.Estado = 'Activo'
          AND ISNULL(P.Stock, 0) >= R.Cantidad;

        IF @@ROWCOUNT <> @ProductosEsperados
        BEGIN
            THROW 50034, 'STOCK_INSUFICIENTE', 1;
        END;

        SELECT @Total = SUM(D.Subtotal)
        FROM dbo.DetalleCotizacion D
        WHERE D.IdCotizacion = @IdCotizacion;

        INSERT dbo.Pedidos
        (
            IdCliente,
            FechaPedido,
            Estado,
            DireccionEntrega,
            Total,
            IdCotizacion
        )
        VALUES
        (
            @IdCliente,
            GETDATE(),
            'Pendiente',
            @DireccionEntrega,
            @Total,
            @IdCotizacion
        );

        SET @IdPedido = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.DetallePedido
        (
            IdPedido,
            IdProducto,
            Cantidad,
            PrecioUnitario,
            Subtotal
        )
        SELECT
            @IdPedido,
            D.IdProducto,
            D.Cantidad,
            D.PrecioUnitario,
            D.Subtotal
        FROM dbo.DetalleCotizacion D
        WHERE D.IdCotizacion = @IdCotizacion;

        UPDATE dbo.Cotizaciones
        SET Total = @Total
        WHERE IdCotizacion = @IdCotizacion;

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            'Cotizacion convertida en pedido correctamente.' AS Mensaje,
            @IdCotizacion AS IdCotizacion,
            'Aprobada' AS Estado,
            @Total AS Total,
            @IdPedido AS IdPedido;

        SELECT
            D.IdProducto,
            P.Nombre,
            P.Imagen,
            D.Cantidad,
            D.PrecioUnitario,
            D.Subtotal
        FROM dbo.DetalleCotizacion D
        INNER JOIN dbo.Productos P
            ON P.IdProducto = D.IdProducto
        WHERE D.IdCotizacion = @IdCotizacion
        ORDER BY D.IdDetalleCotizacion;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje,
            CAST(NULL AS INT) AS IdCotizacion,
            '' AS Estado,
            CAST(0 AS DECIMAL(18,2)) AS Total,
            CAST(NULL AS INT) AS IdPedido;
    END CATCH;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_CrearCotizacionConImagenes
(
    @IdUsuario INT,
    @Descripcion VARCHAR(1000),
    @Preferencias VARCHAR(1000),
    @ProductosSolicitados dbo.TVP_SolicitudCotizacionProducto READONLY,
    @Imagenes dbo.TVP_CotizacionImagen READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @IdCliente INT;
    DECLARE @IdCotizacion INT;
    DECLARE @Correo VARCHAR(150);
    DECLARE @NumeroSeguimiento VARCHAR(30);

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

        IF NULLIF(LTRIM(RTRIM(@Descripcion)), '') IS NULL
        BEGIN
            THROW 50002, 'DESCRIPCION_REQUERIDA', 1;
        END;

        IF NULLIF(LTRIM(RTRIM(@Preferencias)), '') IS NULL
        BEGIN
            THROW 50003, 'PREFERENCIAS_REQUERIDAS', 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM @ProductosSolicitados)
        BEGIN
            THROW 50004, 'PRODUCTOS_REQUERIDOS', 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM @ProductosSolicitados S
            GROUP BY S.IdProducto
            HAVING COUNT(*) > 1
        )
        BEGIN
            THROW 50005, 'PRODUCTO_DUPLICADO', 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM @ProductosSolicitados S
            LEFT JOIN dbo.Productos P
                ON P.IdProducto = S.IdProducto
               AND P.Estado = 'Activo'
            WHERE P.IdProducto IS NULL
               OR S.Cantidad <= 0
        )
        BEGIN
            THROW 50006, 'PRODUCTO_NO_DISPONIBLE', 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM @Imagenes)
        BEGIN
            THROW 50007, 'IMAGEN_REQUERIDA', 1;
        END;

        SELECT @IdCliente = C.IdCliente
        FROM dbo.Clientes C
        WHERE C.IdUsuario = @IdUsuario;

        IF @IdCliente IS NULL
        BEGIN
            SELECT @Correo = U.Correo
            FROM dbo.Usuarios U
            WHERE U.IdUsuario = @IdUsuario;

            SELECT @IdCliente = C.IdCliente
            FROM dbo.Clientes C
            WHERE C.Correo = @Correo
              AND C.IdUsuario IS NULL;

            IF @IdCliente IS NOT NULL
            BEGIN
                UPDATE dbo.Clientes
                SET IdUsuario = @IdUsuario
                WHERE IdCliente = @IdCliente;
            END;
            ELSE
            BEGIN
                INSERT dbo.Clientes
                (
                    Nombre,
                    Apellido,
                    Correo,
                    Telefono,
                    FechaRegistro,
                    Estado,
                    IdUsuario
                )
                SELECT
                    U.Nombre,
                    ISNULL(U.Apellido, ''),
                    U.Correo,
                    U.Telefono,
                    GETDATE(),
                    'Activo',
                    U.IdUsuario
                FROM dbo.Usuarios U
                WHERE U.IdUsuario = @IdUsuario;

                SET @IdCliente = SCOPE_IDENTITY();
            END;
        END;

        INSERT dbo.Cotizaciones
        (
            IdCliente,
            FechaCotizacion,
            Estado,
            Total,
            Descripcion,
            Preferencias
        )
        VALUES
        (
            @IdCliente,
            GETDATE(),
            'Pendiente',
            0,
            LTRIM(RTRIM(@Descripcion)),
            LTRIM(RTRIM(@Preferencias))
        );

        SET @IdCotizacion = SCOPE_IDENTITY();
        SET @NumeroSeguimiento =
            CONCAT('COT-', RIGHT(REPLICATE('0', 10) +
                CONVERT(VARCHAR(10), @IdCotizacion), 10));

        UPDATE dbo.Cotizaciones
        SET NumeroSeguimiento = @NumeroSeguimiento
        WHERE IdCotizacion = @IdCotizacion;

        INSERT dbo.SolicitudCotizacionProductos
        (
            IdCotizacion,
            IdProducto,
            Cantidad
        )
        SELECT
            @IdCotizacion,
            S.IdProducto,
            S.Cantidad
        FROM @ProductosSolicitados S;

        INSERT dbo.CotizacionImagenes
        (
            IdCotizacion,
            RutaArchivo,
            NombreOriginal,
            TipoContenido,
            TamanoBytes
        )
        SELECT
            @IdCotizacion,
            I.RutaArchivo,
            I.NombreOriginal,
            I.TipoContenido,
            I.TamanoBytes
        FROM @Imagenes I;

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            'Cotizacion recibida y lista para ser procesada.' AS Mensaje,
            @IdCotizacion AS IdCotizacion,
            @NumeroSeguimiento AS NumeroSeguimiento,
            COUNT(*) AS CantidadImagenes
        FROM @Imagenes;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
        BEGIN
            ROLLBACK TRANSACTION;
        END;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje,
            CAST(NULL AS INT) AS IdCotizacion,
            '' AS NumeroSeguimiento,
            0 AS CantidadImagenes;
    END CATCH;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_DecidirCotizacion
(
    @IdUsuario INT,
    @IdCotizacion INT,
    @Aceptar BIT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @IdCliente INT;
        DECLARE @Estado VARCHAR(30);
        DECLARE @NuevoEstado VARCHAR(30);
        DECLARE @Total DECIMAL(18,2);

        SELECT
            @IdCliente = C.IdCliente,
            @Estado = C.Estado,
            @Total = C.Total
        FROM dbo.Cotizaciones C WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.Clientes CL
            ON CL.IdCliente = C.IdCliente
        INNER JOIN dbo.Usuarios U
            ON U.IdUsuario = CL.IdUsuario
           AND U.Estado = 'Activo'
        WHERE C.IdCotizacion = @IdCotizacion
          AND CL.IdUsuario = @IdUsuario;

        IF @IdCliente IS NULL
        BEGIN
            THROW 50011, 'COTIZACION_NO_PERTENECE_AL_USUARIO', 1;
        END;

        IF @Estado <> 'Respondida'
        BEGIN
            THROW 50012, 'COTIZACION_ESTADO_INVALIDO', 1;
        END;

        IF @Aceptar = 1
           AND NOT EXISTS
           (
               SELECT 1
               FROM dbo.DetalleCotizacion
               WHERE IdCotizacion = @IdCotizacion
           )
        BEGIN
            THROW 50013, 'COTIZACION_SIN_PRODUCTOS', 1;
        END;

        SET @NuevoEstado =
            CASE WHEN @Aceptar = 1 THEN 'Aceptada' ELSE 'Rechazada' END;

        UPDATE dbo.Cotizaciones
        SET Estado = @NuevoEstado
        WHERE IdCotizacion = @IdCotizacion;

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            CASE
                WHEN @Aceptar = 1
                    THEN 'Cotizacion aceptada y enviada a revision de ventas.'
                ELSE 'Cotizacion rechazada correctamente.'
            END AS Mensaje,
            @IdCotizacion AS IdCotizacion,
            @NuevoEstado AS Estado,
            @Total AS Total,
            CAST(NULL AS INT) AS IdPedido;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje,
            CAST(NULL AS INT) AS IdCotizacion,
            '' AS Estado,
            CAST(0 AS DECIMAL(18,2)) AS Total,
            CAST(NULL AS INT) AS IdPedido;
    END CATCH;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[SP_DesactivarUsuario]
(
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        BEGIN TRANSACTION;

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

        UPDATE Usuarios
        SET IdRol = 4
        WHERE IdUsuario = @IdUsuario;

        COMMIT TRANSACTION;

        SELECT
            1 AS Codigo,
            'Usuario desactivado correctamente.' AS Mensaje;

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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================
-- DUPLICACION DE PRODUCTOS
-- ======================================================

-- Crea una copia del producto indicado, incluyendo inventario y variantes,
-- y la deja en estado Borrador para que no aparezca en el catalogo publico.
CREATE   PROCEDURE dbo.SP_DuplicarProducto
(
    @IdProducto INT,
    @IdUsuario INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @IdProductoCopia INT;
    DECLARE @NombreCopia VARCHAR(150);

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Productos WHERE IdProducto = @IdProducto)
        BEGIN
            SELECT 0 AS Codigo, 'PRODUCTO_NO_EXISTE' AS Mensaje, CAST(NULL AS INT) AS IdProducto;
            RETURN;
        END

        SELECT @NombreCopia = LEFT(CONCAT(Nombre, ' (Copia)'), 150)
        FROM dbo.Productos
        WHERE IdProducto = @IdProducto;

        BEGIN TRANSACTION;

        INSERT INTO dbo.Productos
        (
            Nombre, Descripcion, Precio, Stock, Imagen, Estado,
            FechaRegistro, IdCategoria, Tamano, Material, IdTipo, Caracteristicas
        )
        SELECT
            @NombreCopia,
            Descripcion,
            Precio,
            ISNULL(Stock, 0),
            Imagen,
            'Borrador',
            GETDATE(),
            IdCategoria,
            Tamano,
            Material,
            IdTipo,
            Caracteristicas
        FROM dbo.Productos
        WHERE IdProducto = @IdProducto;

        SET @IdProductoCopia = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO dbo.Inventario (IdProducto, CantidadDisponible, CantidadMinima, FechaActualizacion)
        SELECT @IdProductoCopia, I.CantidadDisponible, I.CantidadMinima, GETDATE()
        FROM dbo.Inventario I
        WHERE I.IdProducto = @IdProducto;

        INSERT INTO dbo.ProductoVariantes
        (
            IdProducto, NombreVariante, Tamano, Material, Precio, Stock, Imagen, Estado, FechaRegistro
        )
        SELECT
            @IdProductoCopia,
            V.NombreVariante,
            V.Tamano,
            V.Material,
            V.Precio,
            V.Stock,
            V.Imagen,
            V.Estado,
            GETDATE()
        FROM dbo.ProductoVariantes V
        WHERE V.IdProducto = @IdProducto;

        IF @IdUsuario IS NOT NULL
        BEGIN
            INSERT INTO dbo.Bitacora (IdUsuario, TablaAfectada, Operacion, Descripcion, FechaHora)
            VALUES
            (
                @IdUsuario,
                'Productos',
                'DUPLICATE',
                CONCAT('Producto #', @IdProducto, ' duplicado como borrador #', @IdProductoCopia, '.'),
                GETDATE()
            );
        END

        COMMIT TRANSACTION;

        SELECT 1 AS Codigo, 'PRODUCTO_DUPLICADO' AS Mensaje, @IdProductoCopia AS IdProducto;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje, CAST(NULL AS INT) AS IdProducto;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[SP_EliminarProducto]
(
    @IdProducto INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Validar que el producto exista
        IF NOT EXISTS
        (
            SELECT 1
            FROM Productos
            WHERE IdProducto = @IdProducto
        )
        BEGIN
            RAISERROR('El producto no existe.',16,1);
            RETURN;
        END

        -- Validar que no esté ya inactivo
        IF EXISTS
        (
            SELECT 1
            FROM Productos
            WHERE IdProducto = @IdProducto
            AND Estado = 'Inactivo'
        )
        BEGIN
            RAISERROR('El producto ya se encuentra inactivo.',16,1);
            RETURN;
        END

        -- Borrado lógico
        UPDATE Productos
        SET
            Estado = 'Inactivo'
        WHERE IdProducto = @IdProducto;

        SELECT
            1 AS Codigo,
            'Producto desactivado correctamente.' AS Mensaje;

    END TRY
    BEGIN CATCH

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_EliminarVisualizacion
(
    @IdUsuario INT,
    @IdVisualizacion INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @RutaImagenEspacio VARCHAR(255) = NULL;

    SELECT
        @RutaImagenEspacio = RutaImagenEspacio
    FROM dbo.Visualizaciones
    WHERE IdVisualizacion = @IdVisualizacion
      AND IdUsuario = @IdUsuario;

    IF @RutaImagenEspacio IS NULL
    BEGIN
        SELECT
            0 AS Codigo,
            'VISUALIZACION_NO_ENCONTRADA' AS Mensaje,
            NULL AS RutaImagenEspacio;

        RETURN;
    END

    DELETE FROM dbo.Visualizaciones
    WHERE IdVisualizacion = @IdVisualizacion
      AND IdUsuario = @IdUsuario;

    SELECT
        1 AS Codigo,
        'VISUALIZACION_ELIMINADA' AS Mensaje,
        @RutaImagenEspacio AS RutaImagenEspacio;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================
-- ESCALAMIENTO DE CHAT
-- Se conserva el comportamiento anterior y solo se completan
-- los nuevos campos de clasificacion de la notificacion.
-- ======================================================

CREATE   PROCEDURE dbo.SP_EscalarChatASoporte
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
            IdUsuario = @IdUsuarioSoporte
        WHERE IdChat = @IdChat;

        IF @IdUsuarioSoporte IS NOT NULL
        BEGIN
            INSERT INTO dbo.Notificaciones
                (IdUsuario, Tipo, Titulo, Mensaje, Enlace, Referencia, Leida, FechaEnvio)
            VALUES
            (
                @IdUsuarioSoporte,
                'Chat',
                'Conversacion escalada a soporte',
                @MensajeNotificacion,
                '/admin/chat',
                @IdChat,
                0,
                GETDATE()
            );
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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_EstadisticasClientesFrecuentes
(
    @Top INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (@Top)
        C.IdCliente,
        LTRIM(RTRIM(CONCAT(ISNULL(C.Nombre, ''), ' ', ISNULL(C.Apellido, '')))) AS NombreCliente,
        COUNT(1) AS CantidadPedidos,
        SUM(P.Total) AS TotalComprado
    FROM Pedidos P
    INNER JOIN Clientes C
        ON C.IdCliente = P.IdCliente
    WHERE P.Estado <> 'Cancelado'
    GROUP BY C.IdCliente, C.Nombre, C.Apellido
    HAVING COUNT(1) > 1
    ORDER BY COUNT(1) DESC, SUM(P.Total) DESC;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_EstadisticasDashboard
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @InicioMes DATE = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1);

    SELECT
        ISNULL((
            SELECT SUM(Total) FROM Pedidos
            WHERE Estado <> 'Cancelado'
                AND FechaPedido >= @InicioMes
                AND FechaPedido < DATEADD(MONTH, 1, @InicioMes)
        ), 0) AS VentasMes,
        ISNULL((
            SELECT COUNT(1) FROM Pedidos WHERE Estado = 'Pendiente'
        ), 0) AS PedidosPendientes,
        ISNULL((
            SELECT COUNT(1) FROM Cotizaciones WHERE Estado IN ('Pendiente', 'Respondida', 'Aceptada')
        ), 0) AS CotizacionesPendientes,
        ISNULL((
            SELECT COUNT(1) FROM Productos PR
            LEFT JOIN Inventario I ON I.IdProducto = PR.IdProducto
            WHERE ISNULL(PR.Estado, 'Activo') = 'Activo'
                AND ISNULL(PR.Stock, 0) <= ISNULL(I.CantidadMinima, 5)
        ), 0) AS ProductosBajoStock,
        ISNULL((
            SELECT COUNT(1) FROM Productos
            WHERE ISNULL(Estado, 'Activo') = 'Activo'
        ), 0) AS ProductosActivos;

    SELECT TOP (6)
        FORMAT(Mes, 'yyyy-MM') AS Periodo,
        Ingresos
    FROM
    (
        SELECT
            DATEFROMPARTS(YEAR(FechaPedido), MONTH(FechaPedido), 1) AS Mes,
            SUM(Total) AS Ingresos
        FROM Pedidos
        WHERE Estado <> 'Cancelado'
        GROUP BY DATEFROMPARTS(YEAR(FechaPedido), MONTH(FechaPedido), 1)
    ) VentasMensuales
    ORDER BY Mes DESC;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_EstadisticasPorCategoria
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH VentasPorCategoria AS
    (
        SELECT
            ISNULL(CAT.NombreCategoria, 'Sin categoria') AS NombreCategoria,
            SUM(DP.Subtotal) AS TotalVendido
        FROM DetallePedido DP
        INNER JOIN Pedidos P
            ON P.IdPedido = DP.IdPedido
        INNER JOIN Productos PR
            ON PR.IdProducto = DP.IdProducto
        LEFT JOIN Categorias CAT
            ON CAT.IdCategoria = PR.IdCategoria
        WHERE P.Estado <> 'Cancelado'
        GROUP BY CAT.NombreCategoria
    )
    SELECT
        NombreCategoria,
        TotalVendido,
        CASE
            WHEN SUM(TotalVendido) OVER() > 0
                THEN (TotalVendido / SUM(TotalVendido) OVER()) * 100
            ELSE 0
        END AS PorcentajeDelTotal
    FROM VentasPorCategoria
    ORDER BY TotalVendido DESC;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_EstadisticasProductosDestacados
(
    @Top INT = 5
)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH VentasPorProducto AS
    (
        SELECT
            PR.Nombre AS NombreProducto,
            SUM(DP.Cantidad) AS CantidadVendida
        FROM DetallePedido DP
        INNER JOIN Pedidos P
            ON P.IdPedido = DP.IdPedido
        INNER JOIN Productos PR
            ON PR.IdProducto = DP.IdProducto
        WHERE P.Estado <> 'Cancelado'
        GROUP BY PR.Nombre
    )
    SELECT TOP (@Top)
        NombreProducto,
        CantidadVendida,
        CASE
            WHEN MAX(CantidadVendida) OVER() > 0
                THEN (CAST(CantidadVendida AS DECIMAL(10, 2)) / MAX(CantidadVendida) OVER()) * 100
            ELSE 0
        END AS PorcentajeRelativo
    FROM VentasPorProducto
    ORDER BY CantidadVendida DESC;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_EstadisticasResumenNegocio
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @InicioMesActual DATE = DATEFROMPARTS(YEAR(GETDATE()), MONTH(GETDATE()), 1);
    DECLARE @InicioMesAnterior DATE = DATEADD(MONTH, -1, @InicioMesActual);

    DECLARE @VentasMesActual DECIMAL(12, 2) = ISNULL(
        (
            SELECT SUM(Total)
            FROM Pedidos
            WHERE FechaPedido >= @InicioMesActual
                AND FechaPedido < DATEADD(MONTH, 1, @InicioMesActual)
                AND Estado <> 'Cancelado'
        ), 0);

    DECLARE @VentasMesAnterior DECIMAL(12, 2) = ISNULL(
        (
            SELECT SUM(Total)
            FROM Pedidos
            WHERE FechaPedido >= @InicioMesAnterior
                AND FechaPedido < @InicioMesActual
                AND Estado <> 'Cancelado'
        ), 0);

    DECLARE @VariacionPorcentaje DECIMAL(10, 2) =
        CASE
            WHEN @VentasMesAnterior > 0
                THEN ((@VentasMesActual - @VentasMesAnterior) / @VentasMesAnterior) * 100
            ELSE 0
        END;

    DECLARE @ProductoDestacado VARCHAR(150) = (
        SELECT TOP (1) PR.Nombre
        FROM DetallePedido DP
        INNER JOIN Pedidos P
            ON P.IdPedido = DP.IdPedido
        INNER JOIN Productos PR
            ON PR.IdProducto = DP.IdProducto
        WHERE P.Estado <> 'Cancelado'
        GROUP BY PR.Nombre
        ORDER BY SUM(DP.Cantidad) DESC
    );

    DECLARE @ClientesFrecuentes INT = (
        SELECT COUNT(1)
        FROM
        (
            SELECT IdCliente
            FROM Pedidos
            WHERE Estado <> 'Cancelado'
            GROUP BY IdCliente
            HAVING COUNT(1) > 1
        ) Frecuentes
    );

    SELECT
        @VentasMesActual AS VentasMesActual,
        @VariacionPorcentaje AS VariacionMesAnteriorPorcentaje,
        ISNULL(@ProductoDestacado, '') AS ProductoDestacado,
        @ClientesFrecuentes AS ClientesFrecuentes;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_FinalizarChat
(
    @IdChat INT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Chats WHERE IdChat = @IdChat)
    BEGIN
        SELECT
            0 AS Codigo,
            'CHAT_NO_EXISTE' AS Mensaje;

        RETURN;
    END

    UPDATE dbo.Chats
    SET
        Estado = 'Finalizado',
        FechaCierre = GETDATE()
    WHERE IdChat = @IdChat;

    SELECT
        1 AS Codigo,
        'CHAT_FINALIZADO' AS Mensaje;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_GenerarRecomendacionesAsesor
(
    @Opciones dbo.TVP_AsesorOpcion READONLY,
    @LimitePorClasificacion INT = 4
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @LimitePorClasificacion =
        CASE
            WHEN @LimitePorClasificacion < 1 THEN 4
            WHEN @LimitePorClasificacion > 12 THEN 12
            ELSE @LimitePorClasificacion
        END;

    SELECT
        CR.IdCategoria,
        CR.IdTipo,
        CR.PalabraClave,
        CR.Peso
    INTO #CriteriosSeleccionados
    FROM dbo.AsesorCriterios CR
    INNER JOIN @Opciones O
        ON O.IdOpcion = CR.IdOpcion;

    SELECT
        P.IdProducto,
        ISNULL(CC.Clasificacion, 'Otro') AS Clasificacion,
        ISNULL
        (
            (
                SELECT SUM(CS.Peso)
                FROM #CriteriosSeleccionados CS
                WHERE
                    (CS.IdCategoria IS NOT NULL AND CS.IdCategoria = P.IdCategoria)
                    OR (CS.IdTipo IS NOT NULL AND CS.IdTipo = P.IdTipo)
                    OR
                    (
                        CS.PalabraClave IS NOT NULL
                        AND
                        (
                            P.Nombre COLLATE Latin1_General_CI_AI LIKE '%' + CS.PalabraClave + '%'
                            OR CONVERT(NVARCHAR(MAX), P.Descripcion) COLLATE Latin1_General_CI_AI
                                LIKE '%' + CS.PalabraClave + '%'
                            OR ISNULL(P.Caracteristicas, '') COLLATE Latin1_General_CI_AI
                                LIKE '%' + CS.PalabraClave + '%'
                            OR ISNULL(P.Material, '') COLLATE Latin1_General_CI_AI
                                LIKE '%' + CS.PalabraClave + '%'
                            OR ISNULL(P.Tamano, '') COLLATE Latin1_General_CI_AI
                                LIKE '%' + CS.PalabraClave + '%'
                        )
                    )
            ),
            0
        ) AS Puntaje
    INTO #ProductosPuntuados
    FROM dbo.Productos P
    LEFT JOIN dbo.CategoriaClasificacion CC
        ON CC.IdCategoria = P.IdCategoria
    WHERE P.Estado = 'Activo'
      AND ISNULL(P.Stock, 0) > 0;

    SELECT
        R.IdProducto,
        P.Nombre,
        ISNULL(CONVERT(NVARCHAR(MAX), P.Descripcion), '') AS Descripcion,
        P.Precio,
        ISNULL(P.Imagen, '') AS Imagen,
        P.IdCategoria,
        C.NombreCategoria,
        ISNULL(T.NombreTipo, '') AS NombreTipo,
        ISNULL(P.Tamano, '') AS Tamano,
        ISNULL(P.Material, '') AS Material,
        ISNULL(P.Stock, 0) AS Stock,
        R.Clasificacion,
        R.Puntaje
    FROM
    (
        SELECT
            PP.IdProducto,
            PP.Clasificacion,
            PP.Puntaje,
            ROW_NUMBER() OVER
            (
                PARTITION BY PP.Clasificacion
                ORDER BY PP.Puntaje DESC, PP.IdProducto DESC
            ) AS Posicion
        FROM #ProductosPuntuados PP
    ) R
    INNER JOIN dbo.Productos P
        ON P.IdProducto = R.IdProducto
    INNER JOIN dbo.Categorias C
        ON C.IdCategoria = P.IdCategoria
    LEFT JOIN dbo.TiposProducto T
        ON T.IdTipo = P.IdTipo
    WHERE R.Posicion <= @LimitePorClasificacion
      AND R.Clasificacion <> 'Otro'
    ORDER BY
        R.Clasificacion,
        R.Puntaje DESC,
        R.IdProducto DESC;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_GuardarRespuestasAsesor
(
    @IdUsuario INT,
    @Opciones dbo.TVP_AsesorOpcion READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Usuarios
        WHERE IdUsuario = @IdUsuario
          AND Estado = 'Activo'
    )
    BEGIN
        SELECT
            0 AS Codigo,
            'USUARIO_NO_EXISTE' AS Mensaje;

        RETURN;
    END

    BEGIN TRANSACTION;

    DELETE FROM dbo.AsesorRespuestas
    WHERE IdUsuario = @IdUsuario;

    INSERT dbo.AsesorRespuestas (IdUsuario, IdPregunta, IdOpcion)
    SELECT
        @IdUsuario,
        O.IdPregunta,
        O.IdOpcion
    FROM dbo.AsesorOpciones O
    INNER JOIN @Opciones S
        ON S.IdOpcion = O.IdOpcion;

    COMMIT TRANSACTION;

    SELECT
        1 AS Codigo,
        'RESPUESTAS_GUARDADAS' AS Mensaje;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ---------------------------------------------------------------------------
-- 4. Procedimientos.
-- ---------------------------------------------------------------------------

-- Crea o actualiza una visualizacion. Devuelve la ruta de la imagen anterior
-- cuando se reemplaza, para que la API pueda borrar el archivo en desuso.
CREATE   PROCEDURE dbo.SP_GuardarVisualizacion
(
    @IdUsuario INT,
    @IdVisualizacion INT = NULL,
    @Nombre VARCHAR(120),
    @RutaImagenEspacio VARCHAR(255),
    @AnchoLienzo INT,
    @AltoLienzo INT,
    @Productos dbo.TVP_VisualizacionProducto READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @RutaImagenAnterior VARCHAR(255) = NULL;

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
            THROW 52001, 'USUARIO_NO_EXISTE', 1;
        END

        IF NOT EXISTS (SELECT 1 FROM @Productos)
        BEGIN
            THROW 52002, 'SIN_PRODUCTOS', 1;
        END

        IF EXISTS
        (
            SELECT 1
            FROM @Productos P
            LEFT JOIN dbo.Productos PR
                ON PR.IdProducto = P.IdProducto
            WHERE PR.IdProducto IS NULL
               OR PR.Estado <> 'Activo'
        )
        BEGIN
            THROW 52003, 'PRODUCTO_NO_DISPONIBLE', 1;
        END

        IF @IdVisualizacion IS NOT NULL
        BEGIN
            SELECT
                @RutaImagenAnterior = RutaImagenEspacio
            FROM dbo.Visualizaciones
            WHERE IdVisualizacion = @IdVisualizacion
              AND IdUsuario = @IdUsuario;

            IF @RutaImagenAnterior IS NULL
            BEGIN
                THROW 52004, 'VISUALIZACION_NO_ENCONTRADA', 1;
            END

            UPDATE dbo.Visualizaciones
            SET
                Nombre = @Nombre,
                RutaImagenEspacio = @RutaImagenEspacio,
                AnchoLienzo = @AnchoLienzo,
                AltoLienzo = @AltoLienzo,
                FechaActualizacion = SYSDATETIME(),
                Estado = 'Activo'
            WHERE IdVisualizacion = @IdVisualizacion
              AND IdUsuario = @IdUsuario;

            DELETE FROM dbo.VisualizacionProductos
            WHERE IdVisualizacion = @IdVisualizacion;

            IF @RutaImagenAnterior = @RutaImagenEspacio
            BEGIN
                SET @RutaImagenAnterior = NULL;
            END
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Visualizaciones
            (
                IdUsuario,
                Nombre,
                RutaImagenEspacio,
                AnchoLienzo,
                AltoLienzo
            )
            VALUES
            (
                @IdUsuario,
                @Nombre,
                @RutaImagenEspacio,
                @AnchoLienzo,
                @AltoLienzo
            );

            SET @IdVisualizacion = CONVERT(INT, SCOPE_IDENTITY());
        END

        INSERT INTO dbo.VisualizacionProductos
        (
            IdVisualizacion,
            IdProducto,
            IdVariante,
            Cantidad,
            Color,
            Macetero,
            PosicionX,
            PosicionY,
            Ancho,
            Alto,
            Rotacion,
            Orden
        )
        SELECT
            @IdVisualizacion,
            P.IdProducto,
            P.IdVariante,
            P.Cantidad,
            ISNULL(P.Color, ''),
            ISNULL(P.Macetero, ''),
            P.PosicionX,
            P.PosicionY,
            P.Ancho,
            P.Alto,
            P.Rotacion,
            P.Orden
        FROM @Productos P;

        COMMIT TRANSACTION;

        SELECT
            1 AS Codigo,
            'VISUALIZACION_GUARDADA' AS Mensaje,
            @IdVisualizacion AS IdVisualizacion,
            @RutaImagenAnterior AS RutaImagenAnterior;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            0 AS Codigo,
            ERROR_MESSAGE() AS Mensaje,
            NULL AS IdVisualizacion,
            NULL AS RutaImagenAnterior;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE SP_InsertarBitacora
(
    @IdUsuario     INT,
    @TablaAfectada VARCHAR(100),
    @Operacion     VARCHAR(20),
    @Descripcion   VARCHAR(500),
    @IpUsuario     VARCHAR(50)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        INSERT INTO Bitacora (IdUsuario, TablaAfectada, Operacion, Descripcion, IpUsuario)
        VALUES (@IdUsuario, @TablaAfectada, @Operacion, @Descripcion, @IpUsuario);

        DECLARE @IdBitacora INT = SCOPE_IDENTITY();

        SELECT
            1           AS Codigo,
            'Registro guardado en bitácora.' AS Mensaje,
            @IdBitacora AS IdBitacora;

    END TRY
    BEGIN CATCH
        SELECT
            -1              AS Codigo,
            ERROR_MESSAGE() AS Mensaje,
            NULL            AS IdBitacora;
    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[SP_InsertarProducto]
(
    @Nombre VARCHAR(150),
    @Descripcion VARCHAR(MAX),
    @Precio DECIMAL(10,2),
    @Imagen VARCHAR(255),
    @IdCategoria INT,
    @CantidadDisponible INT,
    @CantidadMinima INT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        -- Validar categoría
        IF NOT EXISTS
        (
            SELECT 1
            FROM Categorias
            WHERE IdCategoria = @IdCategoria
            AND Estado = 'Activo'
        )
        BEGIN
            RAISERROR('La categoría no existe o está inactiva.',16,1);
            RETURN;
        END

        -- Insertar producto
        INSERT INTO Productos
        (
            Nombre,
            Descripcion,
            Precio,
            Stock,
            Imagen,
            IdCategoria
        )
        VALUES
        (
            @Nombre,
            @Descripcion,
            @Precio,
            @CantidadDisponible,
            @Imagen,
            @IdCategoria
        );

        DECLARE @IdProducto INT = SCOPE_IDENTITY();

        -- Insertar inventario
        INSERT INTO Inventario
        (
            IdProducto,
            CantidadDisponible,
            CantidadMinima
        )
        VALUES
        (
            @IdProducto,
            @CantidadDisponible,
            @CantidadMinima
        );

        -- Respuesta exitosa
        SELECT
            1 AS Codigo,
            'Producto registrado correctamente.' AS Mensaje,
            @IdProducto AS IdProducto;

    END TRY
    BEGIN CATCH

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SP_InsertarUsuario]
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

        DECLARE @ContrasenaHash VARCHAR(64);

        SET @ContrasenaHash =
            CONVERT(VARCHAR(64),
                    HASHBYTES('SHA2_256', @Contrasena),
                    2);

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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_LimpiarRespuestasAsesor
(
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM dbo.AsesorRespuestas
    WHERE IdUsuario = @IdUsuario;

    SELECT
        1 AS Codigo,
        'RESPUESTAS_REINICIADAS' AS Mensaje;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SP_Login]
(
    @Correo VARCHAR(150),
    @Contrasena VARCHAR(255)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        DECLARE @ContrasenaHash VARCHAR(64);
        DECLARE @IdUsuario INT;
        DECLARE @Intentos INT;

        SET @ContrasenaHash =
            CONVERT(VARCHAR(64),
                    HASHBYTES('SHA2_256', @Contrasena),
                    2);

        -- Validar existencia del usuario
        IF NOT EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE Correo = @Correo
        )
        BEGIN
            SELECT
                0 AS Codigo,
                'Correo o contraseña incorrectos.' AS Mensaje;

            RETURN;
        END

        -- Obtener IdUsuario
        SELECT @IdUsuario = IdUsuario
        FROM Usuarios
        WHERE Correo = @Correo;

        -- Validar estado
        IF EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE IdUsuario = @IdUsuario
              AND Estado = 'Inactivo'
        )
        BEGIN
            SELECT
                0 AS Codigo,
                'La cuenta se encuentra bloqueada o inactiva.' AS Mensaje;

            RETURN;
        END

        -- Validar credenciales
        IF EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE Correo = @Correo
              AND ContrasenaHash = @ContrasenaHash
              AND Estado = 'Activo'
        )
        BEGIN

            -- Reiniciar intentos fallidos
            DELETE FROM IntentosLogin
            WHERE IdUsuario = @IdUsuario;

            SELECT
                1 AS Codigo,
                'Inicio de sesión exitoso.' AS Mensaje,
                IdUsuario,
                IdRol
            FROM Usuarios
            WHERE IdUsuario = @IdUsuario;

        END
        ELSE
        BEGIN

            -- Registrar intento fallido
            IF NOT EXISTS
            (
                SELECT 1
                FROM IntentosLogin
                WHERE IdUsuario = @IdUsuario
            )
            BEGIN

                INSERT INTO IntentosLogin
                (
                    IdUsuario,
                    CantidadIntentos,
                    FechaUltimoIntento
                )
                VALUES
                (
                    @IdUsuario,
                    1,
                    GETDATE()
                );

                SET @Intentos = 1;

            END
            ELSE
            BEGIN

                UPDATE IntentosLogin
                SET
                    CantidadIntentos = CantidadIntentos + 1,
                    FechaUltimoIntento = GETDATE()
                WHERE IdUsuario = @IdUsuario;

                SELECT @Intentos = CantidadIntentos
                FROM IntentosLogin
                WHERE IdUsuario = @IdUsuario;

            END

            -- Bloqueo por 3 intentos
            IF @Intentos >= 3
            BEGIN

                UPDATE Usuarios
                SET Estado = 'Inactivo'
                WHERE IdUsuario = @IdUsuario;

                SELECT
                    0 AS Codigo,
                    'Cuenta bloqueada por exceder el número máximo de intentos permitidos.' AS Mensaje;

                RETURN;

            END

            SELECT
                0 AS Codigo,
                CONCAT(
                    'Correo o contraseña incorrectos. Intento ',
                    @Intentos,
                    ' de 3.'
                ) AS Mensaje;

        END

    END TRY
    BEGIN CATCH

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Marca como leidas todas las notificaciones pendientes del usuario.
CREATE   PROCEDURE dbo.SP_MarcarNotificacionesLeidas
(
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        UPDATE dbo.Notificaciones
        SET Leida = 1,
            FechaLectura = GETDATE()
        WHERE IdUsuario = @IdUsuario
          AND Leida = 0;

        SELECT 1 AS Codigo, 'NOTIFICACIONES_LEIDAS' AS Mensaje, 0 AS NoLeidas;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje, 0 AS NoLeidas;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Marca una notificacion como leida. El filtro por usuario evita
-- que alguien modifique notificaciones de otra cuenta.
CREATE   PROCEDURE dbo.SP_MarcarNotificacionLeida
(
    @IdUsuario INT,
    @IdNotificacion INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        UPDATE dbo.Notificaciones
        SET Leida = 1,
            FechaLectura = GETDATE()
        WHERE IdNotificacion = @IdNotificacion
          AND IdUsuario = @IdUsuario
          AND Leida = 0;

        DECLARE @Afectadas INT = @@ROWCOUNT;

        IF @Afectadas = 0 AND NOT EXISTS
        (
            SELECT 1 FROM dbo.Notificaciones
            WHERE IdNotificacion = @IdNotificacion AND IdUsuario = @IdUsuario
        )
        BEGIN
            SELECT 0 AS Codigo, 'NOTIFICACION_NO_EXISTE' AS Mensaje, 0 AS NoLeidas;
            RETURN;
        END

        SELECT
            1 AS Codigo,
            'NOTIFICACION_LEIDA' AS Mensaje,
            (
                SELECT COUNT(1)
                FROM dbo.Notificaciones
                WHERE IdUsuario = @IdUsuario AND Leida = 0
            ) AS NoLeidas;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje, 0 AS NoLeidas;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE SP_ObtenerBitacora
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        b.IdBitacora    AS idBitacora,
        b.IdUsuario     AS idUsuario,
        u.Correo        AS correo,
        u.Nombre + ' ' + u.Apellido AS nombreUsuario,
        b.TablaAfectada AS tablaAfectada,
        b.Operacion     AS operacion,
        b.Descripcion   AS descripcion,
        b.FechaHora     AS fechaHora,
        b.IpUsuario     AS ipUsuario
    FROM Bitacora b
    INNER JOIN Usuarios u ON b.IdUsuario = u.IdUsuario
    ORDER BY b.FechaHora DESC;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ObtenerCatalogoProductos
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        SELECT
            P.IdProducto,
            P.Nombre,
            P.Descripcion,
            P.Precio,
            P.Imagen,
            C.IdCategoria,
            C.NombreCategoria,
            ISNULL(P.Stock, 0) AS Stock,
            CASE
                WHEN ISNULL(P.Stock, 0) > 10 THEN 'Disponible'
                WHEN ISNULL(P.Stock, 0) > 0
                    THEN CONCAT(ISNULL(P.Stock, 0), ' unidades')
                ELSE 'Agotado'
            END AS Disponibilidad
        FROM dbo.Productos P
        INNER JOIN dbo.Categorias C
            ON P.IdCategoria = C.IdCategoria
        WHERE P.Estado = 'Activo'
        ORDER BY P.Nombre;
    END TRY
    BEGIN CATCH
        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;
    END CATCH;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE PROCEDURE [dbo].[SP_ObtenerCategorias]
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        SELECT
            IdCategoria,
            NombreCategoria,
            Descripcion,
            Estado
        FROM Categorias
        WHERE Estado = 'Activo'
        ORDER BY NombreCategoria;

    END TRY
    BEGIN CATCH

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================
-- ATENCION DE CHATS
-- ======================================================

-- Agrega el conteo de mensajes del cliente pendientes de respuesta.
-- Un mensaje esta pendiente cuando llego despues de la ultima respuesta
-- de soporte y la conversacion sigue abierta.
CREATE   PROCEDURE dbo.SP_ObtenerChatsAdmin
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
    WHERE (@Estado IS NULL OR ISNULL(CH.Estado, 'Abierto') = @Estado)
    ORDER BY
        CASE WHEN ISNULL(CH.Estado, 'Abierto') = 'Escalado' THEN 0 ELSE 1 END,
        ISNULL(U.FechaUltimoMensaje, CH.FechaInicio) DESC,
        CH.IdChat DESC;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ObtenerConversacionCliente
(
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @IdChat INT;

    SELECT TOP (1)
        @IdChat = CH.IdChat
    FROM dbo.Chats CH
    INNER JOIN dbo.Clientes CL
        ON CL.IdCliente = CH.IdCliente
    WHERE CL.IdUsuario = @IdUsuario
      AND ISNULL(CH.Estado, 'Abierto') <> 'Finalizado'
    ORDER BY CH.IdChat DESC;

    SELECT
        CH.IdChat,
        ISNULL(CH.Estado, 'Abierto') AS Estado,
        CH.FechaInicio,
        CH.FechaCierre
    FROM dbo.Chats CH
    WHERE CH.IdChat = @IdChat;

    SELECT
        M.IdMensaje,
        M.IdChat,
        ISNULL(M.Remitente, 'Bot') AS Remitente,
        ISNULL(M.Mensaje, '') AS Mensaje,
        M.FechaHora
    FROM dbo.MensajesChat M
    WHERE M.IdChat = @IdChat
    ORDER BY M.FechaHora, M.IdMensaje;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ObtenerCotizacionesAdmin
(
    @Pagina INT = 1,
    @TamanoPagina INT = 20,
    @Estado VARCHAR(30) = NULL,
    @Busqueda VARCHAR(100) = NULL,
    @SoloGestionadas BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Pagina = CASE WHEN @Pagina < 1 THEN 1 ELSE @Pagina END;
    SET @TamanoPagina =
        CASE
            WHEN @TamanoPagina < 1 THEN 20
            WHEN @TamanoPagina > 100 THEN 100
            ELSE @TamanoPagina
        END;
    SET @Estado = NULLIF(LTRIM(RTRIM(@Estado)), '');
    SET @Busqueda = NULLIF(LTRIM(RTRIM(@Busqueda)), '');
    SET @SoloGestionadas = ISNULL(@SoloGestionadas, 0);

    DECLARE @PatronBusqueda VARCHAR(306) = NULL;
    IF @Busqueda IS NOT NULL
    BEGIN
        SET @PatronBusqueda =
            '%' +
            REPLACE(
                REPLACE(
                    REPLACE(@Busqueda, '\', '\\'),
                    '%',
                    '\%'),
                '_',
                '\_') +
            '%';
    END;

    SELECT
        C.IdCotizacion,
        C.FechaCotizacion
    INTO #CotizacionesFiltradas
    FROM dbo.Cotizaciones C
    INNER JOIN dbo.Clientes CL
        ON CL.IdCliente = C.IdCliente
    WHERE (@Estado IS NULL OR C.Estado = @Estado)
      AND (@SoloGestionadas = 0 OR ISNULL(C.Estado, 'Pendiente') <> 'Pendiente')
      AND
      (
          @PatronBusqueda IS NULL
          OR C.NumeroSeguimiento LIKE @PatronBusqueda ESCAPE '\'
          OR C.Descripcion LIKE @PatronBusqueda ESCAPE '\'
          OR C.Preferencias LIKE @PatronBusqueda ESCAPE '\'
          OR C.Respuesta LIKE @PatronBusqueda ESCAPE '\'
          OR CL.Nombre LIKE @PatronBusqueda ESCAPE '\'
          OR CL.Apellido LIKE @PatronBusqueda ESCAPE '\'
          OR CL.Correo LIKE @PatronBusqueda ESCAPE '\'
          OR EXISTS
          (
              SELECT 1
              FROM dbo.SolicitudCotizacionProductos S
              INNER JOIN dbo.Productos P
                  ON P.IdProducto = S.IdProducto
              WHERE S.IdCotizacion = C.IdCotizacion
                AND P.Nombre LIKE @PatronBusqueda ESCAPE '\'
          )
          OR EXISTS
          (
              SELECT 1
              FROM dbo.DetalleCotizacion D
              INNER JOIN dbo.Productos P
                  ON P.IdProducto = D.IdProducto
              WHERE D.IdCotizacion = C.IdCotizacion
                AND P.Nombre LIKE @PatronBusqueda ESCAPE '\'
          )
      );

    CREATE UNIQUE CLUSTERED INDEX IX_CotizacionesFiltradas_Id
        ON #CotizacionesFiltradas (IdCotizacion);

    SELECT F.IdCotizacion
    INTO #CotizacionesPagina
    FROM #CotizacionesFiltradas F
    ORDER BY F.FechaCotizacion DESC, F.IdCotizacion DESC
    OFFSET (@Pagina - 1) * @TamanoPagina ROWS
    FETCH NEXT @TamanoPagina ROWS ONLY;

    CREATE UNIQUE CLUSTERED INDEX IX_CotizacionesPagina_Id
        ON #CotizacionesPagina (IdCotizacion);

    SELECT
        C.IdCotizacion,
        ISNULL(
            C.NumeroSeguimiento,
            CONCAT(
                'COT-',
                RIGHT(
                    REPLICATE('0', 10) +
                    CONVERT(VARCHAR(10), C.IdCotizacion),
                    10))) AS NumeroSeguimiento,
        C.IdCliente,
        CONCAT(CL.Nombre, ' ', CL.Apellido) AS Cliente,
        ISNULL(C.FechaCotizacion, GETDATE()) AS FechaSolicitud,
        ISNULL(C.Estado, 'Pendiente') AS Estado,
        C.Total,
        ISNULL(C.Descripcion, '') AS Descripcion,
        ISNULL(C.Preferencias, '') AS Preferencias,
        ISNULL(C.Respuesta, '') AS Respuesta,
        C.FechaRespuesta,
        P.IdPedido
    FROM #CotizacionesPagina CP
    INNER JOIN dbo.Cotizaciones C
        ON C.IdCotizacion = CP.IdCotizacion
    INNER JOIN dbo.Clientes CL
        ON CL.IdCliente = C.IdCliente
    LEFT JOIN dbo.Pedidos P
        ON P.IdCotizacion = C.IdCotizacion
    ORDER BY C.FechaCotizacion DESC, C.IdCotizacion DESC;

    SELECT
        D.IdCotizacion,
        D.IdProducto,
        P.Nombre,
        P.Imagen,
        D.Cantidad,
        D.PrecioUnitario,
        D.Subtotal
    FROM dbo.DetalleCotizacion D
    INNER JOIN #CotizacionesPagina CP
        ON CP.IdCotizacion = D.IdCotizacion
    INNER JOIN dbo.Productos P
        ON P.IdProducto = D.IdProducto
    ORDER BY D.IdDetalleCotizacion;

    SELECT
        S.IdCotizacion,
        S.IdProducto,
        P.Nombre,
        P.Imagen,
        S.Cantidad
    FROM dbo.SolicitudCotizacionProductos S
    INNER JOIN #CotizacionesPagina CP
        ON CP.IdCotizacion = S.IdCotizacion
    INNER JOIN dbo.Productos P
        ON P.IdProducto = S.IdProducto
    ORDER BY S.IdSolicitudCotizacionProducto;

    SELECT
        I.IdCotizacion,
        I.RutaArchivo,
        I.NombreOriginal,
        I.TipoContenido,
        I.TamanoBytes
    FROM dbo.CotizacionImagenes I
    INNER JOIN #CotizacionesPagina CP
        ON CP.IdCotizacion = I.IdCotizacion
    ORDER BY I.IdCotizacionImagen;

    SELECT
        H.IdCotizacion,
        H.EstadoAnterior,
        H.EstadoNuevo,
        H.FechaCambio
    FROM dbo.CotizacionEstadoHistorial H
    INNER JOIN #CotizacionesPagina CP
        ON CP.IdCotizacion = H.IdCotizacion
    ORDER BY
        H.IdCotizacion,
        H.FechaCambio,
        H.IdCotizacionEstadoHistorial;

    SELECT COUNT(*) AS TotalItems
    FROM #CotizacionesFiltradas;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ---------------------------------------------------------------------------
-- 5. Procedimientos del Asesor Inteligente.
-- ---------------------------------------------------------------------------

CREATE   PROCEDURE dbo.SP_ObtenerCuestionarioAsesor
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.IdPregunta,
        P.Codigo,
        P.Texto,
        P.Ayuda,
        P.Orden
    FROM dbo.AsesorPreguntas P
    WHERE P.Estado = 'Activo'
    ORDER BY P.Orden, P.IdPregunta;

    SELECT
        O.IdOpcion,
        O.IdPregunta,
        O.Codigo,
        O.Etiqueta,
        O.Descripcion,
        O.Orden
    FROM dbo.AsesorOpciones O
    INNER JOIN dbo.AsesorPreguntas P
        ON P.IdPregunta = O.IdPregunta
    WHERE O.Estado = 'Activo'
      AND P.Estado = 'Activo'
    ORDER BY O.IdPregunta, O.Orden, O.IdOpcion;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/* 4. Detalle -------------------------------------------------------------- */
CREATE   PROCEDURE dbo.SP_ObtenerFacturaDetalle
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
            WHEN V.EstadoPago = 'Pagada'          THEN 'pagada'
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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/* 3. Listado -------------------------------------------------------------- */
CREATE   PROCEDURE dbo.SP_ObtenerFacturasAdmin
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
                WHEN EstadoPago = 'Pagada'          THEN 'pagada'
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
               OR CAST(IdPedido AS VARCHAR(20)) LIKE @Filtro)
          AND (NULLIF(@Estado, '') IS NULL OR EstadoFactura = @Estado)
          AND (@Desde IS NULL OR CAST(FechaVenta AS DATE) >= @Desde)
          AND (@Hasta IS NULL OR CAST(FechaVenta AS DATE) <= @Hasta)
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
        SUM(CASE WHEN EstadoFactura <> 'pagada' THEN Total ELSE 0 END) OVER () AS MontoPorCobrar
    FROM Filtrada
    ORDER BY
        CASE EstadoFactura
            WHEN 'vencida' THEN 0 WHEN 'revision' THEN 1
            WHEN 'pendiente' THEN 2 ELSE 3 END,
        FechaVenta DESC
    OFFSET @Offset ROWS FETCH NEXT @TamanoPagina ROWS ONLY;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ObtenerInformacionEmpresa
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP (1)
        IdInformacion, NombreEmpresa, Descripcion, Correo, Telefono, WhatsApp,
        Direccion, Horario, Facebook, Instagram, TikTok, FechaActualizacion
    FROM InformacionEmpresa
    ORDER BY IdInformacion;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ObtenerInformacionUsuario
	@IdUsuario INT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT
		U.IdUsuario,
		U.Nombre,
		U.Apellido,
		U.Correo,
		U.Telefono,
		U.Estado,
		U.FechaRegistro,
		U.IdRol,
		R.NombreRol,

		C.IdCliente,
		C.Direccion,
		C.Estado AS EstadoCliente,
		C.FechaRegistro AS FechaRegistroCliente

	FROM Usuarios U
	INNER JOIN Roles R
		ON U.IdRol = R.IdRol
	LEFT JOIN Clientes C
		ON U.IdUsuario = C.IdUsuario

	WHERE U.IdUsuario = @IdUsuario;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ---------------------------------------------------------------------------
-- 3. Procedimientos.
-- ---------------------------------------------------------------------------

CREATE   PROCEDURE dbo.SP_ObtenerIntencionesBot
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        I.IdIntencion,
        I.Codigo,
        I.Respuesta,
        I.SugiereProductos,
        I.SugiereEscalamiento,
        I.Orden
    FROM dbo.BotIntenciones I
    WHERE I.Estado = 'Activo'
    ORDER BY I.Orden, I.IdIntencion;

    SELECT
        P.IdIntencion,
        P.PalabraClave
    FROM dbo.BotIntencionPalabras P
    INNER JOIN dbo.BotIntenciones I
        ON I.IdIntencion = P.IdIntencion
    WHERE I.Estado = 'Activo'
    ORDER BY P.IdIntencion, P.IdPalabra;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/* --------------------------------------------------------------------------
   2. Listado de inventario
   -------------------------------------------------------------------------- */
CREATE   PROCEDURE dbo.SP_ObtenerInventario
(
    @Busqueda      NVARCHAR(120) = NULL,
    @IdCategoria   INT           = NULL,
    @Estado        VARCHAR(20)   = NULL,  -- disponible | bajo | agotado
    @Pagina        INT           = 1,
    @TamanoPagina  INT           = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Offset INT = (@Pagina - 1) * @TamanoPagina;
    DECLARE @Filtro NVARCHAR(140) =
        CASE WHEN NULLIF(LTRIM(RTRIM(@Busqueda)), '') IS NULL
             THEN NULL
             ELSE '%' + LTRIM(RTRIM(@Busqueda)) + '%'
        END;

    ;WITH Base AS (
        SELECT
            P.IdProducto,
            P.Nombre,
            P.Estado                       AS EstadoProducto,
            P.Precio,
            P.Imagen,
            P.IdCategoria,
            C.NombreCategoria,
            ISNULL(I.CantidadDisponible, ISNULL(P.Stock, 0)) AS CantidadDisponible,
            ISNULL(I.CantidadMinima, 0)                      AS CantidadMinima,
            I.FechaActualizacion,
            (SELECT COUNT(1) FROM dbo.ProductoVariantes V
              WHERE V.IdProducto = P.IdProducto)             AS TotalVariantes
        FROM dbo.Productos P
        LEFT JOIN dbo.Inventario I ON I.IdProducto = P.IdProducto
        LEFT JOIN dbo.Categorias C ON C.IdCategoria = P.IdCategoria
    ),
    Clasificada AS (
        SELECT
            Base.*,
            CASE
                WHEN CantidadDisponible <= 0 THEN 'agotado'
                WHEN CantidadDisponible <= CantidadMinima THEN 'bajo'
                ELSE 'disponible'
            END AS EstadoExistencias
        FROM Base
    ),
    Filtrada AS (
        SELECT *
        FROM Clasificada
        WHERE (@Filtro IS NULL OR Nombre LIKE @Filtro)
          AND (@IdCategoria IS NULL OR IdCategoria = @IdCategoria)
          AND (NULLIF(@Estado, '') IS NULL OR EstadoExistencias = @Estado)
    )
    SELECT
        IdProducto,
        Nombre,
        EstadoProducto,
        Precio,
        Imagen,
        IdCategoria,
        NombreCategoria,
        CantidadDisponible,
        CantidadMinima,
        FechaActualizacion,
        TotalVariantes,
        EstadoExistencias,
        COUNT(1) OVER () AS TotalItems
    FROM Filtrada
    ORDER BY
        CASE EstadoExistencias WHEN 'agotado' THEN 0 WHEN 'bajo' THEN 1 ELSE 2 END,
        Nombre
    OFFSET @Offset ROWS FETCH NEXT @TamanoPagina ROWS ONLY;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



/* --------------------------------------------------------------------------
   3. Ficha de un producto del inventario
   -------------------------------------------------------------------------- */
CREATE   PROCEDURE dbo.SP_ObtenerInventarioDetalle
(
    @IdProducto INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.IdProducto,
        P.Nombre,
        P.Descripcion,
        P.Estado                        AS EstadoProducto,
        P.Precio,
        P.Imagen,
        P.Tamano,
        P.Material,
        P.Caracteristicas,
        P.IdCategoria,
        C.NombreCategoria,
        T.NombreTipo,
        ISNULL(I.CantidadDisponible, ISNULL(P.Stock, 0)) AS CantidadDisponible,
        ISNULL(I.CantidadMinima, 0)                      AS CantidadMinima,
        I.FechaActualizacion
    FROM dbo.Productos P
    LEFT JOIN dbo.Inventario I    ON I.IdProducto = P.IdProducto
    LEFT JOIN dbo.Categorias C    ON C.IdCategoria = P.IdCategoria
    LEFT JOIN dbo.TiposProducto T ON T.IdTipo = P.IdTipo
    WHERE P.IdProducto = @IdProducto;

    SELECT
        V.IdVariante,
        V.NombreVariante,
        V.Tamano,
        V.Material,
        V.Precio,
        V.Stock,
        V.Estado
    FROM dbo.ProductoVariantes V
    WHERE V.IdProducto = @IdProducto
    ORDER BY V.NombreVariante;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ObtenerMensajesChat
(
    @IdChat INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        M.IdMensaje,
        M.IdChat,
        ISNULL(M.Remitente, 'Bot') AS Remitente,
        ISNULL(M.Mensaje, '') AS Mensaje,
        M.FechaHora
    FROM dbo.MensajesChat M
    WHERE M.IdChat = @IdChat
    ORDER BY M.FechaHora, M.IdMensaje;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Se conserva el contrato anterior y solo se agregan las columnas de respuesta.
CREATE   PROCEDURE dbo.SP_ObtenerMensajesContacto
(
    @Estado VARCHAR(20) = NULL,
    @Pagina INT = 1,
    @TamanoPagina INT = 20
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PaginaValida INT = CASE WHEN ISNULL(@Pagina, 1) < 1 THEN 1 ELSE @Pagina END;
    DECLARE @TamanoValido INT = CASE WHEN ISNULL(@TamanoPagina, 20) < 1 THEN 20 ELSE @TamanoPagina END;
    DECLARE @Offset INT = (@PaginaValida - 1) * @TamanoValido;

    SELECT
        IdMensaje, Nombre, Correo, Telefono, Asunto, Mensaje, Estado, FechaEnvio,
        ISNULL(Respuesta, '') AS Respuesta,
        FechaRespuesta,
        COUNT(1) OVER() AS TotalItems
    FROM dbo.MensajesContacto
    WHERE (@Estado IS NULL OR Estado = @Estado)
    ORDER BY FechaEnvio DESC, IdMensaje DESC
    OFFSET @Offset ROWS FETCH NEXT @TamanoValido ROWS ONLY;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ObtenerMisCotizaciones
(
    @IdUsuario INT,
    @Pagina INT = 1,
    @TamanoPagina INT = 10,
    @Estado VARCHAR(30) = NULL,
    @Busqueda VARCHAR(100) = NULL,
    @SoloGestionadas BIT = 0
)
AS
BEGIN
    SET NOCOUNT ON;

    SET @Pagina = CASE WHEN @Pagina < 1 THEN 1 ELSE @Pagina END;
    SET @TamanoPagina =
        CASE
            WHEN @TamanoPagina < 1 THEN 10
            WHEN @TamanoPagina > 100 THEN 100
            ELSE @TamanoPagina
        END;
    SET @Estado = NULLIF(LTRIM(RTRIM(@Estado)), '');
    SET @Busqueda = NULLIF(LTRIM(RTRIM(@Busqueda)), '');
    SET @SoloGestionadas = ISNULL(@SoloGestionadas, 0);

    DECLARE @PatronBusqueda VARCHAR(306) = NULL;
    IF @Busqueda IS NOT NULL
    BEGIN
        SET @PatronBusqueda =
            '%' +
            REPLACE(
                REPLACE(
                    REPLACE(@Busqueda, '\', '\\'),
                    '%',
                    '\%'),
                '_',
                '\_') +
            '%';
    END;

    SELECT
        C.IdCotizacion,
        C.FechaCotizacion
    INTO #CotizacionesFiltradas
    FROM dbo.Cotizaciones C
    INNER JOIN dbo.Clientes CL
        ON CL.IdCliente = C.IdCliente
    WHERE CL.IdUsuario = @IdUsuario
      AND (@Estado IS NULL OR C.Estado = @Estado)
      AND (@SoloGestionadas = 0 OR ISNULL(C.Estado, 'Pendiente') <> 'Pendiente')
      AND
      (
          @PatronBusqueda IS NULL
          OR C.NumeroSeguimiento LIKE @PatronBusqueda ESCAPE '\'
          OR C.Descripcion LIKE @PatronBusqueda ESCAPE '\'
          OR C.Preferencias LIKE @PatronBusqueda ESCAPE '\'
          OR C.Respuesta LIKE @PatronBusqueda ESCAPE '\'
          OR EXISTS
          (
              SELECT 1
              FROM dbo.SolicitudCotizacionProductos S
              INNER JOIN dbo.Productos P
                  ON P.IdProducto = S.IdProducto
              WHERE S.IdCotizacion = C.IdCotizacion
                AND P.Nombre LIKE @PatronBusqueda ESCAPE '\'
          )
          OR EXISTS
          (
              SELECT 1
              FROM dbo.DetalleCotizacion D
              INNER JOIN dbo.Productos P
                  ON P.IdProducto = D.IdProducto
              WHERE D.IdCotizacion = C.IdCotizacion
                AND P.Nombre LIKE @PatronBusqueda ESCAPE '\'
          )
      );

    CREATE UNIQUE CLUSTERED INDEX IX_CotizacionesFiltradas_Id
        ON #CotizacionesFiltradas (IdCotizacion);

    SELECT F.IdCotizacion
    INTO #CotizacionesPagina
    FROM #CotizacionesFiltradas F
    ORDER BY F.FechaCotizacion DESC, F.IdCotizacion DESC
    OFFSET (@Pagina - 1) * @TamanoPagina ROWS
    FETCH NEXT @TamanoPagina ROWS ONLY;

    CREATE UNIQUE CLUSTERED INDEX IX_CotizacionesPagina_Id
        ON #CotizacionesPagina (IdCotizacion);

    SELECT
        C.IdCotizacion,
        ISNULL(
            C.NumeroSeguimiento,
            CONCAT(
                'COT-',
                RIGHT(
                    REPLICATE('0', 10) +
                    CONVERT(VARCHAR(10), C.IdCotizacion),
                    10))) AS NumeroSeguimiento,
        C.IdCliente,
        CONCAT(CL.Nombre, ' ', CL.Apellido) AS Cliente,
        ISNULL(C.FechaCotizacion, GETDATE()) AS FechaSolicitud,
        ISNULL(C.Estado, 'Pendiente') AS Estado,
        C.Total,
        ISNULL(C.Descripcion, '') AS Descripcion,
        ISNULL(C.Preferencias, '') AS Preferencias,
        ISNULL(C.Respuesta, '') AS Respuesta,
        C.FechaRespuesta,
        P.IdPedido
    FROM #CotizacionesPagina CP
    INNER JOIN dbo.Cotizaciones C
        ON C.IdCotizacion = CP.IdCotizacion
    INNER JOIN dbo.Clientes CL
        ON CL.IdCliente = C.IdCliente
    LEFT JOIN dbo.Pedidos P
        ON P.IdCotizacion = C.IdCotizacion
    ORDER BY C.FechaCotizacion DESC, C.IdCotizacion DESC;

    SELECT
        D.IdCotizacion,
        D.IdProducto,
        P.Nombre,
        P.Imagen,
        D.Cantidad,
        D.PrecioUnitario,
        D.Subtotal
    FROM dbo.DetalleCotizacion D
    INNER JOIN #CotizacionesPagina CP
        ON CP.IdCotizacion = D.IdCotizacion
    INNER JOIN dbo.Productos P
        ON P.IdProducto = D.IdProducto
    ORDER BY D.IdDetalleCotizacion;

    SELECT
        S.IdCotizacion,
        S.IdProducto,
        P.Nombre,
        P.Imagen,
        S.Cantidad
    FROM dbo.SolicitudCotizacionProductos S
    INNER JOIN #CotizacionesPagina CP
        ON CP.IdCotizacion = S.IdCotizacion
    INNER JOIN dbo.Productos P
        ON P.IdProducto = S.IdProducto
    ORDER BY S.IdSolicitudCotizacionProducto;

    SELECT
        I.IdCotizacion,
        I.RutaArchivo,
        I.NombreOriginal,
        I.TipoContenido,
        I.TamanoBytes
    FROM dbo.CotizacionImagenes I
    INNER JOIN #CotizacionesPagina CP
        ON CP.IdCotizacion = I.IdCotizacion
    ORDER BY I.IdCotizacionImagen;

    SELECT
        H.IdCotizacion,
        H.EstadoAnterior,
        H.EstadoNuevo,
        H.FechaCambio
    FROM dbo.CotizacionEstadoHistorial H
    INNER JOIN #CotizacionesPagina CP
        ON CP.IdCotizacion = H.IdCotizacion
    ORDER BY
        H.IdCotizacion,
        H.FechaCambio,
        H.IdCotizacionEstadoHistorial;

    SELECT COUNT(*) AS TotalItems
    FROM #CotizacionesFiltradas;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ---------------------------------------------------------------------------
-- 6. Detalle de pedido con tipo de producto y macetero por linea.
-- ---------------------------------------------------------------------------

CREATE   PROCEDURE dbo.SP_ObtenerMisPedidos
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
        (@FechaDesde IS NULL OR P.FechaPedido >= @FechaDesde)
        AND
        (
            @FechaHasta IS NULL
            OR P.FechaPedido < DATEADD(DAY, 1, @FechaHasta)
        )
    ORDER BY
        P.FechaPedido DESC,
        P.IdPedido DESC,
        DP.IdDetallePedido ASC;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Devuelve la pagina solicitada de notificaciones y, en un segundo
-- conjunto de resultados, los totales de la bandeja del usuario.
CREATE   PROCEDURE dbo.SP_ObtenerNotificacionesUsuario
(
    @IdUsuario INT,
    @SoloNoLeidas BIT = 0,
    @Pagina INT = 1,
    @TamanoPagina INT = 20
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PaginaValida INT = CASE WHEN ISNULL(@Pagina, 1) < 1 THEN 1 ELSE @Pagina END;
    DECLARE @TamanoValido INT = CASE WHEN ISNULL(@TamanoPagina, 20) < 1 THEN 20 ELSE @TamanoPagina END;
    DECLARE @Offset INT = (@PaginaValida - 1) * @TamanoValido;

    SELECT
        IdNotificacion,
        Tipo,
        Titulo,
        ISNULL(Mensaje, '') AS Mensaje,
        Enlace,
        Referencia,
        Leida,
        FechaEnvio,
        FechaLectura
    FROM dbo.Notificaciones
    WHERE IdUsuario = @IdUsuario
      AND (@SoloNoLeidas = 0 OR Leida = 0)
    ORDER BY FechaEnvio DESC, IdNotificacion DESC
    OFFSET @Offset ROWS FETCH NEXT @TamanoValido ROWS ONLY;

    SELECT
        COUNT(1) AS TotalItems,
        ISNULL(SUM(CASE WHEN Leida = 0 THEN 1 ELSE 0 END), 0) AS NoLeidas
    FROM dbo.Notificaciones
    WHERE IdUsuario = @IdUsuario
      AND (@SoloNoLeidas = 0 OR Leida = 0);
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Devuelve la conversacion activa del cliente y la crea si aun no existe.
CREATE   PROCEDURE dbo.SP_ObtenerOCrearChatCliente
(
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @IdCliente INT;
    DECLARE @IdChat INT;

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
            THROW 51001, 'USUARIO_NO_EXISTE', 1;
        END

        SELECT TOP (1)
            @IdCliente = IdCliente
        FROM dbo.Clientes
        WHERE IdUsuario = @IdUsuario
          AND ISNULL(Estado, 'Activo') = 'Activo'
        ORDER BY IdCliente DESC;

        IF @IdCliente IS NULL
        BEGIN
            INSERT INTO dbo.Clientes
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
                '',
                'Activo',
                GETDATE()
            FROM dbo.Usuarios
            WHERE IdUsuario = @IdUsuario;

            SET @IdCliente = CONVERT(INT, SCOPE_IDENTITY());
        END

        SELECT TOP (1)
            @IdChat = IdChat
        FROM dbo.Chats
        WHERE IdCliente = @IdCliente
          AND ISNULL(Estado, 'Abierto') <> 'Finalizado'
        ORDER BY IdChat DESC;

        IF @IdChat IS NULL
        BEGIN
            INSERT INTO dbo.Chats (IdCliente, IdUsuario, FechaInicio, Estado)
            VALUES (@IdCliente, NULL, GETDATE(), 'Abierto');

            SET @IdChat = CONVERT(INT, SCOPE_IDENTITY());
        END

        COMMIT TRANSACTION;

        SELECT
            1 AS Codigo,
            'CHAT_DISPONIBLE' AS Mensaje,
            @IdChat AS IdChat,
            @IdCliente AS IdCliente;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        SELECT
            0 AS Codigo,
            ERROR_MESSAGE() AS Mensaje,
            NULL AS IdChat,
            NULL AS IdCliente;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ObtenerPedidoAdminDetalle
(
    @IdPedido INT
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        P.IdPedido,
        P.FechaPedido,
        P.Estado,
        P.DireccionEntrega,
        P.Total,
        C.IdCliente,
        LTRIM(RTRIM(CONCAT(ISNULL(C.Nombre, ''), ' ', ISNULL(C.Apellido, '')))) AS NombreCliente,
        ISNULL(C.Correo, '') AS CorreoCliente,
        ISNULL(C.Telefono, '') AS TelefonoCliente,
        ISNULL(V.MetodoPago, '') AS MetodoPago,
        ISNULL(V.EstadoPago, '') AS EstadoPago
    FROM Pedidos P
    INNER JOIN Clientes C
        ON C.IdCliente = P.IdCliente
    OUTER APPLY
    (
        SELECT TOP (1) VE.MetodoPago, VE.EstadoPago
        FROM Ventas VE
        WHERE VE.IdPedido = P.IdPedido
        ORDER BY VE.IdVenta DESC
    ) V
    WHERE P.IdPedido = @IdPedido;

    SELECT
        DP.IdDetallePedido,
        DP.IdProducto,
        DP.IdVariante,
        COALESCE(PR.Nombre, CONCAT('Producto #', DP.IdProducto)) AS Nombre,
        ISNULL(DP.NombreVariante, '') AS NombreVariante,
        ISNULL(PR.Imagen, '') AS Imagen,
        DP.Cantidad,
        DP.PrecioUnitario,
        DP.Subtotal
    FROM DetallePedido DP
    LEFT JOIN Productos PR
        ON PR.IdProducto = DP.IdProducto
    WHERE DP.IdPedido = @IdPedido
    ORDER BY DP.IdDetallePedido;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ObtenerPedidosAdmin
(
    @Busqueda NVARCHAR(150) = NULL,
    @Estado VARCHAR(50) = NULL,
    @FechaDesde DATE = NULL,
    @FechaHasta DATE = NULL,
    @Pagina INT = 1,
    @TamanoPagina INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @BusquedaNormalizada NVARCHAR(150) = NULLIF(LTRIM(RTRIM(@Busqueda)), '');
    DECLARE @BusquedaPattern NVARCHAR(160) = NULL;
    DECLARE @PaginaValida INT = CASE WHEN ISNULL(@Pagina, 1) < 1 THEN 1 ELSE @Pagina END;
    DECLARE @TamanoPaginaValido INT = CASE WHEN ISNULL(@TamanoPagina, 10) < 1 THEN 10 ELSE @TamanoPagina END;
    DECLARE @Offset INT = (@PaginaValida - 1) * @TamanoPaginaValido;

    IF @BusquedaNormalizada IS NOT NULL
    BEGIN
        SET @BusquedaPattern =
            '%' +
            REPLACE(REPLACE(REPLACE(REPLACE(@BusquedaNormalizada, '\', '\\'), '%', '\%'), '_', '\_'), '[', '\[') +
            '%';
    END

    SELECT
        P.IdPedido,
        P.FechaPedido,
        P.Estado,
        P.DireccionEntrega,
        P.Total,
        C.IdCliente,
        LTRIM(RTRIM(CONCAT(ISNULL(C.Nombre, ''), ' ', ISNULL(C.Apellido, '')))) AS NombreCliente,
        ISNULL(C.Correo, '') AS CorreoCliente,
        ISNULL(V.MetodoPago, '') AS MetodoPago,
        COUNT(1) OVER() AS TotalItems
    FROM Pedidos P
    INNER JOIN Clientes C
        ON C.IdCliente = P.IdCliente
    OUTER APPLY
    (
        SELECT TOP (1) VE.MetodoPago
        FROM Ventas VE
        WHERE VE.IdPedido = P.IdPedido
        ORDER BY VE.IdVenta DESC
    ) V
    WHERE
        (
            @BusquedaPattern IS NULL
            OR CAST(P.IdPedido AS VARCHAR(20)) LIKE @BusquedaPattern ESCAPE '\'
            OR LTRIM(RTRIM(CONCAT(ISNULL(C.Nombre, ''), ' ', ISNULL(C.Apellido, '')))) COLLATE Latin1_General_CI_AI LIKE @BusquedaPattern ESCAPE '\'
            OR ISNULL(C.Correo, '') COLLATE Latin1_General_CI_AI LIKE @BusquedaPattern ESCAPE '\'
        )
        AND (@Estado IS NULL OR P.Estado = @Estado)
        AND (@FechaDesde IS NULL OR P.FechaPedido >= @FechaDesde)
        AND (@FechaHasta IS NULL OR P.FechaPedido < DATEADD(DAY, 1, @FechaHasta))
    ORDER BY
        P.FechaPedido DESC,
        P.IdPedido DESC
    OFFSET @Offset ROWS FETCH NEXT @TamanoPaginaValido ROWS ONLY;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ObtenerPreferenciasUsuario
(
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM PreferenciasUsuario WHERE IdUsuario = @IdUsuario)
    BEGIN
        INSERT INTO PreferenciasUsuario (IdUsuario) VALUES (@IdUsuario);
    END

    SELECT IdUsuario, NotificacionesActivas, NotificacionesCorreo, Tema, FechaActualizacion
    FROM PreferenciasUsuario
    WHERE IdUsuario = @IdUsuario;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Contadores de la bandeja de atencion mostrados en el panel del personal.
CREATE   PROCEDURE dbo.SP_ObtenerResumenChatsAdmin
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
    )
    SELECT
        ISNULL(SUM(CASE WHEN Estado <> 'Finalizado' THEN 1 ELSE 0 END), 0) AS Activas,
        ISNULL(SUM(CASE WHEN Estado = 'Escalado' THEN 1 ELSE 0 END), 0) AS Escaladas,
        ISNULL(SUM(CASE WHEN Estado = 'Finalizado' THEN 1 ELSE 0 END), 0) AS Finalizadas,
        ISNULL(SUM(CASE WHEN Estado <> 'Finalizado' AND MensajesSinLeer > 0 THEN 1 ELSE 0 END), 0) AS Pendientes
    FROM ConversacionesPendientes;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Resumen liviano usado por el indicador de notificaciones.
CREATE   PROCEDURE dbo.SP_ObtenerResumenNotificaciones
(
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @NoLeidas INT =
    (
        SELECT COUNT(1)
        FROM dbo.Notificaciones
        WHERE IdUsuario = @IdUsuario AND Leida = 0
    );

    DECLARE @IdNotificacion INT;
    DECLARE @Tipo VARCHAR(30);
    DECLARE @Titulo VARCHAR(150);
    DECLARE @Mensaje VARCHAR(500);
    DECLARE @Enlace VARCHAR(255);
    DECLARE @Referencia INT;
    DECLARE @FechaEnvio DATETIME;

    SELECT TOP (1)
        @IdNotificacion = IdNotificacion,
        @Tipo = Tipo,
        @Titulo = Titulo,
        @Mensaje = ISNULL(Mensaje, ''),
        @Enlace = Enlace,
        @Referencia = Referencia,
        @FechaEnvio = FechaEnvio
    FROM dbo.Notificaciones
    WHERE IdUsuario = @IdUsuario AND Leida = 0
    ORDER BY FechaEnvio DESC, IdNotificacion DESC;

    SELECT
        @NoLeidas AS NoLeidas,
        @IdNotificacion AS IdNotificacion,
        @Tipo AS Tipo,
        @Titulo AS Titulo,
        @Mensaje AS Mensaje,
        @Enlace AS Enlace,
        @Referencia AS Referencia,
        @FechaEnvio AS FechaEnvio;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[SP_ObtenerRoles]
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        IdRol,
        NombreRol
    FROM Roles
    ORDER BY IdRol;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================
-- Observacion menor Â· SP_ObtenerUsuarios no devolvia el nombre del rol
-- ======================================================

-- Se conserva el orden y el manejo de errores original; solo se agrega NombreRol.
CREATE   PROCEDURE dbo.SP_ObtenerUsuarios
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        SELECT
            U.IdUsuario,
            U.Nombre,
            U.Apellido,
            U.Correo,
            U.Telefono,
            U.IdRol,
            R.NombreRol
        FROM dbo.Usuarios U
        LEFT JOIN dbo.Roles R ON R.IdRol = U.IdRol
        ORDER BY U.Nombre, U.Apellido;

    END TRY
    BEGIN CATCH

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ObtenerVisualizacionesUsuario
(
    @IdUsuario INT,
    @IdVisualizacion INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        V.IdVisualizacion,
        V.Nombre,
        V.RutaImagenEspacio,
        V.AnchoLienzo,
        V.AltoLienzo,
        V.FechaCreacion,
        V.FechaActualizacion
    INTO #VisualizacionesUsuario
    FROM dbo.Visualizaciones V
    WHERE V.IdUsuario = @IdUsuario
      AND V.Estado = 'Activo'
      AND (@IdVisualizacion IS NULL OR V.IdVisualizacion = @IdVisualizacion);

    SELECT
        VU.IdVisualizacion,
        VU.Nombre,
        VU.RutaImagenEspacio,
        VU.AnchoLienzo,
        VU.AltoLienzo,
        VU.FechaCreacion,
        VU.FechaActualizacion,
        (
            SELECT COUNT(*)
            FROM dbo.VisualizacionProductos VP
            WHERE VP.IdVisualizacion = VU.IdVisualizacion
        ) AS TotalProductos
    FROM #VisualizacionesUsuario VU
    ORDER BY VU.FechaActualizacion DESC, VU.IdVisualizacion DESC;

    SELECT
        VP.IdVisualizacionProducto,
        VP.IdVisualizacion,
        VP.IdProducto,
        VP.IdVariante,
        COALESCE(PR.Nombre, CONCAT('Producto #', VP.IdProducto)) AS Nombre,
        ISNULL(PV.Imagen, PR.Imagen) AS Imagen,
        COALESCE(PV.Precio, PR.Precio, 0) AS Precio,
        COALESCE(NULLIF(PV.Tamano, ''), PR.Tamano, '') AS Tamano,
        COALESCE(NULLIF(PV.Material, ''), PR.Material, '') AS Material,
        ISNULL(CC.Clasificacion, 'Otro') AS Clasificacion,
        VP.Cantidad,
        VP.Color,
        VP.Macetero,
        VP.PosicionX,
        VP.PosicionY,
        VP.Ancho,
        VP.Alto,
        VP.Rotacion,
        VP.Orden
    FROM dbo.VisualizacionProductos VP
    INNER JOIN #VisualizacionesUsuario VU
        ON VU.IdVisualizacion = VP.IdVisualizacion
    LEFT JOIN dbo.Productos PR
        ON PR.IdProducto = VP.IdProducto
    LEFT JOIN dbo.ProductoVariantes PV
        ON PV.IdVariante = VP.IdVariante
       AND PV.IdProducto = VP.IdProducto
    LEFT JOIN dbo.CategoriaClasificacion CC
        ON CC.IdCategoria = PR.IdCategoria
    ORDER BY VP.IdVisualizacion, VP.Orden, VP.IdVisualizacionProducto;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_PrepararRecompraPedido
(
    @IdUsuario INT,
    @IdPedido INT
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

    IF NOT EXISTS
    (
        SELECT 1
        FROM Pedidos P
        INNER JOIN Clientes C
            ON C.IdCliente = P.IdCliente
        WHERE P.IdPedido = @IdPedido
          AND C.IdUsuario = @IdUsuario
    )
    BEGIN
        SELECT
            0 AS Exitoso,
            'PEDIDO_NO_ENCONTRADO' AS Mensaje;

        RETURN;
    END

    SELECT
        DP.IdProducto,
        DP.IdVariante,
        COALESCE(P.Nombre, CONCAT('Producto #', DP.IdProducto)) AS Nombre,
        ISNULL(CONVERT(VARCHAR(MAX), P.Descripcion), '') AS Descripcion,
        COALESCE(V.Precio, P.Precio, DP.PrecioUnitario) AS Precio,
        ISNULL(V.Imagen, P.Imagen) AS Imagen,
        COALESCE(NULLIF(DP.NombreVariante, ''), V.NombreVariante, '') AS NombreVariante,
        COALESCE(NULLIF(DP.Tamano, ''), V.Tamano, P.Tamano, '') AS Tamano,
        COALESCE(NULLIF(DP.Material, ''), V.Material, P.Material, '') AS Material,
        ISNULL(DP.Color, '') AS Color,
        DP.Cantidad,
        CAST
        (
            CASE
                WHEN P.IdProducto IS NULL THEN 0
                WHEN ISNULL(P.Estado, 'Activo') <> 'Activo' THEN 0
                WHEN ISNULL(P.Stock, 0) < DP.Cantidad THEN 0
                WHEN DP.IdVariante IS NOT NULL AND V.IdVariante IS NULL THEN 0
                WHEN DP.IdVariante IS NOT NULL AND V.Estado <> 'Activo' THEN 0
                WHEN DP.IdVariante IS NOT NULL AND V.Stock < DP.Cantidad THEN 0
                ELSE 1
            END
            AS BIT
        ) AS Disponible,
        CASE
            WHEN P.IdProducto IS NULL THEN 'El producto ya no existe.'
            WHEN ISNULL(P.Estado, 'Activo') <> 'Activo' THEN 'El producto no esta activo.'
            WHEN ISNULL(P.Stock, 0) < DP.Cantidad THEN 'No hay stock suficiente.'
            WHEN DP.IdVariante IS NOT NULL AND V.IdVariante IS NULL THEN 'La variante ya no existe.'
            WHEN DP.IdVariante IS NOT NULL AND V.Estado <> 'Activo' THEN 'La variante no esta activa.'
            WHEN DP.IdVariante IS NOT NULL AND V.Stock < DP.Cantidad THEN 'No hay stock suficiente para la variante.'
            ELSE ''
        END AS MotivoNoDisponible
    FROM DetallePedido DP
    LEFT JOIN Productos P
        ON P.IdProducto = DP.IdProducto
    LEFT JOIN ProductoVariantes V
        ON V.IdVariante = DP.IdVariante
       AND V.IdProducto = DP.IdProducto
    WHERE DP.IdPedido = @IdPedido
    ORDER BY DP.IdDetallePedido;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================
-- B-04 Â· El intento de acceso denegado debe quedar registrado
-- ======================================================

-- Registra en bitacora un acceso rechazado por las guardas de la aplicacion web.
CREATE   PROCEDURE dbo.SP_RegistrarAccesoDenegado
(
    @IdUsuario INT,
    @Ruta VARCHAR(255),
    @IpAddress VARCHAR(50) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        INSERT INTO dbo.Bitacora (IdUsuario, TablaAfectada, Operacion, Descripcion, FechaHora, IpUsuario)
        VALUES
        (
            @IdUsuario,
            'Seguridad',
            'DENIED',
            CONCAT('Acceso denegado a la ruta protegida ', @Ruta, '.'),
            GETDATE(),
            @IpAddress
        );

        SELECT 1 AS Codigo, 'ACCESO_REGISTRADO' AS Mensaje;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje;
    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Alta de cliente: crea la cuenta y su ficha en una sola transaccion, de modo
-- que la direccion queda asociada desde el primer momento.
CREATE   PROCEDURE dbo.SP_RegistrarCliente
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

        DECLARE @ContrasenaHash VARCHAR(64) =
            CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', @Contrasena), 2);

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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================
-- 3. Registro del comprobante de pago
-- ======================================================

CREATE   PROCEDURE dbo.SP_RegistrarComprobantePago
(
    @IdPedido INT,
    @IdUsuario INT,
    @Referencia VARCHAR(100),
    @ComprobanteArchivo VARCHAR(255) = NULL
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        DECLARE @IdVenta INT;
        DECLARE @Monto DECIMAL(18, 2);
        DECLARE @MetodoPago VARCHAR(50);

        SELECT TOP (1)
            @IdVenta = V.IdVenta,
            @Monto = V.Total,
            @MetodoPago = V.MetodoPago
        FROM dbo.Ventas V
        INNER JOIN dbo.Pedidos P ON P.IdPedido = V.IdPedido
        INNER JOIN dbo.Clientes C ON C.IdCliente = P.IdCliente
        WHERE V.IdPedido = @IdPedido
          AND C.IdUsuario = @IdUsuario
        ORDER BY V.IdVenta DESC;

        IF @IdVenta IS NULL
        BEGIN
            SELECT 0 AS Codigo, 'VENTA_NO_ENCONTRADA' AS Mensaje;
            RETURN;
        END

        -- SINPE Movil se liquida por transferencia, asi que el comprobante es
        -- obligatorio. La regla vive aqui para que ningun cliente pueda saltarsela.
        IF @MetodoPago = 'SINPE Movil' AND NULLIF(LTRIM(RTRIM(@ComprobanteArchivo)), '') IS NULL
        BEGIN
            SELECT 0 AS Codigo, 'COMPROBANTE_REQUERIDO' AS Mensaje;
            RETURN;
        END

        BEGIN TRANSACTION;

        IF EXISTS (SELECT 1 FROM dbo.Pagos WHERE IdVenta = @IdVenta)
        BEGIN
            UPDATE dbo.Pagos
            SET Referencia = @Referencia,
                ComprobanteArchivo = @ComprobanteArchivo,
                FechaPago = GETDATE(),
                IdUsuarioRegistro = @IdUsuario
            WHERE IdVenta = @IdVenta;
        END
        ELSE
        BEGIN
            INSERT INTO dbo.Pagos
                (IdVenta, Monto, FechaPago, MetodoPago, Referencia, ComprobanteArchivo, IdUsuarioRegistro)
            VALUES
                (@IdVenta, @Monto, GETDATE(), @MetodoPago, @Referencia, @ComprobanteArchivo, @IdUsuario);
        END

        -- El comprobante queda a la espera de que el personal lo verifique.
        UPDATE dbo.Ventas
        SET EstadoPago = 'En verificacion'
        WHERE IdVenta = @IdVenta;

        INSERT INTO dbo.Bitacora (IdUsuario, TablaAfectada, Operacion, Descripcion, FechaHora)
        VALUES (@IdUsuario, 'Pagos', 'INSERT',
                CONCAT('Comprobante de pago registrado para el pedido #', @IdPedido, '.'), GETDATE());

        COMMIT TRANSACTION;

        SELECT 1 AS Codigo, 'COMPROBANTE_REGISTRADO' AS Mensaje;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_RegistrarMensajeChat
(
    @IdChat INT,
    @Remitente VARCHAR(100),
    @Mensaje NVARCHAR(1000)
)
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.Chats WHERE IdChat = @IdChat)
    BEGIN
        SELECT
            0 AS Codigo,
            'CHAT_NO_EXISTE' AS Mensaje,
            NULL AS IdMensaje;

        RETURN;
    END

    INSERT INTO dbo.MensajesChat (IdChat, Remitente, Mensaje, FechaHora)
    VALUES (@IdChat, @Remitente, @Mensaje, GETDATE());

    SELECT
        1 AS Codigo,
        'MENSAJE_REGISTRADO' AS Mensaje,
        CONVERT(INT, SCOPE_IDENTITY()) AS IdMensaje;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_RegistrarMensajeContacto
(
    @Nombre VARCHAR(150),
    @Correo VARCHAR(150),
    @Telefono VARCHAR(50),
    @Asunto VARCHAR(150),
    @Mensaje VARCHAR(2000),
    @IdUsuario INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        INSERT INTO MensajesContacto (Nombre, Correo, Telefono, Asunto, Mensaje, IdUsuario)
        VALUES (@Nombre, @Correo, @Telefono, @Asunto, @Mensaje, @IdUsuario);

        SELECT 1 AS Codigo, 'MENSAJE_REGISTRADO' AS Mensaje, CONVERT(INT, SCOPE_IDENTITY()) AS IdMensaje;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje, CAST(NULL AS INT) AS IdMensaje;
    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- ======================================================
-- PROCEDIMIENTOS ALMACENADOS
-- ======================================================

-- Registra una notificacion para un usuario.
CREATE   PROCEDURE dbo.SP_RegistrarNotificacion
(
    @IdUsuario INT,
    @Tipo VARCHAR(30),
    @Titulo VARCHAR(150),
    @Mensaje VARCHAR(500),
    @Enlace VARCHAR(255) = NULL,
    @Referencia INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.Usuarios WHERE IdUsuario = @IdUsuario)
        BEGIN
            SELECT 0 AS Codigo, 'USUARIO_NO_EXISTE' AS Mensaje, CAST(NULL AS INT) AS IdNotificacion;
            RETURN;
        END

        INSERT INTO dbo.Notificaciones
            (IdUsuario, Tipo, Titulo, Mensaje, Enlace, Referencia, Leida, FechaEnvio)
        VALUES
            (@IdUsuario, @Tipo, @Titulo, @Mensaje, @Enlace, @Referencia, 0, GETDATE());

        SELECT
            1 AS Codigo,
            'NOTIFICACION_REGISTRADA' AS Mensaje,
            CONVERT(INT, SCOPE_IDENTITY()) AS IdNotificacion;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje, CAST(NULL AS INT) AS IdNotificacion;
    END CATCH
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_RegistrarPedido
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
            @Total AS Total;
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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ReporteComparativoPeriodos
(
    @PeriodoADesde DATE,
    @PeriodoAHasta DATE,
    @PeriodoBDesde DATE,
    @PeriodoBHasta DATE
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @LimiteA DATETIME = DATEADD(DAY, 1, @PeriodoAHasta);
    DECLARE @LimiteB DATETIME = DATEADD(DAY, 1, @PeriodoBHasta);

    ;WITH Totales AS
    (
        SELECT
            'A' AS Periodo,
            ISNULL(SUM(P.Total), 0) AS Ingresos,
            COUNT(1) AS Pedidos
        FROM Pedidos P
        WHERE P.Estado <> 'Cancelado'
            AND P.FechaPedido >= @PeriodoADesde
            AND P.FechaPedido < @LimiteA
        UNION ALL
        SELECT
            'B' AS Periodo,
            ISNULL(SUM(P.Total), 0) AS Ingresos,
            COUNT(1) AS Pedidos
        FROM Pedidos P
        WHERE P.Estado <> 'Cancelado'
            AND P.FechaPedido >= @PeriodoBDesde
            AND P.FechaPedido < @LimiteB
    )
    SELECT
        Periodo,
        Ingresos,
        Pedidos,
        CASE WHEN Pedidos > 0 THEN Ingresos / Pedidos ELSE 0 END AS TicketPromedio
    FROM Totales
    ORDER BY Periodo;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ReporteProductosMasVendidos
(
    @FechaDesde DATE,
    @FechaHasta DATE,
    @Top INT = 10
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Limite DATETIME = DATEADD(DAY, 1, @FechaHasta);

    SELECT TOP (@Top)
        PR.IdProducto,
        PR.Nombre AS Producto,
        ISNULL(CAT.NombreCategoria, 'Sin categoria') AS Categoria,
        SUM(DP.Cantidad) AS UnidadesVendidas,
        SUM(DP.Subtotal) AS Ingresos
    FROM Pedidos P
    INNER JOIN DetallePedido DP ON DP.IdPedido = P.IdPedido
    INNER JOIN Productos PR ON PR.IdProducto = DP.IdProducto
    LEFT JOIN Categorias CAT ON CAT.IdCategoria = PR.IdCategoria
    WHERE P.Estado <> 'Cancelado'
        AND P.FechaPedido >= @FechaDesde
        AND P.FechaPedido < @Limite
    GROUP BY PR.IdProducto, PR.Nombre, CAT.NombreCategoria
    ORDER BY SUM(DP.Cantidad) DESC;
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE SP_ReporteVentasPorPeriodo
(
    @FechaDesde DATE,
    @FechaHasta DATE,
    @IdCategoria INT = NULL
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Limite DATETIME = DATEADD(DAY, 1, @FechaHasta);

    SELECT
        CAST(P.FechaPedido AS DATE) AS Fecha,
        PR.Nombre AS Producto,
        ISNULL(CAT.NombreCategoria, 'Sin categoria') AS Categoria,
        SUM(DP.Cantidad) AS Unidades,
        COUNT(DISTINCT P.IdPedido) AS Pedidos,
        SUM(DP.Subtotal) AS Ingresos
    FROM Pedidos P
    INNER JOIN DetallePedido DP ON DP.IdPedido = P.IdPedido
    INNER JOIN Productos PR ON PR.IdProducto = DP.IdProducto
    LEFT JOIN Categorias CAT ON CAT.IdCategoria = PR.IdCategoria
    WHERE P.Estado <> 'Cancelado'
        AND P.FechaPedido >= @FechaDesde
        AND P.FechaPedido < @Limite
        AND (@IdCategoria IS NULL OR PR.IdCategoria = @IdCategoria)
    GROUP BY CAST(P.FechaPedido AS DATE), PR.Nombre, CAT.NombreCategoria
    ORDER BY CAST(P.FechaPedido AS DATE), PR.Nombre;

    SELECT
        ISNULL(SUM(DP.Subtotal), 0) AS IngresosTotales,
        ISNULL(COUNT(DISTINCT P.IdPedido), 0) AS PedidosTotales,
        ISNULL(SUM(DP.Cantidad), 0) AS UnidadesTotales
    FROM Pedidos P
    INNER JOIN DetallePedido DP ON DP.IdPedido = P.IdPedido
    INNER JOIN Productos PR ON PR.IdProducto = DP.IdProducto
    WHERE P.Estado <> 'Cancelado'
        AND P.FechaPedido >= @FechaDesde
        AND P.FechaPedido < @Limite
        AND (@IdCategoria IS NULL OR PR.IdCategoria = @IdCategoria);

    SELECT
        CAST(P.FechaPedido AS DATE) AS Fecha,
        SUM(DP.Subtotal) AS Ingresos,
        COUNT(DISTINCT P.IdPedido) AS Pedidos
    FROM Pedidos P
    INNER JOIN DetallePedido DP ON DP.IdPedido = P.IdPedido
    INNER JOIN Productos PR ON PR.IdProducto = DP.IdProducto
    WHERE P.Estado <> 'Cancelado'
        AND P.FechaPedido >= @FechaDesde
        AND P.FechaPedido < @Limite
        AND (@IdCategoria IS NULL OR PR.IdCategoria = @IdCategoria)
    GROUP BY CAST(P.FechaPedido AS DATE)
    ORDER BY CAST(P.FechaPedido AS DATE);
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ResolverCotizacionVendedor
(
    @IdCotizacion INT,
    @Aprobar BIT
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Estado VARCHAR(30);
        DECLARE @NuevoEstado VARCHAR(30);
        DECLARE @Total DECIMAL(18,2);

        SELECT
            @Estado = C.Estado,
            @Total = C.Total
        FROM dbo.Cotizaciones C WITH (UPDLOCK, HOLDLOCK)
        WHERE C.IdCotizacion = @IdCotizacion;

        IF @Estado IS NULL
        BEGIN
            THROW 50021, 'COTIZACION_NO_EXISTE', 1;
        END;

        IF @Estado <> 'Aceptada'
        BEGIN
            THROW 50022, 'COTIZACION_REQUIERE_ACEPTACION', 1;
        END;

        IF @Aprobar = 1
           AND NOT EXISTS
           (
               SELECT 1
               FROM dbo.DetalleCotizacion
               WHERE IdCotizacion = @IdCotizacion
           )
        BEGIN
            THROW 50023, 'COTIZACION_SIN_PRODUCTOS', 1;
        END;

        SET @NuevoEstado =
            CASE WHEN @Aprobar = 1 THEN 'Aprobada' ELSE 'Rechazada' END;

        UPDATE dbo.Cotizaciones
        SET Estado = @NuevoEstado
        WHERE IdCotizacion = @IdCotizacion;

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            CASE
                WHEN @Aprobar = 1
                    THEN 'Cotizacion aprobada por ventas.'
                ELSE 'Cotizacion rechazada por ventas.'
            END AS Mensaje,
            @IdCotizacion AS IdCotizacion,
            @NuevoEstado AS Estado,
            @Total AS Total,
            CAST(NULL AS INT) AS IdPedido;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje,
            CAST(NULL AS INT) AS IdCotizacion,
            '' AS Estado,
            CAST(0 AS DECIMAL(18,2)) AS Total,
            CAST(NULL AS INT) AS IdPedido;
    END CATCH;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ResponderCotizacion
(
    @IdCotizacion INT,
    @Respuesta VARCHAR(1000),
    @Productos dbo.TVP_CotizacionProducto READONLY
)
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        DECLARE @Estado VARCHAR(30);
        DECLARE @Total DECIMAL(18,2);

        SELECT @Estado = C.Estado
        FROM dbo.Cotizaciones C WITH (UPDLOCK, HOLDLOCK)
        WHERE C.IdCotizacion = @IdCotizacion;

        IF @Estado IS NULL
        BEGIN
            THROW 50001, 'COTIZACION_NO_EXISTE', 1;
        END;

        IF @Estado NOT IN ('Pendiente', 'Respondida')
        BEGIN
            THROW 50002, 'COTIZACION_ESTADO_INVALIDO', 1;
        END;

        IF NULLIF(LTRIM(RTRIM(@Respuesta)), '') IS NULL
        BEGIN
            THROW 50003, 'RESPUESTA_REQUERIDA', 1;
        END;

        IF NOT EXISTS (SELECT 1 FROM @Productos)
        BEGIN
            THROW 50004, 'PRODUCTOS_REQUERIDOS', 1;
        END;

        IF EXISTS
        (
            SELECT 1
            FROM @Productos Q
            LEFT JOIN dbo.Productos P
                ON P.IdProducto = Q.IdProducto
               AND P.Estado = 'Activo'
            WHERE P.IdProducto IS NULL
               OR Q.Cantidad <= 0
               OR Q.PrecioUnitario <= 0
        )
        BEGIN
            THROW 50005, 'PRODUCTO_NO_DISPONIBLE', 1;
        END;

        SELECT
            @Total = SUM(
                CONVERT(DECIMAL(18,2), Q.Cantidad * Q.PrecioUnitario))
        FROM @Productos Q;

        DELETE FROM dbo.DetalleCotizacion
        WHERE IdCotizacion = @IdCotizacion;

        INSERT dbo.DetalleCotizacion
        (
            IdCotizacion,
            IdProducto,
            Cantidad,
            PrecioUnitario,
            Subtotal
        )
        SELECT
            @IdCotizacion,
            Q.IdProducto,
            Q.Cantidad,
            Q.PrecioUnitario,
            CONVERT(DECIMAL(18,2), Q.Cantidad * Q.PrecioUnitario)
        FROM @Productos Q;

        UPDATE dbo.Cotizaciones
        SET
            Respuesta = LTRIM(RTRIM(@Respuesta)),
            FechaRespuesta = GETDATE(),
            Estado = 'Respondida',
            Total = @Total
        WHERE IdCotizacion = @IdCotizacion;

        COMMIT TRANSACTION;

        SELECT
            1 AS Exitoso,
            'Cotizacion respondida correctamente.' AS Mensaje,
            @IdCotizacion AS IdCotizacion,
            'Respondida' AS Estado,
            @Total AS Total,
            CAST(NULL AS INT) AS IdPedido;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;

        SELECT
            0 AS Exitoso,
            ERROR_MESSAGE() AS Mensaje,
            CAST(NULL AS INT) AS IdCotizacion,
            '' AS Estado,
            CAST(0 AS DECIMAL(18,2)) AS Total,
            CAST(NULL AS INT) AS IdPedido;
    END CATCH;
END;
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- Registra la respuesta del personal y marca la consulta como atendida.
CREATE   PROCEDURE dbo.SP_ResponderMensajeContacto
(
    @IdMensaje INT,
    @Respuesta VARCHAR(2000),
    @IdUsuario INT
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS (SELECT 1 FROM dbo.MensajesContacto WHERE IdMensaje = @IdMensaje)
        BEGIN
            SELECT 0 AS Codigo, 'MENSAJE_NO_EXISTE' AS Mensaje,
                   CAST(NULL AS VARCHAR(150)) AS Correo,
                   CAST(NULL AS VARCHAR(150)) AS Nombre,
                   CAST(NULL AS VARCHAR(150)) AS Asunto;
            RETURN;
        END

        UPDATE dbo.MensajesContacto
        SET Respuesta = @Respuesta,
            FechaRespuesta = GETDATE(),
            IdUsuarioRespuesta = @IdUsuario,
            Estado = 'Respondido'
        WHERE IdMensaje = @IdMensaje;

        INSERT INTO dbo.Bitacora (IdUsuario, TablaAfectada, Operacion, Descripcion, FechaHora)
        VALUES
        (
            @IdUsuario,
            'MensajesContacto',
            'UPDATE',
            CONCAT('Consulta #', @IdMensaje, ' respondida.'),
            GETDATE()
        );

        SELECT
            1 AS Codigo,
            'CONSULTA_RESPONDIDA' AS Mensaje,
            M.Correo,
            M.Nombre,
            M.Asunto
        FROM dbo.MensajesContacto M
        WHERE M.IdMensaje = @IdMensaje;
    END TRY
    BEGIN CATCH
        SELECT 0 AS Codigo, ERROR_MESSAGE() AS Mensaje,
               CAST(NULL AS VARCHAR(150)) AS Correo,
               CAST(NULL AS VARCHAR(150)) AS Nombre,
               CAST(NULL AS VARCHAR(150)) AS Asunto;
    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE PROCEDURE [dbo].[SP_RestablecerContrasena]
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

        DECLARE @ContrasenaHash VARCHAR(64);

        SET @ContrasenaHash =
            CONVERT(VARCHAR(64),
                    HASHBYTES('SHA2_256', @NuevaContrasena),
                    2);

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

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


CREATE   PROCEDURE [dbo].[SP_ValidarCorreoRecuperacion]
(
    @Correo VARCHAR(150)
)
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY

        IF EXISTS
        (
            SELECT 1
            FROM Usuarios
            WHERE Correo = @Correo
        )
        BEGIN

            SELECT
                1 AS Codigo,
                'Correo encontrado.' AS Mensaje,
                IdUsuario
            FROM Usuarios
            WHERE Correo = @Correo;

        END
        ELSE
        BEGIN

            SELECT
                0 AS Codigo,
                'No existe una cuenta asociada a ese correo.' AS Mensaje;

        END

    END TRY
    BEGIN CATCH

        SELECT
            -1 AS Codigo,
            ERROR_MESSAGE() AS Mensaje;

    END CATCH
END
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   PROCEDURE dbo.SP_ValidarStockCarrito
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

-- ============================================================================
-- Triggers
-- ============================================================================

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   TRIGGER [dbo].[TR_Cotizaciones_RegistrarCambioEstado]
ON [dbo].[Cotizaciones]
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FechaCambio DATETIME2(0) = SYSDATETIME();

    INSERT dbo.CotizacionEstadoHistorial
    (
        IdCotizacion,
        EstadoAnterior,
        EstadoNuevo,
        FechaCambio
    )
    SELECT
        I.IdCotizacion,
        D.Estado,
        ISNULL(I.Estado, 'Pendiente'),
        @FechaCambio
    FROM inserted I
    LEFT JOIN deleted D
        ON D.IdCotizacion = I.IdCotizacion
    WHERE D.IdCotizacion IS NULL
       OR ISNULL(D.Estado, '') <> ISNULL(I.Estado, '');

    INSERT dbo.CotizacionNotificaciones
    (
        IdCotizacion,
        EstadoAnterior,
        EstadoNuevo,
        FechaCambio
    )
    SELECT
        I.IdCotizacion,
        ISNULL(D.Estado, 'Pendiente'),
        ISNULL(I.Estado, 'Pendiente'),
        @FechaCambio
    FROM inserted I
    INNER JOIN deleted D
        ON D.IdCotizacion = I.IdCotizacion
    WHERE ISNULL(D.Estado, '') <> ISNULL(I.Estado, '');
END;
GO

ALTER TABLE [dbo].[Cotizaciones] ENABLE TRIGGER [TR_Cotizaciones_RegistrarCambioEstado]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



CREATE   TRIGGER [dbo].[TR_Productos_SincronizarInventarioStock]
ON [dbo].[Productos]
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(Stock)
    BEGIN
        RETURN;
    END;

    UPDATE I
    SET
        I.CantidadDisponible = ISNULL(N.Stock, 0),
        I.FechaActualizacion = GETDATE()
    FROM dbo.Inventario I
    INNER JOIN inserted N
        ON N.IdProducto = I.IdProducto
    WHERE I.CantidadDisponible <> ISNULL(N.Stock, 0);
END;
GO

ALTER TABLE [dbo].[Productos] ENABLE TRIGGER [TR_Productos_SincronizarInventarioStock]
GO

-- ============================================================================
-- Finalizacion
-- ============================================================================

PRINT N'Base de datos ConcreInnovaDB creada correctamente.';
GO
