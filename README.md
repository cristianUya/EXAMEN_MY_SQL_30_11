# Base de datos de un centro de salud

## Descripción
Este proyecto organiza la información de médicos, empleados, pacientes, horarios de consulta, sustituciones, vacaciones y asignaciones de pacientes. Se desarrolló con SQL para MySQL 8.0.

## Archivos
- `01_estructura.sql`: crea la base de datos y sus tablas, claves primarias y foráneas.
- `02_datos.sql`: agrega datos de prueba para comprobar el funcionamiento.
- `03_consultas.sql`: contiene las 20 consultas solicitadas y una explicación corta.
- `modelo_logico.mmd`: diagrama entidad-relación en formato Mermaid.

## Cómo ejecutar
1. Abrir MySQL Workbench o phpMyAdmin.
2. Ejecutar primero todo el contenido de `01_estructura.sql`.
3. Ejecutar después `02_datos.sql`.
4. Ejecutar las consultas de `03_consultas.sql` de forma individual para revisar los resultados.

## Modelo lógico
Las entidades principales son:
- **Persona:** datos generales que comparten médicos y empleados.
- **Medico:** tipo de médico y especialidad.
- **Empleado:** tipo y cargo del personal no médico.
- **Paciente:** información básica de cada paciente.
- **Horario_consulta:** día y horas de consulta de cada médico.
- **Sustitucion:** médico titular, médico sustituto y período de reemplazo.
- **Vacaciones:** períodos planificados o disfrutados de cualquier persona del personal.
- **Asignacion_paciente:** relación entre pacientes y médicos asignados.

## Relaciones y cardinalidades
- Una persona puede estar registrada como un médico o como un empleado (en este ejercicio se usa una sola categoría por persona).
- Un médico puede tener varios horarios y participar en varias sustituciones.
- Cada sustitución relaciona un médico titular con un médico sustituto.
- Una persona del personal puede tener varios registros de vacaciones.
- Un médico puede tener muchos pacientes y un paciente puede tener historial de asignación a distintos médicos mediante `asignacion_paciente`.
- Un empleado puede supervisar varios médicos; cada médico puede tener un empleado supervisor.

## Decisiones del diseño
- Se creó la tabla `persona` para no repetir los datos personales de médicos y empleados.
- Se usaron claves foráneas para relacionar las tablas y cuidar la integridad de los datos.
- Los horarios guardan la hora de inicio y final para poder calcular las horas de consulta.
- Las vacaciones guardan un estado (`planificada` o `disfrutada`) y sus fechas.
- Una asignación se considera actual cuando `fecha_fin` está en `NULL`.
- Para saber si una sustitución está activa se compara la fecha actual con `fecha_inicio` y `fecha_fin`.

## Diagrama
El archivo `modelo_logico.mmd` contiene el diagrama en sintaxis Mermaid. Se puede visualizar pegando su contenido en Mermaid Live Editor o en un editor compatible. Para la evidencia solicitada, abrir el diagrama y tomar una captura de pantalla donde se vean las entidades y relaciones.

## Repositorio de GitHub
1. Crear un repositorio nuevo y seleccionar la opción **Private**.
2. Subir estos archivos a la raíz del repositorio.
3. En **Settings > Collaborators**, invitar las cuentas de GitHub que indique el instructor.
4. Verificar que los archivos quedaron cargados correctamente.

## Consultas
Las 20 consultas solicitadas están explicadas y desarrolladas en el archivo `03_consultas.sql`. Se pueden ejecutar después de cargar la estructura y los datos de prueba.
