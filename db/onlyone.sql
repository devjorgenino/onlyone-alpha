--
-- PostgreSQL database dump
--

-- Dumped from database version 11.2
-- Dumped by pg_dump version 11.2

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: bancos; Type: SCHEMA; Schema: -; Owner: geekhack
--

CREATE SCHEMA bancos;


ALTER SCHEMA bancos OWNER TO geekhack;

--
-- Name: conciliacion; Type: SCHEMA; Schema: -; Owner: geekhack
--

CREATE SCHEMA conciliacion;


ALTER SCHEMA conciliacion OWNER TO geekhack;

--
-- Name: maestros; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA maestros;


ALTER SCHEMA maestros OWNER TO postgres;

--
-- Name: seguridad; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA seguridad;


ALTER SCHEMA seguridad OWNER TO postgres;

--
-- Name: dblink; Type: EXTENSION; Schema: -; Owner: 
--

CREATE EXTENSION IF NOT EXISTS dblink WITH SCHEMA public;


--
-- Name: EXTENSION dblink; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION dblink IS 'connect to other PostgreSQL databases from within a database';


--
-- Name: sp_actualizaremailpsw(integer, integer, text); Type: FUNCTION; Schema: seguridad; Owner: postgres
--

CREATE FUNCTION seguridad.sp_actualizaremailpsw(cod integer, id integer, psw text) RETURNS integer
    LANGUAGE plpgsql
    AS $$

BEGIN

	case cod

		when 0 then

			update seguridad.usuarios set

				contrasena = psw,

				cambio_pass = false

			where _id=id;

			return 1;

		when 1 then

			update seguridad.usuarios set

				contrasena = psw,

				cambio_pass = true

			where _id=id;

			return 1;

		else

			return 0;

	end case;

END;

$$;


ALTER FUNCTION seguridad.sp_actualizaremailpsw(cod integer, id integer, psw text) OWNER TO postgres;

--
-- Name: sp_registrarusarioredes(text, text, text, text); Type: FUNCTION; Schema: seguridad; Owner: postgres
--

CREATE FUNCTION seguridad.sp_registrarusarioredes(nomb text, ape text, idred text, redsocial text) RETURNS integer
    LANGUAGE plpgsql
    AS $$

DECLARE

 valor integer;

 idUsu integer;

BEGIN

	case redSocial

		when 'face' then

			select count(*) into valor from seguridad.redes where facebook=idRed;

			if valor = 0 then

				insert into seguridad.usuarios (nombre,apellido,email,contrasena,idrol,idstatus,fecharegistro,cambio_pass)

				values(nomb,ape,'','',2,1,current_timestamp,true);

 				idUsu:= lastval();

				insert into seguridad.redes (facebook,linkedin,idusuario)

				values(idRed,'',idUsu);

				return idUsu;

			else

				select idusuario into idUsu from seguridad.redes where facebook=idRed;

				return idUsu;

			end if;

		when 'link' then

			select count(*) into valor from seguridad.redes where linkedin=idRed;

			if valor = 0 then

				insert into seguridad.usuarios (nombre,apellido,email,contrasena,idrol,idstatus,fecharegistro,cambio_pass)

				values(nomb,ape,'','',2,1,current_timestamp,true);

 				idUsu:= lastval();

				insert into seguridad.redes (facebook,linkedin,idusuario)

				values('',idRed,idUsu);

				return idUsu;

			else

				select idusuario into idUsu from seguridad.redes where linkedin=idRed;

				return idUsu;

			end if;

		else

			return -1;

	end case;

END;

$$;


ALTER FUNCTION seguridad.sp_registrarusarioredes(nomb text, ape text, idred text, redsocial text) OWNER TO postgres;

SET default_tablespace = '';

SET default_with_oids = false;

--
-- Name: bancos; Type: TABLE; Schema: bancos; Owner: geekhack
--

CREATE TABLE bancos.bancos (
    id integer NOT NULL,
    razon_comercial character varying(100),
    razon_social character varying(100),
    rif character varying(20),
    "idCiudad" integer,
    "idPais" smallint,
    direccion text,
    "idContacto" integer,
    estatus smallint,
    fecha_creacion timestamp with time zone DEFAULT now(),
    activo boolean DEFAULT false,
    codigo text,
    tipo integer
);


ALTER TABLE bancos.bancos OWNER TO geekhack;

--
-- Name: COLUMN bancos.codigo; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.bancos.codigo IS 'codigo del banco';


--
-- Name: COLUMN bancos.tipo; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.bancos.tipo IS 'tipo de bancos virtual 1 fisico 2';


--
-- Name: bancos_id_seq; Type: SEQUENCE; Schema: bancos; Owner: geekhack
--

CREATE SEQUENCE bancos.bancos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE bancos.bancos_id_seq OWNER TO geekhack;

--
-- Name: bancos_id_seq; Type: SEQUENCE OWNED BY; Schema: bancos; Owner: geekhack
--

ALTER SEQUENCE bancos.bancos_id_seq OWNED BY bancos.bancos.id;


--
-- Name: categorias; Type: TABLE; Schema: bancos; Owner: geekhack
--

CREATE TABLE bancos.categorias (
    id integer NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    titulo character varying(50),
    descripcion character varying(150),
    activo boolean,
    estatus integer,
    fecha_creacion timestamp with time zone DEFAULT now(),
    icono character varying(200),
    grupo character varying(20)
);


ALTER TABLE bancos.categorias OWNER TO geekhack;

--
-- Name: COLUMN categorias.estatus; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.categorias.estatus IS 'id estatus categoria';


--
-- Name: categorias_id_seq; Type: SEQUENCE; Schema: bancos; Owner: geekhack
--

CREATE SEQUENCE bancos.categorias_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE bancos.categorias_id_seq OWNER TO geekhack;

--
-- Name: categorias_id_seq; Type: SEQUENCE OWNED BY; Schema: bancos; Owner: geekhack
--

ALTER SEQUENCE bancos.categorias_id_seq OWNED BY bancos.categorias.id;


--
-- Name: cuentas; Type: TABLE; Schema: bancos; Owner: geekhack
--

CREATE TABLE bancos.cuentas (
    id integer NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    estatus integer,
    fecha_creacion timestamp with time zone DEFAULT now(),
    fecha_mod date,
    activo boolean,
    numero character varying(30),
    aba character varying(10),
    iban character varying(40),
    bic character varying(40),
    tipo integer,
    divisa smallint,
    banco integer,
    saldo_inicial double precision,
    titulo character varying(50),
    saldo real,
    fecha_saldo date,
    swift character varying(20),
    usuario integer
);


ALTER TABLE bancos.cuentas OWNER TO geekhack;

--
-- Name: COLUMN cuentas.estatus; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.cuentas.estatus IS 'id estatus cuenta';


--
-- Name: COLUMN cuentas.tipo; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.cuentas.tipo IS 'id tipo cuenta';


--
-- Name: COLUMN cuentas.divisa; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.cuentas.divisa IS 'id divisa';


--
-- Name: COLUMN cuentas.banco; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.cuentas.banco IS 'id banco';


--
-- Name: COLUMN cuentas.usuario; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.cuentas.usuario IS 'id usuario';


--
-- Name: cuentas_id_seq; Type: SEQUENCE; Schema: bancos; Owner: geekhack
--

CREATE SEQUENCE bancos.cuentas_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE bancos.cuentas_id_seq OWNER TO geekhack;

--
-- Name: cuentas_id_seq; Type: SEQUENCE OWNED BY; Schema: bancos; Owner: geekhack
--

ALTER SEQUENCE bancos.cuentas_id_seq OWNED BY bancos.cuentas.id;


--
-- Name: movimientos; Type: TABLE; Schema: bancos; Owner: geekhack
--

CREATE TABLE bancos.movimientos (
    id bigint NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    fecha_creacion timestamp with time zone DEFAULT now(),
    fecha date,
    monto double precision,
    divisa integer,
    tipo integer,
    operacion character varying(50),
    descripcion character varying(150),
    cuenta integer,
    usuario integer,
    aux integer DEFAULT 0 NOT NULL,
    referencia_2 character varying
);


ALTER TABLE bancos.movimientos OWNER TO geekhack;

--
-- Name: COLUMN movimientos.cuenta; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.movimientos.cuenta IS 'id cuenta';


--
-- Name: COLUMN movimientos.usuario; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.movimientos.usuario IS 'id usuario';


--
-- Name: movimientos_id_seq; Type: SEQUENCE; Schema: bancos; Owner: geekhack
--

CREATE SEQUENCE bancos.movimientos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE bancos.movimientos_id_seq OWNER TO geekhack;

--
-- Name: movimientos_id_seq; Type: SEQUENCE OWNED BY; Schema: bancos; Owner: geekhack
--

ALTER SEQUENCE bancos.movimientos_id_seq OWNED BY bancos.movimientos.id;


--
-- Name: movimientos_info; Type: TABLE; Schema: bancos; Owner: geekhack
--

CREATE TABLE bancos.movimientos_info (
    id bigint NOT NULL,
    categoria integer,
    subcategoria integer,
    titular bigint,
    nota text,
    estatus integer,
    activo boolean,
    fecha_creacion timestamp with time zone DEFAULT now()
);


ALTER TABLE bancos.movimientos_info OWNER TO geekhack;

--
-- Name: COLUMN movimientos_info.titular; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.movimientos_info.titular IS 'id del titular que emite o recibe el monto';


--
-- Name: COLUMN movimientos_info.estatus; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.movimientos_info.estatus IS 'id estatus movimiento';


--
-- Name: subcategorias; Type: TABLE; Schema: bancos; Owner: geekhack
--

CREATE TABLE bancos.subcategorias (
    id integer DEFAULT nextval('bancos.categorias_id_seq'::regclass) NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    titulo character varying(50),
    descripcion character varying(150),
    categoria integer,
    estatus integer,
    activo boolean,
    fecha_creacion timestamp with time zone DEFAULT now()
);


ALTER TABLE bancos.subcategorias OWNER TO geekhack;

--
-- Name: COLUMN subcategorias.categoria; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.subcategorias.categoria IS 'id categoria padre';


--
-- Name: tipos; Type: TABLE; Schema: bancos; Owner: geekhack
--

CREATE TABLE bancos.tipos (
    id integer NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    grupo character varying(10),
    tipo character varying(20),
    descripcion character varying(150),
    fecha_creacion timestamp with time zone DEFAULT now()
);


ALTER TABLE bancos.tipos OWNER TO geekhack;

--
-- Name: COLUMN tipos.grupo; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.tipos.grupo IS 'cuenta/movimiento/';


--
-- Name: tipos_id_seq; Type: SEQUENCE; Schema: bancos; Owner: geekhack
--

CREATE SEQUENCE bancos.tipos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE bancos.tipos_id_seq OWNER TO geekhack;

--
-- Name: tipos_id_seq; Type: SEQUENCE OWNED BY; Schema: bancos; Owner: geekhack
--

ALTER SEQUENCE bancos.tipos_id_seq OWNED BY bancos.tipos.id;


--
-- Name: titulares; Type: TABLE; Schema: bancos; Owner: geekhack
--

CREATE TABLE bancos.titulares (
    id bigint NOT NULL,
    tipo integer,
    nombre character varying(100),
    apellido character varying(100),
    rif character varying(20),
    telefono character varying(20),
    email character varying(50),
    estatus smallint,
    activo boolean,
    "idCiudad" integer,
    "idPais" smallint,
    zona_postal character varying(20),
    fecha_creacion timestamp with time zone DEFAULT now(),
    usuario integer
);


ALTER TABLE bancos.titulares OWNER TO geekhack;

--
-- Name: COLUMN titulares.tipo; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.titulares.tipo IS 'id tipo titular (juridico/natural)';


--
-- Name: COLUMN titulares.nombre; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.titulares.nombre IS 'nombre o razon comercial';


--
-- Name: COLUMN titulares.apellido; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.titulares.apellido IS 'apellido o razon social';


--
-- Name: COLUMN titulares.rif; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.titulares.rif IS 'numero de identificacion fiscal';


--
-- Name: COLUMN titulares.estatus; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.titulares.estatus IS 'id estatus titular';


--
-- Name: COLUMN titulares.usuario; Type: COMMENT; Schema: bancos; Owner: geekhack
--

COMMENT ON COLUMN bancos.titulares.usuario IS 'id usuario';


--
-- Name: titulares_id_seq; Type: SEQUENCE; Schema: bancos; Owner: geekhack
--

CREATE SEQUENCE bancos.titulares_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE bancos.titulares_id_seq OWNER TO geekhack;

--
-- Name: titulares_id_seq; Type: SEQUENCE OWNED BY; Schema: bancos; Owner: geekhack
--

ALTER SEQUENCE bancos.titulares_id_seq OWNED BY bancos.titulares.id;


--
-- Name: titulares_tipo_seq; Type: SEQUENCE; Schema: bancos; Owner: geekhack
--

CREATE SEQUENCE bancos.titulares_tipo_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE bancos.titulares_tipo_seq OWNER TO geekhack;

--
-- Name: titulares_tipo_seq; Type: SEQUENCE OWNED BY; Schema: bancos; Owner: geekhack
--

ALTER SEQUENCE bancos.titulares_tipo_seq OWNED BY bancos.titulares.tipo;


--
-- Name: v_bancos4; Type: VIEW; Schema: bancos; Owner: geekhack
--

CREATE VIEW bancos.v_bancos4 AS
 SELECT cuentas.id,
    concat(( SELECT bancos.razon_comercial
           FROM bancos.bancos
          WHERE (bancos.id = cuentas.banco)), ' ', "substring"((cuentas.referencia)::text, 17, 4)) AS cuenta_detallada
   FROM bancos.cuentas;


ALTER TABLE bancos.v_bancos4 OWNER TO geekhack;

--
-- Name: v_bancosbod; Type: VIEW; Schema: bancos; Owner: postgres
--

CREATE VIEW bancos.v_bancosbod AS
 SELECT cuentas.id,
    concat("substring"((cuentas.numero)::text, 13, 3), '**', "substring"((cuentas.numero)::text, 18, 3)) AS codigo,
    cuentas.banco,
    cuentas.usuario
   FROM bancos.cuentas
  WHERE ((cuentas.codigo)::text = '0116'::text);


ALTER TABLE bancos.v_bancosbod OWNER TO postgres;

--
-- Name: v_bancosmercantil; Type: VIEW; Schema: bancos; Owner: postgres
--

CREATE VIEW bancos.v_bancosmercantil AS
 SELECT cuentas.id,
    "substring"((cuentas.numero)::text, 11, 10) AS codigo,
    cuentas.banco,
    cuentas.usuario
   FROM bancos.cuentas
  WHERE ((cuentas.codigo)::text = '0105'::text);


ALTER TABLE bancos.v_bancosmercantil OWNER TO postgres;

--
-- Name: productos; Type: TABLE; Schema: maestros; Owner: geekhack
--

CREATE TABLE maestros.productos (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    activo boolean DEFAULT true NOT NULL
);


ALTER TABLE maestros.productos OWNER TO geekhack;

--
-- Name: v_cuenta_descripcion; Type: VIEW; Schema: bancos; Owner: postgres
--

CREATE VIEW bancos.v_cuenta_descripcion AS
 SELECT cuentas.id,
        CASE
            WHEN (cuentas.tipo = 1) THEN ("substring"((cuentas.numero)::text, 17, 4))::character varying
            WHEN (cuentas.tipo = 2) THEN ("substring"((cuentas.numero)::text, 17, 4))::character varying
            WHEN (cuentas.tipo = 3) THEN ("substring"((cuentas.numero)::text, 9, 4))::character varying
            WHEN (cuentas.tipo = 4) THEN ("substring"((cuentas.numero)::text, 9, 4))::character varying
            ELSE cuentas.numero
        END AS cuenta,
    bancos.razon_comercial,
    bancos.id AS idb,
    cuentas.tipo,
    cuentas.usuario,
    ( SELECT productos.nombre
           FROM maestros.productos
          WHERE (productos.id = cuentas.tipo)) AS producto
   FROM (bancos.bancos
     JOIN bancos.cuentas ON ((bancos.id = cuentas.banco)));


ALTER TABLE bancos.v_cuenta_descripcion OWNER TO postgres;

--
-- Name: v_maestrobanco; Type: VIEW; Schema: bancos; Owner: postgres
--

CREATE VIEW bancos.v_maestrobanco AS
 SELECT banco.id AS idbanco,
    banco.razon_comercial AS nombrecomercial,
    banco.razon_social AS rasonsocial,
    banco.rif AS rifbanco,
    banco.direccion AS direccionbanco,
    banco.estatus AS estatubanco,
    banco.fecha_creacion AS fechacreacion,
    banco.activo AS activobanco,
    banco.codigo AS codbanco
   FROM bancos.bancos banco
  ORDER BY banco.razon_comercial;


ALTER TABLE bancos.v_maestrobanco OWNER TO postgres;

--
-- Name: v_movimientobanescoconciliar; Type: VIEW; Schema: bancos; Owner: geekhack
--

CREATE VIEW bancos.v_movimientobanescoconciliar AS
 SELECT "substring"((bm.descripcion)::text, 8, 4) AS codigo_trans,
    upper("substring"((bm.descripcion)::text, 13, 10)) AS cedula_trans,
    bm.id,
    bm.codigo,
    bm.referencia,
    bm.fecha_creacion,
    bm.fecha,
    bm.monto,
    bm.divisa,
    bm.tipo,
    bm.operacion,
    bm.descripcion,
    bm.cuenta,
    bm.usuario,
    bm.aux,
    bm.referencia_2
   FROM bancos.movimientos bm
  WHERE (((bm.descripcion)::text ~~ '%trf.ob%'::text) AND (( SELECT cuentas.banco
           FROM bancos.cuentas
          WHERE (cuentas.id = bm.cuenta)) = 2));


ALTER TABLE bancos.v_movimientobanescoconciliar OWNER TO geekhack;

--
-- Name: usuarios_id_seq; Type: SEQUENCE; Schema: seguridad; Owner: postgres
--

CREATE SEQUENCE seguridad.usuarios_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.usuarios_id_seq OWNER TO postgres;

--
-- Name: usuarios; Type: TABLE; Schema: seguridad; Owner: postgres
--

CREATE TABLE seguridad.usuarios (
    id integer DEFAULT nextval('seguridad.usuarios_id_seq'::regclass) NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    nombre character varying(50),
    apellido character varying(50),
    estatus smallint,
    activo boolean DEFAULT false,
    passwd character varying(50),
    email character varying(100),
    telefono character varying(20),
    ciudad integer,
    pais integer,
    zona_postal character varying(20),
    fecha_creacion timestamp with time zone DEFAULT now()
);


ALTER TABLE seguridad.usuarios OWNER TO postgres;

--
-- Name: COLUMN usuarios.referencia; Type: COMMENT; Schema: seguridad; Owner: postgres
--

COMMENT ON COLUMN seguridad.usuarios.referencia IS 'equivalente a nombre de usuario (username)';


--
-- Name: v_usuariocuenta; Type: VIEW; Schema: bancos; Owner: postgres
--

CREATE VIEW bancos.v_usuariocuenta AS
 SELECT cuenta.id AS idcuenta,
    cuenta.codigo AS cod,
    cuenta.referencia,
    cuenta.estatus AS estatu,
    cuenta.fecha_creacion AS fechcreacion,
    cuenta.fecha_mod AS fechmod,
    cuenta.activo,
    cuenta.numero,
    cuenta.aba,
    cuenta.iban,
    cuenta.bic,
    cuenta.tipo,
    cuenta.divisa,
    cuenta.saldo_inicial AS saldoinicial,
    cuenta.titulo,
    cuenta.saldo,
    cuenta.fecha_saldo AS fechsaldo,
    cuenta.swift,
    banco.id AS idbanco,
    banco.razon_comercial AS nombrebanco,
    usuario.id AS idusuario,
    usuario.nombre AS nombreusuario
   FROM ((bancos.cuentas cuenta
     JOIN seguridad.usuarios usuario ON ((cuenta.usuario = usuario.id)))
     JOIN bancos.bancos banco ON ((cuenta.banco = banco.id)))
  ORDER BY banco.razon_comercial;


ALTER TABLE bancos.v_usuariocuenta OWNER TO postgres;

--
-- Name: v_usuariomovimiento; Type: VIEW; Schema: bancos; Owner: geekhack
--

CREATE VIEW bancos.v_usuariomovimiento WITH (security_barrier='false') AS
 SELECT movimiento.id AS idmovimiento,
    movimiento.codigo AS codigomovimiento,
    movimiento.referencia AS referenciamovimiento,
    movimiento.fecha_creacion AS fechcreacionmovimiento,
    movimiento.fecha AS fechmovimiento,
    movimiento.monto AS montomovimiento,
    movimiento.divisa AS divisamovimiento,
    movimiento.operacion AS operacionmovimiento,
    movimiento.descripcion AS descripcionmovimiento,
    movimiento.tipo AS idcategoria,
    cuenta.id AS idcuenta,
    cuenta.numero AS numerocuenta,
    cuenta.banco AS idbanco,
    movimiento.usuario AS idusuario,
    info.subcategoria AS idsubcategoria,
    info.nota,
    ( SELECT bancos.razon_social
           FROM bancos.bancos
          WHERE (bancos.id = cuenta.banco)) AS nombrebanco,
    ( SELECT categorias.titulo
           FROM bancos.categorias
          WHERE (categorias.id = movimiento.tipo)) AS titulocategoria,
    ( SELECT subcategorias.titulo
           FROM bancos.subcategorias
          WHERE (subcategorias.id = info.subcategoria)) AS titulosubcategoria
   FROM ((bancos.movimientos movimiento
     JOIN bancos.movimientos_info info ON ((info.id = movimiento.id)))
     JOIN bancos.cuentas cuenta ON ((cuenta.id = movimiento.cuenta)))
  ORDER BY movimiento.id DESC;


ALTER TABLE bancos.v_usuariomovimiento OWNER TO geekhack;

--
-- Name: conciliacion_reporte; Type: TABLE; Schema: conciliacion; Owner: geekhack
--

CREATE TABLE conciliacion.conciliacion_reporte (
    id integer NOT NULL,
    fecha_creacion time with time zone DEFAULT now() NOT NULL,
    descripcion character varying(100),
    usuario integer NOT NULL,
    total_c integer NOT NULL,
    total_nc integer NOT NULL,
    total_ncm integer NOT NULL
);


ALTER TABLE conciliacion.conciliacion_reporte OWNER TO geekhack;

--
-- Name: conciliacion_reportepago; Type: TABLE; Schema: conciliacion; Owner: geekhack
--

CREATE TABLE conciliacion.conciliacion_reportepago (
    id integer NOT NULL,
    id_reporte integer NOT NULL,
    estatus boolean DEFAULT true NOT NULL,
    id_pago integer NOT NULL,
    usuario integer NOT NULL
);


ALTER TABLE conciliacion.conciliacion_reportepago OWNER TO geekhack;

--
-- Name: conciliacion_reportePago_id_reporte_seq; Type: SEQUENCE; Schema: conciliacion; Owner: geekhack
--

CREATE SEQUENCE conciliacion."conciliacion_reportePago_id_reporte_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE conciliacion."conciliacion_reportePago_id_reporte_seq" OWNER TO geekhack;

--
-- Name: conciliacion_reportePago_id_reporte_seq; Type: SEQUENCE OWNED BY; Schema: conciliacion; Owner: geekhack
--

ALTER SEQUENCE conciliacion."conciliacion_reportePago_id_reporte_seq" OWNED BY conciliacion.conciliacion_reportepago.id_reporte;


--
-- Name: conciliacion_reportePago_id_seq; Type: SEQUENCE; Schema: conciliacion; Owner: geekhack
--

CREATE SEQUENCE conciliacion."conciliacion_reportePago_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE conciliacion."conciliacion_reportePago_id_seq" OWNER TO geekhack;

--
-- Name: conciliacion_reportePago_id_seq; Type: SEQUENCE OWNED BY; Schema: conciliacion; Owner: geekhack
--

ALTER SEQUENCE conciliacion."conciliacion_reportePago_id_seq" OWNED BY conciliacion.conciliacion_reportepago.id;


--
-- Name: conciliacion_reporte_total_nc_seq; Type: SEQUENCE; Schema: conciliacion; Owner: geekhack
--

CREATE SEQUENCE conciliacion.conciliacion_reporte_total_nc_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE conciliacion.conciliacion_reporte_total_nc_seq OWNER TO geekhack;

--
-- Name: conciliacion_reporte_total_nc_seq; Type: SEQUENCE OWNED BY; Schema: conciliacion; Owner: geekhack
--

