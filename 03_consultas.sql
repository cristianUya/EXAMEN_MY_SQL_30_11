-- Consultas - Centro de salud
USE centro_salud;
## 1. Número de pacientes atendidos por cada médico

SELECT m.id_medico, CONCAT(p.nombres,' ',p.apellidos) AS medico,
       COUNT(DISTINCT ap.id_paciente) AS total_pacientes
FROM medico m
JOIN persona p ON p.id_persona = m.id_persona
LEFT JOIN asignacion_paciente ap
  ON ap.id_medico = m.id_medico AND ap.fecha_fin IS NULL
GROUP BY m.id_medico, medico
ORDER BY total_pacientes DESC;


## 2. Total de días de vacaciones planificadas y disfrutadas por cada empleado

SELECT e.id_empleado, CONCAT(p.nombres,' ',p.apellidos) AS empleado,
       SUM(CASE WHEN v.estado='planificada' THEN DATEDIFF(v.fecha_fin,v.fecha_inicio)+1 ELSE 0 END) AS dias_planificados,
       SUM(CASE WHEN v.estado='disfrutada' THEN DATEDIFF(v.fecha_fin,v.fecha_inicio)+1 ELSE 0 END) AS dias_disfrutados
FROM empleado e
JOIN persona p ON p.id_persona=e.id_persona
LEFT JOIN vacaciones v ON v.id_persona=p.id_persona
GROUP BY e.id_empleado, empleado;


## 3. Médicos con mayor cantidad de horas de consulta en la semana

SELECT m.id_medico, CONCAT(p.nombres,' ',p.apellidos) AS medico,
       SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin,h.hora_inicio))/3600) AS horas_semana
FROM medico m
JOIN persona p ON p.id_persona=m.id_persona
JOIN horario_consulta h ON h.id_medico=m.id_medico
GROUP BY m.id_medico, medico
HAVING horas_semana = (
  SELECT MAX(total_horas) FROM (
    SELECT SUM(TIME_TO_SEC(TIMEDIFF(h2.hora_fin,h2.hora_inicio))/3600) AS total_horas
    FROM horario_consulta h2 GROUP BY h2.id_medico
  ) AS totales
);


## 4. Número de sustituciones realizadas por cada médico sustituto

SELECT m.id_medico, CONCAT(p.nombres,' ',p.apellidos) AS medico_sustituto,
       COUNT(s.id_sustitucion) AS total_sustituciones
FROM medico m
JOIN persona p ON p.id_persona=m.id_persona
LEFT JOIN sustitucion s ON s.id_medico_sustituto=m.id_medico
WHERE m.tipo_medico='sustituto'
GROUP BY m.id_medico, medico_sustituto;


## 5. Número de médicos que están actualmente en sustitución

SELECT COUNT(DISTINCT id_medico_sustituto) AS medicos_actualmente_en_sustitucion
FROM sustitucion
WHERE CURDATE() BETWEEN fecha_inicio AND fecha_fin;


## 6. Horas totales de consulta por médico por día de la semana

SELECT m.id_medico, CONCAT(p.nombres,' ',p.apellidos) AS medico, h.dia_semana,
       SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin,h.hora_inicio))/3600) AS horas
FROM horario_consulta h
JOIN medico m ON m.id_medico=h.id_medico
JOIN persona p ON p.id_persona=m.id_persona
GROUP BY m.id_medico, medico, h.dia_semana
ORDER BY medico, FIELD(h.dia_semana,'lunes','martes','miercoles','jueves','viernes','sabado','domingo');


## 7. Médico con mayor cantidad de pacientes asignados

SELECT m.id_medico, CONCAT(p.nombres,' ',p.apellidos) AS medico,
       COUNT(DISTINCT ap.id_paciente) AS pacientes
FROM medico m
JOIN persona p ON p.id_persona=m.id_persona
LEFT JOIN asignacion_paciente ap
  ON ap.id_medico=m.id_medico AND ap.fecha_fin IS NULL
