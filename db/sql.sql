create SCHEMA seguridad;

CREATE TABLE seguridad.usuario(
id serial not null primary key,
empresa integer not null,
role integer not null,
usuario varchar(20) not null UNIQUE,
clave varchar(20) not null,
nombre varchar(30) not null,
apellido varchar(30) not null,
email varchar(30) UNIQUE,
sexo char(1) not null,
fecha_nacimiento date null,
fecha_creacion TIMESTAMP DEFAULT now(),
estatus boolean not null DEFAULT true,
cambio_pass boolean not null DEFAULT false
);
create TABLE seguridad.roles(
  id serial not null primary key,
  nombre varchar(15) not null  
);

create table  seguridad.usuario_invitado(
id serial not null primary key,
codigo varchar(50) not null ,
email VARCHAR(30) not null UNIQUE,
empresa integer not null,
rol integer not null,
fecha_creacion TIMESTAMP DEFAULT now(),
estatus boolean not null DEFAULT true,
);
create table  administracion.reporte_pagos(
id serial not null primary key,
idUsuario INTEGER NOT NULL,
idCuenta INTEGER NOT NULL,
empresa INTEGER NOT NULL,
numero_factura INTEGER NOT NULL,
fecha_pago date not null ,
numero_operacion VARCHAR(15) not null UNIQUE,
doc VARCHAR(15) not null,
tipo_operacion varchar(20) not null,
fecha_creacion TIMESTAMP DEFAULT now(),
estatus boolean not null DEFAULT true,
);
create table seguridad.estatus_facturas(
id serial not null primary key,
nombre varchar(30),
estatus boolean not null DEFAULT true
);
INSERT INTO seguridad.estatus_facturas (nombre) VALUES ('Pendiente Por pago'),('Pendiente AProbacion de  Pago'),('Pagada');
INSERT INTO seguridad.estatus_reporte_pago (nombre) VALUES ('Pendiente Por Conciliacion'),('Conciliado'),('No Conciliado'),('Rechazado');

create table seguridad.estatus_reporte_pago(
id serial not null primary key,
nombre varchar(30),
estatus boolean not null DEFAULT true
);

create table  administracion.facturas(
id serial not null primary key,
numero INTEGER not null UNIQUE,
email VARCHAR(30) not null ,
empresa integer not null,
nombre_cliente VARCHAR(30) not null,
descripcion VARCHAR(30) not null,
monto float not null,
fecha date not null,
fecha_creacion TIMESTAMP DEFAULT now(),
estatus boolean not null DEFAULT false
);
insert into seguridad.roles (nombre) values ('administrador'),('operador');
INSERT INTO seguridad.usuario_invitado (codigo,email,empresa,rol) VALUES ('t85nb1ml4ybjw94165gapgnm6f04n5','','1','2')

SELECT (SELECT true FROM seguridad.usuario where email='jesus-indriago@hotmail.com') AS V_U, (SELECT true FROM seguridad.usuario_invitado where email='jesus-indriago@hotmail.com') AS V_I
SELECT (SELECT count(*) FROM seguridad.usuario where email='jesus-indriago@hotmail.com') AS V_U, (SELECT count(*)  FROM seguridad.usuario_invitado where email='jesus-indriago@hotmail.com') AS V_I
SELECT *, (select COUNT(*) as yes from seguridad.usuario where email=u.email ),  (select nombre from seguridad.roles where id=u.rol ) as roll FROM seguridad.usuario_invitado as u
SELECT * FROM administracion.facturas as af LEFT JOIN administracion.reporte_pagos ap ON af.numero_factura = ap.numero;



 UPDATE administracion.reporte_pagos as jj SET estatus_rep=2 where jj.id=(
select * from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto from bancos.movimientos' ) as (id integer,referencia varchar, monto float) 
INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia where monto=(select monto from administracion.facturas where numero=ap.numero_factura));
SELECT *  FROM administracion.reporte_pagos;
SELECT * FROM  administracion.


SELECT * FROM administracion.reporte_pagos ap INNER JOIN  administracion.reporte_pago_factura rp  ON ap.id=rp.idpago  