ALTER SEQUENCE conciliacion.conciliacion_reporte_total_nc_seq OWNED BY conciliacion.conciliacion_reporte.total_nc;


--
-- Name: conciliacion_reportepago_id_pago_seq; Type: SEQUENCE; Schema: conciliacion; Owner: geekhack
--

CREATE SEQUENCE conciliacion.conciliacion_reportepago_id_pago_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE conciliacion.conciliacion_reportepago_id_pago_seq OWNER TO geekhack;

--
-- Name: conciliacion_reportepago_id_pago_seq; Type: SEQUENCE OWNED BY; Schema: conciliacion; Owner: geekhack
--

ALTER SEQUENCE conciliacion.conciliacion_reportepago_id_pago_seq OWNED BY conciliacion.conciliacion_reportepago.id_pago;


--
-- Name: reporte_conciliacion_id_seq; Type: SEQUENCE; Schema: conciliacion; Owner: geekhack
--

CREATE SEQUENCE conciliacion.reporte_conciliacion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE conciliacion.reporte_conciliacion_id_seq OWNER TO geekhack;

--
-- Name: reporte_conciliacion_id_seq; Type: SEQUENCE OWNED BY; Schema: conciliacion; Owner: geekhack
--

ALTER SEQUENCE conciliacion.reporte_conciliacion_id_seq OWNED BY conciliacion.conciliacion_reporte.id;


--
-- Name: v_cociliacionreporte; Type: VIEW; Schema: conciliacion; Owner: geekhack
--

CREATE VIEW conciliacion.v_cociliacionreporte AS
 SELECT cr.id,
    cr.fecha_creacion,
    cr.descripcion,
    cr.usuario,
    cr.total_c,
    cr.total_nc,
    cr.total_ncm,
    crp.id_pago
   FROM (conciliacion.conciliacion_reporte cr
     JOIN conciliacion.conciliacion_reportepago crp ON ((cr.id = crp.id_reporte)));


ALTER TABLE conciliacion.v_cociliacionreporte OWNER TO geekhack;

--
-- Name: ciudades; Type: TABLE; Schema: maestros; Owner: geekhack
--

CREATE TABLE maestros.ciudades (
    id integer NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    nombre character varying(50),
    descripcion character varying(100),
    estatus smallint,
    activo boolean,
    "idPais" integer,
    estado integer NOT NULL
);


ALTER TABLE maestros.ciudades OWNER TO geekhack;

--
-- Name: COLUMN ciudades.estatus; Type: COMMENT; Schema: maestros; Owner: geekhack
--

COMMENT ON COLUMN maestros.ciudades.estatus IS 'id estatus ciudad';


--
-- Name: ciudades_id_seq; Type: SEQUENCE; Schema: maestros; Owner: geekhack
--

CREATE SEQUENCE maestros.ciudades_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.ciudades_id_seq OWNER TO geekhack;

--
-- Name: ciudades_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: geekhack
--

ALTER SEQUENCE maestros.ciudades_id_seq OWNED BY maestros.ciudades.id;


--
-- Name: divisas; Type: TABLE; Schema: maestros; Owner: geekhack
--

CREATE TABLE maestros.divisas (
    id integer NOT NULL,
    nombre character varying(100) NOT NULL,
    nombreiso character varying(30) NOT NULL,
    codigo character varying(10) NOT NULL,
    simbolo character varying(10) NOT NULL,
    tipo character varying(10) DEFAULT 'fisica'::character varying NOT NULL,
    activo boolean DEFAULT false NOT NULL
);


ALTER TABLE maestros.divisas OWNER TO geekhack;

--
-- Name: divisas_id_seq; Type: SEQUENCE; Schema: maestros; Owner: geekhack
--

CREATE SEQUENCE maestros.divisas_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.divisas_id_seq OWNER TO geekhack;

--
-- Name: divisas_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: geekhack
--

ALTER SEQUENCE maestros.divisas_id_seq OWNED BY maestros.divisas.id;


--
-- Name: estados; Type: TABLE; Schema: maestros; Owner: geekhack
--

CREATE TABLE maestros.estados (
    id integer NOT NULL,
    codigo integer NOT NULL,
    nombre character varying(50) NOT NULL,
    estatus boolean DEFAULT true NOT NULL,
    idpais integer NOT NULL
);


ALTER TABLE maestros.estados OWNER TO geekhack;

--
-- Name: estados_id_seq; Type: SEQUENCE; Schema: maestros; Owner: geekhack
--

CREATE SEQUENCE maestros.estados_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.estados_id_seq OWNER TO geekhack;

--
-- Name: estados_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: geekhack
--

ALTER SEQUENCE maestros.estados_id_seq OWNED BY maestros.estados.id;


--
-- Name: funciones; Type: TABLE; Schema: maestros; Owner: postgres
--

CREATE TABLE maestros.funciones (
    _id integer NOT NULL,
    nombre text
);


ALTER TABLE maestros.funciones OWNER TO postgres;

--
-- Name: funciones_id_seq; Type: SEQUENCE; Schema: maestros; Owner: postgres
--

CREATE SEQUENCE maestros.funciones_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.funciones_id_seq OWNER TO postgres;

--
-- Name: funciones_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: postgres
--

ALTER SEQUENCE maestros.funciones_id_seq OWNED BY maestros.funciones._id;


--
-- Name: identificar_banco; Type: TABLE; Schema: maestros; Owner: geekhack
--

CREATE TABLE maestros.identificar_banco (
    id integer NOT NULL,
    descripcion character varying(500) NOT NULL,
    id_banco integer NOT NULL,
    activo boolean NOT NULL
);


ALTER TABLE maestros.identificar_banco OWNER TO geekhack;

--
-- Name: identificar_banco_id_seq; Type: SEQUENCE; Schema: maestros; Owner: geekhack
--

CREATE SEQUENCE maestros.identificar_banco_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.identificar_banco_id_seq OWNER TO geekhack;

--
-- Name: identificar_banco_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: geekhack
--

ALTER SEQUENCE maestros.identificar_banco_id_seq OWNED BY maestros.identificar_banco.id;


--
-- Name: modulos; Type: TABLE; Schema: maestros; Owner: postgres
--

CREATE TABLE maestros.modulos (
    _id integer NOT NULL,
    nombre text
);


ALTER TABLE maestros.modulos OWNER TO postgres;

--
-- Name: modulos_id_seq; Type: SEQUENCE; Schema: maestros; Owner: postgres
--

CREATE SEQUENCE maestros.modulos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.modulos_id_seq OWNER TO postgres;

--
-- Name: modulos_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: postgres
--

ALTER SEQUENCE maestros.modulos_id_seq OWNED BY maestros.modulos._id;


--
-- Name: paises; Type: TABLE; Schema: maestros; Owner: geekhack
--

CREATE TABLE maestros.paises (
    id integer NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    nombre character varying(50),
    descripcion character varying(100),
    estatus smallint,
    activo boolean
);


ALTER TABLE maestros.paises OWNER TO geekhack;

--
-- Name: productos_id_seq; Type: SEQUENCE; Schema: maestros; Owner: geekhack
--

CREATE SEQUENCE maestros.productos_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.productos_id_seq OWNER TO geekhack;

--
-- Name: productos_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: geekhack
--

ALTER SEQUENCE maestros.productos_id_seq OWNED BY maestros.productos.id;


--
-- Name: status; Type: TABLE; Schema: maestros; Owner: postgres
--

CREATE TABLE maestros.status (
    _id integer NOT NULL,
    nombre text
);


ALTER TABLE maestros.status OWNER TO postgres;

--
-- Name: status_id_seq; Type: SEQUENCE; Schema: maestros; Owner: postgres
--

CREATE SEQUENCE maestros.status_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.status_id_seq OWNER TO postgres;

--
-- Name: status_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: postgres
--

ALTER SEQUENCE maestros.status_id_seq OWNED BY maestros.status._id;


--
-- Name: configuracion; Type: TABLE; Schema: seguridad; Owner: postgres
--

CREATE TABLE seguridad.configuracion (
    _id integer NOT NULL,
    nombre text NOT NULL,
    nombre_corto text,
    rif text NOT NULL,
    telefono text,
    telefono_movil text,
    email text,
    direccion text NOT NULL,
    logo character varying(100)
);


ALTER TABLE seguridad.configuracion OWNER TO postgres;

--
-- Name: configuracion__id_seq; Type: SEQUENCE; Schema: seguridad; Owner: postgres
--

CREATE SEQUENCE seguridad.configuracion__id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.configuracion__id_seq OWNER TO postgres;

--
-- Name: configuracion__id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: postgres
--

ALTER SEQUENCE seguridad.configuracion__id_seq OWNED BY seguridad.configuracion._id;


--
-- Name: log; Type: TABLE; Schema: seguridad; Owner: geekhack
--

CREATE TABLE seguridad.log (
    id bigint NOT NULL,
    codigo character varying(30),
    referencia character varying(30),
    fecha_creacion timestamp with time zone DEFAULT now(),
    operacion character varying(30),
    tabla character varying(30),
    query text
);


ALTER TABLE seguridad.log OWNER TO geekhack;

--
-- Name: COLUMN log.operacion; Type: COMMENT; Schema: seguridad; Owner: geekhack
--

COMMENT ON COLUMN seguridad.log.operacion IS 'INSERT/UPDATE/DELETE';


--
-- Name: log_id_seq; Type: SEQUENCE; Schema: seguridad; Owner: geekhack
--

CREATE SEQUENCE seguridad.log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.log_id_seq OWNER TO geekhack;

--
-- Name: log_id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: geekhack
--

ALTER SEQUENCE seguridad.log_id_seq OWNED BY seguridad.log.id;


--
-- Name: perfil; Type: TABLE; Schema: seguridad; Owner: postgres
--

CREATE TABLE seguridad.perfil (
    _id integer NOT NULL,
    idrol integer NOT NULL,
    idmodulo integer NOT NULL,
    idfuncion integer NOT NULL
);


ALTER TABLE seguridad.perfil OWNER TO postgres;

--
-- Name: perfil_id_seq; Type: SEQUENCE; Schema: seguridad; Owner: postgres
--

CREATE SEQUENCE seguridad.perfil_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.perfil_id_seq OWNER TO postgres;

--
-- Name: perfil_id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: postgres
--

ALTER SEQUENCE seguridad.perfil_id_seq OWNED BY seguridad.perfil._id;


--
-- Name: redes; Type: TABLE; Schema: seguridad; Owner: postgres
--

CREATE TABLE seguridad.redes (
    _id integer NOT NULL,
    facebook text,
    linkedin text,
    idusuario integer NOT NULL
);


ALTER TABLE seguridad.redes OWNER TO postgres;

--
-- Name: redes__id_seq; Type: SEQUENCE; Schema: seguridad; Owner: postgres
--

CREATE SEQUENCE seguridad.redes__id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.redes__id_seq OWNER TO postgres;

--
-- Name: redes__id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: postgres
--

ALTER SEQUENCE seguridad.redes__id_seq OWNED BY seguridad.redes._id;


--
-- Name: roles; Type: TABLE; Schema: seguridad; Owner: postgres
--

CREATE TABLE seguridad.roles (
    _id integer NOT NULL,
    nombre text NOT NULL,
    idstatu integer NOT NULL
);


ALTER TABLE seguridad.roles OWNER TO postgres;

--
-- Name: roles__id_seq; Type: SEQUENCE; Schema: seguridad; Owner: postgres
--

CREATE SEQUENCE seguridad.roles__id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.roles__id_seq OWNER TO postgres;

--
-- Name: roles__id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: postgres
--

ALTER SEQUENCE seguridad.roles__id_seq OWNED BY seguridad.roles._id;


--
-- Name: bancos id; Type: DEFAULT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.bancos ALTER COLUMN id SET DEFAULT nextval('bancos.bancos_id_seq'::regclass);


--
-- Name: categorias id; Type: DEFAULT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.categorias ALTER COLUMN id SET DEFAULT nextval('bancos.categorias_id_seq'::regclass);


--
-- Name: cuentas id; Type: DEFAULT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.cuentas ALTER COLUMN id SET DEFAULT nextval('bancos.cuentas_id_seq'::regclass);


--
-- Name: movimientos id; Type: DEFAULT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.movimientos ALTER COLUMN id SET DEFAULT nextval('bancos.movimientos_id_seq'::regclass);


--
-- Name: tipos id; Type: DEFAULT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.tipos ALTER COLUMN id SET DEFAULT nextval('bancos.tipos_id_seq'::regclass);


--
-- Name: titulares id; Type: DEFAULT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.titulares ALTER COLUMN id SET DEFAULT nextval('bancos.titulares_id_seq'::regclass);


--
-- Name: conciliacion_reporte id; Type: DEFAULT; Schema: conciliacion; Owner: geekhack
--

ALTER TABLE ONLY conciliacion.conciliacion_reporte ALTER COLUMN id SET DEFAULT nextval('conciliacion.reporte_conciliacion_id_seq'::regclass);


--
-- Name: conciliacion_reportepago id; Type: DEFAULT; Schema: conciliacion; Owner: geekhack
--

ALTER TABLE ONLY conciliacion.conciliacion_reportepago ALTER COLUMN id SET DEFAULT nextval('conciliacion."conciliacion_reportePago_id_seq"'::regclass);


--
-- Name: ciudades id; Type: DEFAULT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.ciudades ALTER COLUMN id SET DEFAULT nextval('maestros.ciudades_id_seq'::regclass);


--
-- Name: divisas id; Type: DEFAULT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.divisas ALTER COLUMN id SET DEFAULT nextval('maestros.divisas_id_seq'::regclass);


--
-- Name: estados id; Type: DEFAULT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.estados ALTER COLUMN id SET DEFAULT nextval('maestros.estados_id_seq'::regclass);


--
-- Name: funciones _id; Type: DEFAULT; Schema: maestros; Owner: postgres
--

ALTER TABLE ONLY maestros.funciones ALTER COLUMN _id SET DEFAULT nextval('maestros.funciones_id_seq'::regclass);


--
-- Name: identificar_banco id; Type: DEFAULT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.identificar_banco ALTER COLUMN id SET DEFAULT nextval('maestros.identificar_banco_id_seq'::regclass);


--
-- Name: modulos _id; Type: DEFAULT; Schema: maestros; Owner: postgres
--

ALTER TABLE ONLY maestros.modulos ALTER COLUMN _id SET DEFAULT nextval('maestros.modulos_id_seq'::regclass);


--
-- Name: productos id; Type: DEFAULT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.productos ALTER COLUMN id SET DEFAULT nextval('maestros.productos_id_seq'::regclass);


--
-- Name: status _id; Type: DEFAULT; Schema: maestros; Owner: postgres
--

ALTER TABLE ONLY maestros.status ALTER COLUMN _id SET DEFAULT nextval('maestros.status_id_seq'::regclass);


--
-- Name: configuracion _id; Type: DEFAULT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.configuracion ALTER COLUMN _id SET DEFAULT nextval('seguridad.configuracion__id_seq'::regclass);


--
-- Name: log id; Type: DEFAULT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.log ALTER COLUMN id SET DEFAULT nextval('seguridad.log_id_seq'::regclass);


--
-- Name: perfil _id; Type: DEFAULT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.perfil ALTER COLUMN _id SET DEFAULT nextval('seguridad.perfil_id_seq'::regclass);


--
-- Name: redes _id; Type: DEFAULT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.redes ALTER COLUMN _id SET DEFAULT nextval('seguridad.redes__id_seq'::regclass);


--
-- Name: roles _id; Type: DEFAULT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.roles ALTER COLUMN _id SET DEFAULT nextval('seguridad.roles__id_seq'::regclass);


--
-- Data for Name: bancos; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.bancos (id, razon_comercial, razon_social, rif, "idCiudad", "idPais", direccion, "idContacto", estatus, fecha_creacion, activo, codigo, tipo) FROM stdin;
2	Banesco	Banesco Banco Universal	J-07013380-5	\N	\N	\N	\N	1	2019-03-31 11:08:13.925663-04	t	0134	1
1	Mercantil Banco	Mercantil	J-00002961-0	\N	\N	\N	\N	1	2019-03-31 11:07:30.495798-04	t	0105	1
3	BNC	banco nacional de credito	226254452542	1	1	centro	1	1	2019-05-14 12:35:27.834138-04	t	0191	1
4	banco occidental de descuento	bod	2343242	1	1	centro	1	1	2019-05-14 12:39:58.059315-04	t	0116	1
5	LocalBitcoins	 Localethereum	000000	1	1	https://localbitcoins.com/	1	1	2019-05-30 10:55:01.933269-04	t	LB00	2
7	LocalEthereum	LocalEthereum	0000000	1	1	https://localethereum.com/es/	1	1	2019-05-30 10:56:51.597613-04	t	LE00	2
\.


--
-- Data for Name: categorias; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.categorias (id, codigo, referencia, titulo, descripcion, activo, estatus, fecha_creacion, icono, grupo) FROM stdin;
1	ING	ingreso	Ingresos	\N	t	1	2019-04-08 09:28:32.217027-04	\N	movimientos
2	EGR	egreso	Egreso	\N	t	1	2019-04-08 09:28:32.217027-04	\N	movimientos
\.


--
-- Data for Name: cuentas; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.cuentas (id, codigo, referencia, estatus, fecha_creacion, fecha_mod, activo, numero, aba, iban, bic, tipo, divisa, banco, saldo_inicial, titulo, saldo, fecha_saldo, swift, usuario) FROM stdin;
129	0134	01340000000000000001	1	2019-08-09 10:40:23.989396-04	2019-08-09	t	01340000000000000001	aba	iban	bic	1	1	2	100000	titulos	100000	2019-08-09	3333	1
130	0105	01050000000000000002	1	2019-08-09 10:41:17.229063-04	2019-08-09	t	01050000000000000002	aba	iban	bic	1	1	1	100000	titulos	100000	2019-08-09	3333	1
131	0191	01910000000000000003	1	2019-08-09 10:41:38.868754-04	2019-08-09	t	01910000000000000003	aba	iban	bic	1	1	3	100000	titulos	100000	2019-08-09	3333	1
132	0116	01160000000000000004	1	2019-08-09 10:41:55.341988-04	2019-08-09	t	01160000000000000004	aba	iban	bic	1	1	4	100000	titulos	100000	2019-08-09	3333	1
133	0191	01910161491100038289	1	2019-08-09 19:29:37.650088-04	2019-08-09	t	01910161491100038289	aba	iban	bic	1	1	3	5105.69999999999982	titulos	5105.7002	2019-08-09	3333	6
134	0116	01160001405101027456	1	2019-08-10 20:36:42.997335-04	2019-08-11	t	01160001405101027456	aba	iban	bic	1	1	4	1636.42000000000007	titulos	1636.42004	2019-08-11	3333	6
135	0134	01341194290003000689	1	2019-08-12 14:16:07.484017-04	2019-08-12	t	01341194290003000689	aba	iban	bic	1	1	2	5000	titulos	5000	2019-08-12	3333	6
136	0105	01050001423101024025	1	2019-08-12 15:31:21.412723-04	2019-08-12	t	01050001423101024025	aba	iban	bic	1	1	1	10000.3400000000001	titulos	10000.3398	2019-08-12	3333	6
137	0105	01050001400102070999	1	2019-08-14 15:11:54.002616-04	2019-08-14	t	01050001400102070999	aba	iban	bic	1	1	1	1044726.60999999999	titulos	1044726.62	2019-08-14	3333	6
138	0134	01340000000000000001	1	2019-08-15 08:52:00.080608-04	2019-08-15	t	01340000000000000001	aba	iban	bic	1	3	2	100000	titulos	100000	2019-08-15	3333	8
139	0105	01050000000000000002	1	2019-08-15 08:52:22.239335-04	2019-08-15	t	01050000000000000002	aba	iban	bic	1	3	1	1000000	titulos	1000000	2019-08-15	3333	8
140	0191	01910000000000000003	1	2019-08-15 08:52:42.480024-04	2019-08-15	t	01910000000000000003	aba	iban	bic	1	1	3	1000000	titulos	1000000	2019-08-15	3333	8
141	0116	01160000000000000004	1	2019-08-15 08:52:59.700935-04	2019-08-15	t	01160000000000000004	aba	iban	bic	1	3	4	100000	titulos	100000	2019-08-15	3333	8
\.


