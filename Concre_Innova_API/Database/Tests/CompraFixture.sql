-- Solo base aislada de pruebas, nunca ejecutar en Azure.
CREATE TABLE dbo.Usuarios(IdUsuario INT PRIMARY KEY,Nombre VARCHAR(100),Apellido VARCHAR(100),Correo VARCHAR(150),Telefono VARCHAR(20),Estado VARCHAR(20));
CREATE TABLE dbo.Clientes(IdCliente INT IDENTITY PRIMARY KEY,IdUsuario INT,Nombre VARCHAR(100),Apellido VARCHAR(100),Correo VARCHAR(150),Telefono VARCHAR(20),Direccion VARCHAR(255),Estado VARCHAR(20),FechaRegistro DATETIME);
CREATE TABLE dbo.Categorias(IdCategoria INT PRIMARY KEY,NombreCategoria VARCHAR(100));
CREATE TABLE dbo.CategoriaClasificacion(IdCategoria INT,Clasificacion VARCHAR(50));
CREATE TABLE dbo.TiposProducto(IdTipo INT PRIMARY KEY,NombreTipo VARCHAR(100));
CREATE TABLE dbo.Productos(IdProducto INT PRIMARY KEY,Nombre VARCHAR(100),Precio DECIMAL(10,2),Stock INT,Estado VARCHAR(20),Tamano VARCHAR(80),Material VARCHAR(80),Imagen VARCHAR(255),IdCategoria INT,IdTipo INT);
CREATE TABLE dbo.ProductoVariantes(IdVariante INT PRIMARY KEY,IdProducto INT,NombreVariante VARCHAR(100),Tamano VARCHAR(80),Material VARCHAR(80),Precio DECIMAL(10,2),Stock INT,Imagen VARCHAR(255),Estado VARCHAR(20));
CREATE TABLE dbo.Pedidos(IdPedido INT IDENTITY PRIMARY KEY,IdCliente INT,FechaPedido DATETIME,Estado VARCHAR(50),DireccionEntrega VARCHAR(255),Total DECIMAL(10,2));
CREATE TABLE dbo.DetallePedido(IdDetallePedido INT IDENTITY PRIMARY KEY,IdPedido INT,IdProducto INT,IdVariante INT,NombreVariante VARCHAR(100),Tamano VARCHAR(80),Material VARCHAR(80),Color VARCHAR(50),Cantidad INT,PrecioUnitario DECIMAL(10,2),Subtotal DECIMAL(10,2));
CREATE TABLE dbo.Ventas(IdVenta INT IDENTITY PRIMARY KEY,IdPedido INT,FechaVenta DATETIME,FechaVencimiento DATETIME,MetodoPago VARCHAR(50),EstadoPago VARCHAR(30),Total DECIMAL(10,2),Observaciones VARCHAR(400));
CREATE TABLE dbo.Pagos(IdPago INT IDENTITY PRIMARY KEY,IdVenta INT,Monto DECIMAL(10,2),FechaPago DATETIME,MetodoPago VARCHAR(50),Referencia VARCHAR(120),ComprobanteArchivo VARCHAR(255));
CREATE TABLE dbo.Bitacora(IdUsuario INT,TablaAfectada VARCHAR(50),Operacion VARCHAR(50),Descripcion VARCHAR(MAX),FechaHora DATETIME);
GO
CREATE TYPE dbo.TVP_PedidoItem AS TABLE(IdProducto INT,IdVariante INT,NombreVariante VARCHAR(100),Tamano VARCHAR(80),Material VARCHAR(80),Color VARCHAR(50),Cantidad INT);
GO