UPDATE administracion.reporte_pagos as rps
  set estatus_rep=2,
      tipo_operacion=(select idd from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and  (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta and ap.id=rps.id)
  where rps.id in 
 (select ap.id from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and  (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta);

/*****************************************************************************************/
CREATE OR REPLACE FUNCTION Conciliacion()
  RETURNS INTEGER AS
 DO $$
 Begin
  UPDATE administracion.reporte_pagos as rps
  set estatus_rep=2,
      movimiento=(select idd from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and  (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta and ap.id=rps.id)
  where rps.id in 
 (select ap.id from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and  (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta) and estatus_rep <> 2;
  RETURN 1;
END $$

UPDATE administracion.reporte_pagos as rps
        set estatus_rep=2,
            movimiento=(select idd from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=".$empresa."' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and  (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta and ap.id=rps.id)
        where 
        empresa=".$empresa."
        rps.id in 
       (select ap.id from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=".$empresa."' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and  (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta) and estatus_rep <> 2;
SELECT ar.id as numero_reporte,ar.numero_operacion,SUM(af.monto) as monto,COUNT(*) as total_faturas ,(select nombre from seguridad.estatus_reporte_pago where id=ar.estatus_rep) as nombreEstatus
FROM administracion.reporte_pagos ar INNER JOIN administracion.reporte_pago_factura af on ar.id=af.idpago 
where ar.empresa='1'
GROUP BY af.idpago,ar.id;
SELECT CONCAT((SELECT razon_comercial FROM bancos.bancos where id=banco),' ',SUBSTRING(referencia,16,4)) as cuenta_detallada FROM bancos.cuentas ;

SELECT ar.id as numero_reporte,ar.numero_operacion,SUM(af.monto) as monto,COUNT(*) as total_faturas ,(select nombre from seguridad.estatus_reporte_pago where id=ar.estatus_rep) as nombreEstatus,
(select * from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT cuenta_detallada FROM bancos.v_bancos4 FROM bancos.cuentas where ' ) as (cuenta_detallada VARCHAR)
FROM administracion.reporte_pagos ar INNER JOIN administracion.reporte_pago_factura af on ar.id=af.idpago 
where ar.empresa='1'
GROUP BY af.idpago,ar.id;

select * from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT * FROM bancos.bancos.v_bancos4' ) as (cuenta_detallada VARCHAR);
CREATE VIEW bancos.v_bancos4 as (SELECT CONCAT((SELECT razon_comercial FROM bancos.bancos where id=banco),' ',SUBSTRING(referencia,16,4)) as cuenta_detallada FROM bancos.cuentas );

SELECT ar.id as numero_reporte,(select codigo from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,cuenta_detallada FROM bancos.v_bancos4 where id='SELECT numero_reporte,'' ) as (codigo integer ,cuenta_detallada VARCHAR) ) as nombre_cuenta,
ar.idcuenta,ar.numero_operacion,SUM(af.monto) as monto,COUNT(*) as total_faturas ,(select nombre from seguridad.estatus_reporte_pago where id=ar.estatus_rep) as nombreEstatus
FROM administracion.reporte_pagos ar INNER JOIN administracion.reporte_pago_factura af on ar.id=af.idpago 

GROUP BY af.idpago,ar.id,ar.idcuenta;
  SELECT cuenta_detallada,fecha_pago,nombre,ar.id,ar.idcuenta,ar.numero_operacion,SUM(af.monto) as monto,COUNT(*) as total_faturas ,(select nombre from seguridad.estatus_reporte_pago where id=ar.estatus_rep) as nombreEstatus
  FROM  dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,cuenta_detallada FROM bancos.v_bancos4') as (codigo integer ,cuenta_detallada VARCHAR)
  INNER JOIN administracion.reporte_pagos ar on ar.idcuenta = codigo INNER JOIN administracion.reporte_pago_factura af on ar.id=af.idpago
  where ar.empresa='1'
  GROUP BY af.idpago,ar.id,ar.idcuenta,cuenta_detallada;
  SELECT * FROM administracion.reporte_pagos ar INNER JOIN administracion.reporte_pago_factura arf on ar.id=arf.idpago  INNER JOIN administracion.facturas af. ;


CREATE FUNCTION actualizacion_factuiras() RETURNS TRIGGER AS $$
BEGIN

/** EJEMPLOS DE FUNCIONES**/
CREATE OR REPLACE FUNCTION actualizar_facturas()
  RETURNS trigger AS
$$
BEGIN
         UPDATE administracion.facturas SET estatus_fact=3 WHERE numero_factura=(SELECT numero FROM administracion.reporte_pago_factura where idpago=);
    RETURN NEW;
END;
$$
LANGUAGE 'plpgsql';
/** EJEMPLOS DE FUNCIONES**/
CREATE TRIGGER actualizar_facturas_trigger
  AFTER INSERT
  ON administracion.reporte_pagos
  FOR EACH ROW
  EXECUTE PROCEDURE actualizar_facturas();
select idd from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia  

select * from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta int
eger) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia ;

UPDATE administracion.reporte_pagos as rps set estatus_rep=2, movimiento=(select idd from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta and ap.id=rps.id) 
where empresa='1' and 
rps.id in (select ap.id from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta) and
rps.movimiento not in (select idd from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=1' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta)
and estatus_rep <> 2
 RETURNING rps.id
 add constraint superclave
 unique (referencia);


CREATE OR REPLACE FUNCTION consultar_reportePagos()
  RETURNS text AS
$$
BEGIN
       SELECT * FROM administracion.reporte_pagos; 
END;
$$
LANGUAGE 'plpgsql'

CREATE OR REPLACE  FUNCTION iINCnc(val integer) RETURNS integer AS $$
DECLARE 
_
BEGIN
RETURN val + 1;
END; $$
LANGUAGE PLPGSQL;

CREATE OR REPLACE  FUNCTION conciliar(em varchar(3))
RETURNS TABLE( codigo integer) AS
$BODY$
DECLARE
    reg RECORD;
BEGIN
    FOR REG IN SELECT ar.id
FROM administracion.reporte_pagos ar where ar.empresa=em LOOP
        codigo := reg.id;
        RETURN NEXT;
    END LOOP;
    RETURN;
END
$BODY$ LANGUAGE 'plpgsql'

select ap.id,apf.numero_factura,ap.numero_operacion,ap.idcuenta,sum(apf.monto) as total 
from administracion.reporte_pagos ap inner join administracion.reporte_pago_factura apf  on ap.id=apf.idpago 
GROUP by ap.id,ap.numero_operacion,ap.idcuenta,apf.numero_factura
ORDER BY  ap.id DESC;

CREATE VIEW conciliacion.v_cociliacionreporte as (SELECT * FROM conciliacion.conciliacion_reporte cr INNER JOIN conciliacion.conciliacion_reportepago crp ON cr.id=crp.id_reporte);
CREATE SEQUENCE user_id_seq;
ALTER TABLE user ALTER user_id SET DEFAULT NEXTVAL('user_id_seq');

UPDATE administracion.reporte_pagos as rps
        set estatus_rep=2,
            movimiento=(select idd from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=".$empresa."' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and  (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta and ap.id=rps.id )
        where 
        empresa='".$empresa."'  and
        rps.id in 
       (select ap.id from dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,referencia,monto, cuenta from bancos.movimientos where usuario=".$empresa."' ) as (idd integer,referencia varchar, monto float, cuenta integer) INNER JOIN administracion.reporte_pagos ap on ap.numero_operacion=referencia and  (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id)=monto and cuenta=idcuenta ) and estatus_rep <> 2 
       RETURNING rps.id

  SELECT pg_catalog.set_config('search_path', 'public', false);

 update administracion.reporte_pagos set fecha_pago='2019-03-01' where id in(116,117,118,150,119,120,121);
update administracion.reporte_pagos set fecha_pago='2019-03-20' where id in(122);
 update administracion.reporte_pagos set fecha_pago='2019-03-01' where id in(123,124);
 update administracion.reporte_pagos set fecha_pago='2019-08-01' where id in(125);
 update administracion.reporte_pagos set fecha_pago='2019-04-24' where id in(126);
 update administracion.reporte_pagos set fecha_pago='2019-01-04' where id in(158,159);
 update administracion.reporte_pagos set fecha_pago='2019-01-07' where id in(160);
 update administracion.reporte_pagos set fecha_pago='2019-01-07' where id in(160,161);
 update administracion.reporte_pagos set fecha_pago='2019-01-14' where id in(162,163,164,165);

ALTER TABLE administracion.reporte_pagos DROP COLUMN fecha_pago;
ALTER TABLE administracion.reporte_pagos ADD COLUMN fecha_pago timestamp with time zone;


SELECT 1 FROM administracion.reporte_pagos ap where empresa=$array['empresa'] and idcuenta=$array['cuenta'] and fecha_pago=$array['fecha'] and numero_operacion=$array['numOperacion'] and (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ap.id group by idpago) = $array['MontoTotal']";

"
SELECT * FROM dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT total_c,total_nc, total_ncm,id_pago from conciliacion.v_cociliacionreporte where usuario=6 and id=6' ) as (total_c INTEGER, total_nc INTEGER,total_ncm INTEGER, id_pago INTEGER ) ;

CREATE VIEW conciliacion.v_conciliacionreportes as (
SELECT * FROM dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,total_c,total_nc, total_ncm,id_pago from conciliacion.v_cociliacionreporte' ) as (id_reporte INTEGER,total_c INTEGER, total_nc INTEGER,total_ncm INTEGER, id_pago INTEGER ) INNER JOIN administracion.reporte_pagos ar ON id_pago=ar.id );

CREATE VIEW conciliacion.v_conciliacionreportes_resm as (
SELECT idcuenta,banco,count(*) as total,empresa,cuenta FROM dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id, razon_comercial, cuenta  from  bancos.v_cuenta_descripcion ' ) as (id_cuenta INTEGER,banco varchar,cuenta varchar) INNER JOIN conciliacion.v_conciliacionreportes ON id_cuenta=idcuenta  group by idcuenta,banco,empresa, cuenta);


SELECT * FROM dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id  bancos.v_movimientoBanescoConciliar ' ) as (id_cuenta INTEGER);


SELECT *,DATEADD(DAY,5,fecha) as fecha_top FROM dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+', 'SELECT id,cuenta,codigo_trans,cedula_trans,monto,fecha  from bancos.v_movimientobanescoconciliar;' ) as (id_cuenta INTEGER, cuenta integer, codigo_trans varchar(30),cedula_trans varchar,monto float, fecha date ) INNER JOIN administracion.reporte_pagos ar on cuenta=ar.idcuenta and cedula_trans=ar.doc where ar.movimiento=0 and (SELECT sum(monto) from administracion.reporte_pago_factura where idpago=ar.id)=monto  ;