--
-- Data for Name: movimientos; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.movimientos (id, codigo, referencia, fecha_creacion, fecha, monto, divisa, tipo, operacion, descripcion, cuenta, usuario, aux, referencia_2) FROM stdin;
63971	00000065661	00000065661	2019-08-22 09:59:08.472543-04	2019-07-22	20000	1	1	operacion	trf.ob 0105 v012397130 blanco garcia jua 3463	129	1	0	00000065661
63972	00000496339	00000496339	2019-08-22 09:59:08.472543-04	2019-07-22	40000	1	1	operacion	trf.ob 0191 v013408559 garcia otero jose 3463	129	1	0	00000496339
63973	20356329135	20356329135	2019-08-22 09:59:08.472543-04	2019-07-22	-50000	1	2	operacion	banesco pago movil	129	1	0	20356329135
63974	20356329135	20356329135	2019-08-22 09:59:08.472543-04	2019-07-22	-150	1	2	operacion	banesco pago movil	129	1	0	20356329135
63975	02460408852	02460408852	2019-08-22 09:59:08.472543-04	2019-07-22	20000	1	1	operacion	trf.mb 0134 v009644554 villegas silva jo 3463	129	1	0	02460408852
63976	02462985816	02462985816	2019-08-22 09:59:08.472543-04	2019-07-22	-19499	1	2	operacion	trf.mb 0134 v015160852 gonzalez rojas le 3463	129	1	0	02462985816
63977	02464771160	02464771160	2019-08-22 09:59:08.472543-04	2019-07-23	226000	1	1	operacion	trf.mb 0134 v015871598 torrealba quinter 3463	129	1	0	02464771160
63978	02464776642	02464776642	2019-08-22 09:59:08.472543-04	2019-07-23	-226000	1	2	operacion	trf.mb 0134 v013888897 moreno pitalua ju 3463	129	1	0	02464776642
63979	84722525851	84722525851	2019-08-22 09:59:08.472543-04	2019-07-25	55500	1	1	operacion	banesco pago movil	129	1	0	84722525851
63980	84722529056	84722529056	2019-08-22 09:59:08.472543-04	2019-07-25	115000	1	1	operacion	banesco pago movil	129	1	0	84722529056
63981	73048537811	73048537811	2019-08-22 09:59:08.472543-04	2019-07-25	114000	1	1	operacion	banesco pago movil	129	1	0	73048537811
63982	20657346850	20657346850	2019-08-22 09:59:08.472543-04	2019-07-25	-115000	1	2	operacion	banesco pago movil	129	1	0	20657346850
63983	20657346850	20657346850	2019-08-22 09:59:08.472543-04	2019-07-25	-345	1	2	operacion	banesco pago movil	129	1	0	20657346850
63984	20657342672	20657342672	2019-08-22 09:59:08.472543-04	2019-07-25	-60	1	2	operacion	com. banesco pago movil	129	1	0	20657342672
62769	301130916	301130916	2019-08-20 13:29:27.57071-04	2019-03-01	-1000	1	2	operacion	retiro de pos catsw	133	6	0	\N
62770	804588	804588	2019-08-20 13:29:27.57071-04	2019-03-01	15000	1	1	operacion	abono pago movil bnc	133	6	0	\N
62771	814796	814796	2019-08-20 13:29:27.57071-04	2019-03-01	6600	1	1	operacion	abono pago movil bnc	133	6	0	\N
62772	141642738	141642738	2019-08-20 13:29:27.57071-04	2019-03-01	-2000	1	2	operacion	retiro tdd taquilla	133	6	0	\N
62773	821273	821273	2019-08-20 13:29:27.57071-04	2019-03-01	10000	1	1	operacion	abono pago movil bnc	133	6	0	\N
62774	853333	853333	2019-08-20 13:29:27.57071-04	2019-03-02	10000	1	1	operacion	abono pago movil bnc	133	6	0	\N
62775	302165140	302165140	2019-08-20 13:29:27.57071-04	2019-03-02	-3400	1	2	operacion	retiro de pos catsw	133	6	0	\N
62776	302194314	302194314	2019-08-20 13:29:27.57071-04	2019-03-02	-900	1	2	operacion	retiro de pos catsw	133	6	0	\N
62777	302200325	302200325	2019-08-20 13:29:27.57071-04	2019-03-02	-11200	1	2	operacion	retiro de pos catsw	133	6	0	\N
62778	304193915	304193915	2019-08-20 13:29:27.57071-04	2019-03-04	-8800	1	2	operacion	retiro de pos catsw	133	6	0	\N
62779	2988907	2988907	2019-08-20 13:29:27.57071-04	2019-03-05	-9000	1	2	operacion	cargo pago movil bnc	133	6	0	\N
62780	2988907	2988907	2019-08-20 13:29:27.57071-04	2019-03-05	-27	1	2	operacion	comisi?n pago movil	133	6	0	\N
62781	314173824	314173824	2019-08-20 13:29:27.57071-04	2019-03-14	-2000	1	2	operacion	retiro de pos catsw	133	6	0	\N
62782	314222023	314222023	2019-08-20 13:29:27.57071-04	2019-03-14	-7480	1	2	operacion	retiro de pos catsw	133	6	0	\N
62783	302020	302020	2019-08-20 13:29:27.57071-04	2019-03-20	15000	1	1	operacion	abono pago movil bnc	133	6	0	\N
62784	320142154	320142154	2019-08-20 13:29:27.57071-04	2019-03-20	-7100	1	2	operacion	retiro de pos catsw	133	6	0	\N
62785	320142246	320142246	2019-08-20 13:29:27.57071-04	2019-03-20	-4200	1	2	operacion	retiro de pos catsw	133	6	0	\N
62786	320202417	320202417	2019-08-20 13:29:27.57071-04	2019-03-20	-1200	1	2	operacion	retiro de pos catsw	133	6	0	\N
62787	321121922	321121922	2019-08-20 13:29:27.57071-04	2019-03-21	-2000	1	2	operacion	retiro de pos catsw	133	6	0	\N
62788	321144620	321144620	2019-08-20 13:29:27.57071-04	2019-03-21	-1000	1	2	operacion	retiro de pos catsw	133	6	0	\N
62789	0	0	2019-08-20 13:29:27.57071-04	2019-03-31	126.060000000000002	1	1	operacion	ints. mensual de su cuenta	133	6	0	\N
62790	84705570987	84705570987	2019-08-20 13:29:34.634507-04	2019-01-02	2000	1	1	operacion	banesco pago movil	135	6	0	\N
62791	56327109929	56327109929	2019-08-20 13:29:34.634507-04	2019-01-02	-2300	1	2	operacion	trans.ctas	135	6	0	\N
62792	02099440737	02099440737	2019-08-20 13:29:34.634507-04	2019-01-02	-12500	1	2	operacion	trans.ctas	135	6	0	\N
62793	02103748219	02103748219	2019-08-20 13:29:34.634507-04	2019-01-03	78500	1	1	operacion	trans.ctas	135	6	0	\N
62794	00418551733	00418551733	2019-08-20 13:29:34.634507-04	2019-01-04	-7000	1	2	operacion	banesco pago movil	135	6	0	\N
62795	00418551733	00418551733	2019-08-20 13:29:34.634507-04	2019-01-04	-21	1	2	operacion	banesco pago movil	135	6	0	\N
62796	00418496108	00418496108	2019-08-20 13:29:34.634507-04	2019-01-04	-7000	1	2	operacion	banesco pago movil	135	6	0	\N
62797	00418496108	00418496108	2019-08-20 13:29:34.634507-04	2019-01-04	-21	1	2	operacion	banesco pago movil	135	6	0	\N
62798	00418496358	00418496358	2019-08-20 13:29:34.634507-04	2019-01-04	-15000	1	2	operacion	banesco pago movil	135	6	0	\N
62799	00418496358	00418496358	2019-08-20 13:29:34.634507-04	2019-01-04	-45	1	2	operacion	banesco pago movil	135	6	0	\N
62800	02104427876	02104427876	2019-08-20 13:29:34.634507-04	2019-01-04	-25700	1	2	operacion	trans.ctas	135	6	0	\N
62801	02104568339	02104568339	2019-08-20 13:29:34.634507-04	2019-01-04	-12500	1	2	operacion	trans.ctas	135	6	0	\N
62802	02105335406	02105335406	2019-08-20 13:29:34.634507-04	2019-01-04	64000	1	1	operacion	trans.ctas	135	6	0	\N
62803	00413609971	00413609971	2019-08-20 13:29:34.634507-04	2019-01-04	-15000	1	2	operacion	compra pos cta/cte	135	6	0	\N
62804	00457280032	00457280032	2019-08-20 13:29:34.634507-04	2019-01-04	-300	1	2	operacion	compra pos cta/cte pan de paris	135	6	0	\N
62805	00457280004	00457280004	2019-08-20 13:29:34.634507-04	2019-01-04	-884.100000000000023	1	2	operacion	compra pos cta/cte pan de paris	135	6	0	\N
62806	00578890028	00578890028	2019-08-20 13:29:34.634507-04	2019-01-07	-642	1	2	operacion	compra pos cta/cte maggies	135	6	0	\N
62807	00528980008	00528980008	2019-08-20 13:29:34.634507-04	2019-01-07	-350	1	2	operacion	compra pos cta/cte vanadis	135	6	0	\N
62808	00528980005	00528980005	2019-08-20 13:29:34.634507-04	2019-01-07	-6800	1	2	operacion	compra pos cta/cte vanadis	135	6	0	\N
62809	00748890053	00748890053	2019-08-20 13:29:34.634507-04	2019-01-07	-650	1	2	operacion	compra pos cta/cte soluciones catering	135	6	0	\N
62810	00748890051	00748890051	2019-08-20 13:29:34.634507-04	2019-01-07	-1600	1	2	operacion	compra pos cta/cte soluciones catering	135	6	0	\N
62811	00513984004	00513984004	2019-08-20 13:29:34.634507-04	2019-01-07	-1000	1	2	operacion	compra pos cta/cte	135	6	0	\N
62812	00000002523	00000002523	2019-08-20 13:29:34.634507-04	2019-01-07	-6353	1	2	operacion	compra pos cta/cte	135	6	0	\N
62813	00000097542	00000097542	2019-08-20 13:29:34.634507-04	2019-01-07	-1450	1	2	operacion	compra pos cta/cte	135	6	0	\N
62814	40001312776	40001312776	2019-08-20 13:29:34.634507-04	2019-01-07	-23654	1	2	operacion	compra pos cta/cte	135	6	0	\N
62815	00718715368	00718715368	2019-08-20 13:29:34.634507-04	2019-01-07	-4800	1	2	operacion	banesco pago movil	135	6	0	\N
62816	00518567277	00518567277	2019-08-20 13:29:34.634507-04	2019-01-07	-15000	1	2	operacion	banesco pago movil	135	6	0	\N
62817	00718740377	00718740377	2019-08-20 13:29:34.634507-04	2019-01-07	-20000	1	2	operacion	banesco pago movil	135	6	0	\N
62818	00718715368	00718715368	2019-08-20 13:29:34.634507-04	2019-01-07	-14.4000000000000004	1	2	operacion	banesco pago movil	135	6	0	\N
62819	00518567277	00518567277	2019-08-20 13:29:34.634507-04	2019-01-07	-45	1	2	operacion	banesco pago movil	135	6	0	\N
62820	00718740377	00718740377	2019-08-20 13:29:34.634507-04	2019-01-07	-60	1	2	operacion	banesco pago movil	135	6	0	\N
62821	02109530045	02109530045	2019-08-20 13:29:34.634507-04	2019-01-07	111100	1	1	operacion	trans.ctas	135	6	0	\N
62822	02108299285	02108299285	2019-08-20 13:29:34.634507-04	2019-01-07	105000	1	1	operacion	trans.ctas a tercero en banesco	135	6	0	\N
62823	02105830548	02105830548	2019-08-20 13:29:34.634507-04	2019-01-07	-24000	1	2	operacion	trans.ctas	135	6	0	\N
62824	02109534875	02109534875	2019-08-20 13:29:34.634507-04	2019-01-07	-110000	1	2	operacion	trans.ctas	135	6	0	\N
62825	28335442929	28335442929	2019-08-20 13:29:34.634507-04	2019-01-08	-20000	1	2	operacion	trf transfer/otros bancos     0115	135	6	0	\N
62826	28335442929	28335442929	2019-08-20 13:29:34.634507-04	2019-01-08	-2	1	2	operacion	comision trf otros bcos	135	6	0	\N
62827	28335442929	28335442929	2019-08-20 13:29:34.634507-04	2019-01-08	-100	1	2	operacion	cce/recargo tx alto valor	135	6	0	\N
62828	00857280033	00857280033	2019-08-20 13:29:34.634507-04	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	135	6	0	\N
62829	00872790019	00872790019	2019-08-20 13:29:34.634507-04	2019-01-08	-912	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0	\N
62830	00857280082	00857280082	2019-08-20 13:29:34.634507-04	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	135	6	0	\N
62831	40001064374	40001064374	2019-08-20 13:29:34.634507-04	2019-01-08	-5626.5	1	2	operacion	compra pos cta/cte	135	6	0	\N
62832	40001480280	40001480280	2019-08-20 13:29:34.634507-04	2019-01-08	-1500	1	2	operacion	compra pos cta/cte	135	6	0	\N
62833	00823750046	00823750046	2019-08-20 13:29:34.634507-04	2019-01-08	-4199.25	1	2	operacion	compra pos cta/cte inversiones awm	135	6	0	\N
62834	00823494739	00823494739	2019-08-20 13:29:34.634507-04	2019-01-08	-950	1	2	operacion	compra pos cta/cte	135	6	0	\N
62835	00919010849	00919010849	2019-08-20 13:29:34.634507-04	2019-01-09	-500	1	2	operacion	banesco pago movil	135	6	0	\N
62836	00919010849	00919010849	2019-08-20 13:29:34.634507-04	2019-01-09	-1.5	1	2	operacion	banesco pago movil	135	6	0	\N
62837	00914358191	00914358191	2019-08-20 13:29:34.634507-04	2019-01-09	-4248	1	2	operacion	compra pos cta/cte	135	6	0	\N
62838	00917335943	00917335943	2019-08-20 13:29:34.634507-04	2019-01-09	-575	1	2	operacion	compra pos cta/cte	135	6	0	\N
62839	00948890048	00948890048	2019-08-20 13:29:34.634507-04	2019-01-09	-2450	1	2	operacion	compra pos cta/cte soluciones catering	135	6	0	\N
62840	00972790047	00972790047	2019-08-20 13:29:34.634507-04	2019-01-09	-642	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0	\N
62841	00920331382	00920331382	2019-08-20 13:29:34.634507-04	2019-01-09	-450	1	2	operacion	compra pos cta/cte	135	6	0	\N
62842	00978890027	00978890027	2019-08-20 13:29:34.634507-04	2019-01-09	-8991	1	2	operacion	compra pos cta/cte maggies	135	6	0	\N
62843	00188610398	00188610398	2019-08-20 13:29:34.634507-04	2019-01-10	-478.600000000000023	1	2	operacion	movistar cargo c/cta.	135	6	0	\N
62844	01012678693	01012678693	2019-08-20 13:29:34.634507-04	2019-01-10	-525	1	2	operacion	compra pos cta/cte	135	6	0	\N
62845	01072050030	01072050030	2019-08-20 13:29:34.634507-04	2019-01-10	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	135	6	0	\N
62846	01078890119	01078890119	2019-08-20 13:29:34.634507-04	2019-01-10	-642	1	2	operacion	compra pos cta/cte maggies	135	6	0	\N
62847	01119266959	01119266959	2019-08-20 13:29:34.634507-04	2019-01-11	-22000	1	2	operacion	banesco pago movil	135	6	0	\N
62848	01119266959	01119266959	2019-08-20 13:29:34.634507-04	2019-01-11	-66	1	2	operacion	banesco pago movil	135	6	0	\N
62849	02118008007	02118008007	2019-08-20 13:29:34.634507-04	2019-01-11	24500	1	1	operacion	trans.ctas	135	6	0	\N
62850	01172790007	01172790007	2019-08-20 13:29:34.634507-04	2019-01-11	-280	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0	\N
62851	01172790038	01172790038	2019-08-20 13:29:34.634507-04	2019-01-11	-724	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0	\N
62852	01120335023	01120335023	2019-08-20 13:29:34.634507-04	2019-01-11	-1150	1	2	operacion	compra pos cta/cte	135	6	0	\N
62853	84705545687	84705545687	2019-08-20 13:29:34.634507-04	2019-01-14	2000	1	1	operacion	banesco pago movil	135	6	0	\N
62854	01419586556	01419586556	2019-08-20 13:29:34.634507-04	2019-01-14	-25000	1	2	operacion	banesco pago movil	135	6	0	\N
62855	01419586556	01419586556	2019-08-20 13:29:34.634507-04	2019-01-14	-75	1	2	operacion	banesco pago movil	135	6	0	\N
62856	01419586617	01419586617	2019-08-20 13:29:34.634507-04	2019-01-14	-4500	1	2	operacion	banesco pago movil	135	6	0	\N
62857	01419586617	01419586617	2019-08-20 13:29:34.634507-04	2019-01-14	-13.5	1	2	operacion	banesco pago movil	135	6	0	\N
62858	01419586711	01419586711	2019-08-20 13:29:34.634507-04	2019-01-14	-500	1	2	operacion	banesco pago movil	135	6	0	\N
62859	01419586711	01419586711	2019-08-20 13:29:34.634507-04	2019-01-14	-1.5	1	2	operacion	banesco pago movil	135	6	0	\N
62860	01219410111	01219410111	2019-08-20 13:29:34.634507-04	2019-01-14	-2.41999999999999993	1	2	operacion	com. banesco pago movil	135	6	0	\N
62861	01219410154	01219410154	2019-08-20 13:29:34.634507-04	2019-01-14	-550	1	2	operacion	banesco pago movil	135	6	0	\N
62862	01219410154	01219410154	2019-08-20 13:29:34.634507-04	2019-01-14	-1.64999999999999991	1	2	operacion	banesco pago movil	135	6	0	\N
62863	02123164465	02123164465	2019-08-20 13:29:34.634507-04	2019-01-14	230000	1	1	operacion	trans.ctas	135	6	0	\N
62864	02123225085	02123225085	2019-08-20 13:29:34.634507-04	2019-01-14	-7759.35999999999967	1	2	operacion	trans.ctas	135	6	0	\N
62865	01214070130	01214070130	2019-08-20 13:29:34.634507-04	2019-01-14	-1100	1	2	operacion	compra pos cta/cte	135	6	0	\N
62866	40001208628	40001208628	2019-08-20 13:29:34.634507-04	2019-01-14	-1000	1	2	operacion	compra pos cta/cte	135	6	0	\N
62867	01219174026	01219174026	2019-08-20 13:29:34.634507-04	2019-01-14	-1700	1	2	operacion	compra pos cta/cte	135	6	0	\N
62868	01478890042	01478890042	2019-08-20 13:29:34.634507-04	2019-01-14	-784	1	2	operacion	compra pos cta/cte maggies	135	6	0	\N
62869	01405460099	01405460099	2019-08-20 13:29:34.634507-04	2019-01-14	-3970	1	2	operacion	compra pos cta/cte prolicor pampatar	135	6	0	\N
62870	01405460100	01405460100	2019-08-20 13:29:34.634507-04	2019-01-14	-970	1	2	operacion	compra pos cta/cte prolicor pampatar	135	6	0	\N
62871	02952623593	02952623593	2019-08-20 13:29:34.634507-04	2019-01-15	-14.2899999999999991	1	2	operacion	pago cantv	135	6	0	\N
62872	02952627091	02952627091	2019-08-20 13:29:34.634507-04	2019-01-15	-14.2200000000000006	1	2	operacion	pago cantv	135	6	0	\N
62873	01519636220	01519636220	2019-08-20 13:29:34.634507-04	2019-01-15	-5000	1	2	operacion	banesco pago movil	135	6	0	\N
62874	01519636220	01519636220	2019-08-20 13:29:34.634507-04	2019-01-15	-15	1	2	operacion	banesco pago movil	135	6	0	\N
62875	01519619854	01519619854	2019-08-20 13:29:34.634507-04	2019-01-15	-20000	1	2	operacion	banesco pago movil	135	6	0	\N
62876	01519619854	01519619854	2019-08-20 13:29:34.634507-04	2019-01-15	-60	1	2	operacion	banesco pago movil	135	6	0	\N
62877	01519625026	01519625026	2019-08-20 13:29:34.634507-04	2019-01-15	-5000	1	2	operacion	banesco pago movil	135	6	0	\N
62878	01519625026	01519625026	2019-08-20 13:29:34.634507-04	2019-01-15	-15	1	2	operacion	banesco pago movil	135	6	0	\N
62879	40001433624	40001433624	2019-08-20 13:29:34.634507-04	2019-01-15	-45000	1	2	operacion	compra pos cta/cte	135	6	0	\N
62880	01557280005	01557280005	2019-08-20 13:29:34.634507-04	2019-01-15	-2375	1	2	operacion	compra pos cta/cte pan de paris	135	6	0	\N
62881	10744921641	10744921641	2019-08-20 13:29:34.634507-04	2019-01-16	-508.300000000000011	1	2	operacion	ptc pago tdc otros bancos     0116	135	6	0	\N
62882	10744921641	10744921641	2019-08-20 13:29:34.634507-04	2019-01-16	-0.0500000000000000028	1	2	operacion	comision ptc otros bcos	135	6	0	\N
62883	10744658893	10744658893	2019-08-20 13:29:34.634507-04	2019-01-16	-508.300000000000011	1	2	operacion	ptc pago tdc otros bancos     0116	135	6	0	\N
62884	10744658893	10744658893	2019-08-20 13:29:34.634507-04	2019-01-16	-0.0500000000000000028	1	2	operacion	comision ptc otros bcos	135	6	0	\N
62885	10744675788	10744675788	2019-08-20 13:29:34.634507-04	2019-01-16	-508.300000000000011	1	2	operacion	ptc pago tdc otros bancos     0116	135	6	0	\N
62886	10744675788	10744675788	2019-08-20 13:29:34.634507-04	2019-01-16	-0.0500000000000000028	1	2	operacion	comision ptc otros bcos	135	6	0	\N
62887	23451592929	23451592929	2019-08-20 13:29:34.634507-04	2019-01-16	-35000	1	2	operacion	trf transfer/otros bancos     0115	135	6	0	\N
62888	23451592929	23451592929	2019-08-20 13:29:34.634507-04	2019-01-16	-3.5	1	2	operacion	comision trf otros bcos	135	6	0	\N
62889	23451592929	23451592929	2019-08-20 13:29:34.634507-04	2019-01-16	-100	1	2	operacion	cce/recargo tx alto valor	135	6	0	\N
62890	01628260004	01628260004	2019-08-20 13:29:34.634507-04	2019-01-16	-600	1	2	operacion	compra pos cta/cte pasteleria charlies	135	6	0	\N
62891	01612603817	01612603817	2019-08-20 13:29:34.634507-04	2019-01-16	-1150	1	2	operacion	compra pos cta/cte	135	6	0	\N
62892	01624530118	01624530118	2019-08-20 13:29:34.634507-04	2019-01-16	-6935	1	2	operacion	compra pos cta/cte fressier	135	6	0	\N
62893	01621830999	01621830999	2019-08-20 13:29:34.634507-04	2019-01-16	-2872.96000000000004	1	2	operacion	compra pos cta/cte	135	6	0	\N
62894	10751757933	10751757933	2019-08-20 13:29:34.634507-04	2019-01-17	-10000	1	2	operacion	trf transfer/otros bancos     0174	135	6	0	\N
62895	10751757933	10751757933	2019-08-20 13:29:34.634507-04	2019-01-17	-1	1	2	operacion	comision trf otros bcos	135	6	0	\N
62896	84705985428	84705985428	2019-08-20 13:29:34.634507-04	2019-01-17	15000	1	1	operacion	banesco pago movil	135	6	0	\N
62897	01719875599	01719875599	2019-08-20 13:29:34.634507-04	2019-01-17	-250	1	2	operacion	banesco pago movil	135	6	0	\N
62898	01719875599	01719875599	2019-08-20 13:29:34.634507-04	2019-01-17	-0.75	1	2	operacion	banesco pago movil	135	6	0	\N
62899	39927655929	39927655929	2019-08-20 13:29:34.634507-04	2019-01-17	-33650	1	2	operacion	trans.ctas	135	6	0	\N
62900	01712260004	01712260004	2019-08-20 13:29:34.634507-04	2019-01-17	-28500	1	2	operacion	compra pos cta/cte solovision	135	6	0	\N
62901	84705116488	84705116488	2019-08-20 13:29:34.634507-04	2019-01-18	15000	1	1	operacion	banesco pago movil	135	6	0	\N
62902	02137045016	02137045016	2019-08-20 13:29:34.634507-04	2019-01-21	55000	1	1	operacion	trans.ctas	135	6	0	\N
62903	02120458568	02120458568	2019-08-20 13:29:34.634507-04	2019-01-21	-1900	1	2	operacion	compra pos cta/cte	135	6	0	\N
62904	21206669929	21206669929	2019-08-20 13:29:34.634507-04	2019-01-22	-30000	1	2	operacion	trf transfer/otros bancos     0115	135	6	0	\N
62905	21206669929	21206669929	2019-08-20 13:29:34.634507-04	2019-01-22	-3	1	2	operacion	comision trf otros bcos	135	6	0	\N
62906	21206669929	21206669929	2019-08-20 13:29:34.634507-04	2019-01-22	-100	1	2	operacion	cce/recargo tx alto valor	135	6	0	\N
62907	02220292636	02220292636	2019-08-20 13:29:34.634507-04	2019-01-22	-350	1	2	operacion	banesco pago movil	135	6	0	\N
62908	02220292636	02220292636	2019-08-20 13:29:34.634507-04	2019-01-22	-1.05000000000000004	1	2	operacion	banesco pago movil	135	6	0	\N
62909	02320437544	02320437544	2019-08-20 13:29:34.634507-04	2019-01-23	-600	1	2	operacion	banesco pago movil	135	6	0	\N
62910	02320422903	02320422903	2019-08-20 13:29:34.634507-04	2019-01-23	-500	1	2	operacion	banesco pago movil	135	6	0	\N
62911	02372050015	02372050015	2019-08-20 13:29:34.634507-04	2019-01-23	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	135	6	0	\N
62912	00000115774	00000115774	2019-08-20 13:29:34.634507-04	2019-01-25	100000	1	1	operacion	trf desde otro bco  00000000000000761564 0105	135	6	0	\N
62913	02820937077	02820937077	2019-08-20 13:29:34.634507-04	2019-01-28	-30000	1	2	operacion	banesco pago movil	135	6	0	\N
62914	02820937077	02820937077	2019-08-20 13:29:34.634507-04	2019-01-28	-90	1	2	operacion	banesco pago movil	135	6	0	\N
62915	02672790049	02672790049	2019-08-20 13:29:34.634507-04	2019-01-28	-3861	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0	\N
62916	02814597731	02814597731	2019-08-20 13:29:34.634507-04	2019-01-28	-500	1	2	operacion	compra pos cta/cte	135	6	0	\N
62917	02921057358	02921057358	2019-08-20 13:29:34.634507-04	2019-01-29	-30000	1	2	operacion	banesco pago movil	135	6	0	\N
62918	02921057358	02921057358	2019-08-20 13:29:34.634507-04	2019-01-29	-90	1	2	operacion	banesco pago movil	135	6	0	\N
62919	02151475233	02151475233	2019-08-20 13:29:34.634507-04	2019-01-29	-50911.3300000000017	1	2	operacion	trans.ctas	135	6	0	\N
62920	02912882560	02912882560	2019-08-20 13:29:34.634507-04	2019-01-29	-500	1	2	operacion	compra pos cta/cte	135	6	0	\N
62921	02972050051	02972050051	2019-08-20 13:29:34.634507-04	2019-01-29	-3200	1	2	operacion	compra pos cta/cte est servicios los rob	135	6	0	\N
62922	84705341070	84705341070	2019-08-20 13:29:34.634507-04	2019-01-30	15000	1	1	operacion	banesco pago movil	135	6	0	\N
62923	03021297865	03021297865	2019-08-20 13:29:34.634507-04	2019-01-30	-500	1	2	operacion	banesco pago movil	135	6	0	\N
62924	03021297865	03021297865	2019-08-20 13:29:34.634507-04	2019-01-30	-1.5	1	2	operacion	banesco pago movil	135	6	0	\N
62925	03021283394	03021283394	2019-08-20 13:29:34.634507-04	2019-01-30	-3000	1	2	operacion	banesco pago movil	135	6	0	\N
62926	02153741862	02153741862	2019-08-20 13:29:34.634507-04	2019-01-30	-30000	1	2	operacion	trans.ctas	135	6	0	\N
62927	03121389130	03121389130	2019-08-20 13:29:34.634507-04	2019-01-31	-30000	1	2	operacion	banesco pago movil	135	6	0	\N
62928	03121389130	03121389130	2019-08-20 13:29:34.634507-04	2019-01-31	-90	1	2	operacion	banesco pago movil	135	6	0	\N
62929	02156183145	02156183145	2019-08-20 13:29:34.634507-04	2019-01-31	300000	1	1	operacion	trans.ctas	135	6	0	\N
62930	02157086977	02157086977	2019-08-20 13:29:34.634507-04	2019-01-31	-40000	1	2	operacion	trans.ctas	135	6	0	\N
62931	00000000000	00000000000	2019-08-20 13:29:34.634507-04	2019-01-31	-0.170000000000000012	1	2	operacion	intereses por sobregiro	135	6	0	\N
62932	00000000000	00000000000	2019-08-20 13:29:34.634507-04	2019-01-31	-2.41999999999999993	1	2	operacion	com.serv.mtto cta	135	6	0	\N
62933	00000000000	00000000000	2019-08-20 13:29:34.634507-04	2019-01-31	-4.83999999999999986	1	2	operacion	emision de estado de cuenta	135	6	0	\N
62934	00000000000	00000000000	2019-08-20 13:29:34.634507-04	2019-01-31	0.510000000000000009	1	1	operacion	intereses	135	6	0	\N
62935	03119277959	03119277959	2019-08-20 13:29:34.634507-04	2019-01-31	-10695	1	2	operacion	compra pos cta/cte	135	6	0	\N
62936	03119985260	03119985260	2019-08-20 13:29:34.634507-04	2019-01-31	-3000	1	2	operacion	compra pos cta/cte	135	6	0	\N
62937	00000000403	00000000403	2019-08-20 13:29:34.634507-04	2019-01-31	-3760	1	2	operacion	compra pos cta/cte	135	6	0	\N
62938	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-02	0.0100000000000000002	1	1		abono de intereses	136	6	0	\N
62939	000075002178541	000075002178541	2019-08-20 13:29:41.83589-04	2019-01-02	-4500	1	2		consumo tarjeta de pago abra 24	136	6	0	\N
62940	000073700518026	000073700518026	2019-08-20 13:29:41.83589-04	2019-01-02	-626.059999999999945	1	2		pago master card via internet	136	6	0	\N
62941	000018700359339	000018700359339	2019-08-20 13:29:41.83589-04	2019-01-02	-900	1	2		pago visa via internet	136	6	0	\N
62942	000098200873077	000098200873077	2019-08-20 13:29:41.83589-04	2019-01-02	-2390	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62943	000025549770625	000025549770625	2019-08-20 13:29:41.83589-04	2019-01-02	-1425.71000000000004	1	2		pago a terceros via internet	136	6	0	\N
62944	000025546702066	000025546702066	2019-08-20 13:29:41.83589-04	2019-01-02	-1390.27999999999997	1	2		pago a terceros via internet	136	6	0	\N
62945	000098200149240	000098200149240	2019-08-20 13:29:41.83589-04	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62946	000098200601647	000098200601647	2019-08-20 13:29:41.83589-04	2019-01-02	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62947	000025574276442	000025574276442	2019-08-20 13:29:41.83589-04	2019-01-02	-2997.67999999999984	1	2		pago a terceros via internet	136	6	0	\N
62948	000023900441230	000023900441230	2019-08-20 13:29:41.83589-04	2019-01-02	-100	1	2		recargo comision bcv res 10	136	6	0	\N
62949	000052500441230	000052500441230	2019-08-20 13:29:41.83589-04	2019-01-02	-1.14999999999999991	1	2		comision por recepcion servicios especiales	136	6	0	\N
62950	000052300441230	000052300441230	2019-08-20 13:29:41.83589-04	2019-01-02	-11500	1	2		orden de pago segun nota	136	6	0	\N
62951	000084405594977	000084405594977	2019-08-20 13:29:41.83589-04	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0	\N
62952	000084705594977	000084705594977	2019-08-20 13:29:41.83589-04	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0	\N
62954	000084405570987	000084405570987	2019-08-20 13:29:41.83589-04	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0	\N
62955	000084705570987	000084705570987	2019-08-20 13:29:41.83589-04	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0	\N
62956	000098200848561	000098200848561	2019-08-20 13:29:41.83589-04	2019-01-02	-200	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62957	000098200847391	000098200847391	2019-08-20 13:29:41.83589-04	2019-01-02	-1350	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62958	000098200894339	000098200894339	2019-08-20 13:29:41.83589-04	2019-01-02	-2975	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62959	000098200620595	000098200620595	2019-08-20 13:29:41.83589-04	2019-01-02	-46398	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62960	000098200120273	000098200120273	2019-08-20 13:29:41.83589-04	2019-01-02	-2327.88000000000011	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62961	000098200685057	000098200685057	2019-08-20 13:29:41.83589-04	2019-01-02	-850	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62962	000075001165201	000075001165201	2019-08-20 13:29:41.83589-04	2019-01-02	-11160	1	2		consumo tarjeta de pago abra 24	136	6	0	\N
62963	000075001092787	000075001092787	2019-08-20 13:29:41.83589-04	2019-01-02	-18699	1	2		consumo tarjeta de pago abra 24	136	6	0	\N
62964	000098200859256	000098200859256	2019-08-20 13:29:41.83589-04	2019-01-02	-13370	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62965	000098200002200	000098200002200	2019-08-20 13:29:41.83589-04	2019-01-02	-3551.84999999999991	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62966	000084405496441	000084405496441	2019-08-20 13:29:41.83589-04	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0	\N
62967	000084705496441	000084705496441	2019-08-20 13:29:41.83589-04	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0	\N
62968	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-02	0.0899999999999999967	1	1		abono de intereses	136	6	0	\N
62969	000084405433991	000084405433991	2019-08-20 13:29:41.83589-04	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0	\N
62970	000084705433991	000084705433991	2019-08-20 13:29:41.83589-04	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0	\N
62971	000098200332818	000098200332818	2019-08-20 13:29:41.83589-04	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62972	000098200657891	000098200657891	2019-08-20 13:29:41.83589-04	2019-01-02	-966.299999999999955	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62973	000098200830267	000098200830267	2019-08-20 13:29:41.83589-04	2019-01-02	-1462	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62974	000025596883766	000025596883766	2019-08-20 13:29:41.83589-04	2019-01-02	-4800	1	2		pago a terceros via internet	136	6	0	\N
62975	000098200086242	000098200086242	2019-08-20 13:29:41.83589-04	2019-01-02	-1201	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62976	000098200901176	000098200901176	2019-08-20 13:29:41.83589-04	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62977	000098200984636	000098200984636	2019-08-20 13:29:41.83589-04	2019-01-02	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62978	000084405328536	000084405328536	2019-08-20 13:29:41.83589-04	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0	\N
62979	000084705328536	000084705328536	2019-08-20 13:29:41.83589-04	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0	\N
62980	000098200678115	000098200678115	2019-08-20 13:29:41.83589-04	2019-01-02	-8876.89999999999964	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62981	000098200545369	000098200545369	2019-08-20 13:29:41.83589-04	2019-01-03	-960	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62982	000098200301451	000098200301451	2019-08-20 13:29:41.83589-04	2019-01-03	-259	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62983	000084405649402	000084405649402	2019-08-20 13:29:41.83589-04	2019-01-03	-6	1	2		comision pago movil interbancario	136	6	0	\N
62984	000084705649402	000084705649402	2019-08-20 13:29:41.83589-04	2019-01-03	-2000	1	2		pago movil interbancario	136	6	0	\N
62985	000075001957984	000075001957984	2019-08-20 13:29:41.83589-04	2019-01-03	-612.149999999999977	1	2		consumo tarjeta de pago abra 24	136	6	0	\N
62986	000098200598857	000098200598857	2019-08-20 13:29:41.83589-04	2019-01-03	-400	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62987	000098200251242	000098200251242	2019-08-20 13:29:41.83589-04	2019-01-04	-3510	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62988	000084706943527	000084706943527	2019-08-20 13:29:41.83589-04	2019-01-07	12000	1	1		pago movil interbancario	136	6	0	\N
62989	000084706942576	000084706942576	2019-08-20 13:29:41.83589-04	2019-01-07	4800	1	1		pago movil interbancario	136	6	0	\N
62990	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-07	0.0200000000000000004	1	1		abono de intereses	136	6	0	\N
62991	000062000074590	000062000074590	2019-08-20 13:29:41.83589-04	2019-01-07	-2000	1	2		transferencia de fondos via internet	136	6	0	\N
62992	000084706804526	000084706804526	2019-08-20 13:29:41.83589-04	2019-01-07	15000	1	1		pago movil interbancario	136	6	0	\N
62993	000025595008088	000025595008088	2019-08-20 13:29:41.83589-04	2019-01-07	-19000	1	2		pago a terceros via internet	136	6	0	\N
62994	000084706962833	000084706962833	2019-08-20 13:29:41.83589-04	2019-01-07	20000	1	1		pago movil interbancario	136	6	0	\N
62995	000098200010073	000098200010073	2019-08-20 13:29:41.83589-04	2019-01-07	-1500	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62996	000098200651844	000098200651844	2019-08-20 13:29:41.83589-04	2019-01-07	-487	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
62997	000023900974328	000023900974328	2019-08-20 13:29:41.83589-04	2019-01-07	-100	1	2		recargo comision bcv res 10	136	6	0	\N
62998	000052500974328	000052500974328	2019-08-20 13:29:41.83589-04	2019-01-07	-1.5	1	2		comision por recepcion servicios especiales	136	6	0	\N
62999	000052300974328	000052300974328	2019-08-20 13:29:41.83589-04	2019-01-07	-15000	1	2		orden de pago segun nota	136	6	0	\N
63000	000084405944335	000084405944335	2019-08-20 13:29:41.83589-04	2019-01-07	-45	1	2		comision pago movil interbancario	136	6	0	\N
63001	000084705944335	000084705944335	2019-08-20 13:29:41.83589-04	2019-01-07	-15000	1	2		pago movil interbancario	136	6	0	\N
63002	000084706454174	000084706454174	2019-08-20 13:29:41.83589-04	2019-01-11	22000	1	1		pago movil interbancario	136	6	0	\N
63003	000084405472720	000084405472720	2019-08-20 13:29:41.83589-04	2019-01-11	-0.900000000000000022	1	2		comision pago movil interbancario	136	6	0	\N
63004	000084705472720	000084705472720	2019-08-20 13:29:41.83589-04	2019-01-11	-300	1	2		pago movil interbancario	136	6	0	\N
63005	000098200463233	000098200463233	2019-08-20 13:29:41.83589-04	2019-01-11	-3380	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63006	000098200916217	000098200916217	2019-08-20 13:29:41.83589-04	2019-01-11	-1344	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63007	000025589322876	000025589322876	2019-08-20 13:29:41.83589-04	2019-01-11	-22000	1	2		pago a terceros via internet	136	6	0	\N
63008	000098200508017	000098200508017	2019-08-20 13:29:41.83589-04	2019-01-14	-784	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63009	000018700359339	000018700359339	2019-08-20 13:29:41.83589-04	2019-01-14	-82.25	1	2		pago visa via internet	136	6	0	\N
63010	000073700518026	000073700518026	2019-08-20 13:29:41.83589-04	2019-01-14	-890	1	2		pago master card via internet	136	6	0	\N
63011	000084706713755	000084706713755	2019-08-20 13:29:41.83589-04	2019-01-14	4500	1	1		pago movil interbancario	136	6	0	\N
63012	000084405694419	000084405694419	2019-08-20 13:29:41.83589-04	2019-01-14	-1.77000000000000002	1	2		comision pago movil interbancario	136	6	0	\N
63013	000084705694419	000084705694419	2019-08-20 13:29:41.83589-04	2019-01-14	-590	1	2		pago movil interbancario	136	6	0	\N
63014	000084405658457	000084405658457	2019-08-20 13:29:41.83589-04	2019-01-14	-6	1	2		comision pago movil interbancario	136	6	0	\N
63015	000084705658457	000084705658457	2019-08-20 13:29:41.83589-04	2019-01-14	-2000	1	2		pago movil interbancario	136	6	0	\N
63016	000098200381761	000098200381761	2019-08-20 13:29:41.83589-04	2019-01-14	-1448	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63017	000025556666080	000025556666080	2019-08-20 13:29:41.83589-04	2019-01-14	4000	1	1		pago a terceros via internet	136	6	0	\N
63018	000084405570168	000084405570168	2019-08-20 13:29:41.83589-04	2019-01-14	-10.5	1	2		comision pago movil interbancario	136	6	0	\N
63019	000084705570168	000084705570168	2019-08-20 13:29:41.83589-04	2019-01-14	-3500	1	2		pago movil interbancario	136	6	0	\N
63020	000084706765972	000084706765972	2019-08-20 13:29:41.83589-04	2019-01-15	5000	1	1		pago movil interbancario	136	6	0	\N
63021	000025527730649	000025527730649	2019-08-20 13:29:41.83589-04	2019-01-15	-4500	1	2		pago a terceros via internet	136	6	0	\N
63022	000026902462498	000026902462498	2019-08-20 13:29:41.83589-04	2019-01-15	-1303.17000000000007	1	2		pago luz electrica via internet	136	6	0	\N
63023	000062000030333	000062000030333	2019-08-20 13:29:41.83589-04	2019-01-15	-2000	1	2		transferencia de fondos via internet	136	6	0	\N
63024	000052500497289	000052500497289	2019-08-20 13:29:41.83589-04	2019-01-16	-0.100000000000000006	1	2		comision por recepcion servicios especiales	136	6	0	\N
63025	000052300497289	000052300497289	2019-08-20 13:29:41.83589-04	2019-01-16	-1000	1	2		orden de pago segun nota	136	6	0	\N
63026	000023900491979	000023900491979	2019-08-20 13:29:41.83589-04	2019-01-16	-100	1	2		recargo comision bcv res 10	136	6	0	\N
63027	000052500491979	000052500491979	2019-08-20 13:29:41.83589-04	2019-01-16	-2.10000000000000009	1	2		comision por recepcion servicios especiales	136	6	0	\N
63028	000052300491979	000052300491979	2019-08-20 13:29:41.83589-04	2019-01-16	-21078.4399999999987	1	2		orden de pago segun nota	136	6	0	\N
63029	000023900491977	000023900491977	2019-08-20 13:29:41.83589-04	2019-01-16	-100	1	2		recargo comision bcv res 10	136	6	0	\N
63030	000052500491977	000052500491977	2019-08-20 13:29:41.83589-04	2019-01-16	-3.08999999999999986	1	2		comision por recepcion servicios especiales	136	6	0	\N
63031	000052300491977	000052300491977	2019-08-20 13:29:41.83589-04	2019-01-16	-30960.5699999999997	1	2		orden de pago segun nota	136	6	0	\N
63032	000084405921567	000084405921567	2019-08-20 13:29:41.83589-04	2019-01-16	-45	1	2		comision pago movil interbancario	136	6	0	\N
63033	000084705921567	000084705921567	2019-08-20 13:29:41.83589-04	2019-01-16	-15000	1	2		pago movil interbancario	136	6	0	\N
63034	000023900488948	000023900488948	2019-08-20 13:29:41.83589-04	2019-01-16	-100	1	2		recargo comision bcv res 10	136	6	0	\N
63035	000052500488948	000052500488948	2019-08-20 13:29:41.83589-04	2019-01-16	-7	1	2		comision por recepcion servicios especiales	136	6	0	\N
63036	000052300488948	000052300488948	2019-08-20 13:29:41.83589-04	2019-01-16	-70000	1	2		orden de pago segun nota	136	6	0	\N
63037	000025572361444	000025572361444	2019-08-20 13:29:41.83589-04	2019-01-16	-98000	1	2		pago a terceros via internet	136	6	0	\N
63038	000025572359437	000025572359437	2019-08-20 13:29:41.83589-04	2019-01-16	-98000	1	2		pago a terceros via internet	136	6	0	\N
63039	000047900042282	000047900042282	2019-08-20 13:29:41.83589-04	2019-01-16	600000	1	1		pago a proveedores en linea	136	6	0	\N
63040	000052537177489	000052537177489	2019-08-20 13:29:41.83589-04	2019-01-16	-12.0800000000000001	1	2		comision por recepcion servicios especiales	136	6	0	\N
63041	000034437177489	000034437177489	2019-08-20 13:29:41.83589-04	2019-01-16	-509	1	2		pago tarjetas de credito otros bancos	136	6	0	\N
63042	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-16	0.0700000000000000067	1	1		abono de intereses	136	6	0	\N
63043	000098200760375	000098200760375	2019-08-20 13:29:41.83589-04	2019-01-16	-1890	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63044	000098200432333	000098200432333	2019-08-20 13:29:41.83589-04	2019-01-16	-23800	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63045	000098200024991	000098200024991	2019-08-20 13:29:41.83589-04	2019-01-17	-80000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63046	000098200099525	000098200099525	2019-08-20 13:29:41.83589-04	2019-01-17	-1515	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63047	000084405985428	000084405985428	2019-08-20 13:29:41.83589-04	2019-01-17	-45	1	2		comision pago movil interbancario	136	6	0	\N
63048	000084705985428	000084705985428	2019-08-20 13:29:41.83589-04	2019-01-17	-15000	1	2		pago movil interbancario	136	6	0	\N
63049	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-17	0.0299999999999999989	1	1		abono de intereses	136	6	0	\N
63050	000098200634905	000098200634905	2019-08-20 13:29:41.83589-04	2019-01-17	-978	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63051	000098200618256	000098200618256	2019-08-20 13:29:41.83589-04	2019-01-17	-17245	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63052	000098200390911	000098200390911	2019-08-20 13:29:41.83589-04	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63053	000084405116488	000084405116488	2019-08-20 13:29:41.83589-04	2019-01-18	-45	1	2		comision pago movil interbancario	136	6	0	\N
63054	000084705116488	000084705116488	2019-08-20 13:29:41.83589-04	2019-01-18	-15000	1	2		pago movil interbancario	136	6	0	\N
63055	000098200016131	000098200016131	2019-08-20 13:29:41.83589-04	2019-01-18	-3275	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63056	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-18	0.0299999999999999989	1	1		abono de intereses	136	6	0	\N
63057	000098200676766	000098200676766	2019-08-20 13:29:41.83589-04	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63058	000098200313473	000098200313473	2019-08-20 13:29:41.83589-04	2019-01-18	-2450	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63059	000084405319580	000084405319580	2019-08-20 13:29:41.83589-04	2019-01-21	-18	1	2		comision pago movil interbancario	136	6	0	\N
63060	000084705319580	000084705319580	2019-08-20 13:29:41.83589-04	2019-01-21	-6000	1	2		pago movil interbancario	136	6	0	\N
63061	000098200097701	000098200097701	2019-08-20 13:29:41.83589-04	2019-01-21	-1100	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63062	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-21	0.0299999999999999989	1	1		abono de intereses	136	6	0	\N
63063	000075001475584	000075001475584	2019-08-20 13:29:41.83589-04	2019-01-21	-6600	1	2		consumo tarjeta de pago abra 24	136	6	0	\N
63064	000098200000643	000098200000643	2019-08-20 13:29:41.83589-04	2019-01-21	-9950	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63065	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-21	0.0100000000000000002	1	1		abono de intereses	136	6	0	\N
63066	000098200033811	000098200033811	2019-08-20 13:29:41.83589-04	2019-01-21	-1800	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63067	000098200020903	000098200020903	2019-08-20 13:29:41.83589-04	2019-01-21	-3000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63068	000098200002139	000098200002139	2019-08-20 13:29:41.83589-04	2019-01-21	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63069	000098200364705	000098200364705	2019-08-20 13:29:41.83589-04	2019-01-21	-34049	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63070	000075002458359	000075002458359	2019-08-20 13:29:41.83589-04	2019-01-21	-3550	1	2		consumo tarjeta de pago abra 24	136	6	0	\N
63071	000098200763075	000098200763075	2019-08-20 13:29:41.83589-04	2019-01-21	-2429.61000000000013	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63072	000098200584507	000098200584507	2019-08-20 13:29:41.83589-04	2019-01-21	-3980	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63073	000084405321668	000084405321668	2019-08-20 13:29:41.83589-04	2019-01-21	-27	1	2		comision pago movil interbancario	136	6	0	\N
63074	000084705321668	000084705321668	2019-08-20 13:29:41.83589-04	2019-01-21	-9000	1	2		pago movil interbancario	136	6	0	\N
63075	000098200621417	000098200621417	2019-08-20 13:29:41.83589-04	2019-01-22	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63076	000098200332362	000098200332362	2019-08-20 13:29:41.83589-04	2019-01-22	-1646	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63077	000098200521548	000098200521548	2019-08-20 13:29:41.83589-04	2019-01-22	-2215.51999999999998	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63078	000047900096455	000047900096455	2019-08-20 13:29:41.83589-04	2019-01-24	250000	1	1		pago a proveedores en linea	136	6	0	\N
63079	000098200406895	000098200406895	2019-08-20 13:29:41.83589-04	2019-01-24	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63080	000098200003454	000098200003454	2019-08-20 13:29:41.83589-04	2019-01-24	-4400	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63081	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-24	0.0400000000000000008	1	1		abono de intereses	136	6	0	\N
63082	000023900761564	000023900761564	2019-08-20 13:29:41.83589-04	2019-01-24	-100	1	2		recargo comision bcv res 10	136	6	0	\N
63083	000052500761564	000052500761564	2019-08-20 13:29:41.83589-04	2019-01-24	-10	1	2		comision por recepcion servicios especiales	136	6	0	\N
63084	000052300761564	000052300761564	2019-08-20 13:29:41.83589-04	2019-01-24	-100000	1	2		orden de pago segun nota	136	6	0	\N
63085	000084403743636	000084403743636	2019-08-20 13:29:41.83589-04	2019-01-24	-45	1	2		comision pago movil interbancario	136	6	0	\N
63086	000084703743636	000084703743636	2019-08-20 13:29:41.83589-04	2019-01-24	-15000	1	2		pago movil interbancario	136	6	0	\N
63087	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-25	0.160000000000000003	1	1		abono de intereses	136	6	0	\N
63088	000047900030886	000047900030886	2019-08-20 13:29:41.83589-04	2019-01-25	513000	1	1		pago a proveedores en linea	136	6	0	\N
63089	000098200500822	000098200500822	2019-08-20 13:29:41.83589-04	2019-01-25	-1650	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63090	000098200019916	000098200019916	2019-08-20 13:29:41.83589-04	2019-01-25	-17610	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63091	000098200700070	000098200700070	2019-08-20 13:29:41.83589-04	2019-01-25	-2650	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63092	000084405829027	000084405829027	2019-08-20 13:29:41.83589-04	2019-01-25	-30	1	2		comision pago movil interbancario	136	6	0	\N
63093	000084705829027	000084705829027	2019-08-20 13:29:41.83589-04	2019-01-25	-10000	1	2		pago movil interbancario	136	6	0	\N
63094	000052500907082	000052500907082	2019-08-20 13:29:41.83589-04	2019-01-25	-0.0400000000000000008	1	2		comision por recepcion servicios especiales	136	6	0	\N
63095	000052300907082	000052300907082	2019-08-20 13:29:41.83589-04	2019-01-25	-400	1	2		orden de pago segun nota	136	6	0	\N
63096	000052500907081	000052500907081	2019-08-20 13:29:41.83589-04	2019-01-25	-0.0400000000000000008	1	2		comision por recepcion servicios especiales	136	6	0	\N
63097	000052300907081	000052300907081	2019-08-20 13:29:41.83589-04	2019-01-25	-400	1	2		orden de pago segun nota	136	6	0	\N
63098	000098200399789	000098200399789	2019-08-20 13:29:41.83589-04	2019-01-25	-2980.23999999999978	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63099	000098200000381	000098200000381	2019-08-20 13:29:41.83589-04	2019-01-25	-49858.6999999999971	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63100	000084405777779	000084405777779	2019-08-20 13:29:41.83589-04	2019-01-25	-2.10000000000000009	1	2		comision pago movil interbancario	136	6	0	\N
63101	000084705777779	000084705777779	2019-08-20 13:29:41.83589-04	2019-01-25	-700	1	2		pago movil interbancario	136	6	0	\N
63102	000098200139921	000098200139921	2019-08-20 13:29:41.83589-04	2019-01-28	-2000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63103	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-28	0.140000000000000013	1	1		abono de intereses	136	6	0	\N
63104	000098200689550	000098200689550	2019-08-20 13:29:41.83589-04	2019-01-28	-12600	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63105	000098200817491	000098200817491	2019-08-20 13:29:41.83589-04	2019-01-28	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63106	000098200817361	000098200817361	2019-08-20 13:29:41.83589-04	2019-01-28	-7200	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63107	000023900007290	000023900007290	2019-08-20 13:29:41.83589-04	2019-01-28	-100	1	2		recargo comision bcv res 10	136	6	0	\N
63108	000052500007290	000052500007290	2019-08-20 13:29:41.83589-04	2019-01-28	-30	1	2		comision por recepcion servicios especiales	136	6	0	\N
63109	000052300007290	000052300007290	2019-08-20 13:29:41.83589-04	2019-01-28	-300000	1	2		orden de pago segun nota	136	6	0	\N
63110	000084405930757	000084405930757	2019-08-20 13:29:41.83589-04	2019-01-28	-24	1	2		comision pago movil interbancario	136	6	0	\N
63111	000084705930757	000084705930757	2019-08-20 13:29:41.83589-04	2019-01-28	-8000	1	2		pago movil interbancario	136	6	0	\N
63112	000098200932648	000098200932648	2019-08-20 13:29:41.83589-04	2019-01-28	-3690	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63113	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-28	0.0200000000000000004	1	1		abono de intereses	136	6	0	\N
63114	000098200000712	000098200000712	2019-08-20 13:29:41.83589-04	2019-01-28	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63115	000023900160932	000023900160932	2019-08-20 13:29:41.83589-04	2019-01-28	-100	1	2		recargo comision bcv res 10	136	6	0	\N
63116	000052500160932	000052500160932	2019-08-20 13:29:41.83589-04	2019-01-28	-17.5	1	2		comision por recepcion servicios especiales	136	6	0	\N
63117	000052300160932	000052300160932	2019-08-20 13:29:41.83589-04	2019-01-28	-175000	1	2		orden de pago segun nota	136	6	0	\N
63118	000098200000778	000098200000778	2019-08-20 13:29:41.83589-04	2019-01-29	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63119	000084405227299	000084405227299	2019-08-20 13:29:41.83589-04	2019-01-29	-1.19999999999999996	1	2		comision pago movil interbancario	136	6	0	\N
63120	000084705227299	000084705227299	2019-08-20 13:29:41.83589-04	2019-01-29	-400	1	2		pago movil interbancario	136	6	0	\N
63121	000084405221442	000084405221442	2019-08-20 13:29:41.83589-04	2019-01-29	-15	1	2		comision pago movil interbancario	136	6	0	\N
63122	000084705221442	000084705221442	2019-08-20 13:29:41.83589-04	2019-01-29	-5000	1	2		pago movil interbancario	136	6	0	\N
63123	000098200784898	000098200784898	2019-08-20 13:29:41.83589-04	2019-01-29	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63124	000098200867941	000098200867941	2019-08-20 13:29:41.83589-04	2019-01-29	-3400	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63125	000098200862380	000098200862380	2019-08-20 13:29:41.83589-04	2019-01-29	-1999	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63126	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-29	0.0100000000000000002	1	1		abono de intereses	136	6	0	\N
63127	000000000000000	000000000000000	2019-08-20 13:29:41.83589-04	2019-01-30	0.0100000000000000002	1	1		abono de intereses	136	6	0	\N
63128	000075001656579	000075001656579	2019-08-20 13:29:41.83589-04	2019-01-30	-1125	1	2		consumo tarjeta de pago abra 24	136	6	0	\N
63129	000098200000226	000098200000226	2019-08-20 13:29:41.83589-04	2019-01-30	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63130	000084405341070	000084405341070	2019-08-20 13:29:41.83589-04	2019-01-30	-45	1	2		comision pago movil interbancario	136	6	0	\N
63131	000084705341070	000084705341070	2019-08-20 13:29:41.83589-04	2019-01-30	-15000	1	2		pago movil interbancario	136	6	0	\N
63132	000084705548172	000084705548172	2019-08-20 13:29:41.83589-04	2019-01-31	-1000	1	2		pago movil interbancario	136	6	0	\N
63133	000098200000341	000098200000341	2019-08-20 13:29:41.83589-04	2019-01-31	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63134	000098200138854	000098200138854	2019-08-20 13:29:41.83589-04	2019-01-31	-5300	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63135	000098200155784	000098200155784	2019-08-20 13:29:41.83589-04	2019-01-31	-800	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0	\N
63136	000075001042219	000075001042219	2019-08-20 13:29:41.83589-04	2019-01-31	-800	1	2		consumo tarjeta de pago abra 24	136	6	0	\N
63137	000071600000000	000071600000000	2019-08-20 13:29:41.83589-04	2019-01-31	-4.83999999999999986	1	2		emision de estados de cuenta	136	6	0	\N
63138	000084405548172	000084405548172	2019-08-20 13:29:41.83589-04	2019-01-31	-3	1	2		comision pago movil interbancario	136	6	0	\N
63139	0	0	2019-08-20 13:29:50.535156-04	2019-08-01	-296	1	2	operacion	comi. envio estado de cuenta	134	6	0	\N
63140	0	0	2019-08-20 13:29:50.535156-04	2019-07-31	-833	1	2	operacion	comision de mantenimiento de c	134	6	0	\N
63141	0	0	2019-08-20 13:29:50.535156-04	2019-03-29	-185.430000000000007	1	2	operacion	comision de mantenimiento de c	134	6	0	\N
63142	0	0	2019-08-20 13:29:50.535156-04	2019-03-22	-51.9200000000000017	1	2	operacion	c.comi.env.edo.cta  c 22/03/19	134	6	0	\N
63143	217970564	217970564	2019-08-20 13:29:50.535156-04	2019-03-20	-1500	1	2	operacion	pago tarj credito internet	134	6	0	\N
63144	0	0	2019-08-20 13:29:50.535156-04	2019-03-01	-12.0800000000000001	1	2	operacion	comi. envio estado de cuenta	134	6	0	\N
63145	0	0	2019-08-20 13:29:50.535156-04	2019-04-30	-833	1	2	operacion	comision de mantenimiento de c	134	6	0	\N
63146	230102353	230102353	2019-08-20 13:29:50.535156-04	2019-04-25	-35	1	2	operacion	comision por transferencia	134	6	0	\N
63147	230102353	230102353	2019-08-20 13:29:50.535156-04	2019-04-25	-35000	1	2	operacion	te0230102353transf.banesco ban	134	6	0	\N
63148	229546621	229546621	2019-08-20 13:29:50.535156-04	2019-04-24	-11308.2600000000002	1	2	operacion	pago tarj credito internet	134	6	0	\N
63149	0	0	2019-08-20 13:29:50.535156-04	2019-04-24	-296	1	2	operacion	comision envio estado de cta.	134	6	0	\N
63150	0	0	2019-08-20 13:29:50.535156-04	2019-04-24	-647.57000000000005	1	2	operacion	comision de mantenimiento de c	134	6	0	\N
63151	66767	66767	2019-08-20 13:29:50.535156-04	2019-04-24	50000	1	1	operacion	cr cce tran:banco mercantil	134	6	0	\N
63985	20657204318	20657204318	2019-08-22 09:59:08.472543-04	2019-07-25	-114000	1	2	operacion	banesco pago movil	129	1	0	20657204318
63986	20657204318	20657204318	2019-08-22 09:59:08.472543-04	2019-07-25	-342	1	2	operacion	banesco pago movil	129	1	0	20657204318
63987	20657192882	20657192882	2019-08-22 09:59:08.472543-04	2019-07-25	-115000	1	2	operacion	banesco pago movil	129	1	0	20657192882
63988	20657192882	20657192882	2019-08-22 09:59:08.472543-04	2019-07-25	-345	1	2	operacion	banesco pago movil	129	1	0	20657192882
63989	20657106337	20657106337	2019-08-22 09:59:08.472543-04	2019-07-25	-55500	1	2	operacion	banesco pago movil	129	1	0	20657106337
63990	20657106337	20657106337	2019-08-22 09:59:08.472543-04	2019-07-25	-166.5	1	2	operacion	banesco pago movil	129	1	0	20657106337
63991	02467165215	02467165215	2019-08-22 09:59:08.472543-04	2019-07-25	30000	1	1	operacion	trf.mb 0134 v024671558 valero osorio ghe 3463	129	1	0	02467165215
63992	02467672797	02467672797	2019-08-22 09:59:08.472543-04	2019-07-25	339000	1	1	operacion	trf.mb 0134 v020678381 salama marcano sa 3463	129	1	0	02467672797
63993	02467699232	02467699232	2019-08-22 09:59:08.472543-04	2019-07-25	-226000	1	2	operacion	trf.mb 0134 v010487243 fiorentini uzcate 3463	129	1	0	02467699232
63994	20670830006	20670830006	2019-08-22 09:59:08.472543-04	2019-07-25	-29329.3100000000013	1	2	operacion	compra pos cta/cte mrw (el bosque)	129	1	0	20670830006
\.


