# Correcciones de permisos y privacidad — 10 de diciembre de 2026

Esta versión requiere aplicar `Concre_Innova_API/Database/Scripts/20261210_SeguridadDisenoRolesYPrivacidad.sql` antes del próximo despliegue. La migración es idempotente. No se ha aplicado en Azure en esta tarea.

- La gestión administrativa admite únicamente rol y estado de cuentas ajenas. No acepta nombre, correo, teléfono ni contraseña, ni permite al administrador inactivar o cambiar su propio rol. La persona debe registrar primero su cuenta; posteriormente un administrador puede asignarle un rol.
- La operación SQL vuelve a comprobar que el actor sigue siendo administrador activo dentro de una transacción y serializa cambios de roles para evitar desactivar administradores concurrentemente. Conserva credenciales y datos personales. Los mecanismos existentes de revocación invalidan sesiones al cambiar rol o estado.
- La consulta y edición del perfil completo quedan reservadas a su titular; la administración conserva el detalle mínimo de contacto y rol para operar.
- El navegador no puede insertar auditorías con actores o descripciones arbitrarios. Las operaciones se auditan desde sus controladores.
- El historial del bot no aparece al personal hasta que el cliente solicita soporte. `CompartidaConSoporte` conserva el consentimiento tras cerrar el chat. El relleno inicial incluye solamente chats escalados, asignados o con respuestas de soporte; no todos los finalizados. Listados, contadores, lectura y respuestas del personal respetan este alcance. No se admiten respuestas en chats finalizados.
- Las notificaciones de soporte contienen un aviso genérico, no el texto completo de la conversación. El destinatario se resuelve por la relación de propiedad en la base de datos.
- Las respuestas API llevan `Cache-Control: no-store` para evitar conservar datos personales en cachés.

## Validación local

Desde la raíz del repositorio:

```powershell
dotnet test
sqlcmd -S '(localdb)\MSSQLLocalDB' -E -C -b -i Concre_Innova_API.Tests/DesignSecurityFixture.sql
sqlcmd -S '(localdb)\MSSQLLocalDB' -E -C -b -d SecurityDesign20261210A -i Concre_Innova_API/Database/Scripts/20261210_SeguridadDisenoRolesYPrivacidad.sql
# Repetir la migración comprueba la idempotencia.
sqlcmd -S '(localdb)\MSSQLLocalDB' -E -C -b -d SecurityDesign20261210A -i Concre_Innova_API/Database/Scripts/20261210_SeguridadDisenoRolesYPrivacidad.sql
sqlcmd -S '(localdb)\MSSQLLocalDB' -E -C -b -d SecurityDesign20261210A -i Concre_Innova_API.Tests/DesignSecurityRegression.sql
```

La fixture crea una base nueva con datos sintéticos. No ejecutar los scripts de prueba en Azure ni contra datos de aplicación. La regresión se niega a escribir en una base con otro nombre. Las pruebas unitarias no envían correos reales.

La revisión cubre permisos y propiedad en usuarios, pedidos, pagos/comprobantes, cotizaciones, archivos privados, visualizaciones, favoritos, preferencias, notificaciones, chat y bitácora. Los controles de propietario correctos se conservan. No equivale a una garantía de ausencia de todos los defectos posibles.