GROUP BY m.id_medico, medico
ORDER BY pacientes DESC
LIMIT 1;


## 8. Empleados con más de 10 días de vacaciones disfrutadas

SELECT e.id_empleado, CONCAT(p.nombres,' ',p.apellidos) AS empleado,
       SUM(DATEDIFF(v.fecha_fin,v.fecha_inicio)+1) AS dias_disfrutados
FROM empleado e
JOIN persona p ON p.id_persona=e.id_persona
JOIN vacaciones v ON v.id_persona=p.id_persona
WHERE v.estado='disfrutada'
GROUP BY e.id_empleado, empleado
HAVING dias_disfrutados > 10;


## 9. Médicos que actualmente están realizando una sustitución

SELECT DISTINCT m.id_medico, CONCAT(p.nombres,' ',p.apellidos) AS medico,
       s.fecha_inicio, s.fecha_fin
FROM sustitucion s
JOIN medico m ON m.id_medico=s.id_medico_sustituto
JOIN persona p ON p.id_persona=m.id_persona
WHERE CURDATE() BETWEEN s.fecha_inicio AND s.fecha_fin;

## 10. Promedio de horas de consulta por médico por día de la semana

SELECT h.dia_semana,
       ROUND(AVG(TIME_TO_SEC(TIMEDIFF(h.hora_fin,h.hora_inicio))/3600),2) AS promedio_horas
FROM horario_consulta h
GROUP BY h.dia_semana
ORDER BY FIELD(h.dia_semana,'lunes','martes','miercoles','jueves','viernes','sabado','domingo');


## 11. Empleados con más de 10 pacientes atendidos por los médicos bajo su supervisión

SELECT e.id_empleado, CONCAT(pe.nombres,' ',pe.apellidos) AS empleado,
       COUNT(DISTINCT ap.id_paciente) AS pacientes_atendidos
FROM empleado e
JOIN persona pe ON pe.id_persona=e.id_persona
JOIN medico m ON m.id_empleado_supervisor=e.id_empleado
JOIN asignacion_paciente ap ON ap.id_medico=m.id_medico AND ap.fecha_fin IS NULL
GROUP BY e.id_empleado, empleado
HAVING pacientes_atendidos > 10;


## 12. Médicos con más de 5 pacientes y total de horas de consulta en la semana

SELECT m.id_medico, CONCAT(p.nombres,' ',p.apellidos) AS medico,
       COALESCE(pa.pacientes,0) AS pacientes,
       COALESCE(ho.horas_semana,0) AS horas_semana
FROM medico m
JOIN persona p ON p.id_persona=m.id_persona
LEFT JOIN (
    SELECT id_medico, COUNT(DISTINCT id_paciente) AS pacientes
    FROM asignacion_paciente
    WHERE fecha_fin IS NULL
    GROUP BY id_medico
) pa ON pa.id_medico=m.id_medico
LEFT JOIN (
    SELECT id_medico,
           SUM(TIME_TO_SEC(TIMEDIFF(hora_fin,hora_inicio))/3600) AS horas_semana
    FROM horario_consulta
    GROUP BY id_medico
) ho ON ho.id_medico=m.id_medico
WHERE COALESCE(pa.pacientes,0) > 5;


## 13. Total de días de vacaciones planificadas y disfrutadas por cada tipo de empleado

SELECT e.tipo_empleado,
       SUM(CASE WHEN v.estado='planificada' THEN DATEDIFF(v.fecha_fin,v.fecha_inicio)+1 ELSE 0 END) AS dias_planificados,
       SUM(CASE WHEN v.estado='disfrutada' THEN DATEDIFF(v.fecha_fin,v.fecha_inicio)+1 ELSE 0 END) AS dias_disfrutados
FROM empleado e
JOIN persona p ON p.id_persona=e.id_persona
LEFT JOIN vacaciones v ON v.id_persona=p.id_persona
GROUP BY e.tipo_empleado;


## 14. Total de pacientes por cada tipo de médico