--
-- Data for Name: movimientos_info; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.movimientos_info (id, categoria, subcategoria, titular, nota, estatus, activo, fecha_creacion) FROM stdin;
60911	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60912	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60913	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60914	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60915	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60916	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60917	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60918	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60919	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60920	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60921	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60922	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60923	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60924	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60925	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60927	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60928	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60929	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60930	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60931	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60932	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60933	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60934	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60935	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60936	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60937	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60938	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60939	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60940	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60941	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60942	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60943	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60944	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60945	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60946	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60947	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60948	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60949	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60950	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60951	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60952	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60953	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60954	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60955	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60956	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60957	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60958	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60959	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60960	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60961	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60962	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60963	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60964	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60965	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60966	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60967	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60968	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60969	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60970	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60971	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60972	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60973	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60974	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60975	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60976	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60977	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60978	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60979	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60980	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60981	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60982	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60983	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60984	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60985	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60986	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60987	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60988	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60989	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60990	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60991	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60992	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60993	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60994	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
60995	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60996	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60997	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60998	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
60999	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61000	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61001	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61002	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61003	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61004	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61005	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61006	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61007	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61008	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61009	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61010	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61011	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61012	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61013	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61014	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61015	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61016	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61017	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61018	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61019	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61020	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61021	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61022	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61023	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61024	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61025	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61026	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61027	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61028	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61029	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61030	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61031	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61032	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61033	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61034	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61035	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61036	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61037	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61038	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61039	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61040	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61041	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61042	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61043	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61044	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61045	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61046	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61047	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61048	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61049	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61050	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61051	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61052	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61053	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61054	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61055	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61056	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61057	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61058	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61059	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61060	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61061	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61062	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61063	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61064	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61065	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61066	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61067	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61068	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61069	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61070	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61071	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61072	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61073	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61074	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61075	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61076	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61077	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61078	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61079	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61080	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61081	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61082	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61083	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61084	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61085	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61086	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61087	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61088	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61089	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61090	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61091	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61092	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61093	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61094	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61095	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61096	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61097	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61098	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61099	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61100	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61101	1	19	\N		1	t	2019-08-09 11:51:25.375141-04
61102	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61103	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61104	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61105	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61106	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61107	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61108	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61109	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61110	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61111	2	22	\N		1	t	2019-08-09 11:51:25.375141-04
61112	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61113	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61114	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61115	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61116	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61117	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61118	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61119	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61120	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61121	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61122	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61123	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61124	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61125	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61126	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61127	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61128	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61129	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61130	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61131	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61132	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61133	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61134	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61135	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61136	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61137	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61138	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61139	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61140	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61141	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61142	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61143	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61144	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61145	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61146	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61147	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61148	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61149	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61150	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61151	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61152	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61153	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61154	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61155	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61156	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61157	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61158	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61159	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61160	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61161	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61162	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61163	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61164	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61165	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61166	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61167	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61168	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61169	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61170	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61171	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61172	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61173	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61174	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61175	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61176	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61177	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61178	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61179	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61180	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61181	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61182	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61183	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61184	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61185	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61186	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61187	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61188	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61189	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61190	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61191	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61192	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61193	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61194	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61195	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61196	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61197	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61198	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61199	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61200	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61201	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61202	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61203	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61204	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61205	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61206	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61207	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61208	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61209	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61210	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61211	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61212	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61213	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61214	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61215	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61216	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61217	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61218	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61219	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61220	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61221	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61222	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61223	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61224	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61225	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61226	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61227	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61228	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61229	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61230	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61231	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61232	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61233	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61234	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61235	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61236	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61237	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61238	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61239	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61240	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61241	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61242	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61243	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61244	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61245	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61246	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61247	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61248	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61249	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61250	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61251	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61252	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61253	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61254	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61255	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61256	1	19	\N		1	t	2019-08-09 12:10:08.989667-04
61257	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61258	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61259	2	22	\N		1	t	2019-08-09 12:10:08.989667-04
61260	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61261	1	19	\N		1	t	2019-08-09 12:10:18.090089-04
61262	1	19	\N		1	t	2019-08-09 12:10:18.090089-04
61263	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61264	1	19	\N		1	t	2019-08-09 12:10:18.090089-04
61265	1	19	\N		1	t	2019-08-09 12:10:18.090089-04
61266	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61267	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61268	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61269	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61270	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61271	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61272	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61273	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61274	1	19	\N		1	t	2019-08-09 12:10:18.090089-04
61275	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61276	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61277	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61278	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61279	2	22	\N		1	t	2019-08-09 12:10:18.090089-04
61280	1	19	\N		1	t	2019-08-09 12:10:18.090089-04
61281	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61282	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61283	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61284	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61285	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61286	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61287	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61288	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61289	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61290	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61291	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61292	2	22	\N		1	t	2019-08-09 12:10:28.179898-04
61293	1	19	\N		1	t	2019-08-09 12:10:28.179898-04
61294	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61295	1	19	\N		1	t	2019-08-09 21:05:16.674612-04
61296	1	19	\N		1	t	2019-08-09 21:05:16.674612-04
61297	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61298	1	19	\N		1	t	2019-08-09 21:05:16.674612-04
61299	1	19	\N		1	t	2019-08-09 21:05:16.674612-04
61300	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61301	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61302	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61303	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61304	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61305	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61306	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61307	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61308	1	19	\N		1	t	2019-08-09 21:05:16.674612-04
61309	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61310	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61311	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61312	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61313	2	22	\N		1	t	2019-08-09 21:05:16.674612-04
61314	1	19	\N		1	t	2019-08-09 21:05:16.674612-04
61315	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61316	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61317	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61318	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61319	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61320	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61321	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61322	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61323	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61324	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61325	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61326	2	22	\N		1	t	2019-08-10 20:57:02.099808-04
61327	1	19	\N		1	t	2019-08-10 20:57:02.099808-04
61328	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61329	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61330	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61331	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61332	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61333	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61334	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61335	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61336	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61337	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61338	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61339	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61340	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61341	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61342	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61343	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61344	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61345	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61346	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61347	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61348	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61349	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61350	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61351	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61352	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61353	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61354	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61355	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61356	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61357	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61358	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61359	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61360	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61361	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61362	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61363	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61364	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61365	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61366	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61367	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61368	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61369	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61370	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61371	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61372	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61373	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61374	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61375	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61376	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61377	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61378	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61379	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61380	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61381	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61382	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61383	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61384	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61385	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61386	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61387	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61388	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61389	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61390	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61391	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61392	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61393	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61394	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61395	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61396	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61397	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61398	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61399	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61400	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61401	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61402	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61403	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61404	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61405	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61406	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61407	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61408	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61409	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61410	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61411	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61412	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61413	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61414	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61415	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61416	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61417	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61418	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61419	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61420	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61421	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61422	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61423	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61424	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61425	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61426	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61427	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61428	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61429	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61430	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61431	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61432	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61433	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61434	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61435	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61436	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61437	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61438	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61439	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61440	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61441	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61442	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61443	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61444	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61445	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61446	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61447	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61448	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61449	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61450	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61451	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61452	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61453	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61454	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61455	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61456	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61457	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61458	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61459	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61460	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61461	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61462	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61463	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61464	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61465	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61466	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61467	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61468	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61469	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61470	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61471	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61472	1	19	\N		1	t	2019-08-12 15:01:49.971515-04
61473	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61474	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61475	2	22	\N		1	t	2019-08-12 15:01:49.971515-04
61476	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61477	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61478	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61479	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61480	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61481	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61482	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61483	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61484	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61485	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61486	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61487	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61488	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61489	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61490	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61492	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61493	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61494	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61495	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61496	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61497	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61498	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61499	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61500	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61501	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61502	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61503	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61504	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61505	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61506	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61507	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61508	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61509	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61510	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61511	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61512	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61513	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61514	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61515	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61516	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61517	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61518	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61519	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61520	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61521	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61522	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61523	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61524	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61525	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61526	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61527	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61528	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61529	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61530	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61531	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61532	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61533	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61534	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61535	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61536	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61537	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61538	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61539	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61540	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61541	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61542	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61543	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61544	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61545	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61546	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61547	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61548	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61549	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61550	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61551	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61552	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61553	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61554	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61555	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61556	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61557	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61558	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61559	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61560	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61561	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61562	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61563	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61564	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61565	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61566	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61567	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61568	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61569	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61570	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61571	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61572	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61573	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61574	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61575	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61576	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61577	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61578	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61579	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61580	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61581	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61582	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61583	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61584	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61585	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61586	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61587	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61588	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61589	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61590	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61591	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61592	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61593	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61594	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61595	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61596	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61597	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61598	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61599	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61600	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61601	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61602	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61603	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61604	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61605	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61606	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61607	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61608	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61609	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61610	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61611	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61612	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61613	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61614	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61615	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61616	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61617	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61618	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61619	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61620	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61621	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61622	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61623	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61624	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61625	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61626	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61627	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61628	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61629	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61630	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61631	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61632	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61633	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61634	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61635	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61636	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61637	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61638	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61639	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61640	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61641	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61642	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61643	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61644	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61645	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61646	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61647	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61648	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61649	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61650	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61651	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61652	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61653	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61654	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61655	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61656	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61657	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61658	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61659	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61660	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61661	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61662	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61663	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61664	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61665	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61666	1	19	\N		1	t	2019-08-12 15:35:50.973677-04
61667	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61668	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61669	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61670	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61671	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61672	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61673	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61674	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61675	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61676	2	22	\N		1	t	2019-08-12 15:35:50.973677-04
61677	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61678	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61679	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61680	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61681	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61682	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61683	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61684	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61685	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61686	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61687	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61688	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61689	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61690	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61691	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61692	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61693	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61694	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61695	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61696	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61697	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61698	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61699	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61700	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61701	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61702	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61703	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61704	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61705	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61706	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61707	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61708	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61709	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61710	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61711	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61712	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61713	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61714	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61715	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61716	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61717	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61718	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61719	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61720	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61721	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61722	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61723	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61724	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61725	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61726	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61727	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61728	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61729	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61730	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61731	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61732	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61733	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61734	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61735	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61736	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61737	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61738	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61739	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61740	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61741	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61742	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61743	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61744	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61745	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61746	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61747	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61748	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61749	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61750	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61751	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61752	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61753	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61754	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61755	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61756	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61757	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61758	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61759	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61760	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61761	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61762	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61763	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61764	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61765	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61766	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61767	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61768	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61769	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61770	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61771	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61772	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61773	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61774	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61775	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61776	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61777	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61778	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61779	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61780	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61781	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61782	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61783	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61784	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61785	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61786	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61787	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61788	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61789	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61790	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61791	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61792	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61793	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61794	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61795	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61796	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61797	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61798	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61799	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61800	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61801	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61802	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61803	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61804	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61805	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61806	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61807	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61808	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61809	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61810	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61811	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61812	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61813	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61814	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61815	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61816	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61817	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61818	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61819	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61820	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61821	1	19	\N		1	t	2019-08-13 13:53:00.709262-04
61822	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61823	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61824	2	22	\N		1	t	2019-08-13 13:53:00.709262-04
61825	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61826	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61827	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61828	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61829	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61830	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61831	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61832	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61833	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61834	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61835	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61836	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61837	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61838	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61839	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61841	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61842	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61843	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61844	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61845	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61846	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61847	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61848	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61849	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61850	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61851	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61852	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61853	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61854	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61855	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61856	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61857	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61858	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61859	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61860	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61861	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61862	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61863	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61864	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61865	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61866	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61867	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61868	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61869	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61870	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61871	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61872	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61873	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61874	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61875	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61876	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61877	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61878	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61879	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61880	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61881	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61882	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61883	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61884	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61885	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61886	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61887	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61888	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61889	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61890	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61891	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61892	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61893	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61894	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61895	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61896	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61897	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61898	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61899	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61900	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61901	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61902	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61903	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61904	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61905	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61906	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61907	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61908	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61909	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61910	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61911	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61912	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61913	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61914	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61915	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61916	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61917	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61918	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61919	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61920	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61921	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61922	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61923	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61924	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61925	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61926	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61927	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61928	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61929	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61930	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61931	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61932	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61933	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61934	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61935	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61936	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61937	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61938	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61939	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61940	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61941	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61942	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61943	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61944	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61945	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61946	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61947	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61948	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61949	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61950	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61951	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61952	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61953	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61954	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61955	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61956	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61957	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61958	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61959	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61960	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61961	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61962	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61963	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61964	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61965	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61966	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61967	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61968	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61969	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61970	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61971	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61972	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61973	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61974	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61975	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61976	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61977	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61978	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61979	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61980	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61981	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61982	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61983	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61984	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61985	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61986	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61987	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61988	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61989	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61990	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61991	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
61992	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61993	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61994	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61995	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61996	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61997	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61998	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
61999	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62000	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62001	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
62002	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62003	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62004	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62005	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62006	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62007	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62008	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62009	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62010	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62011	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62012	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62013	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62014	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
62015	1	19	\N		1	t	2019-08-13 14:12:13.742913-04
62016	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62017	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62018	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62019	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62020	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62021	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62022	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62023	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62024	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62025	2	22	\N		1	t	2019-08-13 14:12:13.742913-04
62026	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62027	1	19	\N		1	t	2019-08-13 14:34:13.71566-04
62028	1	19	\N		1	t	2019-08-13 14:34:13.71566-04
62029	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62030	1	19	\N		1	t	2019-08-13 14:34:13.71566-04
62031	1	19	\N		1	t	2019-08-13 14:34:13.71566-04
62032	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62033	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62034	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62035	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62036	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62037	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62038	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62039	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62040	1	19	\N		1	t	2019-08-13 14:34:13.71566-04
62041	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62042	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62043	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62044	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62045	2	22	\N		1	t	2019-08-13 14:34:13.71566-04
62046	1	19	\N		1	t	2019-08-13 14:34:13.71566-04
62047	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62048	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62049	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62050	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62051	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62052	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62053	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62054	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62055	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62056	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62057	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62058	2	22	\N		1	t	2019-08-13 14:42:49.944648-04
62059	1	19	\N		1	t	2019-08-13 14:42:49.944648-04
62060	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62061	1	19	\N		1	t	2019-08-13 15:12:07.436254-04
62062	1	19	\N		1	t	2019-08-13 15:12:07.436254-04
62063	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62064	1	19	\N		1	t	2019-08-13 15:12:07.436254-04
62065	1	19	\N		1	t	2019-08-13 15:12:07.436254-04
62066	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62067	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62069	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62070	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62071	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62072	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62073	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62074	1	19	\N		1	t	2019-08-13 15:12:07.436254-04
62075	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62076	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62077	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62078	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62079	2	22	\N		1	t	2019-08-13 15:12:07.436254-04
62080	1	19	\N		1	t	2019-08-13 15:12:07.436254-04
62282	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62283	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62284	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62285	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62286	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62287	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62288	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62289	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62290	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62291	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62292	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62293	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62294	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62295	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62296	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62297	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62298	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62299	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62300	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62301	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62302	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62303	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62304	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62305	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62306	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62307	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62308	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62309	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62310	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62311	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62312	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62313	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62314	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62315	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62316	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62317	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62318	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62319	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62320	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62321	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62322	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62323	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62324	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62325	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62326	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62327	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62328	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62329	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62330	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62331	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62332	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62333	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62334	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62335	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62336	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62337	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62338	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62339	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62340	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62341	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62342	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62343	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62344	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62345	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62346	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62347	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62348	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62349	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62350	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62351	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62352	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62353	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62354	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62355	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62356	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62357	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62358	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62359	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62360	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62361	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62362	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62363	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62364	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62365	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62366	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62367	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62368	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62369	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62370	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62371	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62372	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62373	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62374	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62375	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62376	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62377	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62378	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62379	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62380	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62381	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62382	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62383	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62384	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62385	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62386	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62387	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62388	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62389	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62390	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62391	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62392	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62393	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62394	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62395	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62396	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62397	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62398	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62399	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62400	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62401	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62402	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62403	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62404	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62405	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62406	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62407	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62408	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62409	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62410	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62411	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62412	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62413	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62414	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62415	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62416	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62417	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62418	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62419	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62420	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62421	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62422	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62423	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62424	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62425	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62426	1	19	\N		1	t	2019-08-15 08:53:23.044147-04
62427	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62428	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62429	2	22	\N		1	t	2019-08-15 08:53:23.044147-04
62430	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62431	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62432	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62433	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62434	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62435	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62436	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62437	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62438	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62439	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62440	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62441	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62442	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62443	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62444	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62446	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62447	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62448	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62449	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62450	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62451	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62452	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62453	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62454	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62455	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62456	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62457	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62458	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62459	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62460	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62461	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62462	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62463	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62464	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62465	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62466	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62467	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62468	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62469	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62470	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62471	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62472	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62473	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62474	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62475	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62476	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62477	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62478	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62479	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62480	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62481	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62482	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62483	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62484	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62485	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62486	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62487	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62488	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62489	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62490	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62491	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62492	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62493	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62494	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62495	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62496	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62497	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62498	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62499	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62500	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62501	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62502	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62503	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62504	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62505	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62506	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62507	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62508	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62509	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62510	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62511	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62512	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62513	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62514	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62515	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62516	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62517	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62518	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62519	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62520	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62521	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62522	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62523	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62524	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62525	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62526	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62527	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62528	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62529	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62530	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62531	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62532	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62533	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62534	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62535	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62536	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62537	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62538	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62539	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62540	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62541	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62542	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62543	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62544	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62545	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62546	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62547	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62548	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62549	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62550	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62551	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62552	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62553	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62554	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62555	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62556	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62557	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62558	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62559	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62560	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62561	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62562	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62563	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62564	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62565	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62566	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62567	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62568	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62569	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62570	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62571	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62572	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62573	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62574	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62575	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62576	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62577	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62578	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62579	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62580	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62581	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62582	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62583	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62584	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62585	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62586	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62587	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62588	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62589	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62590	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62591	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62592	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62593	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62594	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62595	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62596	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62597	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62598	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62599	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62600	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62601	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62602	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62603	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62604	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62605	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62606	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62607	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62608	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62609	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62610	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62611	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62612	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62613	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62614	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62615	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62616	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62617	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62618	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62619	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62620	1	19	\N		1	t	2019-08-15 08:53:38.061514-04
62621	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62622	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62623	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62624	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62625	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62626	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62627	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62628	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62629	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62630	2	22	\N		1	t	2019-08-15 08:53:38.061514-04
62631	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62632	1	19	\N		1	t	2019-08-15 08:53:51.561906-04
62633	1	19	\N		1	t	2019-08-15 08:53:51.561906-04
62634	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62635	1	19	\N		1	t	2019-08-15 08:53:51.561906-04
62636	1	19	\N		1	t	2019-08-15 08:53:51.561906-04
62637	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62638	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62639	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62640	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62641	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62642	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62643	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62644	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62645	1	19	\N		1	t	2019-08-15 08:53:51.561906-04
62646	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62647	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62648	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62649	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62650	2	22	\N		1	t	2019-08-15 08:53:51.561906-04
62651	1	19	\N		1	t	2019-08-15 08:53:51.561906-04
62652	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62653	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62654	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62655	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62656	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62657	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62658	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62659	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62660	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62661	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62662	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62663	2	22	\N		1	t	2019-08-15 08:53:59.095879-04
62664	1	19	\N		1	t	2019-08-15 08:53:59.095879-04
62068	2	29	\N	kkkk	1	t	2019-08-13 15:12:07.436254-04
62665	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62666	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62667	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62668	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62669	1	19	\N		1	t	2019-08-20 10:53:53.508171-04
62670	1	19	\N		1	t	2019-08-20 10:53:53.508171-04
62671	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62672	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62673	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62674	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62675	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62676	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62677	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62678	2	22	\N		1	t	2019-08-20 10:53:53.508171-04
62679	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62680	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62681	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62682	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62683	1	19	\N		1	t	2019-08-20 10:57:31.89143-04
62684	1	19	\N		1	t	2019-08-20 10:57:31.89143-04
62685	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62686	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62687	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62688	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62689	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62690	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62691	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62692	2	22	\N		1	t	2019-08-20 10:57:31.89143-04
62693	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62694	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62695	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62696	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62697	1	19	\N		1	t	2019-08-20 11:04:05.540449-04
62698	1	19	\N		1	t	2019-08-20 11:04:05.540449-04
62699	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62700	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62701	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62702	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62703	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62704	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62705	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62706	2	22	\N		1	t	2019-08-20 11:04:05.540449-04
62721	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62722	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62723	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62724	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62725	1	19	\N		1	t	2019-08-20 11:06:29.019037-04
62726	1	19	\N		1	t	2019-08-20 11:06:29.019037-04
62727	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62728	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62729	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62730	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62731	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62732	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62733	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62734	2	22	\N		1	t	2019-08-20 11:06:29.019037-04
62755	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62756	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62757	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62758	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62759	1	19	\N		1	t	2019-08-20 11:24:42.885923-04
62760	1	19	\N		1	t	2019-08-20 11:24:42.885923-04
62761	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62762	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62763	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62764	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62765	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62766	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62767	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62768	2	22	\N		1	t	2019-08-20 11:24:42.885923-04
62769	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62770	1	19	\N		1	t	2019-08-20 13:29:27.579238-04
62771	1	19	\N		1	t	2019-08-20 13:29:27.579238-04
62772	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62773	1	19	\N		1	t	2019-08-20 13:29:27.579238-04
62774	1	19	\N		1	t	2019-08-20 13:29:27.579238-04
62775	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62776	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62777	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62778	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62779	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62780	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62781	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62782	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62783	1	19	\N		1	t	2019-08-20 13:29:27.579238-04
62784	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62785	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62786	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62787	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62788	2	22	\N		1	t	2019-08-20 13:29:27.579238-04
62789	1	19	\N		1	t	2019-08-20 13:29:27.579238-04
62790	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62791	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62792	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62793	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62794	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62795	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62796	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62797	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62798	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62799	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62800	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62801	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62802	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62803	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62804	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62805	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62806	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62807	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62808	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62809	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62810	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62811	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62812	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62813	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62814	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62815	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62816	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62817	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62818	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62819	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62820	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62821	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62822	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62823	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62824	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62825	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62826	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62827	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62828	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62829	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62830	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62831	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62832	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62833	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62834	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62835	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62836	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62837	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62838	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62839	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62840	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62841	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62842	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62843	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62844	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62845	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62846	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62847	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62848	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62849	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62850	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62851	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62852	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62853	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62854	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62855	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62856	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62857	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62858	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62859	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62860	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62861	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62862	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62863	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62864	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62865	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62866	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62867	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62868	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62869	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62870	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62871	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62872	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62873	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62874	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62875	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62876	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62877	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62878	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62879	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62880	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62881	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62882	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62883	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62884	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62885	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62886	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62887	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62888	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62889	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62890	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62891	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62892	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62893	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62894	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62895	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62896	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62897	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62898	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62899	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62900	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62901	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62902	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62903	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62904	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62905	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62906	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62907	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62908	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62909	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62910	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62911	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62912	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62913	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62914	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62915	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62916	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62917	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62918	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62919	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62920	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62921	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62922	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62923	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62924	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62925	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62926	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62927	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62928	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62929	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62930	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62931	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62932	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62933	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62934	1	19	\N		1	t	2019-08-20 13:29:34.647024-04
62935	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62936	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62937	2	22	\N		1	t	2019-08-20 13:29:34.647024-04
62938	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
62939	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62940	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62941	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62942	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62943	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62944	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62945	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62946	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62947	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62948	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62949	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62950	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62951	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62952	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62954	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
62955	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62956	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62957	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62958	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62959	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62960	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62961	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62962	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62963	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62964	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62965	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62966	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62967	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62968	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62969	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
62970	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62971	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62972	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62973	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62974	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62975	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62976	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62977	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62978	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62979	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62980	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62981	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62982	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62983	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62984	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62985	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62986	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62987	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62988	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62989	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
62990	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
62991	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
62992	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62993	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
62994	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62995	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
62996	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62997	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62998	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
62999	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63000	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63001	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63002	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63003	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63004	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63005	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63006	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63007	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63008	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63009	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63010	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63011	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63012	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63013	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63014	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63015	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63016	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63017	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63018	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63019	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63020	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63021	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63022	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63023	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63024	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63025	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63026	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63027	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63028	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63029	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63030	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63031	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63032	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63033	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63034	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63035	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63036	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63037	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63038	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63039	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63040	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63041	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63042	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63043	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63044	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63045	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63046	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63047	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63048	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63049	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63050	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63051	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63052	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63053	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63054	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63055	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63056	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63057	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63058	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63059	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63060	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63061	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63062	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63063	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63064	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63065	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63066	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63067	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63068	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63069	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63070	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63071	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63072	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63073	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63074	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63075	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63076	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63077	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63078	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63079	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63080	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63081	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63082	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63083	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63084	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63085	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63086	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63087	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63088	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63089	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63090	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63091	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63092	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63093	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63094	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63095	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63096	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63097	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63098	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63099	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63100	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63101	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63102	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63103	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63104	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63105	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63106	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63107	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63108	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63109	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63110	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63111	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63112	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63113	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63114	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63115	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63116	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63117	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63118	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63119	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63120	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63121	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63122	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63123	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63124	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63125	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63126	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63127	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63128	1	19	\N		1	t	2019-08-20 13:29:41.850898-04
63129	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63130	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63131	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63132	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63133	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63134	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63135	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63136	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63137	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63138	2	22	\N		1	t	2019-08-20 13:29:41.850898-04
63139	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63140	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63141	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63142	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63143	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63144	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63145	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63146	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63147	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63148	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63149	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63150	2	22	\N		1	t	2019-08-20 13:29:50.55945-04
63151	1	19	\N		1	t	2019-08-20 13:29:50.55945-04
63152	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63153	1	19	\N		1	t	2019-08-22 09:06:40.149384-04
63154	1	19	\N		1	t	2019-08-22 09:06:40.149384-04
63155	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63156	1	19	\N		1	t	2019-08-22 09:06:40.149384-04
63157	1	19	\N		1	t	2019-08-22 09:06:40.149384-04
63158	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63159	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63160	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63161	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63162	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63163	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63164	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63165	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63166	1	19	\N		1	t	2019-08-22 09:06:40.149384-04
63167	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63168	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63169	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63170	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63171	2	22	\N		1	t	2019-08-22 09:06:40.149384-04
63172	1	19	\N		1	t	2019-08-22 09:06:40.149384-04
63194	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63195	1	19	\N		1	t	2019-08-22 09:08:08.836389-04
63196	1	19	\N		1	t	2019-08-22 09:08:08.836389-04
63197	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63198	1	19	\N		1	t	2019-08-22 09:08:08.836389-04
63199	1	19	\N		1	t	2019-08-22 09:08:08.836389-04
63200	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63201	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63202	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63203	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63204	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63205	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63206	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63207	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63208	1	19	\N		1	t	2019-08-22 09:08:08.836389-04
63209	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63210	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63211	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63212	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63213	2	22	\N		1	t	2019-08-22 09:08:08.836389-04
63214	1	19	\N		1	t	2019-08-22 09:08:08.836389-04
63257	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63258	1	19	\N		1	t	2019-08-22 09:37:09.971909-04
63259	1	19	\N		1	t	2019-08-22 09:37:09.971909-04
63260	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63261	1	19	\N		1	t	2019-08-22 09:37:09.971909-04
63262	1	19	\N		1	t	2019-08-22 09:37:09.971909-04
63263	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63264	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63265	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63266	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63267	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63268	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63269	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63270	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63271	1	19	\N		1	t	2019-08-22 09:37:09.971909-04
63272	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63273	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63274	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63275	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63276	2	22	\N		1	t	2019-08-22 09:37:09.971909-04
63277	1	19	\N		1	t	2019-08-22 09:37:09.971909-04
63320	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63321	1	19	\N		1	t	2019-08-22 09:48:08.869438-04
63322	1	19	\N		1	t	2019-08-22 09:48:08.869438-04
63323	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63324	1	19	\N		1	t	2019-08-22 09:48:08.869438-04
63325	1	19	\N		1	t	2019-08-22 09:48:08.869438-04
63326	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63327	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63328	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63329	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63330	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63331	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63332	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63333	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63334	1	19	\N		1	t	2019-08-22 09:48:08.869438-04
63335	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63336	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63337	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63338	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63339	2	22	\N		1	t	2019-08-22 09:48:08.869438-04
63340	1	19	\N		1	t	2019-08-22 09:48:08.869438-04
63341	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63342	1	19	\N		1	t	2019-08-22 09:49:25.740778-04
63343	1	19	\N		1	t	2019-08-22 09:49:25.740778-04
63344	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63345	1	19	\N		1	t	2019-08-22 09:49:25.740778-04
63346	1	19	\N		1	t	2019-08-22 09:49:25.740778-04
63347	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63348	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63349	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63350	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63351	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63352	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63353	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63354	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63355	1	19	\N		1	t	2019-08-22 09:49:25.740778-04
63356	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63357	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63358	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63359	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63360	2	22	\N		1	t	2019-08-22 09:49:25.740778-04
63361	1	19	\N		1	t	2019-08-22 09:49:25.740778-04
63427	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63428	1	19	\N		1	t	2019-08-22 09:52:15.729821-04
63429	1	19	\N		1	t	2019-08-22 09:52:15.729821-04
63430	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63431	1	19	\N		1	t	2019-08-22 09:52:15.729821-04
63432	1	19	\N		1	t	2019-08-22 09:52:15.729821-04
63433	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63434	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63435	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63436	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63437	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63438	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63439	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63440	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63441	1	19	\N		1	t	2019-08-22 09:52:15.729821-04
63442	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63443	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63444	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63445	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63446	2	22	\N		1	t	2019-08-22 09:52:15.729821-04
63447	1	19	\N		1	t	2019-08-22 09:52:15.729821-04
63448	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63449	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63450	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63451	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63452	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63453	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63454	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63455	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63456	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63457	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63458	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63459	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63460	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63461	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63462	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63463	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63464	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63465	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63466	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63467	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63468	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63469	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63470	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63471	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63472	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63473	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63474	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63475	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63476	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63477	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63478	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63479	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63480	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63481	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63482	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63483	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63484	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63485	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63486	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63487	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63488	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63489	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63490	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63491	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63492	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63493	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63494	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63495	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63496	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63497	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63498	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63499	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63500	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63501	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63502	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63503	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63504	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63505	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63506	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63507	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63508	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63509	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63510	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63511	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63512	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63513	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63514	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63515	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63516	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63517	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63518	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63519	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63520	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63521	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63522	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63523	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63524	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63525	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63526	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63527	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63528	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63529	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63530	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63531	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63532	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63533	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63534	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63535	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63536	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63537	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63538	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63539	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63540	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63541	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63542	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63543	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63544	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63545	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63546	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63547	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63548	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63549	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63550	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63551	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63552	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63553	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63554	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63555	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63556	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63557	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63558	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63559	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63560	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63561	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63562	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63563	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63564	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63565	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63566	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63567	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63568	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63569	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63570	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63571	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63572	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63573	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63574	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63575	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63576	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63577	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63578	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63579	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63580	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63581	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63582	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63583	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63584	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63585	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63586	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63587	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63588	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63589	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63590	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63591	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63592	1	19	\N		1	t	2019-08-22 09:52:35.608754-04
63593	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63594	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63595	2	22	\N		1	t	2019-08-22 09:52:35.608754-04
63596	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63597	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63598	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63599	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63600	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63601	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63602	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63603	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63604	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63605	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63606	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63607	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63608	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63609	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63610	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63611	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63612	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63613	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63614	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63615	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63616	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63617	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63618	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63619	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63620	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63621	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63622	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63623	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63624	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63625	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63626	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63627	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63628	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63629	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63630	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63631	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63632	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63633	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63634	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63635	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63636	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63637	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63638	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63639	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63640	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63641	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63642	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63643	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63644	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63645	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63646	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63647	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63648	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63649	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63650	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63651	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63652	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63653	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63654	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63655	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63656	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63657	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63658	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63659	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63660	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63661	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63662	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63663	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63664	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63665	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63666	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63667	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63668	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63669	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63670	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63671	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63672	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63673	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63674	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63675	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63676	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63677	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63678	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63679	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63680	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63681	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63682	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63683	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63684	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63685	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63686	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63687	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63688	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63689	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63690	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63691	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63692	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63693	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63694	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63695	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63696	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63697	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63698	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63699	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63700	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63701	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63702	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63703	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63704	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63705	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63706	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63707	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63708	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63709	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63710	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63711	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63712	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63713	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63714	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63715	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63716	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63717	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63718	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63719	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63720	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63721	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63722	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63723	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63724	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63725	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63726	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63727	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63728	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63729	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63730	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63731	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63732	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63733	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63734	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63735	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63736	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63737	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63738	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63739	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63740	1	19	\N		1	t	2019-08-22 09:53:17.94212-04
63741	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63742	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63743	2	22	\N		1	t	2019-08-22 09:53:17.94212-04
63744	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63745	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63746	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63747	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63748	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63749	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63750	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63751	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63752	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63753	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63754	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63755	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63756	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63757	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63758	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63760	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63761	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63762	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63763	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63764	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63765	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63766	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63767	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63768	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63769	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63770	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63771	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63772	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63773	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63774	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63775	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63776	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63777	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63778	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63779	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63780	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63781	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63782	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63783	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63784	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63785	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63786	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63787	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63788	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63789	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63790	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63791	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63792	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63793	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63794	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63795	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63796	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63797	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63798	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63799	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63800	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63801	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63802	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63803	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63804	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63805	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63806	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63807	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63808	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63809	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63810	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63811	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63812	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63813	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63814	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63815	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63816	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63817	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63818	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63819	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63820	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63821	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63822	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63823	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63824	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63825	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63826	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63827	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63828	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63829	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63830	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63831	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63832	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63833	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63834	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63835	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63836	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63837	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63838	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63839	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63840	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63841	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63842	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63843	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63844	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63845	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63846	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63847	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63848	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63849	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63850	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63851	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63852	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63853	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63854	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63855	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63856	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63857	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63858	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63859	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63860	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63861	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63862	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63863	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63864	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63865	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63866	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63867	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63868	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63869	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63870	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63871	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63872	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63873	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63874	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63875	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63876	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63877	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63878	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63879	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63880	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63881	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63882	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63883	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63884	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63885	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63886	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63887	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63888	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63889	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63890	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63891	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63892	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63893	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63894	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63895	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63896	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63897	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63898	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63899	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63900	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63901	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63902	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63903	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63904	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63905	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63906	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63907	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63908	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63909	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63910	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63911	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63912	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63913	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63914	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63915	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63916	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63917	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63918	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63919	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63920	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63921	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63922	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63923	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63924	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63925	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63926	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63927	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63928	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63929	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63930	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63931	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63932	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63933	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63934	1	19	\N		1	t	2019-08-22 09:53:33.292648-04
63935	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63936	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63937	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63938	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63939	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63940	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63941	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63942	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63943	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63944	2	22	\N		1	t	2019-08-22 09:53:33.292648-04
63945	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63946	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63947	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63948	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63949	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63950	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63951	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63952	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63953	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63954	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63955	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63956	2	22	\N		1	t	2019-08-22 09:54:17.321508-04
63957	1	19	\N		1	t	2019-08-22 09:54:17.321508-04
63958	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63959	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63960	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63961	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63962	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63963	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63964	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63965	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63966	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63967	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63968	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63969	2	22	\N		1	t	2019-08-22 09:54:51.66071-04
63970	1	19	\N		1	t	2019-08-22 09:54:51.66071-04
63971	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63972	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63973	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63974	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63975	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63976	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63977	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63978	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63979	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63980	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63981	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63982	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63983	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63984	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63985	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63986	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63987	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63988	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63989	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63990	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63991	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63992	1	19	\N		1	t	2019-08-22 09:59:08.480256-04
63993	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
63994	2	22	\N		1	t	2019-08-22 09:59:08.480256-04
\.


