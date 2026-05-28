create Database bd_universidad;
go
use bd_universidad;
go

select name
from sys.databases
go

select SERVERPROPERTY('Collaction');
go

Create Table Carrera(
id_carrera int primary key identity(1,1),
nombre varchar(100) not null,
duracion_anios int not null,
modalidad nvarchar (20) not null,
CONSTRAINT ck_modalidad_carrera
check( 
modalidad In(
N'Presencial',N'Virtual',N'Semipresencial')
)
);

GO


Create Table Materia (
id_materia int identity(1,1),
condigo nvarchar(10) not null unique,
nombre varchar(100) not null,
creditos TINYINT not null,
semestre TINYINT not null,
CONSTRAINT pk_materia PRIMARY KEY (id_materia),
CONSTRAINT ck_creditos_psoitivos CHECK (creditos > 0),
CONSTRAINT Ck_semestre check (semestre between 1 and 10)
);
go


Create Table Estudiante (
id_estudiante int identity(1,1) primary key,
carnet varchar(20) not null unique,
nombre_completo varchar(150) not null,
fecha_nacimiento date not null,
email nvarchar (100) not null unique,
id_carrera int not null,
Constraint fk_estudiante_carrera 
foreign key (id_carrera)
references Carrera(id_carrera)
on delete no action
on update cascade
);

go

select * 
from INFORMATION_SCHEMA.REFERENTIAL_CONSTRAINTS;
go

-- Comprobar error
INSERT INTO ESTUDIANTE
(
    carnet,
    nombre_completo,
    fecha_nacimiento,
    email,
    id_carrera
)
VALUES
(
    N'2025001',
    N'Juan Pérez',
    '2004-05-10',
    N'juan@gmail.com',
    99
);
GO

Create Table Inscripcion (
id_inscripcion int identity(1,1) primary key,
id_estudiante int not null,
id_materia int not null,
anio smallint not null,
periodo nvarchar(3) not null,
nota_final decimal(4,2) null,

constraint fk_inscripcion_estudiante
foreign key (id_estudiante)
References Estudiante(id_estudiante),

constraint fk_inscripcion_materia
foreign key (id_materia)
references Materia(id_materia),

constraint ck_periodo_inscripcion
check(periodo in (N'01',N'02',N'03')),


constraint ck_anio_valido
check ( anio between 2000 and 2099),
constraint uq_inscripcion
unique(id_estudiante, id_materia, anio, periodo)
);
go


alter table Estudiante
add telefono Nvarchar(20) null;
go
ALTER TABLE ESTUDIANTE
ADD
    estado NVARCHAR(10)
        NOT NULL
        DEFAULT N'Activo',

    CONSTRAINT ck_estado_valido
        CHECK (
            estado IN (
                N'Activo',
                N'Inactivo'
            )
        );
GO

Alter table MATERIA
ADd descripcion Nvarchar(MAX) null;
go

select * 
from information_schema.columns
where table_name = 'Materia'
go

Alter table Estudiante
Alter column telefono nvarchar(20) null;
go

EXEC sp_rename
    N'CARRERA.duracion_anios',
    N'duracion',
    N'COLUMN';
GO

ALTER TABLE INSCRIPCION
ALTER COLUMN nota_final DECIMAL(5,2) NULL;
GO


ALTER TABLE CARRERA
ADD CONSTRAINT ck_duracion_carrera
CHECK (duracion BETWEEN 3 AND 6);
GO

CREATE NONCLUSTERED INDEX IX_estudiante_email
ON ESTUDIANTE(email);
GO

SELECT name, definition
FROM sys.check_constraints
WHERE parent_object_id = OBJECT_ID(N'MATERIA');
GO

ALTER TABLE MATERIA
DROP CONSTRAINT ck_semestre;
GO

ALTER TABLE MATERIA
ADD CONSTRAINT ck_semestre_valido
CHECK (semestre BETWEEN 1 AND 10);
GO  


SELECT d.name AS default_name
FROM sys.default_constraints d
JOIN sys.columns c
ON d.parent_column_id = c.column_id
AND d.parent_object_id = c.object_id
WHERE c.object_id = OBJECT_ID(N'MATERIA')
AND c.name = N'descripcion';
GO

ALTER TABLE MATERIA
DROP COLUMN descripcion;
GO

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'MATERIA';
GO

DROP TABLE CARRERA;
GO

INSERT INTO CARRERA(nombre, duracion, modalidad)
VALUES
(N'Ingeniería en Sistemas', 5, N'Presencial'),
(N'Administración', 4, N'Virtual');
GO

DELETE FROM CARRERA;
GO

INSERT INTO CARRERA(nombre, duracion, modalidad)
VALUES
(N'Derecho', 5, N'Presencial');
GO

USE master;
GO

ALTER DATABASE bd_universidad
SET SINGLE_USER
WITH ROLLBACK IMMEDIATE;
GO

DROP DATABASE IF EXISTS bd_universidad;
GO