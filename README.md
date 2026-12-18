# Reembolsos Médicos

App web de una sola página para hacer seguimiento a los reembolsos de gastos médicos de la familia ante la **Isapre** y el **seguro complementario**.

- Registra gastos por familiar (consulta, medicamento, examen, otro).
- Cada gasto puede tener una solicitud a la Isapre y otra al seguro, con su **N° de solicitud**, monto solicitado y estado (*solicitado*, *pagado* o *rechazado*).
- Al marcar una solicitud como pagada, muestra lo reembolsado, el % de cobertura y, en la Isapre, el copago a solicitar al seguro.
- Botón para **copiar** el N° de solicitud (Isapre y seguro) y el monto de copago de la Isapre, para pegarlos en el sitio del seguro.
- El resumen muestra un gráfico de los últimos 12 meses (Isapre, seguro, copago), las solicitudes pendientes y los gastos sin solicitud.
- La pestaña *Reembolsos* permite buscar por descripción, familiar o N° de solicitud, y filtrar por familiar, tipo de gasto y estado.

Funciona con HTML/JS puro, sin compilación, y usa [Supabase](https://supabase.com) como base de datos y autenticación. Está pensada para publicarse en GitHub Pages.

## Archivos

| Archivo | Para qué |
|---|---|
| `index.html` | La app completa. |
| `esquema_reembolsos.sql` | Crea las tablas desde cero (solo para una instalación nueva). |
| `migracion_seguridad.sql` | Restringe el acceso a los usuarios autorizados y evita solicitudes duplicadas. |
| `migracion_numero_solicitud.sql` | Agrega el N° de solicitud a una base existente. |
| `img/` | Ícono de la app y logos de la Isapre y el seguro. |

## Puesta en marcha (instalación nueva)

1. Crea un proyecto en Supabase y ejecuta `esquema_reembolsos.sql` en el SQL Editor (ya incluye el N° de solicitud).
2. En **Authentication > Users**, crea tu usuario (correo + contraseña, con *Auto Confirm User*).
3. En **Authentication > Sign In / Providers**, desactiva *Allow new users to sign up*.
4. Edita `migracion_seguridad.sql` con tu correo y ejecútalo: deja los datos visibles solo para tu usuario.
5. En `index.html`, pon la URL y la *publishable key* de tu proyecto (`SUPABASE_URL`, `SUPABASE_KEY`).
6. Publica el repositorio con GitHub Pages.

La *publishable key* es pública por diseño; la protección de los datos depende de las políticas RLS del paso 4.

## Actualizar una base existente

Si la base ya tiene datos, **no ejecutes `esquema_reembolsos.sql`**. Ejecuta solo las migraciones, antes de publicar el nuevo `index.html`:

1. `migracion_numero_solicitud.sql`: agrega la columna `numero_solicitud`. Las solicitudes existentes quedan con el número vacío y se puede completar desde la app.
2. `migracion_seguridad.sql` (con tu correo): no modifica datos. Si tu correo no existe en *Authentication > Users* o hay solicitudes duplicadas, se cancela completa sin cambiar nada. Para revisar duplicados antes:

   ```sql
   select gasto_id, entidad, count(*)
   from reembolsos_solicitudes
   group by 1, 2
   having count(*) > 1;
   ```

Ambas migraciones son independientes y se pueden ejecutar en cualquier orden.

Para autorizar a otra persona más adelante:

```sql
insert into reembolsos_usuarios_autorizados (user_id)
select id from auth.users where email = 'otro@correo.com';
```