--
-- Data for Name: subcategorias; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.subcategorias (id, codigo, referencia, titulo, descripcion, categoria, estatus, activo, fecha_creacion) FROM stdin;
20	INT	interes	Intereses	\N	1	1	t	2019-04-08 09:46:43.861978-04
21	COM	comision	Comisiones	\N	2	1	t	2019-04-08 09:46:43.861978-04
22	OTG	otroegreso	Otros egresos	\N	2	1	t	2019-04-08 09:46:43.861978-04
19	OTE	otroingreso	Otros ingresos	\N	1	1	t	2019-04-08 09:46:43.861978-04
23	\N	\N	Ventas	\N	1	1	t	2019-04-29 18:14:37.405701-04
24	\N	\N	Comisiones		1	1	t	2019-04-29 18:14:53.518754-04
25	\N	\N	Prestamos		1	1	t	2019-04-29 18:15:15.336373-04
26	\N	\N	Pago ISLR	\N	2	1	t	2019-04-29 18:15:43.713588-04
27	\N	\N	Nomina	\N	2	1	t	2019-04-29 18:15:57.159017-04
28	\N	\N	Servicios	\N	2	1	t	2019-04-29 18:16:13.623642-04
29	\N	\N	Intereses	\N	2	1	t	2019-04-30 09:30:01.848782-04
\.


