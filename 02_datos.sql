USE centro_salud;

-- Personas
INSERT INTO persona (id_persona,nombres,apellidos,documento,telefono,correo,fecha_nacimiento) VALUES
(1,'Laura','Gomez','1001001','3001112233','laura@salud.com','1980-04-12'),
(2,'Carlos','Perez','1001002','3001112234','carlos@salud.com','1985-07-20'),
(3,'Ana','Rodriguez','1001003','3001112235','ana@salud.com','1990-02-15'),
(4,'Jorge','Martinez','1001004','3001112236','jorge@salud.com','1988-11-03'),
(5,'Diana','Lopez','1001005','3001112237','diana@salud.com','1992-09-10'),
(6,'Pedro','Ramirez','1001006','3001112238','pedro@salud.com','1983-05-25'),
(7,'Marta','Diaz','1001007','3001112239','marta@salud.com','1987-01-18'),
(8,'Sofia','Torres','1001008','3001112240','sofia@salud.com','1994-08-08'),
(9,'Andres','Castro','1001009','3001112241','andres@salud.com','1989-06-06');

-- Médicos
INSERT INTO medico (id_medico,id_persona,tipo_medico,especialidad,activo) VALUES
(1,1,'titular','Medicina general',TRUE),
(2,2,'titular','Pediatria',TRUE),
(3,3,'interino','Medicina general',TRUE),
(4,4,'sustituto','Pediatria',TRUE),
(5,5,'sustituto','Dermatologia',TRUE);

-- Empleados no médicos
INSERT INTO empleado (id_empleado,id_persona,tipo_empleado,cargo,activo) VALUES
(1,6,'ATS','Enfermero jefe',TRUE),
(2,7,'auxiliar de enfermeria','Auxiliar de enfermeria',TRUE),
(3,8,'administrativo','Apoyo administrativo',TRUE),
(4,9,'celador','Celador',TRUE);

-- Asignar supervisores a médicos
UPDATE medico SET id_empleado_supervisor = 1 WHERE id_medico IN (1,2,3);
UPDATE medico SET id_empleado_supervisor = 2 WHERE id_medico IN (4,5);

-- Pacientes
INSERT INTO paciente (id_paciente,nombres,apellidos,documento,telefono,fecha_nacimiento) VALUES
(1,'Juan','Rojas','2001','3100000001','1995-01-10'),
(2,'Maria','Silva','2002','3100000002','2000-02-11'),
(3,'Luis','Vargas','2003','3100000003','1982-03-12'),
(4,'Camila','Mendez','2004','3100000004','2010-04-13'),
(5,'David','Ortiz','2005','3100000005','1978-05-14'),
(6,'Valentina','Rey','2006','3100000006','2005-06-15'),
(7,'Samuel','Leon','2007','3100000007','1999-07-16'),
(8,'Isabella','Cruz','2008','3100000008','2015-08-17'),
(9,'Mateo','Ruiz','2009','3100000009','1987-09-18'),
(10,'Paula','Mora','2010','3100000010','1993-10-19'),
(11,'Nicolas','Gil','2011','3100000011','2001-11-20'),
(12,'Sara','Pardo','2012','3100000012','2012-12-21');

-- Horarios de consulta
INSERT INTO horario_consulta (id_medico,dia_semana,hora_inicio,hora_fin) VALUES
(1,'lunes','08:00','12:00'),(1,'miercoles','08:00','12:00'),(1,'viernes','08:00','12:00'),
(2,'lunes','13:00','17:00'),(2,'martes','08:00','12:00'),(2,'jueves','08:00','12:00'),
(3,'martes','13:00','17:00'),(3,'miercoles','13:00','17:00'),(3,'viernes','13:00','17:00'),
(4,'lunes','08:00','12:00'),(4,'jueves','13:00','17:00'),
(5,'martes','08:00','12:00'),(5,'viernes','08:00','12:00');

-- Sustituciones (incluye una vigente para la fecha de evaluación 2026-11-30)
INSERT INTO sustitucion (id_sustitucion,id_medico_titular,id_medico_sustituto,fecha_inicio,fecha_fin,motivo) VALUES
(1,1,4,'2026-11-20','2026-12-05','Vacaciones del titular'),
(2,2,5,'2026-08-01','2026-08-15','Incapacidad temporal'),
(3,3,4,'2026-06-01','2026-06-10','Permiso');

-- Vacaciones de médicos y empleados
INSERT INTO vacaciones (id_persona,fecha_inicio,fecha_fin,estado,observacion) VALUES
(1,'2026-11-20','2026-12-05','planificada','Vacaciones anuales'),
(2,'2026-08-01','2026-08-15','disfrutada','Vacaciones tomadas'),
(3,'2026-12-10','2026-12-20','planificada','Vacaciones programadas'),
(6,'2026-01-05','2026-01-18','disfrutada','Vacaciones anuales'),
(6,'2026-07-01','2026-07-08','disfrutada','Días pendientes'),
(7,'2026-02-01','2026-02-12','disfrutada','Vacaciones anuales'),
(7,'2026-12-01','2026-12-10','planificada','Vacaciones programadas'),
(8,'2026-09-01','2026-09-06','disfrutada','Vacaciones tomadas'),
(9,'2026-12-15','2026-12-28','planificada','Vacaciones programadas');

-- Asignaciones de pacientes a médicos
INSERT INTO asignacion_paciente (id_paciente,id_medico,fecha_asignacion,fecha_fin) VALUES
(1,1,'2025-01-10',NULL),(2,1,'2025-02-10',NULL),(3,1,'2025-03-10',NULL),
(4,1,'2025-04-10',NULL),(5,1,'2025-05-10',NULL),(6,1,'2025-06-10',NULL),
(7,2,'2025-01-15',NULL),(8,2,'2025-02-15',NULL),(9,2,'2025-03-15',NULL),
(10,2,'2025-04-15',NULL),(11,3,'2025-01-20',NULL),(12,4,'2025-02-20',NULL);
