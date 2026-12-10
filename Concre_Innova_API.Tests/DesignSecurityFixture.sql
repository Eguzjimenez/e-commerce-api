CREATE DATABASE SecurityDesign20261210A;
GO
USE SecurityDesign20261210A;
GO
CREATE TABLE dbo.Roles(IdRol INT PRIMARY KEY, NombreRol VARCHAR(50));
INSERT dbo.Roles VALUES(1,'Administrador'),(2,'Vendedor'),(3,'Cliente'),(4,'Inactivo');
CREATE TABLE dbo.Usuarios(IdUsuario INT PRIMARY KEY,Nombre VARCHAR(100),Apellido VARCHAR(100),Correo VARCHAR(150),ContrasenaHash VARCHAR(255),Telefono VARCHAR(20),IdRol INT,Estado VARCHAR(20));
CREATE TABLE dbo.Clientes(IdCliente INT PRIMARY KEY,IdUsuario INT,Nombre VARCHAR(100),Apellido VARCHAR(100),Correo VARCHAR(150),Estado VARCHAR(20));
CREATE TABLE dbo.Chats(IdChat INT PRIMARY KEY,IdCliente INT,IdUsuario INT NULL,Estado VARCHAR(30),FechaInicio DATETIME DEFAULT GETDATE(),FechaCierre DATETIME NULL);
CREATE TABLE dbo.MensajesChat(IdMensaje INT IDENTITY PRIMARY KEY,IdChat INT,Remitente VARCHAR(100),Mensaje NVARCHAR(1000),FechaHora DATETIME);
CREATE TABLE dbo.Notificaciones(IdNotificacion INT IDENTITY PRIMARY KEY,IdUsuario INT,Mensaje NVARCHAR(500),Leida BIT,FechaEnvio DATETIME);
INSERT dbo.Usuarios VALUES(1,'Admin','One','one@example.test','original-hash','88888888',1,'Activo'),(2,'Admin','Two','two@example.test','original-hash-2','88888888',1,'Activo'),(3,'Client','Three','three@example.test','client-hash','88888888',3,'Activo');
INSERT dbo.Clientes VALUES(1,3,'Client','Three','three@example.test','Activo');
INSERT dbo.Chats(IdChat,IdCliente,IdUsuario,Estado) VALUES(1,1,NULL,'Abierto'),(2,1,NULL,'Finalizado'),(3,1,1,'Escalado');