--
-- Data for Name: tipos; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.tipos (id, codigo, referencia, grupo, tipo, descripcion, fecha_creacion) FROM stdin;
\.


--
-- Data for Name: titulares; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.titulares (id, tipo, nombre, apellido, rif, telefono, email, estatus, activo, "idCiudad", "idPais", zona_postal, fecha_creacion, usuario) FROM stdin;
\.


--
-- Data for Name: conciliacion_reporte; Type: TABLE DATA; Schema: conciliacion; Owner: geekhack
--

COPY conciliacion.conciliacion_reporte (id, fecha_creacion, descripcion, usuario, total_c, total_nc, total_ncm) FROM stdin;
14	13:31:08.934315-04	\N	6	9	4	0
15	14:23:34.392751-04	\N	1	1	0	0
16	14:24:50.525672-04	\N	6	9	4	0
17	14:26:40.445426-04	\N	1	1	0	0
18	14:29:01.096946-04	\N	1	1	0	0
19	15:26:48.627858-04	\N	6	9	4	0
20	13:53:04.036759-04	\N	1	2	0	0
21	13:53:45.76261-04	\N	1	2	0	0
22	13:55:29.37378-04	\N	1	2	0	0
23	13:56:35.698902-04	\N	1	2	0	0
24	13:57:13.858838-04	\N	1	2	0	0
25	13:58:41.141875-04	\N	1	2	0	0
26	13:59:50.522735-04	\N	1	0	0	0
27	14:01:41.326943-04	\N	1	2	0	0
\.


--
-- Data for Name: conciliacion_reportepago; Type: TABLE DATA; Schema: conciliacion; Owner: geekhack
--

COPY conciliacion.conciliacion_reportepago (id, id_reporte, estatus, id_pago, usuario) FROM stdin;
92	14	t	121	6
93	14	t	116	6
94	14	t	126	6
95	14	t	122	6
96	14	t	161	6
97	14	t	162	6
98	14	t	160	6
99	14	t	186	6
100	14	t	187	6
101	15	t	188	1
102	16	t	121	6
103	16	t	116	6
104	16	t	126	6
105	16	t	122	6
106	16	t	161	6
107	16	t	162	6
108	16	t	160	6
109	16	t	186	6
110	16	t	187	6
111	17	t	188	1
112	18	t	188	1
113	19	t	121	6
114	19	t	116	6
115	19	t	126	6
116	19	t	122	6
117	19	t	161	6
118	19	t	162	6
119	19	t	160	6
120	19	t	186	6
121	19	t	187	6
122	20	t	192	1
123	20	t	193	1
124	21	t	192	1
125	21	t	193	1
126	22	t	192	1
127	22	t	193	1
128	23	t	192	1
129	23	t	193	1
130	24	t	192	1
131	24	t	193	1
132	25	t	192	1
133	25	t	193	1
\.


--
-- Data for Name: ciudades; Type: TABLE DATA; Schema: maestros; Owner: geekhack
--