SELECT m.tipo_medico, COUNT(DISTINCT ap.id_paciente) AS total_pacientes
FROM medico m
LEFT JOIN asignacion_paciente ap
  ON ap.id_medico=m.id_medico AND ap.fecha_fin IS NULL
GROUP BY m.tipo_medico;


## 15. Total de horas de consulta por médico y día de la semana

SELECT m.id_medico, CONCAT(p.nombres,' ',p.apellidos) AS medico, h.dia_semana,
       ROUND(SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin,h.hora_inicio))/3600),2) AS total_horas
FROM horario_consulta h
JOIN medico m ON m.id_medico=h.id_medico
JOIN persona p ON p.id_persona=m.id_persona
GROUP BY m.id_medico, medico, h.dia_semana;


## 16. Número de sustituciones por tipo de médico

SELECT m.tipo_medico, COUNT(s.id_sustitucion) AS total_sustituciones
FROM medico m
LEFT JOIN sustitucion s ON s.id_medico_sustituto=m.id_medico
GROUP BY m.tipo_medico;


## 17. Total de pacientes por médico y por especialidad

SELECT m.especialidad, m.id_medico,
       CONCAT(p.nombres,' ',p.apellidos) AS medico,
       COUNT(DISTINCT ap.id_paciente) AS total_pacientes
FROM medico m
JOIN persona p ON p.id_persona=m.id_persona
LEFT JOIN asignacion_paciente ap
  ON ap.id_medico=m.id_medico AND ap.fecha_fin IS NULL
GROUP BY m.especialidad, m.id_medico, medico
ORDER BY m.especialidad, total_pacientes DESC;


## 18. Empleados y médicos con más de 20 días de vacaciones planificadas

SELECT 'Empleado' AS tipo_personal, CONCAT(p.nombres,' ',p.apellidos) AS nombre,
       SUM(DATEDIFF(v.fecha_fin,v.fecha_inicio)+1) AS dias_planificados
FROM persona p
JOIN empleado e ON e.id_persona=p.id_persona
JOIN vacaciones v ON v.id_persona=p.id_persona
WHERE v.estado='planificada'
GROUP BY p.id_persona, nombre
HAVING dias_planificados > 20
UNION ALL
SELECT 'Medico' AS tipo_personal, CONCAT(p.nombres,' ',p.apellidos) AS nombre,
       SUM(DATEDIFF(v.fecha_fin,v.fecha_inicio)+1) AS dias_planificados
FROM persona p
JOIN medico m ON m.id_persona=p.id_persona
JOIN vacaciones v ON v.id_persona=p.id_persona
WHERE v.estado='planificada'
GROUP BY p.id_persona, nombre
HAVING dias_planificados > 20;


## 19. Médicos con el mayor número de pacientes actualmente en sustitución

SELECT titular.id_medico, CONCAT(pt.nombres,' ',pt.apellidos) AS medico_titular,
       COUNT(DISTINCT ap.id_paciente) AS pacientes
FROM sustitucion s
JOIN medico titular ON titular.id_medico=s.id_medico_titular
JOIN persona pt ON pt.id_persona=titular.id_persona
LEFT JOIN asignacion_paciente ap
  ON ap.id_medico=titular.id_medico AND ap.fecha_fin IS NULL
WHERE CURDATE() BETWEEN s.fecha_inicio AND s.fecha_fin
GROUP BY titular.id_medico, medico_titular
ORDER BY pacientes DESC
LIMIT 1;


## 20. Total de horas de consulta por especialidad y día de la semana

SELECT m.especialidad, h.dia_semana,
       ROUND(SUM(TIME_TO_SEC(TIMEDIFF(h.hora_fin,h.hora_inicio))/3600),2) AS total_horas
FROM medico m
JOIN horario_consulta h ON h.id_medico=m.id_medico
GROUP BY m.especialidad, h.dia_semana
ORDER BY m.especialidad, FIELD(h.dia_semana,'lunes','martes','miercoles','jueves','viernes','sabado','domingo');

