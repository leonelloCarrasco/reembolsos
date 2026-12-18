# Reembolsos Médicos
 
App web de una sola página para hacer seguimiento a los reembolsos de gastos médicos de la familia ante la **Isapre** y el **seguro complementario**.
 
- Registra gastos por familiar (consulta, medicamento, examen, otro).
- Cada gasto puede tener una solicitud a la Isapre y otra al seguro, con estado *solicitado*, *pagado* o *rechazado*.
- El resumen muestra un gráfico de los últimos 12 meses (Isapre, seguro, copago), las solicitudes pendientes y los gastos sin solicitud.
 
Funciona con HTML/JS puro, sin compilación, y usa [Supabase](https://supabase.com) como base de datos y autenticación. Está pensada para publicarse en GitHub Pages.
 
## Puesta en marcha
 
1. Crea un proyecto en Supabase y ejecuta `esquema_reembolsos.sql` en el SQL Editor.
2. En **Authentication > Users**, crea tu usuario (correo + contraseña, con *Auto Confirm User*).
3. En **Authentication > Sign In / Providers**, desactiva *Allow new users to sign up*.
4. Edita `migracion_seguridad.sql` con tu correo y ejecútalo: deja los datos visibles solo para tu usuario.
5. En `index.html`, pon la URL y la *publishable key* de tu proyecto (`SUPABASE_URL`, `SUPABASE_KEY`).
6. Publica el repositorio con GitHub Pages.
 
La *publishable key* es pública por diseño; la protección de los datos depende de las políticas RLS del paso 4.
 