COPY maestros.ciudades (id, codigo, referencia, nombre, descripcion, estatus, activo, "idPais", estado) FROM stdin;
1	1	\N	Maroa	\N	\N	t	\N	1
2	2	\N	Puerto Ayacucho	\N	\N	t	\N	1
3	3	\N	San Fernando de Atabapo	\N	\N	t	\N	1
4	4	\N	Anaco	\N	\N	t	\N	2
5	5	\N	Aragua de Barcelona	\N	\N	t	\N	2
6	6	\N	Barcelona	\N	\N	t	\N	2
7	7	\N	Boca de Uchire	\N	\N	t	\N	2
8	8	\N	Cantaura	\N	\N	t	\N	2
9	9	\N	Clarines	\N	\N	t	\N	2
10	10	\N	El Chaparro	\N	\N	t	\N	2
11	11	\N	El Pao Anzoátegui	\N	\N	t	\N	2
12	12	\N	El Tigre	\N	\N	t	\N	2
13	13	\N	El Tigrito	\N	\N	t	\N	2
14	14	\N	Guanape	\N	\N	t	\N	2
15	15	\N	Guanta	\N	\N	t	\N	2
16	16	\N	Lechería	\N	\N	t	\N	2
17	17	\N	Onoto	\N	\N	t	\N	2
18	18	\N	Pariaguán	\N	\N	t	\N	2
19	19	\N	Píritu	\N	\N	t	\N	2
20	20	\N	Puerto La Cruz	\N	\N	t	\N	2
21	21	\N	Puerto Píritu	\N	\N	t	\N	2
22	22	\N	Sabana de Uchire	\N	\N	t	\N	2
23	23	\N	San Mateo Anzoátegui	\N	\N	t	\N	2
24	24	\N	San Pablo Anzoátegui	\N	\N	t	\N	2
25	25	\N	San Tomé	\N	\N	t	\N	2
26	26	\N	Santa Ana de Anzoátegui	\N	\N	t	\N	2
27	27	\N	Santa Fe Anzoátegui	\N	\N	t	\N	2
28	28	\N	Santa Rosa	\N	\N	t	\N	2
29	29	\N	Soledad	\N	\N	t	\N	2
30	30	\N	Urica	\N	\N	t	\N	2
31	31	\N	Valle de Guanape	\N	\N	t	\N	2
32	43	\N	Achaguas	\N	\N	t	\N	3
33	44	\N	Biruaca	\N	\N	t	\N	3
34	45	\N	Bruzual	\N	\N	t	\N	3
35	46	\N	El Amparo	\N	\N	t	\N	3
36	47	\N	El Nula	\N	\N	t	\N	3
37	48	\N	Elorza	\N	\N	t	\N	3
38	49	\N	Guasdualito	\N	\N	t	\N	3
39	50	\N	Mantecal	\N	\N	t	\N	3
40	51	\N	Puerto Páez	\N	\N	t	\N	3
41	52	\N	San Fernando de Apure	\N	\N	t	\N	3
42	53	\N	San Juan de Payara	\N	\N	t	\N	3
43	54	\N	Barbacoas	\N	\N	t	\N	4
44	55	\N	Cagua	\N	\N	t	\N	4
45	56	\N	Camatagua	\N	\N	t	\N	4
46	58	\N	Choroní	\N	\N	t	\N	4
47	59	\N	Colonia Tovar	\N	\N	t	\N	4
48	60	\N	El Consejo	\N	\N	t	\N	4
49	61	\N	La Victoria	\N	\N	t	\N	4
50	62	\N	Las Tejerías	\N	\N	t	\N	4
51	63	\N	Magdaleno	\N	\N	t	\N	4
52	64	\N	Maracay	\N	\N	t	\N	4
53	65	\N	Ocumare de La Costa	\N	\N	t	\N	4
54	66	\N	Palo Negro	\N	\N	t	\N	4
55	67	\N	San Casimiro	\N	\N	t	\N	4
56	68	\N	San Mateo	\N	\N	t	\N	4
57	69	\N	San Sebastián	\N	\N	t	\N	4
58	70	\N	Santa Cruz de Aragua	\N	\N	t	\N	4
59	71	\N	Tocorón	\N	\N	t	\N	4
60	72	\N	Turmero	\N	\N	t	\N	4
61	73	\N	Villa de Cura	\N	\N	t	\N	4
62	74	\N	Zuata	\N	\N	t	\N	4
63	75	\N	Barinas	\N	\N	t	\N	5
64	76	\N	Barinitas	\N	\N	t	\N	5
65	77	\N	Barrancas	\N	\N	t	\N	5
66	78	\N	Calderas	\N	\N	t	\N	5
67	79	\N	Capitanejo	\N	\N	t	\N	5
68	80	\N	Ciudad Bolivia	\N	\N	t	\N	5
69	81	\N	El Cantón	\N	\N	t	\N	5
70	82	\N	Las Veguitas	\N	\N	t	\N	5
71	83	\N	Libertad de Barinas	\N	\N	t	\N	5
72	84	\N	Sabaneta	\N	\N	t	\N	5
73	85	\N	Santa Bárbara de Barinas	\N	\N	t	\N	5
74	86	\N	Socopó	\N	\N	t	\N	5
75	87	\N	Caicara del Orinoco	\N	\N	t	\N	6
76	88	\N	Canaima	\N	\N	t	\N	6
77	89	\N	Ciudad Bolívar	\N	\N	t	\N	6
78	90	\N	Ciudad Piar	\N	\N	t	\N	6
79	91	\N	El Callao	\N	\N	t	\N	6
80	92	\N	El Dorado	\N	\N	t	\N	6
81	93	\N	El Manteco	\N	\N	t	\N	6
82	94	\N	El Palmar	\N	\N	t	\N	6
83	95	\N	El Pao	\N	\N	t	\N	6
84	96	\N	Guasipati	\N	\N	t	\N	6
85	97	\N	Guri	\N	\N	t	\N	6
86	98	\N	La Paragua	\N	\N	t	\N	6
87	99	\N	Matanzas	\N	\N	t	\N	6
88	100	\N	Puerto Ordaz	\N	\N	t	\N	6
89	101	\N	San Félix	\N	\N	t	\N	6
90	102	\N	Santa Elena de Uairén	\N	\N	t	\N	6
91	103	\N	Tumeremo	\N	\N	t	\N	6
92	104	\N	Unare	\N	\N	t	\N	6
93	105	\N	Upata	\N	\N	t	\N	6
94	106	\N	Bejuma	\N	\N	t	\N	7
95	107	\N	Belén	\N	\N	t	\N	7
96	108	\N	Campo de Carabobo	\N	\N	t	\N	7
97	109	\N	Canoabo	\N	\N	t	\N	7
98	110	\N	Central Tacarigua	\N	\N	t	\N	7
99	111	\N	Chirgua	\N	\N	t	\N	7
100	112	\N	Ciudad Alianza	\N	\N	t	\N	7
101	113	\N	El Palito	\N	\N	t	\N	7
102	114	\N	Guacara	\N	\N	t	\N	7
103	115	\N	Guigue	\N	\N	t	\N	7
104	116	\N	Las Trincheras	\N	\N	t	\N	7
105	117	\N	Los Guayos	\N	\N	t	\N	7
106	118	\N	Mariara	\N	\N	t	\N	7
107	119	\N	Miranda	\N	\N	t	\N	7
108	120	\N	Montalbán	\N	\N	t	\N	7
109	121	\N	Morón	\N	\N	t	\N	7
110	122	\N	Naguanagua	\N	\N	t	\N	7
111	123	\N	Puerto Cabello	\N	\N	t	\N	7
112	124	\N	San Joaquín	\N	\N	t	\N	7
113	125	\N	Tocuyito	\N	\N	t	\N	7
114	126	\N	Urama	\N	\N	t	\N	7
115	127	\N	Valencia	\N	\N	t	\N	7
116	128	\N	Vigirimita	\N	\N	t	\N	7
117	129	\N	Aguirre	\N	\N	t	\N	8
118	130	\N	Apartaderos Cojedes	\N	\N	t	\N	8
119	131	\N	Arismendi	\N	\N	t	\N	8
120	132	\N	Camuriquito	\N	\N	t	\N	8
121	133	\N	El Baúl	\N	\N	t	\N	8
122	134	\N	El Limón	\N	\N	t	\N	8
123	135	\N	El Pao Cojedes	\N	\N	t	\N	8
124	136	\N	El Socorro	\N	\N	t	\N	8
125	137	\N	La Aguadita	\N	\N	t	\N	8
126	138	\N	Las Vegas	\N	\N	t	\N	8
127	139	\N	Libertad de Cojedes	\N	\N	t	\N	8
128	140	\N	Mapuey	\N	\N	t	\N	8
129	141	\N	Piñedo	\N	\N	t	\N	8
130	142	\N	Samancito	\N	\N	t	\N	8
131	143	\N	San Carlos	\N	\N	t	\N	8
132	144	\N	Sucre	\N	\N	t	\N	8
133	145	\N	Tinaco	\N	\N	t	\N	8
134	146	\N	Tinaquillo	\N	\N	t	\N	8
135	147	\N	Vallecito	\N	\N	t	\N	8
136	148	\N	Tucupita	\N	\N	t	\N	9
137	149	\N	Caracas	\N	\N	t	\N	24
138	150	\N	El Junquito	\N	\N	t	\N	24
139	151	\N	Adícora	\N	\N	t	\N	10
140	152	\N	Boca de Aroa	\N	\N	t	\N	10
141	153	\N	Cabure	\N	\N	t	\N	10
142	154	\N	Capadare	\N	\N	t	\N	10
143	155	\N	Capatárida	\N	\N	t	\N	10
144	156	\N	Chichiriviche	\N	\N	t	\N	10
145	157	\N	Churuguara	\N	\N	t	\N	10
146	158	\N	Coro	\N	\N	t	\N	10
147	159	\N	Cumarebo	\N	\N	t	\N	10
148	160	\N	Dabajuro	\N	\N	t	\N	10
149	161	\N	Judibana	\N	\N	t	\N	10
150	162	\N	La Cruz de Taratara	\N	\N	t	\N	10
151	163	\N	La Vela de Coro	\N	\N	t	\N	10
152	164	\N	Los Taques	\N	\N	t	\N	10
153	165	\N	Maparari	\N	\N	t	\N	10
154	166	\N	Mene de Mauroa	\N	\N	t	\N	10
155	167	\N	Mirimire	\N	\N	t	\N	10
156	168	\N	Pedregal	\N	\N	t	\N	10
157	169	\N	Píritu Falcón	\N	\N	t	\N	10
158	170	\N	Pueblo Nuevo Falcón	\N	\N	t	\N	10
159	171	\N	Puerto Cumarebo	\N	\N	t	\N	10
160	172	\N	Punta Cardón	\N	\N	t	\N	10
161	173	\N	Punto Fijo	\N	\N	t	\N	10
162	174	\N	San Juan de Los Cayos	\N	\N	t	\N	10
163	175	\N	San Luis	\N	\N	t	\N	10
164	176	\N	Santa Ana Falcón	\N	\N	t	\N	10
165	177	\N	Santa Cruz De Bucaral	\N	\N	t	\N	10
166	178	\N	Tocopero	\N	\N	t	\N	10
167	179	\N	Tocuyo de La Costa	\N	\N	t	\N	10
168	180	\N	Tucacas	\N	\N	t	\N	10
169	181	\N	Yaracal	\N	\N	t	\N	10
170	182	\N	Altagracia de Orituco	\N	\N	t	\N	11
171	183	\N	Cabruta	\N	\N	t	\N	11
172	184	\N	Calabozo	\N	\N	t	\N	11
173	185	\N	Camaguán	\N	\N	t	\N	11
174	196	\N	Chaguaramas Guárico	\N	\N	t	\N	11
175	197	\N	El Socorro	\N	\N	t	\N	11
176	198	\N	El Sombrero	\N	\N	t	\N	11
177	199	\N	Las Mercedes de Los Llanos	\N	\N	t	\N	11
178	200	\N	Lezama	\N	\N	t	\N	11
179	201	\N	Onoto	\N	\N	t	\N	11
180	202	\N	Ortíz	\N	\N	t	\N	11
181	203	\N	San José de Guaribe	\N	\N	t	\N	11
182	204	\N	San Juan de Los Morros	\N	\N	t	\N	11
183	205	\N	San Rafael de Laya	\N	\N	t	\N	11
184	206	\N	Santa María de Ipire	\N	\N	t	\N	11
185	207	\N	Tucupido	\N	\N	t	\N	11
186	208	\N	Valle de La Pascua	\N	\N	t	\N	11
187	209	\N	Zaraza	\N	\N	t	\N	11
188	210	\N	Aguada Grande	\N	\N	t	\N	12
189	211	\N	Atarigua	\N	\N	t	\N	12
190	212	\N	Barquisimeto	\N	\N	t	\N	12
191	213	\N	Bobare	\N	\N	t	\N	12
192	214	\N	Cabudare	\N	\N	t	\N	12
193	215	\N	Carora	\N	\N	t	\N	12
194	216	\N	Cubiro	\N	\N	t	\N	12
195	217	\N	Cují	\N	\N	t	\N	12
196	218	\N	Duaca	\N	\N	t	\N	12
197	219	\N	El Manzano	\N	\N	t	\N	12
198	220	\N	El Tocuyo	\N	\N	t	\N	12
199	221	\N	Guaríco	\N	\N	t	\N	12
200	222	\N	Humocaro Alto	\N	\N	t	\N	12
201	223	\N	Humocaro Bajo	\N	\N	t	\N	12
202	224	\N	La Miel	\N	\N	t	\N	12
203	225	\N	Moroturo	\N	\N	t	\N	12
204	226	\N	Quíbor	\N	\N	t	\N	12
205	227	\N	Río Claro	\N	\N	t	\N	12
206	228	\N	Sanare	\N	\N	t	\N	12
207	229	\N	Santa Inés	\N	\N	t	\N	12
208	230	\N	Sarare	\N	\N	t	\N	12
209	231	\N	Siquisique	\N	\N	t	\N	12
210	232	\N	Tintorero	\N	\N	t	\N	12
211	233	\N	Apartaderos Mérida	\N	\N	t	\N	13
212	234	\N	Arapuey	\N	\N	t	\N	13
213	235	\N	Bailadores	\N	\N	t	\N	13
214	236	\N	Caja Seca	\N	\N	t	\N	13
215	237	\N	Canaguá	\N	\N	t	\N	13
216	238	\N	Chachopo	\N	\N	t	\N	13
217	239	\N	Chiguara	\N	\N	t	\N	13
218	240	\N	Ejido	\N	\N	t	\N	13
219	241	\N	El Vigía	\N	\N	t	\N	13
220	242	\N	La Azulita	\N	\N	t	\N	13
221	243	\N	La Playa	\N	\N	t	\N	13
222	244	\N	Lagunillas Mérida	\N	\N	t	\N	13
223	245	\N	Mérida	\N	\N	t	\N	13
224	246	\N	Mesa de Bolívar	\N	\N	t	\N	13
225	247	\N	Mucuchíes	\N	\N	t	\N	13
226	248	\N	Mucujepe	\N	\N	t	\N	13
227	249	\N	Mucuruba	\N	\N	t	\N	13
228	250	\N	Nueva Bolivia	\N	\N	t	\N	13
229	251	\N	Palmarito	\N	\N	t	\N	13
230	252	\N	Pueblo Llano	\N	\N	t	\N	13
231	253	\N	Santa Cruz de Mora	\N	\N	t	\N	13
232	254	\N	Santa Elena de Arenales	\N	\N	t	\N	13
233	255	\N	Santo Domingo	\N	\N	t	\N	13
234	256	\N	Tabáy	\N	\N	t	\N	13
235	257	\N	Timotes	\N	\N	t	\N	13
236	258	\N	Torondoy	\N	\N	t	\N	13
237	259	\N	Tovar	\N	\N	t	\N	13
238	260	\N	Tucani	\N	\N	t	\N	13
239	261	\N	Zea	\N	\N	t	\N	13
240	262	\N	Araguita	\N	\N	t	\N	14
241	263	\N	Carrizal	\N	\N	t	\N	14
242	264	\N	Caucagua	\N	\N	t	\N	14
243	265	\N	Chaguaramas Miranda	\N	\N	t	\N	14
244	266	\N	Charallave	\N	\N	t	\N	14
245	267	\N	Chirimena	\N	\N	t	\N	14
246	268	\N	Chuspa	\N	\N	t	\N	14
247	269	\N	Cúa	\N	\N	t	\N	14
248	270	\N	Cupira	\N	\N	t	\N	14
249	271	\N	Curiepe	\N	\N	t	\N	14
250	272	\N	El Guapo	\N	\N	t	\N	14
251	273	\N	El Jarillo	\N	\N	t	\N	14
252	274	\N	Filas de Mariche	\N	\N	t	\N	14
253	275	\N	Guarenas	\N	\N	t	\N	14
254	276	\N	Guatire	\N	\N	t	\N	14
255	277	\N	Higuerote	\N	\N	t	\N	14
256	278	\N	Los Anaucos	\N	\N	t	\N	14
257	279	\N	Los Teques	\N	\N	t	\N	14
258	280	\N	Ocumare del Tuy	\N	\N	t	\N	14
259	281	\N	Panaquire	\N	\N	t	\N	14
260	282	\N	Paracotos	\N	\N	t	\N	14
261	283	\N	Río Chico	\N	\N	t	\N	14
262	284	\N	San Antonio de Los Altos	\N	\N	t	\N	14
263	285	\N	San Diego de Los Altos	\N	\N	t	\N	14
264	286	\N	San Fernando del Guapo	\N	\N	t	\N	14
265	287	\N	San Francisco de Yare	\N	\N	t	\N	14
266	288	\N	San José de Los Altos	\N	\N	t	\N	14
267	289	\N	San José de Río Chico	\N	\N	t	\N	14
268	290	\N	San Pedro de Los Altos	\N	\N	t	\N	14
269	291	\N	Santa Lucía	\N	\N	t	\N	14
270	292	\N	Santa Teresa	\N	\N	t	\N	14
271	293	\N	Tacarigua de La Laguna	\N	\N	t	\N	14
272	294	\N	Tacarigua de Mamporal	\N	\N	t	\N	14
273	295	\N	Tácata	\N	\N	t	\N	14
274	296	\N	Turumo	\N	\N	t	\N	14
275	297	\N	Aguasay	\N	\N	t	\N	15
276	298	\N	Aragua de Maturín	\N	\N	t	\N	15
277	299	\N	Barrancas del Orinoco	\N	\N	t	\N	15
278	300	\N	Caicara de Maturín	\N	\N	t	\N	15
279	301	\N	Caripe	\N	\N	t	\N	15
280	302	\N	Caripito	\N	\N	t	\N	15
281	303	\N	Chaguaramal	\N	\N	t	\N	15
282	305	\N	Chaguaramas Monagas	\N	\N	t	\N	15
283	307	\N	El Furrial	\N	\N	t	\N	15
284	308	\N	El Tejero	\N	\N	t	\N	15
285	309	\N	Jusepín	\N	\N	t	\N	15
286	310	\N	La Toscana	\N	\N	t	\N	15
287	311	\N	Maturín	\N	\N	t	\N	15
288	312	\N	Miraflores	\N	\N	t	\N	15
289	313	\N	Punta de Mata	\N	\N	t	\N	15
290	314	\N	Quiriquire	\N	\N	t	\N	15
291	315	\N	San Antonio de Maturín	\N	\N	t	\N	15
292	316	\N	San Vicente Monagas	\N	\N	t	\N	15
293	317	\N	Santa Bárbara	\N	\N	t	\N	15
294	318	\N	Temblador	\N	\N	t	\N	15
295	319	\N	Teresen	\N	\N	t	\N	15
296	320	\N	Uracoa	\N	\N	t	\N	15
297	321	\N	Altagracia	\N	\N	t	\N	16
298	322	\N	Boca de Pozo	\N	\N	t	\N	16
299	323	\N	Boca de Río	\N	\N	t	\N	16
300	324	\N	El Espinal	\N	\N	t	\N	16
301	325	\N	El Valle del Espíritu Santo	\N	\N	t	\N	16
302	326	\N	El Yaque	\N	\N	t	\N	16
303	327	\N	Juangriego	\N	\N	t	\N	16
304	328	\N	La Asunción	\N	\N	t	\N	16
305	329	\N	La Guardia	\N	\N	t	\N	16
306	330	\N	Pampatar	\N	\N	t	\N	16
307	331	\N	Porlamar	\N	\N	t	\N	16
308	332	\N	Puerto Fermín	\N	\N	t	\N	16
309	333	\N	Punta de Piedras	\N	\N	t	\N	16
310	334	\N	San Francisco de Macanao	\N	\N	t	\N	16
311	335	\N	San Juan Bautista	\N	\N	t	\N	16
312	336	\N	San Pedro de Coche	\N	\N	t	\N	16
313	337	\N	Santa Ana de Nueva Esparta	\N	\N	t	\N	16
314	338	\N	Villa Rosa	\N	\N	t	\N	16
315	339	\N	Acarigua	\N	\N	t	\N	17
316	340	\N	Agua Blanca	\N	\N	t	\N	17
317	341	\N	Araure	\N	\N	t	\N	17
318	342	\N	Biscucuy	\N	\N	t	\N	17
319	343	\N	Boconoito	\N	\N	t	\N	17
320	344	\N	Campo Elías	\N	\N	t	\N	17
321	345	\N	Chabasquén	\N	\N	t	\N	17
322	346	\N	Guanare	\N	\N	t	\N	17
323	347	\N	Guanarito	\N	\N	t	\N	17
324	348	\N	La Aparición	\N	\N	t	\N	17
325	349	\N	La Misión	\N	\N	t	\N	17
326	350	\N	Mesa de Cavacas	\N	\N	t	\N	17
327	351	\N	Ospino	\N	\N	t	\N	17
328	352	\N	Papelón	\N	\N	t	\N	17
329	353	\N	Payara	\N	\N	t	\N	17
330	354	\N	Pimpinela	\N	\N	t	\N	17
331	355	\N	Píritu de Portuguesa	\N	\N	t	\N	17
332	356	\N	San Rafael de Onoto	\N	\N	t	\N	17
333	357	\N	Santa Rosalía	\N	\N	t	\N	17
334	358	\N	Turén	\N	\N	t	\N	17
335	359	\N	Altos de Sucre	\N	\N	t	\N	18
336	360	\N	Araya	\N	\N	t	\N	18
337	361	\N	Cariaco	\N	\N	t	\N	18
338	362	\N	Carúpano	\N	\N	t	\N	18
339	363	\N	Casanay	\N	\N	t	\N	18
340	364	\N	Cumaná	\N	\N	t	\N	18
341	365	\N	Cumanacoa	\N	\N	t	\N	18
342	366	\N	El Morro Puerto Santo	\N	\N	t	\N	18
343	367	\N	El Pilar	\N	\N	t	\N	18
344	368	\N	El Poblado	\N	\N	t	\N	18
345	369	\N	Guaca	\N	\N	t	\N	18
346	370	\N	Guiria	\N	\N	t	\N	18
347	371	\N	Irapa	\N	\N	t	\N	18
348	372	\N	Manicuare	\N	\N	t	\N	18
349	373	\N	Mariguitar	\N	\N	t	\N	18
350	374	\N	Río Caribe	\N	\N	t	\N	18
351	375	\N	San Antonio del Golfo	\N	\N	t	\N	18
352	376	\N	San José de Aerocuar	\N	\N	t	\N	18
353	377	\N	San Vicente de Sucre	\N	\N	t	\N	18
354	378	\N	Santa Fe de Sucre	\N	\N	t	\N	18
355	379	\N	Tunapuy	\N	\N	t	\N	18
356	380	\N	Yaguaraparo	\N	\N	t	\N	18
357	381	\N	Yoco	\N	\N	t	\N	18
358	382	\N	Abejales	\N	\N	t	\N	19
359	383	\N	Borota	\N	\N	t	\N	19
360	384	\N	Bramon	\N	\N	t	\N	19
361	385	\N	Capacho	\N	\N	t	\N	19
362	386	\N	Colón	\N	\N	t	\N	19
363	387	\N	Coloncito	\N	\N	t	\N	19
364	388	\N	Cordero	\N	\N	t	\N	19
365	389	\N	El Cobre	\N	\N	t	\N	19
366	390	\N	El Pinal	\N	\N	t	\N	19
367	391	\N	Independencia	\N	\N	t	\N	19
368	392	\N	La Fría	\N	\N	t	\N	19
369	393	\N	La Grita	\N	\N	t	\N	19
370	394	\N	La Pedrera	\N	\N	t	\N	19
371	395	\N	La Tendida	\N	\N	t	\N	19
372	396	\N	Las Delicias	\N	\N	t	\N	19
373	397	\N	Las Hernández	\N	\N	t	\N	19
374	398	\N	Lobatera	\N	\N	t	\N	19
375	399	\N	Michelena	\N	\N	t	\N	19
376	400	\N	Palmira	\N	\N	t	\N	19
377	401	\N	Pregonero	\N	\N	t	\N	19
378	402	\N	Queniquea	\N	\N	t	\N	19
379	403	\N	Rubio	\N	\N	t	\N	19
380	404	\N	San Antonio del Tachira	\N	\N	t	\N	19
381	405	\N	San Cristobal	\N	\N	t	\N	19
382	406	\N	San José de Bolívar	\N	\N	t	\N	19
383	407	\N	San Josecito	\N	\N	t	\N	19
384	408	\N	San Pedro del Río	\N	\N	t	\N	19
385	409	\N	Santa Ana Táchira	\N	\N	t	\N	19
386	410	\N	Seboruco	\N	\N	t	\N	19
387	411	\N	Táriba	\N	\N	t	\N	19
388	412	\N	Umuquena	\N	\N	t	\N	19
389	413	\N	Ureña	\N	\N	t	\N	19
390	414	\N	Batatal	\N	\N	t	\N	20
391	415	\N	Betijoque	\N	\N	t	\N	20
392	416	\N	Boconó	\N	\N	t	\N	20
393	417	\N	Carache	\N	\N	t	\N	20
394	418	\N	Chejende	\N	\N	t	\N	20
395	419	\N	Cuicas	\N	\N	t	\N	20
396	420	\N	El Dividive	\N	\N	t	\N	20
397	421	\N	El Jaguito	\N	\N	t	\N	20
398	422	\N	Escuque	\N	\N	t	\N	20
399	423	\N	Isnotú	\N	\N	t	\N	20
400	424	\N	Jajó	\N	\N	t	\N	20
401	425	\N	La Ceiba	\N	\N	t	\N	20
402	426	\N	La Concepción de Trujllo	\N	\N	t	\N	20
403	427	\N	La Mesa de Esnujaque	\N	\N	t	\N	20
404	428	\N	La Puerta	\N	\N	t	\N	20
405	429	\N	La Quebrada	\N	\N	t	\N	20
406	430	\N	Mendoza Fría	\N	\N	t	\N	20
407	431	\N	Meseta de Chimpire	\N	\N	t	\N	20
408	432	\N	Monay	\N	\N	t	\N	20
409	433	\N	Motatán	\N	\N	t	\N	20
410	434	\N	Pampán	\N	\N	t	\N	20
411	435	\N	Pampanito	\N	\N	t	\N	20
412	436	\N	Sabana de Mendoza	\N	\N	t	\N	20
413	437	\N	San Lázaro	\N	\N	t	\N	20
414	438	\N	Santa Ana de Trujillo	\N	\N	t	\N	20
415	439	\N	Tostós	\N	\N	t	\N	20
416	440	\N	Trujillo	\N	\N	t	\N	20
417	441	\N	Valera	\N	\N	t	\N	20
418	442	\N	Carayaca	\N	\N	t	\N	21
419	443	\N	Litoral	\N	\N	t	\N	21
420	444	\N	Archipiélago Los Roques	\N	\N	t	\N	25
421	445	\N	Aroa	\N	\N	t	\N	22
422	446	\N	Boraure	\N	\N	t	\N	22
423	447	\N	Campo Elías de Yaracuy	\N	\N	t	\N	22
424	448	\N	Chivacoa	\N	\N	t	\N	22
425	449	\N	Cocorote	\N	\N	t	\N	22
426	450	\N	Farriar	\N	\N	t	\N	22
427	451	\N	Guama	\N	\N	t	\N	22
428	452	\N	Marín	\N	\N	t	\N	22
429	453	\N	Nirgua	\N	\N	t	\N	22
430	454	\N	Sabana de Parra	\N	\N	t	\N	22
431	455	\N	Salom	\N	\N	t	\N	22
432	456	\N	San Felipe	\N	\N	t	\N	22
433	457	\N	San Pablo de Yaracuy	\N	\N	t	\N	22
434	458	\N	Urachiche	\N	\N	t	\N	22
435	459	\N	Yaritagua	\N	\N	t	\N	22
436	460	\N	Yumare	\N	\N	t	\N	22
437	461	\N	Bachaquero	\N	\N	t	\N	23
438	462	\N	Bobures	\N	\N	t	\N	23
439	463	\N	Cabimas	\N	\N	t	\N	23
440	464	\N	Campo Concepción	\N	\N	t	\N	23
441	465	\N	Campo Mara	\N	\N	t	\N	23
442	466	\N	Campo Rojo	\N	\N	t	\N	23
443	467	\N	Carrasquero	\N	\N	t	\N	23
444	468	\N	Casigua	\N	\N	t	\N	23
445	469	\N	Chiquinquirá	\N	\N	t	\N	23
446	470	\N	Ciudad Ojeda	\N	\N	t	\N	23
447	471	\N	El Batey	\N	\N	t	\N	23
448	472	\N	El Carmelo	\N	\N	t	\N	23
449	473	\N	El Chivo	\N	\N	t	\N	23
450	474	\N	El Guayabo	\N	\N	t	\N	23
451	475	\N	El Mene	\N	\N	t	\N	23
452	476	\N	El Venado	\N	\N	t	\N	23
453	477	\N	Encontrados	\N	\N	t	\N	23
454	478	\N	Gibraltar	\N	\N	t	\N	23
455	479	\N	Isla de Toas	\N	\N	t	\N	23
456	480	\N	La Concepción del Zulia	\N	\N	t	\N	23
457	481	\N	La Paz	\N	\N	t	\N	23
458	482	\N	La Sierrita	\N	\N	t	\N	23
459	483	\N	Lagunillas del Zulia	\N	\N	t	\N	23
460	484	\N	Las Piedras de Perijá	\N	\N	t	\N	23
461	485	\N	Los Cortijos	\N	\N	t	\N	23
462	486	\N	Machiques	\N	\N	t	\N	23
463	487	\N	Maracaibo	\N	\N	t	\N	23
464	488	\N	Mene Grande	\N	\N	t	\N	23
465	489	\N	Palmarejo	\N	\N	t	\N	23
466	490	\N	Paraguaipoa	\N	\N	t	\N	23
467	491	\N	Potrerito	\N	\N	t	\N	23
468	492	\N	Pueblo Nuevo del Zulia	\N	\N	t	\N	23
469	493	\N	Puertos de Altagracia	\N	\N	t	\N	23
470	494	\N	Punta Gorda	\N	\N	t	\N	23
471	495	\N	Sabaneta de Palma	\N	\N	t	\N	23
472	496	\N	San Francisco	\N	\N	t	\N	23
473	497	\N	San José de Perijá	\N	\N	t	\N	23
474	498	\N	San Rafael del Moján	\N	\N	t	\N	23
475	499	\N	San Timoteo	\N	\N	t	\N	23
476	500	\N	Santa Bárbara Del Zulia	\N	\N	t	\N	23
477	501	\N	Santa Cruz de Mara	\N	\N	t	\N	23
478	502	\N	Santa Cruz del Zulia	\N	\N	t	\N	23
479	503	\N	Santa Rita	\N	\N	t	\N	23
480	504	\N	Sinamaica	\N	\N	t	\N	23
481	505	\N	Tamare	\N	\N	t	\N	23
482	506	\N	Tía Juana	\N	\N	t	\N	23
483	507	\N	Villa del Rosario	\N	\N	t	\N	23
484	508	\N	La Guaira	\N	\N	t	\N	21
485	509	\N	Catia La Mar	\N	\N	t	\N	21
486	510	\N	Macuto	\N	\N	t	\N	21
487	511	\N	Naiguatá	\N	\N	t	\N	21
488	512	\N	Archipiélago Los Monjes	\N	\N	t	\N	25
489	513	\N	Isla La Tortuga y Cayos adyacentes	\N	\N	t	\N	25
490	514	\N	Isla La Sola	\N	\N	t	\N	25
491	515	\N	Islas Los Testigos	\N	\N	t	\N	25
492	516	\N	Islas Los Frailes	\N	\N	t	\N	25
493	517	\N	Isla La Orchila	\N	\N	t	\N	25
494	518	\N	Archipiélago Las Aves	\N	\N	t	\N	25
495	519	\N	Isla de Aves	\N	\N	t	\N	25
496	520	\N	Isla La Blanquilla	\N	\N	t	\N	25
497	521	\N	Isla de Patos	\N	\N	t	\N	25
498	522	\N	Islas Los Hermanos	\N	\N	t	\N	25
\.


