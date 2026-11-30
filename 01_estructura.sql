CREATE DATABASE IF NOT EXISTS centro_salud
USE centro_salud;

CREATE TABLE persona (
    id_persona INT AUTO_INCREMENT PRIMARY KEY,
    nombres VARCHAR(80) NOT NULL,
    apellidos VARCHAR(80) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    correo VARCHAR(100),
    fecha_nacimiento DATE
);

CREATE TABLE medico (
    id_medico INT AUTO_INCREMENT PRIMARY KEY,
    id_persona INT NOT NULL UNIQUE,
    tipo_medico ENUM('titular','interino','sustituto') NOT NULL,
    especialidad VARCHAR(80) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_medico_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona)
);

CREATE TABLE empleado (
    id_empleado INT AUTO_INCREMENT PRIMARY KEY,
    id_persona INT NOT NULL UNIQUE,
    tipo_empleado ENUM('ATS','auxiliar de enfermeria','celador','administrativo') NOT NULL,
    cargo VARCHAR(80) NOT NULL,
    activo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_empleado_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona)
);

CREATE TABLE paciente (
    id_paciente INT AUTO_INCREMENT PRIMARY KEY,
    nombres VARCHAR(80) NOT NULL,
    apellidos VARCHAR(80) NOT NULL,
    documento VARCHAR(20) NOT NULL UNIQUE,
    telefono VARCHAR(20),
    fecha_nacimiento DATE NOT NULL
);

CREATE TABLE horario_consulta (
    id_horario INT AUTO_INCREMENT PRIMARY KEY,
    id_medico INT NOT NULL,
    dia_semana ENUM('lunes','martes','miercoles','jueves','viernes','sabado','domingo') NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fin TIME NOT NULL,
    CONSTRAINT fk_horario_medico FOREIGN KEY (id_medico)
        REFERENCES medico(id_medico) ON DELETE CASCADE,
    CONSTRAINT chk_horario CHECK (hora_fin > hora_inicio),
    CONSTRAINT uq_horario_medico_dia UNIQUE (id_medico, dia_semana, hora_inicio)
);

CREATE TABLE sustitucion (
    id_sustitucion INT AUTO_INCREMENT PRIMARY KEY,
    id_medico_titular INT NOT NULL,
    id_medico_sustituto INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    motivo VARCHAR(200),
    CONSTRAINT fk_sust_titular FOREIGN KEY (id_medico_titular)
        REFERENCES medico(id_medico),
    CONSTRAINT fk_sust_sustituto FOREIGN KEY (id_medico_sustituto)
        REFERENCES medico(id_medico),
    CONSTRAINT chk_fechas_sustitucion CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT chk_medicos_distintos CHECK (id_medico_titular <> id_medico_sustituto)
);

CREATE TABLE vacaciones (
    id_vacaciones INT AUTO_INCREMENT PRIMARY KEY,
    id_persona INT NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NOT NULL,
    estado ENUM('planificada','disfrutada') NOT NULL,
    observacion VARCHAR(200),
    CONSTRAINT fk_vacaciones_persona FOREIGN KEY (id_persona)
        REFERENCES persona(id_persona) ON DELETE CASCADE,
    CONSTRAINT chk_fechas_vacaciones CHECK (fecha_fin >= fecha_inicio)
);

CREATE TABLE asignacion_paciente (
    id_asignacion INT AUTO_INCREMENT PRIMARY KEY,
    id_paciente INT NOT NULL,
    id_medico INT NOT NULL,
    fecha_asignacion DATE NOT NULL,
    fecha_fin DATE NULL,
    CONSTRAINT fk_asignacion_paciente FOREIGN KEY (id_paciente)
        REFERENCES paciente(id_paciente),
    CONSTRAINT fk_asignacion_medico FOREIGN KEY (id_medico)
        REFERENCES medico(id_medico),
    CONSTRAINT chk_fechas_asignacion CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_asignacion)
);

-- Relación de supervisión: un empleado puede supervisar médicos.
ALTER TABLE medico
    ADD COLUMN id_empleado_supervisor INT NULL,
    ADD CONSTRAINT fk_medico_supervisor FOREIGN KEY (id_empleado_supervisor)
        REFERENCES empleado(id_empleado);

CREATE INDEX idx_sustitucion_fechas ON sustitucion(fecha_inicio, fecha_fin);
CREATE INDEX idx_vacaciones_persona_estado ON vacaciones(id_persona, estado);
CREATE INDEX idx_asignacion_medico ON asignacion_paciente(id_medico);