--
-- Data for Name: divisas; Type: TABLE DATA; Schema: maestros; Owner: geekhack
--

COPY maestros.divisas (id, nombre, nombreiso, codigo, simbolo, tipo, activo) FROM stdin;
3	Dólar	Dólar Americano	USD	$	fisica	t
4	bitcoin	bitcoin	BTC	BTC	virtual	t
5	Ethereum	Ethereum	ETH	ETH	virtual	t
1	Bolívar	Bolivar soberano	VES	B	fisica	t
\.


--
-- Data for Name: estados; Type: TABLE DATA; Schema: maestros; Owner: geekhack
--

COPY maestros.estados (id, codigo, nombre, estatus, idpais) FROM stdin;
1	1	Amazonas	t	1
2	2	Anzoátegui	t	1
3	3	Apure	t	1
4	4	Aragua	t	1
5	5	Barinas	t	1
6	6	Bolívar	t	1
7	7	Carabobo	t	1
8	8	Cojedes	t	1
9	9	Delta Amacuro	t	1
10	10	Falcón	t	1
11	11	Guárico	t	1
12	12	Lara	t	1
13	13	Mérida	t	1
14	14	Miranda	t	1
15	15	Monagas	t	1
16	16	Nueva Esparta	t	1
17	17	Portuguesa	t	1
18	18	Sucre	t	1
19	19	Táchira	t	1
20	20	Trujillo	t	1
21	21	Vargas	t	1
22	22	Yaracuy	t	1
23	23	Zulia	t	1
24	24	Distrito Capital	t	1
25	25	Dependencias Federales	t	1
\.


--
-- Data for Name: funciones; Type: TABLE DATA; Schema: maestros; Owner: postgres
--

COPY maestros.funciones (_id, nombre) FROM stdin;
1	all
2	registrar
3	editar
4	eliminar
5	bloquear
6	desbloquera
7	activar
8	desactivar
9	reenviar clave
\.


--
-- Data for Name: identificar_banco; Type: TABLE DATA; Schema: maestros; Owner: geekhack
--

COPY maestros.identificar_banco (id, descripcion, id_banco, activo) FROM stdin;
3	0191	3	t
1	OFXH	1	t
4	Cons	4	t
2	Cód	2	t
\.


--
-- Data for Name: modulos; Type: TABLE DATA; Schema: maestros; Owner: postgres
--

COPY maestros.modulos (_id, nombre) FROM stdin;
1	all
2	usuarios
3	maestros
4	roles
5	seguridad
6	autoregistrado
\.


--
-- Data for Name: paises; Type: TABLE DATA; Schema: maestros; Owner: geekhack
--

COPY maestros.paises (id, codigo, referencia, nombre, descripcion, estatus, activo) FROM stdin;
1	1		venezuela		1	t
\.


--
-- Data for Name: productos; Type: TABLE DATA; Schema: maestros; Owner: geekhack
--

COPY maestros.productos (id, nombre, activo) FROM stdin;
1	cuenta	t
2	tarjeta de credito	t
3	cryptomoneda	t
4	credito	t
\.


--
-- Data for Name: status; Type: TABLE DATA; Schema: maestros; Owner: postgres
--

COPY maestros.status (_id, nombre) FROM stdin;
2	inactivo
1	activo
\.


--
-- Data for Name: configuracion; Type: TABLE DATA; Schema: seguridad; Owner: postgres
--

COPY seguridad.configuracion (_id, nombre, nombre_corto, rif, telefono, telefono_movil, email, direccion, logo) FROM stdin;
\.


--
-- Data for Name: log; Type: TABLE DATA; Schema: seguridad; Owner: geekhack
--

COPY seguridad.log (id, codigo, referencia, fecha_creacion, operacion, tabla, query) FROM stdin;
\.


--
-- Data for Name: perfil; Type: TABLE DATA; Schema: seguridad; Owner: postgres
--

COPY seguridad.perfil (_id, idrol, idmodulo, idfuncion) FROM stdin;
1	1	1	1
\.


--
-- Data for Name: redes; Type: TABLE DATA; Schema: seguridad; Owner: postgres
--

COPY seguridad.redes (_id, facebook, linkedin, idusuario) FROM stdin;
1	11111		2
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: seguridad; Owner: postgres
--

COPY seguridad.roles (_id, nombre, idstatu) FROM stdin;
1	administrador	1
\.


--
-- Data for Name: usuarios; Type: TABLE DATA; Schema: seguridad; Owner: postgres
--

COPY seguridad.usuarios (id, codigo, referencia, nombre, apellido, estatus, activo, passwd, email, telefono, ciudad, pais, zona_postal, fecha_creacion) FROM stdin;
1	admin	admin	Admin	\N	\N	t	admin	bb@geekhack.net.ve	\N	\N	\N	\N	2019-03-23 10:45:47.805014-04
4	01010	pb	patricia	bermudez	1	t	pb123	pb@geekhack.net.ve		1	1	1221	2019-04-25 11:10:02.016263-04
5	3232	bb	bernardo	bossio	1	t	bb123	bb@geekhack.net.ve		1	1	11	2019-04-25 11:10:35.182584-04
3	COD-123	jesus	jorge	niño	1	t	jesus	jn@geekhack.net.ve	Jorge	5	5	\N	2019-04-09 14:02:16.530542-04
8	354235	jorge	jorge	nino	1	t	123			1	1		2019-04-26 15:32:41.250398-04
7	cb	cb	Carlos	Becerra	1	t	cb123	clb@wek.io	\N	134	1	\N	2019-04-25 12:09:21.843945-04
9	testi	testi	testi	testi	1	t	testi123			1	1		2019-06-10 13:18:57.392569-04
6	AM	am	AM	AM	1	t	am123	am@wek.io	\N	134	1	\N	2019-04-25 12:08:23.26733-04
\.


--
-- Name: bancos_id_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.bancos_id_seq', 8, true);


--
-- Name: categorias_id_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.categorias_id_seq', 29, true);


--
-- Name: cuentas_id_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.cuentas_id_seq', 141, true);


--
-- Name: movimientos_id_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.movimientos_id_seq', 63994, true);


--
-- Name: tipos_id_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.tipos_id_seq', 1, false);


--
-- Name: titulares_id_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.titulares_id_seq', 1, false);


--
-- Name: titulares_tipo_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.titulares_tipo_seq', 1, false);


--
-- Name: conciliacion_reportePago_id_reporte_seq; Type: SEQUENCE SET; Schema: conciliacion; Owner: geekhack
--

SELECT pg_catalog.setval('conciliacion."conciliacion_reportePago_id_reporte_seq"', 1, false);


--
-- Name: conciliacion_reportePago_id_seq; Type: SEQUENCE SET; Schema: conciliacion; Owner: geekhack
--

SELECT pg_catalog.setval('conciliacion."conciliacion_reportePago_id_seq"', 133, true);


--
-- Name: conciliacion_reporte_total_nc_seq; Type: SEQUENCE SET; Schema: conciliacion; Owner: geekhack
--

SELECT pg_catalog.setval('conciliacion.conciliacion_reporte_total_nc_seq', 1, false);


--
-- Name: conciliacion_reportepago_id_pago_seq; Type: SEQUENCE SET; Schema: conciliacion; Owner: geekhack
--

SELECT pg_catalog.setval('conciliacion.conciliacion_reportepago_id_pago_seq', 1, false);


--
-- Name: reporte_conciliacion_id_seq; Type: SEQUENCE SET; Schema: conciliacion; Owner: geekhack
--

SELECT pg_catalog.setval('conciliacion.reporte_conciliacion_id_seq', 27, true);


--
-- Name: ciudades_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: geekhack
--

SELECT pg_catalog.setval('maestros.ciudades_id_seq', 498, true);


--
-- Name: divisas_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: geekhack
--

SELECT pg_catalog.setval('maestros.divisas_id_seq', 5, true);


--
-- Name: estados_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: geekhack
--

SELECT pg_catalog.setval('maestros.estados_id_seq', 25, true);


--
-- Name: funciones_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: postgres
--

SELECT pg_catalog.setval('maestros.funciones_id_seq', 9, true);


--
-- Name: identificar_banco_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: geekhack
--

SELECT pg_catalog.setval('maestros.identificar_banco_id_seq', 4, true);


--
-- Name: modulos_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: postgres
--

SELECT pg_catalog.setval('maestros.modulos_id_seq', 6, true);


--
-- Name: productos_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: geekhack
--

SELECT pg_catalog.setval('maestros.productos_id_seq', 4, true);


--
-- Name: status_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: postgres
--

SELECT pg_catalog.setval('maestros.status_id_seq', 2, true);


--
-- Name: configuracion__id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: postgres
--

SELECT pg_catalog.setval('seguridad.configuracion__id_seq', 1, false);


--
-- Name: log_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: geekhack
--

SELECT pg_catalog.setval('seguridad.log_id_seq', 1, false);


--
-- Name: perfil_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: postgres
--

SELECT pg_catalog.setval('seguridad.perfil_id_seq', 1, true);


--
-- Name: redes__id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: postgres
--

SELECT pg_catalog.setval('seguridad.redes__id_seq', 1, true);


--
-- Name: roles__id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: postgres
--

SELECT pg_catalog.setval('seguridad.roles__id_seq', 1, true);


--
-- Name: usuarios_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: postgres
--

SELECT pg_catalog.setval('seguridad.usuarios_id_seq', 9, true);


--
-- Name: bancos bancos_pkey; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.bancos
    ADD CONSTRAINT bancos_pkey PRIMARY KEY (id);


--
-- Name: bancos bancos_rif_key; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.bancos
    ADD CONSTRAINT bancos_rif_key UNIQUE (rif);


--
-- Name: categorias categorias_codigo_key; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.categorias
    ADD CONSTRAINT categorias_codigo_key UNIQUE (codigo);


--
-- Name: categorias categorias_pkey; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.categorias
    ADD CONSTRAINT categorias_pkey PRIMARY KEY (id);


--
-- Name: categorias categorias_referencia_key; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.categorias
    ADD CONSTRAINT categorias_referencia_key UNIQUE (referencia);


--
-- Name: cuentas cuentas_pkey; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.cuentas
    ADD CONSTRAINT cuentas_pkey PRIMARY KEY (id);


--
-- Name: movimientos movimientos_pkey; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.movimientos
    ADD CONSTRAINT movimientos_pkey PRIMARY KEY (id);


--
-- Name: movimientos movimientos_referencia_fecha_monto_cuenta_usuario_key; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.movimientos
    ADD CONSTRAINT movimientos_referencia_fecha_monto_cuenta_usuario_key UNIQUE (referencia, fecha, monto, cuenta, usuario);


--
-- Name: subcategorias subcategorias_codigo_key; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.subcategorias
    ADD CONSTRAINT subcategorias_codigo_key UNIQUE (codigo);


--
-- Name: subcategorias subcategorias_pkey; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.subcategorias
    ADD CONSTRAINT subcategorias_pkey PRIMARY KEY (id);


--
-- Name: subcategorias subcategorias_referencia_key; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.subcategorias
    ADD CONSTRAINT subcategorias_referencia_key UNIQUE (referencia);


--
-- Name: tipos tipos_codigo_key; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.tipos
    ADD CONSTRAINT tipos_codigo_key UNIQUE (codigo);


--
-- Name: tipos tipos_pkey; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.tipos
    ADD CONSTRAINT tipos_pkey PRIMARY KEY (id);


--
-- Name: tipos tipos_referencia_key; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.tipos
    ADD CONSTRAINT tipos_referencia_key UNIQUE (referencia);


--
-- Name: titulares titulares_pkey; Type: CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.titulares
    ADD CONSTRAINT titulares_pkey PRIMARY KEY (id);


--
-- Name: conciliacion_reportepago conciliacion_reportePago_pkey; Type: CONSTRAINT; Schema: conciliacion; Owner: geekhack
--

ALTER TABLE ONLY conciliacion.conciliacion_reportepago
    ADD CONSTRAINT "conciliacion_reportePago_pkey" PRIMARY KEY (id);


--
-- Name: conciliacion_reporte reporte_conciliacion_pkey; Type: CONSTRAINT; Schema: conciliacion; Owner: geekhack
--

ALTER TABLE ONLY conciliacion.conciliacion_reporte
    ADD CONSTRAINT reporte_conciliacion_pkey PRIMARY KEY (id);


--
-- Name: ciudades ciudades_pkey; Type: CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.ciudades
    ADD CONSTRAINT ciudades_pkey PRIMARY KEY (id);


--
-- Name: divisas divisas_pkey; Type: CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.divisas
    ADD CONSTRAINT divisas_pkey PRIMARY KEY (id);


--
-- Name: estados estados_id_key; Type: CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.estados
    ADD CONSTRAINT estados_id_key UNIQUE (id);


--
-- Name: estados estados_pkey; Type: CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.estados
    ADD CONSTRAINT estados_pkey PRIMARY KEY (id);


--
-- Name: funciones funciones_pkey; Type: CONSTRAINT; Schema: maestros; Owner: postgres
--

ALTER TABLE ONLY maestros.funciones
    ADD CONSTRAINT funciones_pkey PRIMARY KEY (_id);


--
-- Name: identificar_banco identificar_banco_pkey; Type: CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.identificar_banco
    ADD CONSTRAINT identificar_banco_pkey PRIMARY KEY (id);


--
-- Name: modulos modulos_pkey; Type: CONSTRAINT; Schema: maestros; Owner: postgres
--

ALTER TABLE ONLY maestros.modulos
    ADD CONSTRAINT modulos_pkey PRIMARY KEY (_id);


--
-- Name: paises paises_id_key; Type: CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.paises
    ADD CONSTRAINT paises_id_key UNIQUE (id);


--
-- Name: productos productos_pkey; Type: CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.productos
    ADD CONSTRAINT productos_pkey PRIMARY KEY (id);


--
-- Name: status status_pkey; Type: CONSTRAINT; Schema: maestros; Owner: postgres
--

ALTER TABLE ONLY maestros.status
    ADD CONSTRAINT status_pkey PRIMARY KEY (_id);


--
-- Name: configuracion configuracion_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.configuracion
    ADD CONSTRAINT configuracion_pkey PRIMARY KEY (_id);


--
-- Name: perfil perfil_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.perfil
    ADD CONSTRAINT perfil_pkey PRIMARY KEY (_id);


--
-- Name: redes redes_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.redes
    ADD CONSTRAINT redes_pkey PRIMARY KEY (_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (_id);


--
-- Name: usuarios usuarios_id_key; Type: CONSTRAINT; Schema: seguridad; Owner: postgres
--

ALTER TABLE ONLY seguridad.usuarios
    ADD CONSTRAINT usuarios_id_key UNIQUE (id);


--
-- Name: bancos bancos_idPais_fkey; Type: FK CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.bancos
    ADD CONSTRAINT "bancos_idPais_fkey" FOREIGN KEY ("idPais") REFERENCES maestros.paises(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cuentas cuentas_divisa_fkey; Type: FK CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.cuentas
    ADD CONSTRAINT cuentas_divisa_fkey FOREIGN KEY (divisa) REFERENCES maestros.divisas(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cuentas cuentas_usuario_fkey; Type: FK CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.cuentas
    ADD CONSTRAINT cuentas_usuario_fkey FOREIGN KEY (usuario) REFERENCES seguridad.usuarios(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: cuentas fk_cuenta_banco; Type: FK CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.cuentas
    ADD CONSTRAINT fk_cuenta_banco FOREIGN KEY (banco) REFERENCES bancos.bancos(id);


--
-- Name: movimientos_info fk_movimientos_info_categoria; Type: FK CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.movimientos_info
    ADD CONSTRAINT fk_movimientos_info_categoria FOREIGN KEY (categoria) REFERENCES bancos.categorias(id);


--
-- Name: movimientos_info fk_movimientos_info_subcategoria; Type: FK CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.movimientos_info
    ADD CONSTRAINT fk_movimientos_info_subcategoria FOREIGN KEY (subcategoria) REFERENCES bancos.subcategorias(id);


--
-- Name: subcategorias fk_subcategoria_categoria; Type: FK CONSTRAINT; Schema: bancos; Owner: geekhack
--

ALTER TABLE ONLY bancos.subcategorias
    ADD CONSTRAINT fk_subcategoria_categoria FOREIGN KEY (categoria) REFERENCES bancos.categorias(id);


--
-- Name: ciudades ciudades_estado_fkey; Type: FK CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.ciudades
    ADD CONSTRAINT ciudades_estado_fkey FOREIGN KEY (estado) REFERENCES maestros.estados(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: estados estados_idpais_fkey; Type: FK CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.estados
    ADD CONSTRAINT estados_idpais_fkey FOREIGN KEY (idpais) REFERENCES maestros.paises(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

