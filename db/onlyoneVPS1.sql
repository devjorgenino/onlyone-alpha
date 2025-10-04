--
-- PostgreSQL database dump
--

-- Dumped from database version 10.10 (Ubuntu 10.10-0ubuntu0.18.04.1)
-- Dumped by pg_dump version 11.2

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'SQL_ASCII';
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
    monto real,
    divisa integer,
    tipo integer,
    operacion character varying(50),
    descripcion character varying(150),
    cuenta integer,
    usuario integer,
    aux integer DEFAULT 0 NOT NULL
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

CREATE VIEW bancos.v_usuariomovimiento AS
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
2	Banesco	Banesco Banco Universal	J-07013380-5	\N	\N	\N	\N	1	2019-03-31 15:08:13.925663+00	t	0134	1
1	Mercantil Banco	Mercantil	J-00002961-0	\N	\N	\N	\N	1	2019-03-31 15:07:30.495798+00	t	0105	1
3	BNC	banco nacional de credito	226254452542	1	1	centro	1	1	2019-05-14 16:35:27.834138+00	t	0191	1
4	banco occidental de descuento	bod	2343242	1	1	centro	1	1	2019-05-14 16:39:58.059315+00	t	0116	1
5	LocalBitcoins	 Localethereum	000000	1	1	https://localbitcoins.com/	1	1	2019-05-30 14:55:01.933269+00	t	LB00	2
7	LocalEthereum	LocalEthereum	0000000	1	1	https://localethereum.com/es/	1	1	2019-05-30 14:56:51.597613+00	t	LE00	2
\.


--
-- Data for Name: categorias; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.categorias (id, codigo, referencia, titulo, descripcion, activo, estatus, fecha_creacion, icono, grupo) FROM stdin;
1	ING	ingreso	Ingresos	\N	t	1	2019-04-08 13:28:32.217027+00	\N	movimientos
2	EGR	egreso	Egreso	\N	t	1	2019-04-08 13:28:32.217027+00	\N	movimientos
\.


--
-- Data for Name: cuentas; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.cuentas (id, codigo, referencia, estatus, fecha_creacion, fecha_mod, activo, numero, aba, iban, bic, tipo, divisa, banco, saldo_inicial, titulo, saldo, fecha_saldo, swift, usuario) FROM stdin;
129	0134	01340000000000000001	1	2019-08-09 14:40:23.989396+00	2019-08-09	t	01340000000000000001	aba	iban	bic	1	1	2	100000	titulos	100000	2019-08-09	3333	1
130	0105	01050000000000000002	1	2019-08-09 14:41:17.229063+00	2019-08-09	t	01050000000000000002	aba	iban	bic	1	1	1	100000	titulos	100000	2019-08-09	3333	1
131	0191	01910000000000000003	1	2019-08-09 14:41:38.868754+00	2019-08-09	t	01910000000000000003	aba	iban	bic	1	1	3	100000	titulos	100000	2019-08-09	3333	1
132	0116	01160000000000000004	1	2019-08-09 14:41:55.341988+00	2019-08-09	t	01160000000000000004	aba	iban	bic	1	1	4	100000	titulos	100000	2019-08-09	3333	1
133	0191	01910161491100038289	1	2019-08-09 23:29:37.650088+00	2019-08-09	t	01910161491100038289	aba	iban	bic	1	1	3	5105.69999999999982	titulos	5105.7002	2019-08-09	3333	6
134	0116	01160001405101027456	1	2019-08-11 00:36:42.997335+00	2019-08-11	t	01160001405101027456	aba	iban	bic	1	1	4	1636.42000000000007	titulos	1636.42004	2019-08-11	3333	6
135	0134	01341194290003000689	1	2019-08-12 18:16:07.484017+00	2019-08-12	t	01341194290003000689	aba	iban	bic	1	1	2	5000	titulos	5000	2019-08-12	3333	6
136	0105	01050001423101024025	1	2019-08-12 19:31:21.412723+00	2019-08-12	t	01050001423101024025	aba	iban	bic	1	1	1	10000.3400000000001	titulos	10000.3398	2019-08-12	3333	6
137	0105	01050001400102070999	1	2019-08-14 19:11:54.002616+00	2019-08-14	t	01050001400102070999	aba	iban	bic	1	1	1	1044726.60999999999	titulos	1044726.62	2019-08-14	3333	6
138	0134	01340000000000000001	1	2019-08-15 12:52:00.080608+00	2019-08-15	t	01340000000000000001	aba	iban	bic	1	3	2	100000	titulos	100000	2019-08-15	3333	8
139	0105	01050000000000000002	1	2019-08-15 12:52:22.239335+00	2019-08-15	t	01050000000000000002	aba	iban	bic	1	3	1	1000000	titulos	1000000	2019-08-15	3333	8
140	0191	01910000000000000003	1	2019-08-15 12:52:42.480024+00	2019-08-15	t	01910000000000000003	aba	iban	bic	1	1	3	1000000	titulos	1000000	2019-08-15	3333	8
141	0116	01160000000000000004	1	2019-08-15 12:52:59.700935+00	2019-08-15	t	01160000000000000004	aba	iban	bic	1	3	4	100000	titulos	100000	2019-08-15	3333	8
142	0105	01050111341111094136	1	2019-08-15 22:21:19.619447+00	2019-08-15	t	01050111341111094136	aba	iban	bic	1	1	1	1	titulos	1	2019-08-15	3333	5
143	0134	01341104290003000689	1	2019-08-15 22:22:07.306638+00	2019-08-15	t	01341104290003000689	aba	iban	bic	1	1	2	1	titulos	1	2019-08-15	3333	5
144	0191	01910161491100038289	1	2019-08-15 22:23:16.988289+00	2019-08-15	t	01910161491100038289	aba	iban	bic	1	1	3	1	titulos	1	2019-08-15	3333	5
146	0134	01340000000000000006	1	2019-08-19 15:00:09.973786+00	2019-08-19	t	01340000000000000006	aba	iban	bic	1	1	2	1000000	titulos	1000000	2019-08-19	3333	8
145	0105	01050000000000000005	1	2019-08-19 14:59:40.743562+00	2019-08-19	t	01050000000000000005	aba	iban	bic	1	1	1	590000	titulos	590000	2019-08-19	3333	8
147	0191	01910000000000000007	1	2019-08-19 15:04:49.06744+00	2019-08-19	t	01910000000000000007	aba	iban	bic	1	1	3	250000	titulos	250000	2019-08-19	3333	8
149	0134	01340020115109094078	1	2019-08-19 15:16:27.655603+00	2019-08-19	t	01340020115109094078	aba	iban	bic	1	1	2	1207090.84000000008	titulos	1207090.88	2019-08-19	3333	6
150	0191	01910052932152014281	1	2019-08-19 18:08:05.266677+00	2019-08-19	t	01910052932152014281	aba	iban	bic	1	1	3	1342856.31000000006	titulos	1342856.25	2019-08-19	3333	6
148	0116	01160000000000000008	1	2019-08-19 15:06:03.954158+00	2019-08-19	t	01160000000000000008	aba	iban	bic	1	1	4	15000000	titulos	15000000	2019-08-19	3333	8
151	0116	01161111111111111111	1	2019-08-19 22:34:44.591491+00	2019-08-19	t	01161111111111111111	aba	iban	bic	1	1	4	1	titulos	1	2019-08-19	3333	5
\.


--
-- Data for Name: movimientos; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.movimientos (id, codigo, referencia, fecha_creacion, fecha, monto, divisa, tipo, operacion, descripcion, cuenta, usuario, aux) FROM stdin;
68389	84705570987	84705570987	2019-08-19 20:54:35.56187+00	2019-01-02	2000	1	1	operacion	banesco pago movil	138	8	0
68390	56327109929	56327109929	2019-08-19 20:54:35.56187+00	2019-01-02	-2300	1	2	operacion	trans.ctas	138	8	0
68391	02099440737	02099440737	2019-08-19 20:54:35.56187+00	2019-01-02	-12500	1	2	operacion	trans.ctas	138	8	0
68392	02103748219	02103748219	2019-08-19 20:54:35.56187+00	2019-01-03	78500	1	1	operacion	trans.ctas	138	8	0
68393	00418551733	00418551733	2019-08-19 20:54:35.56187+00	2019-01-04	-7000	1	2	operacion	banesco pago movil	138	8	0
68394	00418551733	00418551733	2019-08-19 20:54:35.56187+00	2019-01-04	-21	1	2	operacion	banesco pago movil	138	8	0
68395	00418496108	00418496108	2019-08-19 20:54:35.56187+00	2019-01-04	-7000	1	2	operacion	banesco pago movil	138	8	0
68396	00418496108	00418496108	2019-08-19 20:54:35.56187+00	2019-01-04	-21	1	2	operacion	banesco pago movil	138	8	0
68397	00418496358	00418496358	2019-08-19 20:54:35.56187+00	2019-01-04	-15000	1	2	operacion	banesco pago movil	138	8	0
68398	00418496358	00418496358	2019-08-19 20:54:35.56187+00	2019-01-04	-45	1	2	operacion	banesco pago movil	138	8	0
68399	02104427876	02104427876	2019-08-19 20:54:35.56187+00	2019-01-04	-25700	1	2	operacion	trans.ctas	138	8	0
68400	02104568339	02104568339	2019-08-19 20:54:35.56187+00	2019-01-04	-12500	1	2	operacion	trans.ctas	138	8	0
68401	02105335406	02105335406	2019-08-19 20:54:35.56187+00	2019-01-04	64000	1	1	operacion	trans.ctas	138	8	0
68402	00413609971	00413609971	2019-08-19 20:54:35.56187+00	2019-01-04	-15000	1	2	operacion	compra pos cta/cte	138	8	0
68403	00457280032	00457280032	2019-08-19 20:54:35.56187+00	2019-01-04	-300	1	2	operacion	compra pos cta/cte pan de paris	138	8	0
68404	00457280004	00457280004	2019-08-19 20:54:35.56187+00	2019-01-04	-884.099976	1	2	operacion	compra pos cta/cte pan de paris	138	8	0
68405	00578890028	00578890028	2019-08-19 20:54:35.56187+00	2019-01-07	-642	1	2	operacion	compra pos cta/cte maggies	138	8	0
68406	00528980008	00528980008	2019-08-19 20:54:35.56187+00	2019-01-07	-350	1	2	operacion	compra pos cta/cte vanadis	138	8	0
68407	00528980005	00528980005	2019-08-19 20:54:35.56187+00	2019-01-07	-6800	1	2	operacion	compra pos cta/cte vanadis	138	8	0
68408	00748890053	00748890053	2019-08-19 20:54:35.56187+00	2019-01-07	-650	1	2	operacion	compra pos cta/cte soluciones catering	138	8	0
68409	00748890051	00748890051	2019-08-19 20:54:35.56187+00	2019-01-07	-1600	1	2	operacion	compra pos cta/cte soluciones catering	138	8	0
68410	00513984004	00513984004	2019-08-19 20:54:35.56187+00	2019-01-07	-1000	1	2	operacion	compra pos cta/cte	138	8	0
68411	00000002523	00000002523	2019-08-19 20:54:35.56187+00	2019-01-07	-6353	1	2	operacion	compra pos cta/cte	138	8	0
68412	00000097542	00000097542	2019-08-19 20:54:35.56187+00	2019-01-07	-1450	1	2	operacion	compra pos cta/cte	138	8	0
68413	40001312776	40001312776	2019-08-19 20:54:35.56187+00	2019-01-07	-23654	1	2	operacion	compra pos cta/cte	138	8	0
68414	00718715368	00718715368	2019-08-19 20:54:35.56187+00	2019-01-07	-4800	1	2	operacion	banesco pago movil	138	8	0
68415	00518567277	00518567277	2019-08-19 20:54:35.56187+00	2019-01-07	-15000	1	2	operacion	banesco pago movil	138	8	0
68416	00718740377	00718740377	2019-08-19 20:54:35.56187+00	2019-01-07	-20000	1	2	operacion	banesco pago movil	138	8	0
68417	00718715368	00718715368	2019-08-19 20:54:35.56187+00	2019-01-07	-14.3999996	1	2	operacion	banesco pago movil	138	8	0
68418	00518567277	00518567277	2019-08-19 20:54:35.56187+00	2019-01-07	-45	1	2	operacion	banesco pago movil	138	8	0
68419	00718740377	00718740377	2019-08-19 20:54:35.56187+00	2019-01-07	-60	1	2	operacion	banesco pago movil	138	8	0
68420	02109530045	02109530045	2019-08-19 20:54:35.56187+00	2019-01-07	111100	1	1	operacion	trans.ctas	138	8	0
68421	02108299285	02108299285	2019-08-19 20:54:35.56187+00	2019-01-07	105000	1	1	operacion	trans.ctas a tercero en banesco	138	8	0
68422	02105830548	02105830548	2019-08-19 20:54:35.56187+00	2019-01-07	-24000	1	2	operacion	trans.ctas	138	8	0
68423	02109534875	02109534875	2019-08-19 20:54:35.56187+00	2019-01-07	-110000	1	2	operacion	trans.ctas	138	8	0
68424	28335442929	28335442929	2019-08-19 20:54:35.56187+00	2019-01-08	-20000	1	2	operacion	trf transfer/otros bancos     0115	138	8	0
68425	28335442929	28335442929	2019-08-19 20:54:35.56187+00	2019-01-08	-2	1	2	operacion	comision trf otros bcos	138	8	0
68426	28335442929	28335442929	2019-08-19 20:54:35.56187+00	2019-01-08	-100	1	2	operacion	cce/recargo tx alto valor	138	8	0
68427	00857280033	00857280033	2019-08-19 20:54:35.56187+00	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	138	8	0
68428	00872790019	00872790019	2019-08-19 20:54:35.56187+00	2019-01-08	-912	1	2	operacion	compra pos cta/cte hogar plaza	138	8	0
68429	00857280082	00857280082	2019-08-19 20:54:35.56187+00	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	138	8	0
68430	40001064374	40001064374	2019-08-19 20:54:35.56187+00	2019-01-08	-5626.5	1	2	operacion	compra pos cta/cte	138	8	0
68431	40001480280	40001480280	2019-08-19 20:54:35.56187+00	2019-01-08	-1500	1	2	operacion	compra pos cta/cte	138	8	0
68432	00823750046	00823750046	2019-08-19 20:54:35.56187+00	2019-01-08	-4199.25	1	2	operacion	compra pos cta/cte inversiones awm	138	8	0
68433	00823494739	00823494739	2019-08-19 20:54:35.56187+00	2019-01-08	-950	1	2	operacion	compra pos cta/cte	138	8	0
68434	00919010849	00919010849	2019-08-19 20:54:35.56187+00	2019-01-09	-500	1	2	operacion	banesco pago movil	138	8	0
68435	00919010849	00919010849	2019-08-19 20:54:35.56187+00	2019-01-09	-1.5	1	2	operacion	banesco pago movil	138	8	0
68436	00914358191	00914358191	2019-08-19 20:54:35.56187+00	2019-01-09	-4248	1	2	operacion	compra pos cta/cte	138	8	0
68437	00917335943	00917335943	2019-08-19 20:54:35.56187+00	2019-01-09	-575	1	2	operacion	compra pos cta/cte	138	8	0
68438	00948890048	00948890048	2019-08-19 20:54:35.56187+00	2019-01-09	-2450	1	2	operacion	compra pos cta/cte soluciones catering	138	8	0
68439	00972790047	00972790047	2019-08-19 20:54:35.56187+00	2019-01-09	-642	1	2	operacion	compra pos cta/cte hogar plaza	138	8	0
68440	00920331382	00920331382	2019-08-19 20:54:35.56187+00	2019-01-09	-450	1	2	operacion	compra pos cta/cte	138	8	0
68441	00978890027	00978890027	2019-08-19 20:54:35.56187+00	2019-01-09	-8991	1	2	operacion	compra pos cta/cte maggies	138	8	0
68442	00188610398	00188610398	2019-08-19 20:54:35.56187+00	2019-01-10	-478.600006	1	2	operacion	movistar cargo c/cta.	138	8	0
68443	01012678693	01012678693	2019-08-19 20:54:35.56187+00	2019-01-10	-525	1	2	operacion	compra pos cta/cte	138	8	0
68444	01072050030	01072050030	2019-08-19 20:54:35.56187+00	2019-01-10	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	138	8	0
68445	01078890119	01078890119	2019-08-19 20:54:35.56187+00	2019-01-10	-642	1	2	operacion	compra pos cta/cte maggies	138	8	0
68446	01119266959	01119266959	2019-08-19 20:54:35.56187+00	2019-01-11	-22000	1	2	operacion	banesco pago movil	138	8	0
68447	01119266959	01119266959	2019-08-19 20:54:35.56187+00	2019-01-11	-66	1	2	operacion	banesco pago movil	138	8	0
68448	02118008007	02118008007	2019-08-19 20:54:35.56187+00	2019-01-11	24500	1	1	operacion	trans.ctas	138	8	0
69202	04022556428	04022556428	2019-08-20 21:23:38.354222+00	2019-02-11	-11000	1	2	operacion	banesco pago movil	143	5	0
65993	02480936917	02480936917	2019-08-19 15:20:10.740158+00	2019-08-02	372400	1	1	operacion	trf.mb 0134 v003176589 rodriguez gallad  4078	149	6	0
65994	11384479465	11384479465	2019-08-19 15:20:10.740158+00	2019-08-05	-372400	1	2	operacion	trf.ob 0175 j001365443 construcciones de 4078	149	6	0
65995	11384479465	11384479465	2019-08-19 15:20:10.740158+00	2019-08-05	-372.399994	1	2	operacion	comision trf otros bcos	149	6	0
65996	11384479465	11384479465	2019-08-19 15:20:10.740158+00	2019-08-05	-7.44000006	1	2	operacion	itf 2000 db 00   a57sccepp21	149	6	0
65997	11385106176	11385106176	2019-08-19 15:20:10.740158+00	2019-08-05	-266800	1	2	operacion	trf.ob 0102 g200024518 servicio nacional 4078	149	6	0
65998	11385106176	11385106176	2019-08-19 15:20:10.740158+00	2019-08-05	-5336	1	2	operacion	itf 2000 db 00   a57sccepp21	149	6	0
65999	11385106176	11385106176	2019-08-19 15:20:10.740158+00	2019-08-05	-266.799988	1	2	operacion	comision trf otros bcos	149	6	0
66000	11385106176	11385106176	2019-08-19 15:20:10.740158+00	2019-08-05	-5.32999992	1	2	operacion	itf 2000 db 00   a57sccepp21	149	6	0
66001	00001138939	00001138939	2019-08-19 15:20:10.740158+00	2019-08-05	-298.839996	1	2	operacion	7486 col fid-cobro de comision nd cta fideico	149	6	0
66002	00001138939	00001138939	2019-08-19 15:20:10.740158+00	2019-08-05	-5.96999979	1	2	operacion	itf 2000 id 00   a06ti0690	149	6	0
66003	02492080829	02492080829	2019-08-19 15:20:10.740158+00	2019-08-09	-94150	1	2	operacion	trf.mb 0134 j002880716 ambulancias resca 4078	149	6	0
66004	02492080829	02492080829	2019-08-19 15:20:10.740158+00	2019-08-09	-1883	1	2	operacion	itf 2000 id 00   a06ti0690	149	6	0
66005	02492086912	02492086912	2019-08-19 15:20:10.740158+00	2019-08-09	-25900	1	2	operacion	trf.mb 0134 j002880716 ambulancias resca 4078	149	6	0
66006	02492086912	02492086912	2019-08-19 15:20:10.740158+00	2019-08-09	-518	1	2	operacion	itf 2000 id 00   a06ti0690	149	6	0
68449	01172790007	01172790007	2019-08-19 20:54:35.56187+00	2019-01-11	-280	1	2	operacion	compra pos cta/cte hogar plaza	138	8	0
68450	01172790038	01172790038	2019-08-19 20:54:35.56187+00	2019-01-11	-724	1	2	operacion	compra pos cta/cte hogar plaza	138	8	0
68451	01120335023	01120335023	2019-08-19 20:54:35.56187+00	2019-01-11	-1150	1	2	operacion	compra pos cta/cte	138	8	0
68452	84705545687	84705545687	2019-08-19 20:54:35.56187+00	2019-01-14	2000	1	1	operacion	banesco pago movil	138	8	0
68453	01419586556	01419586556	2019-08-19 20:54:35.56187+00	2019-01-14	-25000	1	2	operacion	banesco pago movil	138	8	0
68454	01419586556	01419586556	2019-08-19 20:54:35.56187+00	2019-01-14	-75	1	2	operacion	banesco pago movil	138	8	0
68455	01419586617	01419586617	2019-08-19 20:54:35.56187+00	2019-01-14	-4500	1	2	operacion	banesco pago movil	138	8	0
68456	01419586617	01419586617	2019-08-19 20:54:35.56187+00	2019-01-14	-13.5	1	2	operacion	banesco pago movil	138	8	0
68457	01419586711	01419586711	2019-08-19 20:54:35.56187+00	2019-01-14	-500	1	2	operacion	banesco pago movil	138	8	0
68458	01419586711	01419586711	2019-08-19 20:54:35.56187+00	2019-01-14	-1.5	1	2	operacion	banesco pago movil	138	8	0
68459	01219410111	01219410111	2019-08-19 20:54:35.56187+00	2019-01-14	-2.42000008	1	2	operacion	com. banesco pago movil	138	8	0
68460	01219410154	01219410154	2019-08-19 20:54:35.56187+00	2019-01-14	-550	1	2	operacion	banesco pago movil	138	8	0
68461	01219410154	01219410154	2019-08-19 20:54:35.56187+00	2019-01-14	-1.64999998	1	2	operacion	banesco pago movil	138	8	0
68462	02123164465	02123164465	2019-08-19 20:54:35.56187+00	2019-01-14	230000	1	1	operacion	trans.ctas	138	8	0
68463	02123225085	02123225085	2019-08-19 20:54:35.56187+00	2019-01-14	-7759.35986	1	2	operacion	trans.ctas	138	8	0
68464	01214070130	01214070130	2019-08-19 20:54:35.56187+00	2019-01-14	-1100	1	2	operacion	compra pos cta/cte	138	8	0
68465	40001208628	40001208628	2019-08-19 20:54:35.56187+00	2019-01-14	-1000	1	2	operacion	compra pos cta/cte	138	8	0
68466	01219174026	01219174026	2019-08-19 20:54:35.56187+00	2019-01-14	-1700	1	2	operacion	compra pos cta/cte	138	8	0
68467	01478890042	01478890042	2019-08-19 20:54:35.56187+00	2019-01-14	-784	1	2	operacion	compra pos cta/cte maggies	138	8	0
68468	01405460099	01405460099	2019-08-19 20:54:35.56187+00	2019-01-14	-3970	1	2	operacion	compra pos cta/cte prolicor pampatar	138	8	0
68469	01405460100	01405460100	2019-08-19 20:54:35.56187+00	2019-01-14	-970	1	2	operacion	compra pos cta/cte prolicor pampatar	138	8	0
68470	02952623593	02952623593	2019-08-19 20:54:35.56187+00	2019-01-15	-14.29	1	2	operacion	pago cantv	138	8	0
68471	02952627091	02952627091	2019-08-19 20:54:35.56187+00	2019-01-15	-14.2200003	1	2	operacion	pago cantv	138	8	0
68472	01519636220	01519636220	2019-08-19 20:54:35.56187+00	2019-01-15	-5000	1	2	operacion	banesco pago movil	138	8	0
68473	01519636220	01519636220	2019-08-19 20:54:35.56187+00	2019-01-15	-15	1	2	operacion	banesco pago movil	138	8	0
68474	01519619854	01519619854	2019-08-19 20:54:35.56187+00	2019-01-15	-20000	1	2	operacion	banesco pago movil	138	8	0
68475	01519619854	01519619854	2019-08-19 20:54:35.56187+00	2019-01-15	-60	1	2	operacion	banesco pago movil	138	8	0
68476	01519625026	01519625026	2019-08-19 20:54:35.56187+00	2019-01-15	-5000	1	2	operacion	banesco pago movil	138	8	0
68477	01519625026	01519625026	2019-08-19 20:54:35.56187+00	2019-01-15	-15	1	2	operacion	banesco pago movil	138	8	0
68478	40001433624	40001433624	2019-08-19 20:54:35.56187+00	2019-01-15	-45000	1	2	operacion	compra pos cta/cte	138	8	0
68479	01557280005	01557280005	2019-08-19 20:54:35.56187+00	2019-01-15	-2375	1	2	operacion	compra pos cta/cte pan de paris	138	8	0
68480	10744921641	10744921641	2019-08-19 20:54:35.56187+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	138	8	0
68481	10744921641	10744921641	2019-08-19 20:54:35.56187+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	138	8	0
68482	10744658893	10744658893	2019-08-19 20:54:35.56187+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	138	8	0
68483	10744658893	10744658893	2019-08-19 20:54:35.56187+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	138	8	0
68484	10744675788	10744675788	2019-08-19 20:54:35.56187+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	138	8	0
68485	10744675788	10744675788	2019-08-19 20:54:35.56187+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	138	8	0
68486	23451592929	23451592929	2019-08-19 20:54:35.56187+00	2019-01-16	-35000	1	2	operacion	trf transfer/otros bancos     0115	138	8	0
68487	23451592929	23451592929	2019-08-19 20:54:35.56187+00	2019-01-16	-3.5	1	2	operacion	comision trf otros bcos	138	8	0
68488	23451592929	23451592929	2019-08-19 20:54:35.56187+00	2019-01-16	-100	1	2	operacion	cce/recargo tx alto valor	138	8	0
68489	01628260004	01628260004	2019-08-19 20:54:35.56187+00	2019-01-16	-600	1	2	operacion	compra pos cta/cte pasteleria charlies	138	8	0
68490	01612603817	01612603817	2019-08-19 20:54:35.56187+00	2019-01-16	-1150	1	2	operacion	compra pos cta/cte	138	8	0
68491	01624530118	01624530118	2019-08-19 20:54:35.56187+00	2019-01-16	-6935	1	2	operacion	compra pos cta/cte fressier	138	8	0
68492	01621830999	01621830999	2019-08-19 20:54:35.56187+00	2019-01-16	-2872.95996	1	2	operacion	compra pos cta/cte	138	8	0
68493	10751757933	10751757933	2019-08-19 20:54:35.56187+00	2019-01-17	-10000	1	2	operacion	trf transfer/otros bancos     0174	138	8	0
68494	10751757933	10751757933	2019-08-19 20:54:35.56187+00	2019-01-17	-1	1	2	operacion	comision trf otros bcos	138	8	0
68495	84705985428	84705985428	2019-08-19 20:54:35.56187+00	2019-01-17	15000	1	1	operacion	banesco pago movil	138	8	0
68496	01719875599	01719875599	2019-08-19 20:54:35.56187+00	2019-01-17	-250	1	2	operacion	banesco pago movil	138	8	0
68497	01719875599	01719875599	2019-08-19 20:54:35.56187+00	2019-01-17	-0.75	1	2	operacion	banesco pago movil	138	8	0
68498	39927655929	39927655929	2019-08-19 20:54:35.56187+00	2019-01-17	-33650	1	2	operacion	trans.ctas	138	8	0
68499	01712260004	01712260004	2019-08-19 20:54:35.56187+00	2019-01-17	-28500	1	2	operacion	compra pos cta/cte solovision	138	8	0
68500	84705116488	84705116488	2019-08-19 20:54:35.56187+00	2019-01-18	15000	1	1	operacion	banesco pago movil	138	8	0
68501	02137045016	02137045016	2019-08-19 20:54:35.56187+00	2019-01-21	55000	1	1	operacion	trans.ctas	138	8	0
68502	02120458568	02120458568	2019-08-19 20:54:35.56187+00	2019-01-21	-1900	1	2	operacion	compra pos cta/cte	138	8	0
68503	21206669929	21206669929	2019-08-19 20:54:35.56187+00	2019-01-22	-30000	1	2	operacion	trf transfer/otros bancos     0115	138	8	0
68504	21206669929	21206669929	2019-08-19 20:54:35.56187+00	2019-01-22	-3	1	2	operacion	comision trf otros bcos	138	8	0
68505	21206669929	21206669929	2019-08-19 20:54:35.56187+00	2019-01-22	-100	1	2	operacion	cce/recargo tx alto valor	138	8	0
68506	02220292636	02220292636	2019-08-19 20:54:35.56187+00	2019-01-22	-350	1	2	operacion	banesco pago movil	138	8	0
68507	02220292636	02220292636	2019-08-19 20:54:35.56187+00	2019-01-22	-1.04999995	1	2	operacion	banesco pago movil	138	8	0
68508	02320437544	02320437544	2019-08-19 20:54:35.56187+00	2019-01-23	-600	1	2	operacion	banesco pago movil	138	8	0
68509	02320422903	02320422903	2019-08-19 20:54:35.56187+00	2019-01-23	-500	1	2	operacion	banesco pago movil	138	8	0
68510	02372050015	02372050015	2019-08-19 20:54:35.56187+00	2019-01-23	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	138	8	0
68511	00000115774	00000115774	2019-08-19 20:54:35.56187+00	2019-01-25	100000	1	1	operacion	trf desde otro bco  00000000000000761564 0105	138	8	0
68512	02820937077	02820937077	2019-08-19 20:54:35.56187+00	2019-01-28	-30000	1	2	operacion	banesco pago movil	138	8	0
68513	02820937077	02820937077	2019-08-19 20:54:35.56187+00	2019-01-28	-90	1	2	operacion	banesco pago movil	138	8	0
68514	02672790049	02672790049	2019-08-19 20:54:35.56187+00	2019-01-28	-3861	1	2	operacion	compra pos cta/cte hogar plaza	138	8	0
68515	02814597731	02814597731	2019-08-19 20:54:35.56187+00	2019-01-28	-500	1	2	operacion	compra pos cta/cte	138	8	0
68516	02921057358	02921057358	2019-08-19 20:54:35.56187+00	2019-01-29	-30000	1	2	operacion	banesco pago movil	138	8	0
68517	02921057358	02921057358	2019-08-19 20:54:35.56187+00	2019-01-29	-90	1	2	operacion	banesco pago movil	138	8	0
68518	02151475233	02151475233	2019-08-19 20:54:35.56187+00	2019-01-29	-50911.3281	1	2	operacion	trans.ctas	138	8	0
68519	02912882560	02912882560	2019-08-19 20:54:35.56187+00	2019-01-29	-500	1	2	operacion	compra pos cta/cte	138	8	0
68520	02972050051	02972050051	2019-08-19 20:54:35.56187+00	2019-01-29	-3200	1	2	operacion	compra pos cta/cte est servicios los rob	138	8	0
68521	84705341070	84705341070	2019-08-19 20:54:35.56187+00	2019-01-30	15000	1	1	operacion	banesco pago movil	138	8	0
68522	03021297865	03021297865	2019-08-19 20:54:35.56187+00	2019-01-30	-500	1	2	operacion	banesco pago movil	138	8	0
68523	03021297865	03021297865	2019-08-19 20:54:35.56187+00	2019-01-30	-1.5	1	2	operacion	banesco pago movil	138	8	0
68524	03021283394	03021283394	2019-08-19 20:54:35.56187+00	2019-01-30	-3000	1	2	operacion	banesco pago movil	138	8	0
68525	02153741862	02153741862	2019-08-19 20:54:35.56187+00	2019-01-30	-30000	1	2	operacion	trans.ctas	138	8	0
68526	03121389130	03121389130	2019-08-19 20:54:35.56187+00	2019-01-31	-30000	1	2	operacion	banesco pago movil	138	8	0
68527	03121389130	03121389130	2019-08-19 20:54:35.56187+00	2019-01-31	-90	1	2	operacion	banesco pago movil	138	8	0
68528	02156183145	02156183145	2019-08-19 20:54:35.56187+00	2019-01-31	300000	1	1	operacion	trans.ctas	138	8	0
68529	02157086977	02157086977	2019-08-19 20:54:35.56187+00	2019-01-31	-40000	1	2	operacion	trans.ctas	138	8	0
68530	00000000000	00000000000	2019-08-19 20:54:35.56187+00	2019-01-31	-0.170000002	1	2	operacion	intereses por sobregiro	138	8	0
68531	00000000000	00000000000	2019-08-19 20:54:35.56187+00	2019-01-31	-2.42000008	1	2	operacion	com.serv.mtto cta	138	8	0
68532	00000000000	00000000000	2019-08-19 20:54:35.56187+00	2019-01-31	-4.84000015	1	2	operacion	emision de estado de cuenta	138	8	0
68533	00000000000	00000000000	2019-08-19 20:54:35.56187+00	2019-01-31	0.50999999	1	1	operacion	intereses	138	8	0
68534	03119277959	03119277959	2019-08-19 20:54:35.56187+00	2019-01-31	-10695	1	2	operacion	compra pos cta/cte	138	8	0
68535	03119985260	03119985260	2019-08-19 20:54:35.56187+00	2019-01-31	-3000	1	2	operacion	compra pos cta/cte	138	8	0
68536	00000000403	00000000403	2019-08-19 20:54:35.56187+00	2019-01-31	-3760	1	2	operacion	compra pos cta/cte	138	8	0
69203	04022556428	04022556428	2019-08-20 21:23:38.354222+00	2019-02-11	-33	1	2	operacion	banesco pago movil	143	5	0
69204	04022446133	04022446133	2019-08-20 21:23:38.354222+00	2019-02-11	-30000	1	2	operacion	banesco pago movil	143	5	0
69205	04022446133	04022446133	2019-08-20 21:23:38.354222+00	2019-02-11	-90	1	2	operacion	banesco pago movil	143	5	0
69206	02177775256	02177775256	2019-08-20 21:23:38.354222+00	2019-02-11	48000	1	1	operacion	trans.ctas	143	5	0
69207	04013807805	04013807805	2019-08-20 21:23:38.354222+00	2019-02-11	-3520	1	2	operacion	compra pos cta/cte	143	5	0
69208	04015753305	04015753305	2019-08-20 21:23:38.354222+00	2019-02-11	-1750	1	2	operacion	compra pos cta/cte	143	5	0
69209	00000001716	00000001716	2019-08-20 21:23:38.354222+00	2019-02-11	-1681	1	2	operacion	compra pos cta/cte	143	5	0
69210	04123384709	04123384709	2019-08-20 21:23:38.354222+00	2019-02-11	-1695.51001	1	2	operacion	compra pos cta/cte	143	5	0
69211	04257280025	04257280025	2019-08-20 21:23:38.354222+00	2019-02-11	-2650	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69212	04217762013	04217762013	2019-08-20 21:23:38.354222+00	2019-02-11	-30000	1	2	operacion	compra pos cta/cte	143	5	0
69213	40001415987	40001415987	2019-08-20 21:23:38.354222+00	2019-02-11	-3700	1	2	operacion	compra pos cta/cte	143	5	0
69214	40001438052	40001438052	2019-08-20 21:23:38.354222+00	2019-02-11	-7000	1	2	operacion	compra pos cta/cte	143	5	0
69215	00000566862	00000566862	2019-08-20 21:23:38.354222+00	2019-02-14	50000	1	1	operacion	trf desde otro bco  00000000000000320746 0105	143	5	0
69216	04523086244	04523086244	2019-08-20 21:23:38.354222+00	2019-02-14	-15000	1	2	operacion	banesco pago movil	143	5	0
69217	04523086244	04523086244	2019-08-20 21:23:38.354222+00	2019-02-14	-45	1	2	operacion	banesco pago movil	143	5	0
69218	04523068161	04523068161	2019-08-20 21:23:38.354222+00	2019-02-14	-500	1	2	operacion	banesco pago movil	143	5	0
69219	04523068161	04523068161	2019-08-20 21:23:38.354222+00	2019-02-14	-1.5	1	2	operacion	banesco pago movil	143	5	0
69220	33232081929	33232081929	2019-08-20 21:23:38.354222+00	2019-02-14	-15000	1	2	operacion	trans.ctas	143	5	0
68537	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-02	0.00999999978	1	1		abono de intereses	139	8	0
68538	000075002178541	000075002178541	2019-08-19 20:54:47.792408+00	2019-01-02	-4500	1	2		consumo tarjeta de pago abra 24	139	8	0
68539	000073700518026	000073700518026	2019-08-19 20:54:47.792408+00	2019-01-02	-626.059998	1	2		pago master card via internet	139	8	0
68540	000018700359339	000018700359339	2019-08-19 20:54:47.792408+00	2019-01-02	-900	1	2		pago visa via internet	139	8	0
68541	000098200873077	000098200873077	2019-08-19 20:54:47.792408+00	2019-01-02	-2390	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68542	000025549770625	000025549770625	2019-08-19 20:54:47.792408+00	2019-01-02	-1425.70996	1	2		pago a terceros via internet	139	8	0
68543	000025546702066	000025546702066	2019-08-19 20:54:47.792408+00	2019-01-02	-1390.28003	1	2		pago a terceros via internet	139	8	0
68544	000098200149240	000098200149240	2019-08-19 20:54:47.792408+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68545	000098200601647	000098200601647	2019-08-19 20:54:47.792408+00	2019-01-02	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68546	000025574276442	000025574276442	2019-08-19 20:54:47.792408+00	2019-01-02	-2997.67993	1	2		pago a terceros via internet	139	8	0
68547	000023900441230	000023900441230	2019-08-19 20:54:47.792408+00	2019-01-02	-100	1	2		recargo comision bcv res 10	139	8	0
68548	000052500441230	000052500441230	2019-08-19 20:54:47.792408+00	2019-01-02	-1.14999998	1	2		comision por recepcion servicios especiales	139	8	0
68549	000052300441230	000052300441230	2019-08-19 20:54:47.792408+00	2019-01-02	-11500	1	2		orden de pago segun nota	139	8	0
68550	000084405594977	000084405594977	2019-08-19 20:54:47.792408+00	2019-01-02	-6	1	2		comision pago movil interbancario	139	8	0
68551	000084705594977	000084705594977	2019-08-19 20:54:47.792408+00	2019-01-02	-2000	1	2		pago movil interbancario	139	8	0
68553	000084405570987	000084405570987	2019-08-19 20:54:47.792408+00	2019-01-02	-6	1	2		comision pago movil interbancario	139	8	0
68554	000084705570987	000084705570987	2019-08-19 20:54:47.792408+00	2019-01-02	-2000	1	2		pago movil interbancario	139	8	0
68555	000098200848561	000098200848561	2019-08-19 20:54:47.792408+00	2019-01-02	-200	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68556	000098200847391	000098200847391	2019-08-19 20:54:47.792408+00	2019-01-02	-1350	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68557	000098200894339	000098200894339	2019-08-19 20:54:47.792408+00	2019-01-02	-2975	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68558	000098200620595	000098200620595	2019-08-19 20:54:47.792408+00	2019-01-02	-46398	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68559	000098200120273	000098200120273	2019-08-19 20:54:47.792408+00	2019-01-02	-2327.87988	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68560	000098200685057	000098200685057	2019-08-19 20:54:47.792408+00	2019-01-02	-850	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68561	000075001165201	000075001165201	2019-08-19 20:54:47.792408+00	2019-01-02	-11160	1	2		consumo tarjeta de pago abra 24	139	8	0
68562	000075001092787	000075001092787	2019-08-19 20:54:47.792408+00	2019-01-02	-18699	1	2		consumo tarjeta de pago abra 24	139	8	0
68563	000098200859256	000098200859256	2019-08-19 20:54:47.792408+00	2019-01-02	-13370	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68564	000098200002200	000098200002200	2019-08-19 20:54:47.792408+00	2019-01-02	-3551.8501	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68565	000084405496441	000084405496441	2019-08-19 20:54:47.792408+00	2019-01-02	-6	1	2		comision pago movil interbancario	139	8	0
68566	000084705496441	000084705496441	2019-08-19 20:54:47.792408+00	2019-01-02	-2000	1	2		pago movil interbancario	139	8	0
68567	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-02	0.0900000036	1	1		abono de intereses	139	8	0
68568	000084405433991	000084405433991	2019-08-19 20:54:47.792408+00	2019-01-02	-6	1	2		comision pago movil interbancario	139	8	0
68569	000084705433991	000084705433991	2019-08-19 20:54:47.792408+00	2019-01-02	-2000	1	2		pago movil interbancario	139	8	0
68570	000098200332818	000098200332818	2019-08-19 20:54:47.792408+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68571	000098200657891	000098200657891	2019-08-19 20:54:47.792408+00	2019-01-02	-966.299988	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68572	000098200830267	000098200830267	2019-08-19 20:54:47.792408+00	2019-01-02	-1462	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68573	000025596883766	000025596883766	2019-08-19 20:54:47.792408+00	2019-01-02	-4800	1	2		pago a terceros via internet	139	8	0
68574	000098200086242	000098200086242	2019-08-19 20:54:47.792408+00	2019-01-02	-1201	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68575	000098200901176	000098200901176	2019-08-19 20:54:47.792408+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68576	000098200984636	000098200984636	2019-08-19 20:54:47.792408+00	2019-01-02	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68577	000084405328536	000084405328536	2019-08-19 20:54:47.792408+00	2019-01-02	-6	1	2		comision pago movil interbancario	139	8	0
68578	000084705328536	000084705328536	2019-08-19 20:54:47.792408+00	2019-01-02	-2000	1	2		pago movil interbancario	139	8	0
68579	000098200678115	000098200678115	2019-08-19 20:54:47.792408+00	2019-01-02	-8876.90039	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68580	000098200545369	000098200545369	2019-08-19 20:54:47.792408+00	2019-01-03	-960	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68581	000098200301451	000098200301451	2019-08-19 20:54:47.792408+00	2019-01-03	-259	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68582	000084405649402	000084405649402	2019-08-19 20:54:47.792408+00	2019-01-03	-6	1	2		comision pago movil interbancario	139	8	0
68583	000084705649402	000084705649402	2019-08-19 20:54:47.792408+00	2019-01-03	-2000	1	2		pago movil interbancario	139	8	0
68584	000075001957984	000075001957984	2019-08-19 20:54:47.792408+00	2019-01-03	-612.150024	1	2		consumo tarjeta de pago abra 24	139	8	0
68585	000098200598857	000098200598857	2019-08-19 20:54:47.792408+00	2019-01-03	-400	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68586	000098200251242	000098200251242	2019-08-19 20:54:47.792408+00	2019-01-04	-3510	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68587	000084706943527	000084706943527	2019-08-19 20:54:47.792408+00	2019-01-07	12000	1	1		pago movil interbancario	139	8	0
68588	000084706942576	000084706942576	2019-08-19 20:54:47.792408+00	2019-01-07	4800	1	1		pago movil interbancario	139	8	0
68589	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-07	0.0199999996	1	1		abono de intereses	139	8	0
68590	000062000074590	000062000074590	2019-08-19 20:54:47.792408+00	2019-01-07	-2000	1	2		transferencia de fondos via internet	139	8	0
68591	000084706804526	000084706804526	2019-08-19 20:54:47.792408+00	2019-01-07	15000	1	1		pago movil interbancario	139	8	0
68592	000025595008088	000025595008088	2019-08-19 20:54:47.792408+00	2019-01-07	-19000	1	2		pago a terceros via internet	139	8	0
68593	000084706962833	000084706962833	2019-08-19 20:54:47.792408+00	2019-01-07	20000	1	1		pago movil interbancario	139	8	0
68594	000098200010073	000098200010073	2019-08-19 20:54:47.792408+00	2019-01-07	-1500	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68595	000098200651844	000098200651844	2019-08-19 20:54:47.792408+00	2019-01-07	-487	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68596	000023900974328	000023900974328	2019-08-19 20:54:47.792408+00	2019-01-07	-100	1	2		recargo comision bcv res 10	139	8	0
68597	000052500974328	000052500974328	2019-08-19 20:54:47.792408+00	2019-01-07	-1.5	1	2		comision por recepcion servicios especiales	139	8	0
68598	000052300974328	000052300974328	2019-08-19 20:54:47.792408+00	2019-01-07	-15000	1	2		orden de pago segun nota	139	8	0
68599	000084405944335	000084405944335	2019-08-19 20:54:47.792408+00	2019-01-07	-45	1	2		comision pago movil interbancario	139	8	0
68600	000084705944335	000084705944335	2019-08-19 20:54:47.792408+00	2019-01-07	-15000	1	2		pago movil interbancario	139	8	0
68601	000084706454174	000084706454174	2019-08-19 20:54:47.792408+00	2019-01-11	22000	1	1		pago movil interbancario	139	8	0
68602	000084405472720	000084405472720	2019-08-19 20:54:47.792408+00	2019-01-11	-0.899999976	1	2		comision pago movil interbancario	139	8	0
68603	000084705472720	000084705472720	2019-08-19 20:54:47.792408+00	2019-01-11	-300	1	2		pago movil interbancario	139	8	0
68604	000098200463233	000098200463233	2019-08-19 20:54:47.792408+00	2019-01-11	-3380	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68605	000098200916217	000098200916217	2019-08-19 20:54:47.792408+00	2019-01-11	-1344	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68606	000025589322876	000025589322876	2019-08-19 20:54:47.792408+00	2019-01-11	-22000	1	2		pago a terceros via internet	139	8	0
68607	000098200508017	000098200508017	2019-08-19 20:54:47.792408+00	2019-01-14	-784	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68608	000018700359339	000018700359339	2019-08-19 20:54:47.792408+00	2019-01-14	-82.25	1	2		pago visa via internet	139	8	0
68609	000073700518026	000073700518026	2019-08-19 20:54:47.792408+00	2019-01-14	-890	1	2		pago master card via internet	139	8	0
68610	000084706713755	000084706713755	2019-08-19 20:54:47.792408+00	2019-01-14	4500	1	1		pago movil interbancario	139	8	0
68611	000084405694419	000084405694419	2019-08-19 20:54:47.792408+00	2019-01-14	-1.76999998	1	2		comision pago movil interbancario	139	8	0
68612	000084705694419	000084705694419	2019-08-19 20:54:47.792408+00	2019-01-14	-590	1	2		pago movil interbancario	139	8	0
68613	000084405658457	000084405658457	2019-08-19 20:54:47.792408+00	2019-01-14	-6	1	2		comision pago movil interbancario	139	8	0
68614	000084705658457	000084705658457	2019-08-19 20:54:47.792408+00	2019-01-14	-2000	1	2		pago movil interbancario	139	8	0
68615	000098200381761	000098200381761	2019-08-19 20:54:47.792408+00	2019-01-14	-1448	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68616	000025556666080	000025556666080	2019-08-19 20:54:47.792408+00	2019-01-14	4000	1	1		pago a terceros via internet	139	8	0
68617	000084405570168	000084405570168	2019-08-19 20:54:47.792408+00	2019-01-14	-10.5	1	2		comision pago movil interbancario	139	8	0
68618	000084705570168	000084705570168	2019-08-19 20:54:47.792408+00	2019-01-14	-3500	1	2		pago movil interbancario	139	8	0
68619	000084706765972	000084706765972	2019-08-19 20:54:47.792408+00	2019-01-15	5000	1	1		pago movil interbancario	139	8	0
68620	000025527730649	000025527730649	2019-08-19 20:54:47.792408+00	2019-01-15	-4500	1	2		pago a terceros via internet	139	8	0
68621	000026902462498	000026902462498	2019-08-19 20:54:47.792408+00	2019-01-15	-1303.17004	1	2		pago luz electrica via internet	139	8	0
68622	000062000030333	000062000030333	2019-08-19 20:54:47.792408+00	2019-01-15	-2000	1	2		transferencia de fondos via internet	139	8	0
68623	000052500497289	000052500497289	2019-08-19 20:54:47.792408+00	2019-01-16	-0.100000001	1	2		comision por recepcion servicios especiales	139	8	0
68624	000052300497289	000052300497289	2019-08-19 20:54:47.792408+00	2019-01-16	-1000	1	2		orden de pago segun nota	139	8	0
68625	000023900491979	000023900491979	2019-08-19 20:54:47.792408+00	2019-01-16	-100	1	2		recargo comision bcv res 10	139	8	0
68626	000052500491979	000052500491979	2019-08-19 20:54:47.792408+00	2019-01-16	-2.0999999	1	2		comision por recepcion servicios especiales	139	8	0
68627	000052300491979	000052300491979	2019-08-19 20:54:47.792408+00	2019-01-16	-21078.4395	1	2		orden de pago segun nota	139	8	0
68628	000023900491977	000023900491977	2019-08-19 20:54:47.792408+00	2019-01-16	-100	1	2		recargo comision bcv res 10	139	8	0
68629	000052500491977	000052500491977	2019-08-19 20:54:47.792408+00	2019-01-16	-3.08999991	1	2		comision por recepcion servicios especiales	139	8	0
68630	000052300491977	000052300491977	2019-08-19 20:54:47.792408+00	2019-01-16	-30960.5703	1	2		orden de pago segun nota	139	8	0
68631	000084405921567	000084405921567	2019-08-19 20:54:47.792408+00	2019-01-16	-45	1	2		comision pago movil interbancario	139	8	0
68632	000084705921567	000084705921567	2019-08-19 20:54:47.792408+00	2019-01-16	-15000	1	2		pago movil interbancario	139	8	0
68633	000023900488948	000023900488948	2019-08-19 20:54:47.792408+00	2019-01-16	-100	1	2		recargo comision bcv res 10	139	8	0
68634	000052500488948	000052500488948	2019-08-19 20:54:47.792408+00	2019-01-16	-7	1	2		comision por recepcion servicios especiales	139	8	0
68635	000052300488948	000052300488948	2019-08-19 20:54:47.792408+00	2019-01-16	-70000	1	2		orden de pago segun nota	139	8	0
68636	000025572361444	000025572361444	2019-08-19 20:54:47.792408+00	2019-01-16	-98000	1	2		pago a terceros via internet	139	8	0
68637	000025572359437	000025572359437	2019-08-19 20:54:47.792408+00	2019-01-16	-98000	1	2		pago a terceros via internet	139	8	0
68638	000047900042282	000047900042282	2019-08-19 20:54:47.792408+00	2019-01-16	600000	1	1		pago a proveedores en linea	139	8	0
68639	000052537177489	000052537177489	2019-08-19 20:54:47.792408+00	2019-01-16	-12.0799999	1	2		comision por recepcion servicios especiales	139	8	0
68640	000034437177489	000034437177489	2019-08-19 20:54:47.792408+00	2019-01-16	-509	1	2		pago tarjetas de credito otros bancos	139	8	0
68641	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-16	0.0700000003	1	1		abono de intereses	139	8	0
68642	000098200760375	000098200760375	2019-08-19 20:54:47.792408+00	2019-01-16	-1890	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68643	000098200432333	000098200432333	2019-08-19 20:54:47.792408+00	2019-01-16	-23800	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68644	000098200024991	000098200024991	2019-08-19 20:54:47.792408+00	2019-01-17	-80000	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68645	000098200099525	000098200099525	2019-08-19 20:54:47.792408+00	2019-01-17	-1515	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68646	000084405985428	000084405985428	2019-08-19 20:54:47.792408+00	2019-01-17	-45	1	2		comision pago movil interbancario	139	8	0
68647	000084705985428	000084705985428	2019-08-19 20:54:47.792408+00	2019-01-17	-15000	1	2		pago movil interbancario	139	8	0
68648	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-17	0.0299999993	1	1		abono de intereses	139	8	0
68649	000098200634905	000098200634905	2019-08-19 20:54:47.792408+00	2019-01-17	-978	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68650	000098200618256	000098200618256	2019-08-19 20:54:47.792408+00	2019-01-17	-17245	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68651	000098200390911	000098200390911	2019-08-19 20:54:47.792408+00	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68652	000084405116488	000084405116488	2019-08-19 20:54:47.792408+00	2019-01-18	-45	1	2		comision pago movil interbancario	139	8	0
68653	000084705116488	000084705116488	2019-08-19 20:54:47.792408+00	2019-01-18	-15000	1	2		pago movil interbancario	139	8	0
68654	000098200016131	000098200016131	2019-08-19 20:54:47.792408+00	2019-01-18	-3275	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68655	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-18	0.0299999993	1	1		abono de intereses	139	8	0
68656	000098200676766	000098200676766	2019-08-19 20:54:47.792408+00	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68657	000098200313473	000098200313473	2019-08-19 20:54:47.792408+00	2019-01-18	-2450	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68658	000084405319580	000084405319580	2019-08-19 20:54:47.792408+00	2019-01-21	-18	1	2		comision pago movil interbancario	139	8	0
68659	000084705319580	000084705319580	2019-08-19 20:54:47.792408+00	2019-01-21	-6000	1	2		pago movil interbancario	139	8	0
68660	000098200097701	000098200097701	2019-08-19 20:54:47.792408+00	2019-01-21	-1100	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68661	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-21	0.0299999993	1	1		abono de intereses	139	8	0
68662	000075001475584	000075001475584	2019-08-19 20:54:47.792408+00	2019-01-21	-6600	1	2		consumo tarjeta de pago abra 24	139	8	0
68663	000098200000643	000098200000643	2019-08-19 20:54:47.792408+00	2019-01-21	-9950	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68664	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-21	0.00999999978	1	1		abono de intereses	139	8	0
68665	000098200033811	000098200033811	2019-08-19 20:54:47.792408+00	2019-01-21	-1800	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68666	000098200020903	000098200020903	2019-08-19 20:54:47.792408+00	2019-01-21	-3000	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68667	000098200002139	000098200002139	2019-08-19 20:54:47.792408+00	2019-01-21	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68668	000098200364705	000098200364705	2019-08-19 20:54:47.792408+00	2019-01-21	-34049	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68669	000075002458359	000075002458359	2019-08-19 20:54:47.792408+00	2019-01-21	-3550	1	2		consumo tarjeta de pago abra 24	139	8	0
68670	000098200763075	000098200763075	2019-08-19 20:54:47.792408+00	2019-01-21	-2429.61011	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68671	000098200584507	000098200584507	2019-08-19 20:54:47.792408+00	2019-01-21	-3980	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68672	000084405321668	000084405321668	2019-08-19 20:54:47.792408+00	2019-01-21	-27	1	2		comision pago movil interbancario	139	8	0
68673	000084705321668	000084705321668	2019-08-19 20:54:47.792408+00	2019-01-21	-9000	1	2		pago movil interbancario	139	8	0
68674	000098200621417	000098200621417	2019-08-19 20:54:47.792408+00	2019-01-22	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68675	000098200332362	000098200332362	2019-08-19 20:54:47.792408+00	2019-01-22	-1646	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68676	000098200521548	000098200521548	2019-08-19 20:54:47.792408+00	2019-01-22	-2215.52002	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68677	000047900096455	000047900096455	2019-08-19 20:54:47.792408+00	2019-01-24	250000	1	1		pago a proveedores en linea	139	8	0
68678	000098200406895	000098200406895	2019-08-19 20:54:47.792408+00	2019-01-24	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68679	000098200003454	000098200003454	2019-08-19 20:54:47.792408+00	2019-01-24	-4400	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68680	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-24	0.0399999991	1	1		abono de intereses	139	8	0
68681	000023900761564	000023900761564	2019-08-19 20:54:47.792408+00	2019-01-24	-100	1	2		recargo comision bcv res 10	139	8	0
68682	000052500761564	000052500761564	2019-08-19 20:54:47.792408+00	2019-01-24	-10	1	2		comision por recepcion servicios especiales	139	8	0
68683	000052300761564	000052300761564	2019-08-19 20:54:47.792408+00	2019-01-24	-100000	1	2		orden de pago segun nota	139	8	0
68684	000084403743636	000084403743636	2019-08-19 20:54:47.792408+00	2019-01-24	-45	1	2		comision pago movil interbancario	139	8	0
68685	000084703743636	000084703743636	2019-08-19 20:54:47.792408+00	2019-01-24	-15000	1	2		pago movil interbancario	139	8	0
68686	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-25	0.159999996	1	1		abono de intereses	139	8	0
68687	000047900030886	000047900030886	2019-08-19 20:54:47.792408+00	2019-01-25	513000	1	1		pago a proveedores en linea	139	8	0
68688	000098200500822	000098200500822	2019-08-19 20:54:47.792408+00	2019-01-25	-1650	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68689	000098200019916	000098200019916	2019-08-19 20:54:47.792408+00	2019-01-25	-17610	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68690	000098200700070	000098200700070	2019-08-19 20:54:47.792408+00	2019-01-25	-2650	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68691	000084405829027	000084405829027	2019-08-19 20:54:47.792408+00	2019-01-25	-30	1	2		comision pago movil interbancario	139	8	0
68692	000084705829027	000084705829027	2019-08-19 20:54:47.792408+00	2019-01-25	-10000	1	2		pago movil interbancario	139	8	0
68693	000052500907082	000052500907082	2019-08-19 20:54:47.792408+00	2019-01-25	-0.0399999991	1	2		comision por recepcion servicios especiales	139	8	0
68694	000052300907082	000052300907082	2019-08-19 20:54:47.792408+00	2019-01-25	-400	1	2		orden de pago segun nota	139	8	0
68695	000052500907081	000052500907081	2019-08-19 20:54:47.792408+00	2019-01-25	-0.0399999991	1	2		comision por recepcion servicios especiales	139	8	0
68696	000052300907081	000052300907081	2019-08-19 20:54:47.792408+00	2019-01-25	-400	1	2		orden de pago segun nota	139	8	0
68697	000098200399789	000098200399789	2019-08-19 20:54:47.792408+00	2019-01-25	-2980.23999	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68698	000098200000381	000098200000381	2019-08-19 20:54:47.792408+00	2019-01-25	-49858.6992	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68699	000084405777779	000084405777779	2019-08-19 20:54:47.792408+00	2019-01-25	-2.0999999	1	2		comision pago movil interbancario	139	8	0
68700	000084705777779	000084705777779	2019-08-19 20:54:47.792408+00	2019-01-25	-700	1	2		pago movil interbancario	139	8	0
68701	000098200139921	000098200139921	2019-08-19 20:54:47.792408+00	2019-01-28	-2000	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68702	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-28	0.140000001	1	1		abono de intereses	139	8	0
68703	000098200689550	000098200689550	2019-08-19 20:54:47.792408+00	2019-01-28	-12600	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68704	000098200817491	000098200817491	2019-08-19 20:54:47.792408+00	2019-01-28	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68705	000098200817361	000098200817361	2019-08-19 20:54:47.792408+00	2019-01-28	-7200	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68706	000023900007290	000023900007290	2019-08-19 20:54:47.792408+00	2019-01-28	-100	1	2		recargo comision bcv res 10	139	8	0
68707	000052500007290	000052500007290	2019-08-19 20:54:47.792408+00	2019-01-28	-30	1	2		comision por recepcion servicios especiales	139	8	0
68708	000052300007290	000052300007290	2019-08-19 20:54:47.792408+00	2019-01-28	-300000	1	2		orden de pago segun nota	139	8	0
68709	000084405930757	000084405930757	2019-08-19 20:54:47.792408+00	2019-01-28	-24	1	2		comision pago movil interbancario	139	8	0
68710	000084705930757	000084705930757	2019-08-19 20:54:47.792408+00	2019-01-28	-8000	1	2		pago movil interbancario	139	8	0
68711	000098200932648	000098200932648	2019-08-19 20:54:47.792408+00	2019-01-28	-3690	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68712	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-28	0.0199999996	1	1		abono de intereses	139	8	0
68713	000098200000712	000098200000712	2019-08-19 20:54:47.792408+00	2019-01-28	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68714	000023900160932	000023900160932	2019-08-19 20:54:47.792408+00	2019-01-28	-100	1	2		recargo comision bcv res 10	139	8	0
68715	000052500160932	000052500160932	2019-08-19 20:54:47.792408+00	2019-01-28	-17.5	1	2		comision por recepcion servicios especiales	139	8	0
68716	000052300160932	000052300160932	2019-08-19 20:54:47.792408+00	2019-01-28	-175000	1	2		orden de pago segun nota	139	8	0
68717	000098200000778	000098200000778	2019-08-19 20:54:47.792408+00	2019-01-29	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68718	000084405227299	000084405227299	2019-08-19 20:54:47.792408+00	2019-01-29	-1.20000005	1	2		comision pago movil interbancario	139	8	0
68719	000084705227299	000084705227299	2019-08-19 20:54:47.792408+00	2019-01-29	-400	1	2		pago movil interbancario	139	8	0
68720	000084405221442	000084405221442	2019-08-19 20:54:47.792408+00	2019-01-29	-15	1	2		comision pago movil interbancario	139	8	0
68721	000084705221442	000084705221442	2019-08-19 20:54:47.792408+00	2019-01-29	-5000	1	2		pago movil interbancario	139	8	0
68722	000098200784898	000098200784898	2019-08-19 20:54:47.792408+00	2019-01-29	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68723	000098200867941	000098200867941	2019-08-19 20:54:47.792408+00	2019-01-29	-3400	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68724	000098200862380	000098200862380	2019-08-19 20:54:47.792408+00	2019-01-29	-1999	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68725	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-29	0.00999999978	1	1		abono de intereses	139	8	0
68726	000000000000000	000000000000000	2019-08-19 20:54:47.792408+00	2019-01-30	0.00999999978	1	1		abono de intereses	139	8	0
68727	000075001656579	000075001656579	2019-08-19 20:54:47.792408+00	2019-01-30	-1125	1	2		consumo tarjeta de pago abra 24	139	8	0
68728	000098200000226	000098200000226	2019-08-19 20:54:47.792408+00	2019-01-30	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68729	000084405341070	000084405341070	2019-08-19 20:54:47.792408+00	2019-01-30	-45	1	2		comision pago movil interbancario	139	8	0
68730	000084705341070	000084705341070	2019-08-19 20:54:47.792408+00	2019-01-30	-15000	1	2		pago movil interbancario	139	8	0
68731	000084705548172	000084705548172	2019-08-19 20:54:47.792408+00	2019-01-31	-1000	1	2		pago movil interbancario	139	8	0
68732	000098200000341	000098200000341	2019-08-19 20:54:47.792408+00	2019-01-31	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68733	000098200138854	000098200138854	2019-08-19 20:54:47.792408+00	2019-01-31	-5300	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68734	000098200155784	000098200155784	2019-08-19 20:54:47.792408+00	2019-01-31	-800	1	2		consumo tarjeta llave mercantil maestro nac.	139	8	0
68735	000075001042219	000075001042219	2019-08-19 20:54:47.792408+00	2019-01-31	-800	1	2		consumo tarjeta de pago abra 24	139	8	0
68736	000071600000000	000071600000000	2019-08-19 20:54:47.792408+00	2019-01-31	-4.84000015	1	2		emision de estados de cuenta	139	8	0
68737	000084405548172	000084405548172	2019-08-19 20:54:47.792408+00	2019-01-31	-3	1	2		comision pago movil interbancario	139	8	0
62060	301130916	301130916	2019-08-13 19:12:07.339116+00	2019-03-01	-1000	1	2	operacion	retiro de pos catsw	133	6	0
62061	804588	804588	2019-08-13 19:12:07.339116+00	2019-03-01	15000	1	1	operacion	abono pago movil bnc	133	6	0
61315	0	0	2019-08-11 00:57:01.971267+00	2019-08-01	-296	1	2	operacion	comi. envio estado de cuenta	134	6	0
61316	0	0	2019-08-11 00:57:01.971267+00	2019-07-31	-833	1	2	operacion	comision de mantenimiento de c	134	6	0
61317	0	0	2019-08-11 00:57:01.971267+00	2019-03-29	-185.429993	1	2	operacion	comision de mantenimiento de c	134	6	0
61318	0	0	2019-08-11 00:57:01.971267+00	2019-03-22	-51.9199982	1	2	operacion	c.comi.env.edo.cta  c 22/03/19	134	6	0
61319	217970564	217970564	2019-08-11 00:57:01.971267+00	2019-03-20	-1500	1	2	operacion	pago tarj credito internet	134	6	0
61320	0	0	2019-08-11 00:57:01.971267+00	2019-03-01	-12.0799999	1	2	operacion	comi. envio estado de cuenta	134	6	0
61321	0	0	2019-08-11 00:57:01.971267+00	2019-04-30	-833	1	2	operacion	comision de mantenimiento de c	134	6	0
62062	814796	814796	2019-08-13 19:12:07.339116+00	2019-03-01	6600	1	1	operacion	abono pago movil bnc	133	6	0
62063	141642738	141642738	2019-08-13 19:12:07.339116+00	2019-03-01	-2000	1	2	operacion	retiro tdd taquilla	133	6	0
62064	821273	821273	2019-08-13 19:12:07.339116+00	2019-03-01	10000	1	1	operacion	abono pago movil bnc	133	6	0
62065	853333	853333	2019-08-13 19:12:07.339116+00	2019-03-02	10000	1	1	operacion	abono pago movil bnc	133	6	0
62066	302165140	302165140	2019-08-13 19:12:07.339116+00	2019-03-02	-3400	1	2	operacion	retiro de pos catsw	133	6	0
62067	302194314	302194314	2019-08-13 19:12:07.339116+00	2019-03-02	-900	1	2	operacion	retiro de pos catsw	133	6	0
62068	302200325	302200325	2019-08-13 19:12:07.339116+00	2019-03-02	-11200	1	2	operacion	retiro de pos catsw	133	6	0
62069	304193915	304193915	2019-08-13 19:12:07.339116+00	2019-03-04	-8800	1	2	operacion	retiro de pos catsw	133	6	0
62070	2988907	2988907	2019-08-13 19:12:07.339116+00	2019-03-05	-9000	1	2	operacion	cargo pago movil bnc	133	6	0
62071	2988907	2988907	2019-08-13 19:12:07.339116+00	2019-03-05	-27	1	2	operacion	comisi?n pago movil	133	6	0
62072	314173824	314173824	2019-08-13 19:12:07.339116+00	2019-03-14	-2000	1	2	operacion	retiro de pos catsw	133	6	0
62073	314222023	314222023	2019-08-13 19:12:07.339116+00	2019-03-14	-7480	1	2	operacion	retiro de pos catsw	133	6	0
62074	302020	302020	2019-08-13 19:12:07.339116+00	2019-03-20	15000	1	1	operacion	abono pago movil bnc	133	6	0
62075	320142154	320142154	2019-08-13 19:12:07.339116+00	2019-03-20	-7100	1	2	operacion	retiro de pos catsw	133	6	0
62076	320142246	320142246	2019-08-13 19:12:07.339116+00	2019-03-20	-4200	1	2	operacion	retiro de pos catsw	133	6	0
62077	320202417	320202417	2019-08-13 19:12:07.339116+00	2019-03-20	-1200	1	2	operacion	retiro de pos catsw	133	6	0
62078	321121922	321121922	2019-08-13 19:12:07.339116+00	2019-03-21	-2000	1	2	operacion	retiro de pos catsw	133	6	0
62079	321144620	321144620	2019-08-13 19:12:07.339116+00	2019-03-21	-1000	1	2	operacion	retiro de pos catsw	133	6	0
62080	0	0	2019-08-13 19:12:07.339116+00	2019-03-31	126.059998	1	1	operacion	ints. mensual de su cuenta	133	6	0
61322	230102353	230102353	2019-08-11 00:57:01.971267+00	2019-04-25	-35	1	2	operacion	comision por transferencia	134	6	0
61323	230102353	230102353	2019-08-11 00:57:01.971267+00	2019-04-25	-35000	1	2	operacion	te0230102353transf.banesco ban	134	6	0
61324	229546621	229546621	2019-08-11 00:57:01.971267+00	2019-04-24	-11308.2598	1	2	operacion	pago tarj credito internet	134	6	0
61325	0	0	2019-08-11 00:57:01.971267+00	2019-04-24	-296	1	2	operacion	comision envio estado de cta.	134	6	0
61326	0	0	2019-08-11 00:57:01.971267+00	2019-04-24	-647.570007	1	2	operacion	comision de mantenimiento de c	134	6	0
61327	66767	66767	2019-08-11 00:57:01.971267+00	2019-04-24	50000	1	1	operacion	cr cce tran:banco mercantil	134	6	0
61328	84705570987	84705570987	2019-08-12 19:01:49.850543+00	2019-01-02	2000	1	1	operacion	banesco pago movil	135	6	0
61329	56327109929	56327109929	2019-08-12 19:01:49.850543+00	2019-01-02	-2300	1	2	operacion	trans.ctas	135	6	0
61330	02099440737	02099440737	2019-08-12 19:01:49.850543+00	2019-01-02	-12500	1	2	operacion	trans.ctas	135	6	0
61331	02103748219	02103748219	2019-08-12 19:01:49.850543+00	2019-01-03	78500	1	1	operacion	trans.ctas	135	6	0
61332	00418551733	00418551733	2019-08-12 19:01:49.850543+00	2019-01-04	-7000	1	2	operacion	banesco pago movil	135	6	0
61333	00418551733	00418551733	2019-08-12 19:01:49.850543+00	2019-01-04	-21	1	2	operacion	banesco pago movil	135	6	0
61334	00418496108	00418496108	2019-08-12 19:01:49.850543+00	2019-01-04	-7000	1	2	operacion	banesco pago movil	135	6	0
61335	00418496108	00418496108	2019-08-12 19:01:49.850543+00	2019-01-04	-21	1	2	operacion	banesco pago movil	135	6	0
61336	00418496358	00418496358	2019-08-12 19:01:49.850543+00	2019-01-04	-15000	1	2	operacion	banesco pago movil	135	6	0
61337	00418496358	00418496358	2019-08-12 19:01:49.850543+00	2019-01-04	-45	1	2	operacion	banesco pago movil	135	6	0
61338	02104427876	02104427876	2019-08-12 19:01:49.850543+00	2019-01-04	-25700	1	2	operacion	trans.ctas	135	6	0
61339	02104568339	02104568339	2019-08-12 19:01:49.850543+00	2019-01-04	-12500	1	2	operacion	trans.ctas	135	6	0
61340	02105335406	02105335406	2019-08-12 19:01:49.850543+00	2019-01-04	64000	1	1	operacion	trans.ctas	135	6	0
61341	00413609971	00413609971	2019-08-12 19:01:49.850543+00	2019-01-04	-15000	1	2	operacion	compra pos cta/cte	135	6	0
61342	00457280032	00457280032	2019-08-12 19:01:49.850543+00	2019-01-04	-300	1	2	operacion	compra pos cta/cte pan de paris	135	6	0
61343	00457280004	00457280004	2019-08-12 19:01:49.850543+00	2019-01-04	-884.099976	1	2	operacion	compra pos cta/cte pan de paris	135	6	0
61344	00578890028	00578890028	2019-08-12 19:01:49.850543+00	2019-01-07	-642	1	2	operacion	compra pos cta/cte maggies	135	6	0
61345	00528980008	00528980008	2019-08-12 19:01:49.850543+00	2019-01-07	-350	1	2	operacion	compra pos cta/cte vanadis	135	6	0
61346	00528980005	00528980005	2019-08-12 19:01:49.850543+00	2019-01-07	-6800	1	2	operacion	compra pos cta/cte vanadis	135	6	0
61347	00748890053	00748890053	2019-08-12 19:01:49.850543+00	2019-01-07	-650	1	2	operacion	compra pos cta/cte soluciones catering	135	6	0
61348	00748890051	00748890051	2019-08-12 19:01:49.850543+00	2019-01-07	-1600	1	2	operacion	compra pos cta/cte soluciones catering	135	6	0
61349	00513984004	00513984004	2019-08-12 19:01:49.850543+00	2019-01-07	-1000	1	2	operacion	compra pos cta/cte	135	6	0
61350	00000002523	00000002523	2019-08-12 19:01:49.850543+00	2019-01-07	-6353	1	2	operacion	compra pos cta/cte	135	6	0
61351	00000097542	00000097542	2019-08-12 19:01:49.850543+00	2019-01-07	-1450	1	2	operacion	compra pos cta/cte	135	6	0
61352	40001312776	40001312776	2019-08-12 19:01:49.850543+00	2019-01-07	-23654	1	2	operacion	compra pos cta/cte	135	6	0
61353	00718715368	00718715368	2019-08-12 19:01:49.850543+00	2019-01-07	-4800	1	2	operacion	banesco pago movil	135	6	0
61354	00518567277	00518567277	2019-08-12 19:01:49.850543+00	2019-01-07	-15000	1	2	operacion	banesco pago movil	135	6	0
61355	00718740377	00718740377	2019-08-12 19:01:49.850543+00	2019-01-07	-20000	1	2	operacion	banesco pago movil	135	6	0
61356	00718715368	00718715368	2019-08-12 19:01:49.850543+00	2019-01-07	-14.3999996	1	2	operacion	banesco pago movil	135	6	0
61357	00518567277	00518567277	2019-08-12 19:01:49.850543+00	2019-01-07	-45	1	2	operacion	banesco pago movil	135	6	0
61358	00718740377	00718740377	2019-08-12 19:01:49.850543+00	2019-01-07	-60	1	2	operacion	banesco pago movil	135	6	0
61359	02109530045	02109530045	2019-08-12 19:01:49.850543+00	2019-01-07	111100	1	1	operacion	trans.ctas	135	6	0
61360	02108299285	02108299285	2019-08-12 19:01:49.850543+00	2019-01-07	105000	1	1	operacion	trans.ctas a tercero en banesco	135	6	0
61361	02105830548	02105830548	2019-08-12 19:01:49.850543+00	2019-01-07	-24000	1	2	operacion	trans.ctas	135	6	0
61362	02109534875	02109534875	2019-08-12 19:01:49.850543+00	2019-01-07	-110000	1	2	operacion	trans.ctas	135	6	0
61363	28335442929	28335442929	2019-08-12 19:01:49.850543+00	2019-01-08	-20000	1	2	operacion	trf transfer/otros bancos     0115	135	6	0
61364	28335442929	28335442929	2019-08-12 19:01:49.850543+00	2019-01-08	-2	1	2	operacion	comision trf otros bcos	135	6	0
61365	28335442929	28335442929	2019-08-12 19:01:49.850543+00	2019-01-08	-100	1	2	operacion	cce/recargo tx alto valor	135	6	0
61366	00857280033	00857280033	2019-08-12 19:01:49.850543+00	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	135	6	0
61367	00872790019	00872790019	2019-08-12 19:01:49.850543+00	2019-01-08	-912	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0
61368	00857280082	00857280082	2019-08-12 19:01:49.850543+00	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	135	6	0
61369	40001064374	40001064374	2019-08-12 19:01:49.850543+00	2019-01-08	-5626.5	1	2	operacion	compra pos cta/cte	135	6	0
61370	40001480280	40001480280	2019-08-12 19:01:49.850543+00	2019-01-08	-1500	1	2	operacion	compra pos cta/cte	135	6	0
61371	00823750046	00823750046	2019-08-12 19:01:49.850543+00	2019-01-08	-4199.25	1	2	operacion	compra pos cta/cte inversiones awm	135	6	0
61372	00823494739	00823494739	2019-08-12 19:01:49.850543+00	2019-01-08	-950	1	2	operacion	compra pos cta/cte	135	6	0
61373	00919010849	00919010849	2019-08-12 19:01:49.850543+00	2019-01-09	-500	1	2	operacion	banesco pago movil	135	6	0
61374	00919010849	00919010849	2019-08-12 19:01:49.850543+00	2019-01-09	-1.5	1	2	operacion	banesco pago movil	135	6	0
61375	00914358191	00914358191	2019-08-12 19:01:49.850543+00	2019-01-09	-4248	1	2	operacion	compra pos cta/cte	135	6	0
61376	00917335943	00917335943	2019-08-12 19:01:49.850543+00	2019-01-09	-575	1	2	operacion	compra pos cta/cte	135	6	0
61377	00948890048	00948890048	2019-08-12 19:01:49.850543+00	2019-01-09	-2450	1	2	operacion	compra pos cta/cte soluciones catering	135	6	0
61378	00972790047	00972790047	2019-08-12 19:01:49.850543+00	2019-01-09	-642	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0
61379	00920331382	00920331382	2019-08-12 19:01:49.850543+00	2019-01-09	-450	1	2	operacion	compra pos cta/cte	135	6	0
61380	00978890027	00978890027	2019-08-12 19:01:49.850543+00	2019-01-09	-8991	1	2	operacion	compra pos cta/cte maggies	135	6	0
61381	00188610398	00188610398	2019-08-12 19:01:49.850543+00	2019-01-10	-478.600006	1	2	operacion	movistar cargo c/cta.	135	6	0
61382	01012678693	01012678693	2019-08-12 19:01:49.850543+00	2019-01-10	-525	1	2	operacion	compra pos cta/cte	135	6	0
61383	01072050030	01072050030	2019-08-12 19:01:49.850543+00	2019-01-10	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	135	6	0
61384	01078890119	01078890119	2019-08-12 19:01:49.850543+00	2019-01-10	-642	1	2	operacion	compra pos cta/cte maggies	135	6	0
61385	01119266959	01119266959	2019-08-12 19:01:49.850543+00	2019-01-11	-22000	1	2	operacion	banesco pago movil	135	6	0
61386	01119266959	01119266959	2019-08-12 19:01:49.850543+00	2019-01-11	-66	1	2	operacion	banesco pago movil	135	6	0
61387	02118008007	02118008007	2019-08-12 19:01:49.850543+00	2019-01-11	24500	1	1	operacion	trans.ctas	135	6	0
61388	01172790007	01172790007	2019-08-12 19:01:49.850543+00	2019-01-11	-280	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0
61389	01172790038	01172790038	2019-08-12 19:01:49.850543+00	2019-01-11	-724	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0
61390	01120335023	01120335023	2019-08-12 19:01:49.850543+00	2019-01-11	-1150	1	2	operacion	compra pos cta/cte	135	6	0
61391	84705545687	84705545687	2019-08-12 19:01:49.850543+00	2019-01-14	2000	1	1	operacion	banesco pago movil	135	6	0
61392	01419586556	01419586556	2019-08-12 19:01:49.850543+00	2019-01-14	-25000	1	2	operacion	banesco pago movil	135	6	0
61393	01419586556	01419586556	2019-08-12 19:01:49.850543+00	2019-01-14	-75	1	2	operacion	banesco pago movil	135	6	0
61394	01419586617	01419586617	2019-08-12 19:01:49.850543+00	2019-01-14	-4500	1	2	operacion	banesco pago movil	135	6	0
61395	01419586617	01419586617	2019-08-12 19:01:49.850543+00	2019-01-14	-13.5	1	2	operacion	banesco pago movil	135	6	0
61396	01419586711	01419586711	2019-08-12 19:01:49.850543+00	2019-01-14	-500	1	2	operacion	banesco pago movil	135	6	0
61397	01419586711	01419586711	2019-08-12 19:01:49.850543+00	2019-01-14	-1.5	1	2	operacion	banesco pago movil	135	6	0
61398	01219410111	01219410111	2019-08-12 19:01:49.850543+00	2019-01-14	-2.42000008	1	2	operacion	com. banesco pago movil	135	6	0
61399	01219410154	01219410154	2019-08-12 19:01:49.850543+00	2019-01-14	-550	1	2	operacion	banesco pago movil	135	6	0
61400	01219410154	01219410154	2019-08-12 19:01:49.850543+00	2019-01-14	-1.64999998	1	2	operacion	banesco pago movil	135	6	0
61401	02123164465	02123164465	2019-08-12 19:01:49.850543+00	2019-01-14	230000	1	1	operacion	trans.ctas	135	6	0
61402	02123225085	02123225085	2019-08-12 19:01:49.850543+00	2019-01-14	-7759.35986	1	2	operacion	trans.ctas	135	6	0
61403	01214070130	01214070130	2019-08-12 19:01:49.850543+00	2019-01-14	-1100	1	2	operacion	compra pos cta/cte	135	6	0
61404	40001208628	40001208628	2019-08-12 19:01:49.850543+00	2019-01-14	-1000	1	2	operacion	compra pos cta/cte	135	6	0
61405	01219174026	01219174026	2019-08-12 19:01:49.850543+00	2019-01-14	-1700	1	2	operacion	compra pos cta/cte	135	6	0
61406	01478890042	01478890042	2019-08-12 19:01:49.850543+00	2019-01-14	-784	1	2	operacion	compra pos cta/cte maggies	135	6	0
61407	01405460099	01405460099	2019-08-12 19:01:49.850543+00	2019-01-14	-3970	1	2	operacion	compra pos cta/cte prolicor pampatar	135	6	0
61408	01405460100	01405460100	2019-08-12 19:01:49.850543+00	2019-01-14	-970	1	2	operacion	compra pos cta/cte prolicor pampatar	135	6	0
61409	02952623593	02952623593	2019-08-12 19:01:49.850543+00	2019-01-15	-14.29	1	2	operacion	pago cantv	135	6	0
61410	02952627091	02952627091	2019-08-12 19:01:49.850543+00	2019-01-15	-14.2200003	1	2	operacion	pago cantv	135	6	0
61411	01519636220	01519636220	2019-08-12 19:01:49.850543+00	2019-01-15	-5000	1	2	operacion	banesco pago movil	135	6	0
61412	01519636220	01519636220	2019-08-12 19:01:49.850543+00	2019-01-15	-15	1	2	operacion	banesco pago movil	135	6	0
61413	01519619854	01519619854	2019-08-12 19:01:49.850543+00	2019-01-15	-20000	1	2	operacion	banesco pago movil	135	6	0
61414	01519619854	01519619854	2019-08-12 19:01:49.850543+00	2019-01-15	-60	1	2	operacion	banesco pago movil	135	6	0
61415	01519625026	01519625026	2019-08-12 19:01:49.850543+00	2019-01-15	-5000	1	2	operacion	banesco pago movil	135	6	0
61416	01519625026	01519625026	2019-08-12 19:01:49.850543+00	2019-01-15	-15	1	2	operacion	banesco pago movil	135	6	0
61417	40001433624	40001433624	2019-08-12 19:01:49.850543+00	2019-01-15	-45000	1	2	operacion	compra pos cta/cte	135	6	0
61418	01557280005	01557280005	2019-08-12 19:01:49.850543+00	2019-01-15	-2375	1	2	operacion	compra pos cta/cte pan de paris	135	6	0
61419	10744921641	10744921641	2019-08-12 19:01:49.850543+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	135	6	0
61420	10744921641	10744921641	2019-08-12 19:01:49.850543+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	135	6	0
61421	10744658893	10744658893	2019-08-12 19:01:49.850543+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	135	6	0
61422	10744658893	10744658893	2019-08-12 19:01:49.850543+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	135	6	0
61423	10744675788	10744675788	2019-08-12 19:01:49.850543+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	135	6	0
61424	10744675788	10744675788	2019-08-12 19:01:49.850543+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	135	6	0
61425	23451592929	23451592929	2019-08-12 19:01:49.850543+00	2019-01-16	-35000	1	2	operacion	trf transfer/otros bancos     0115	135	6	0
61426	23451592929	23451592929	2019-08-12 19:01:49.850543+00	2019-01-16	-3.5	1	2	operacion	comision trf otros bcos	135	6	0
61427	23451592929	23451592929	2019-08-12 19:01:49.850543+00	2019-01-16	-100	1	2	operacion	cce/recargo tx alto valor	135	6	0
61428	01628260004	01628260004	2019-08-12 19:01:49.850543+00	2019-01-16	-600	1	2	operacion	compra pos cta/cte pasteleria charlies	135	6	0
61429	01612603817	01612603817	2019-08-12 19:01:49.850543+00	2019-01-16	-1150	1	2	operacion	compra pos cta/cte	135	6	0
61430	01624530118	01624530118	2019-08-12 19:01:49.850543+00	2019-01-16	-6935	1	2	operacion	compra pos cta/cte fressier	135	6	0
61431	01621830999	01621830999	2019-08-12 19:01:49.850543+00	2019-01-16	-2872.95996	1	2	operacion	compra pos cta/cte	135	6	0
61432	10751757933	10751757933	2019-08-12 19:01:49.850543+00	2019-01-17	-10000	1	2	operacion	trf transfer/otros bancos     0174	135	6	0
61433	10751757933	10751757933	2019-08-12 19:01:49.850543+00	2019-01-17	-1	1	2	operacion	comision trf otros bcos	135	6	0
61434	84705985428	84705985428	2019-08-12 19:01:49.850543+00	2019-01-17	15000	1	1	operacion	banesco pago movil	135	6	0
61435	01719875599	01719875599	2019-08-12 19:01:49.850543+00	2019-01-17	-250	1	2	operacion	banesco pago movil	135	6	0
61436	01719875599	01719875599	2019-08-12 19:01:49.850543+00	2019-01-17	-0.75	1	2	operacion	banesco pago movil	135	6	0
61437	39927655929	39927655929	2019-08-12 19:01:49.850543+00	2019-01-17	-33650	1	2	operacion	trans.ctas	135	6	0
61438	01712260004	01712260004	2019-08-12 19:01:49.850543+00	2019-01-17	-28500	1	2	operacion	compra pos cta/cte solovision	135	6	0
61439	84705116488	84705116488	2019-08-12 19:01:49.850543+00	2019-01-18	15000	1	1	operacion	banesco pago movil	135	6	0
61440	02137045016	02137045016	2019-08-12 19:01:49.850543+00	2019-01-21	55000	1	1	operacion	trans.ctas	135	6	0
61441	02120458568	02120458568	2019-08-12 19:01:49.850543+00	2019-01-21	-1900	1	2	operacion	compra pos cta/cte	135	6	0
61442	21206669929	21206669929	2019-08-12 19:01:49.850543+00	2019-01-22	-30000	1	2	operacion	trf transfer/otros bancos     0115	135	6	0
61443	21206669929	21206669929	2019-08-12 19:01:49.850543+00	2019-01-22	-3	1	2	operacion	comision trf otros bcos	135	6	0
61444	21206669929	21206669929	2019-08-12 19:01:49.850543+00	2019-01-22	-100	1	2	operacion	cce/recargo tx alto valor	135	6	0
61445	02220292636	02220292636	2019-08-12 19:01:49.850543+00	2019-01-22	-350	1	2	operacion	banesco pago movil	135	6	0
61446	02220292636	02220292636	2019-08-12 19:01:49.850543+00	2019-01-22	-1.04999995	1	2	operacion	banesco pago movil	135	6	0
61447	02320437544	02320437544	2019-08-12 19:01:49.850543+00	2019-01-23	-600	1	2	operacion	banesco pago movil	135	6	0
61448	02320422903	02320422903	2019-08-12 19:01:49.850543+00	2019-01-23	-500	1	2	operacion	banesco pago movil	135	6	0
61449	02372050015	02372050015	2019-08-12 19:01:49.850543+00	2019-01-23	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	135	6	0
61450	00000115774	00000115774	2019-08-12 19:01:49.850543+00	2019-01-25	100000	1	1	operacion	trf desde otro bco  00000000000000761564 0105	135	6	0
61451	02820937077	02820937077	2019-08-12 19:01:49.850543+00	2019-01-28	-30000	1	2	operacion	banesco pago movil	135	6	0
61452	02820937077	02820937077	2019-08-12 19:01:49.850543+00	2019-01-28	-90	1	2	operacion	banesco pago movil	135	6	0
61453	02672790049	02672790049	2019-08-12 19:01:49.850543+00	2019-01-28	-3861	1	2	operacion	compra pos cta/cte hogar plaza	135	6	0
61454	02814597731	02814597731	2019-08-12 19:01:49.850543+00	2019-01-28	-500	1	2	operacion	compra pos cta/cte	135	6	0
61455	02921057358	02921057358	2019-08-12 19:01:49.850543+00	2019-01-29	-30000	1	2	operacion	banesco pago movil	135	6	0
61456	02921057358	02921057358	2019-08-12 19:01:49.850543+00	2019-01-29	-90	1	2	operacion	banesco pago movil	135	6	0
61457	02151475233	02151475233	2019-08-12 19:01:49.850543+00	2019-01-29	-50911.3281	1	2	operacion	trans.ctas	135	6	0
61458	02912882560	02912882560	2019-08-12 19:01:49.850543+00	2019-01-29	-500	1	2	operacion	compra pos cta/cte	135	6	0
61459	02972050051	02972050051	2019-08-12 19:01:49.850543+00	2019-01-29	-3200	1	2	operacion	compra pos cta/cte est servicios los rob	135	6	0
61460	84705341070	84705341070	2019-08-12 19:01:49.850543+00	2019-01-30	15000	1	1	operacion	banesco pago movil	135	6	0
61461	03021297865	03021297865	2019-08-12 19:01:49.850543+00	2019-01-30	-500	1	2	operacion	banesco pago movil	135	6	0
61462	03021297865	03021297865	2019-08-12 19:01:49.850543+00	2019-01-30	-1.5	1	2	operacion	banesco pago movil	135	6	0
61463	03021283394	03021283394	2019-08-12 19:01:49.850543+00	2019-01-30	-3000	1	2	operacion	banesco pago movil	135	6	0
61464	02153741862	02153741862	2019-08-12 19:01:49.850543+00	2019-01-30	-30000	1	2	operacion	trans.ctas	135	6	0
61465	03121389130	03121389130	2019-08-12 19:01:49.850543+00	2019-01-31	-30000	1	2	operacion	banesco pago movil	135	6	0
61466	03121389130	03121389130	2019-08-12 19:01:49.850543+00	2019-01-31	-90	1	2	operacion	banesco pago movil	135	6	0
61467	02156183145	02156183145	2019-08-12 19:01:49.850543+00	2019-01-31	300000	1	1	operacion	trans.ctas	135	6	0
61468	02157086977	02157086977	2019-08-12 19:01:49.850543+00	2019-01-31	-40000	1	2	operacion	trans.ctas	135	6	0
61469	00000000000	00000000000	2019-08-12 19:01:49.850543+00	2019-01-31	-0.170000002	1	2	operacion	intereses por sobregiro	135	6	0
61470	00000000000	00000000000	2019-08-12 19:01:49.850543+00	2019-01-31	-2.42000008	1	2	operacion	com.serv.mtto cta	135	6	0
61471	00000000000	00000000000	2019-08-12 19:01:49.850543+00	2019-01-31	-4.84000015	1	2	operacion	emision de estado de cuenta	135	6	0
61472	00000000000	00000000000	2019-08-12 19:01:49.850543+00	2019-01-31	0.50999999	1	1	operacion	intereses	135	6	0
61473	03119277959	03119277959	2019-08-12 19:01:49.850543+00	2019-01-31	-10695	1	2	operacion	compra pos cta/cte	135	6	0
61474	03119985260	03119985260	2019-08-12 19:01:49.850543+00	2019-01-31	-3000	1	2	operacion	compra pos cta/cte	135	6	0
61475	00000000403	00000000403	2019-08-12 19:01:49.850543+00	2019-01-31	-3760	1	2	operacion	compra pos cta/cte	135	6	0
61476	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-02	0.00999999978	1	1		abono de intereses	136	6	0
61477	000075002178541	000075002178541	2019-08-12 19:35:50.845182+00	2019-01-02	-4500	1	2		consumo tarjeta de pago abra 24	136	6	0
61478	000073700518026	000073700518026	2019-08-12 19:35:50.845182+00	2019-01-02	-626.059998	1	2		pago master card via internet	136	6	0
61479	000018700359339	000018700359339	2019-08-12 19:35:50.845182+00	2019-01-02	-900	1	2		pago visa via internet	136	6	0
61480	000098200873077	000098200873077	2019-08-12 19:35:50.845182+00	2019-01-02	-2390	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61481	000025549770625	000025549770625	2019-08-12 19:35:50.845182+00	2019-01-02	-1425.70996	1	2		pago a terceros via internet	136	6	0
61482	000025546702066	000025546702066	2019-08-12 19:35:50.845182+00	2019-01-02	-1390.28003	1	2		pago a terceros via internet	136	6	0
61483	000098200149240	000098200149240	2019-08-12 19:35:50.845182+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61484	000098200601647	000098200601647	2019-08-12 19:35:50.845182+00	2019-01-02	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61485	000025574276442	000025574276442	2019-08-12 19:35:50.845182+00	2019-01-02	-2997.67993	1	2		pago a terceros via internet	136	6	0
61486	000023900441230	000023900441230	2019-08-12 19:35:50.845182+00	2019-01-02	-100	1	2		recargo comision bcv res 10	136	6	0
61487	000052500441230	000052500441230	2019-08-12 19:35:50.845182+00	2019-01-02	-1.14999998	1	2		comision por recepcion servicios especiales	136	6	0
61488	000052300441230	000052300441230	2019-08-12 19:35:50.845182+00	2019-01-02	-11500	1	2		orden de pago segun nota	136	6	0
61489	000084405594977	000084405594977	2019-08-12 19:35:50.845182+00	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0
61490	000084705594977	000084705594977	2019-08-12 19:35:50.845182+00	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0
61492	000084405570987	000084405570987	2019-08-12 19:35:50.845182+00	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0
61493	000084705570987	000084705570987	2019-08-12 19:35:50.845182+00	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0
61494	000098200848561	000098200848561	2019-08-12 19:35:50.845182+00	2019-01-02	-200	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61495	000098200847391	000098200847391	2019-08-12 19:35:50.845182+00	2019-01-02	-1350	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61496	000098200894339	000098200894339	2019-08-12 19:35:50.845182+00	2019-01-02	-2975	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61497	000098200620595	000098200620595	2019-08-12 19:35:50.845182+00	2019-01-02	-46398	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61498	000098200120273	000098200120273	2019-08-12 19:35:50.845182+00	2019-01-02	-2327.87988	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61499	000098200685057	000098200685057	2019-08-12 19:35:50.845182+00	2019-01-02	-850	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61500	000075001165201	000075001165201	2019-08-12 19:35:50.845182+00	2019-01-02	-11160	1	2		consumo tarjeta de pago abra 24	136	6	0
61501	000075001092787	000075001092787	2019-08-12 19:35:50.845182+00	2019-01-02	-18699	1	2		consumo tarjeta de pago abra 24	136	6	0
61502	000098200859256	000098200859256	2019-08-12 19:35:50.845182+00	2019-01-02	-13370	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61503	000098200002200	000098200002200	2019-08-12 19:35:50.845182+00	2019-01-02	-3551.8501	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61504	000084405496441	000084405496441	2019-08-12 19:35:50.845182+00	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0
61505	000084705496441	000084705496441	2019-08-12 19:35:50.845182+00	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0
61506	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-02	0.0900000036	1	1		abono de intereses	136	6	0
61507	000084405433991	000084405433991	2019-08-12 19:35:50.845182+00	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0
61508	000084705433991	000084705433991	2019-08-12 19:35:50.845182+00	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0
61509	000098200332818	000098200332818	2019-08-12 19:35:50.845182+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61510	000098200657891	000098200657891	2019-08-12 19:35:50.845182+00	2019-01-02	-966.299988	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61511	000098200830267	000098200830267	2019-08-12 19:35:50.845182+00	2019-01-02	-1462	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61512	000025596883766	000025596883766	2019-08-12 19:35:50.845182+00	2019-01-02	-4800	1	2		pago a terceros via internet	136	6	0
61513	000098200086242	000098200086242	2019-08-12 19:35:50.845182+00	2019-01-02	-1201	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61514	000098200901176	000098200901176	2019-08-12 19:35:50.845182+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61515	000098200984636	000098200984636	2019-08-12 19:35:50.845182+00	2019-01-02	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61516	000084405328536	000084405328536	2019-08-12 19:35:50.845182+00	2019-01-02	-6	1	2		comision pago movil interbancario	136	6	0
61517	000084705328536	000084705328536	2019-08-12 19:35:50.845182+00	2019-01-02	-2000	1	2		pago movil interbancario	136	6	0
61518	000098200678115	000098200678115	2019-08-12 19:35:50.845182+00	2019-01-02	-8876.90039	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61519	000098200545369	000098200545369	2019-08-12 19:35:50.845182+00	2019-01-03	-960	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61520	000098200301451	000098200301451	2019-08-12 19:35:50.845182+00	2019-01-03	-259	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61521	000084405649402	000084405649402	2019-08-12 19:35:50.845182+00	2019-01-03	-6	1	2		comision pago movil interbancario	136	6	0
61522	000084705649402	000084705649402	2019-08-12 19:35:50.845182+00	2019-01-03	-2000	1	2		pago movil interbancario	136	6	0
61523	000075001957984	000075001957984	2019-08-12 19:35:50.845182+00	2019-01-03	-612.150024	1	2		consumo tarjeta de pago abra 24	136	6	0
61524	000098200598857	000098200598857	2019-08-12 19:35:50.845182+00	2019-01-03	-400	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61525	000098200251242	000098200251242	2019-08-12 19:35:50.845182+00	2019-01-04	-3510	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61526	000084706943527	000084706943527	2019-08-12 19:35:50.845182+00	2019-01-07	12000	1	1		pago movil interbancario	136	6	0
61527	000084706942576	000084706942576	2019-08-12 19:35:50.845182+00	2019-01-07	4800	1	1		pago movil interbancario	136	6	0
61528	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-07	0.0199999996	1	1		abono de intereses	136	6	0
61529	000062000074590	000062000074590	2019-08-12 19:35:50.845182+00	2019-01-07	-2000	1	2		transferencia de fondos via internet	136	6	0
61530	000084706804526	000084706804526	2019-08-12 19:35:50.845182+00	2019-01-07	15000	1	1		pago movil interbancario	136	6	0
61531	000025595008088	000025595008088	2019-08-12 19:35:50.845182+00	2019-01-07	-19000	1	2		pago a terceros via internet	136	6	0
61532	000084706962833	000084706962833	2019-08-12 19:35:50.845182+00	2019-01-07	20000	1	1		pago movil interbancario	136	6	0
61533	000098200010073	000098200010073	2019-08-12 19:35:50.845182+00	2019-01-07	-1500	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61534	000098200651844	000098200651844	2019-08-12 19:35:50.845182+00	2019-01-07	-487	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61535	000023900974328	000023900974328	2019-08-12 19:35:50.845182+00	2019-01-07	-100	1	2		recargo comision bcv res 10	136	6	0
61536	000052500974328	000052500974328	2019-08-12 19:35:50.845182+00	2019-01-07	-1.5	1	2		comision por recepcion servicios especiales	136	6	0
61537	000052300974328	000052300974328	2019-08-12 19:35:50.845182+00	2019-01-07	-15000	1	2		orden de pago segun nota	136	6	0
61538	000084405944335	000084405944335	2019-08-12 19:35:50.845182+00	2019-01-07	-45	1	2		comision pago movil interbancario	136	6	0
61539	000084705944335	000084705944335	2019-08-12 19:35:50.845182+00	2019-01-07	-15000	1	2		pago movil interbancario	136	6	0
61540	000084706454174	000084706454174	2019-08-12 19:35:50.845182+00	2019-01-11	22000	1	1		pago movil interbancario	136	6	0
61541	000084405472720	000084405472720	2019-08-12 19:35:50.845182+00	2019-01-11	-0.899999976	1	2		comision pago movil interbancario	136	6	0
61542	000084705472720	000084705472720	2019-08-12 19:35:50.845182+00	2019-01-11	-300	1	2		pago movil interbancario	136	6	0
61543	000098200463233	000098200463233	2019-08-12 19:35:50.845182+00	2019-01-11	-3380	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61544	000098200916217	000098200916217	2019-08-12 19:35:50.845182+00	2019-01-11	-1344	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61545	000025589322876	000025589322876	2019-08-12 19:35:50.845182+00	2019-01-11	-22000	1	2		pago a terceros via internet	136	6	0
61546	000098200508017	000098200508017	2019-08-12 19:35:50.845182+00	2019-01-14	-784	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61547	000018700359339	000018700359339	2019-08-12 19:35:50.845182+00	2019-01-14	-82.25	1	2		pago visa via internet	136	6	0
61548	000073700518026	000073700518026	2019-08-12 19:35:50.845182+00	2019-01-14	-890	1	2		pago master card via internet	136	6	0
61549	000084706713755	000084706713755	2019-08-12 19:35:50.845182+00	2019-01-14	4500	1	1		pago movil interbancario	136	6	0
61550	000084405694419	000084405694419	2019-08-12 19:35:50.845182+00	2019-01-14	-1.76999998	1	2		comision pago movil interbancario	136	6	0
61551	000084705694419	000084705694419	2019-08-12 19:35:50.845182+00	2019-01-14	-590	1	2		pago movil interbancario	136	6	0
61552	000084405658457	000084405658457	2019-08-12 19:35:50.845182+00	2019-01-14	-6	1	2		comision pago movil interbancario	136	6	0
61553	000084705658457	000084705658457	2019-08-12 19:35:50.845182+00	2019-01-14	-2000	1	2		pago movil interbancario	136	6	0
61554	000098200381761	000098200381761	2019-08-12 19:35:50.845182+00	2019-01-14	-1448	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61555	000025556666080	000025556666080	2019-08-12 19:35:50.845182+00	2019-01-14	4000	1	1		pago a terceros via internet	136	6	0
61556	000084405570168	000084405570168	2019-08-12 19:35:50.845182+00	2019-01-14	-10.5	1	2		comision pago movil interbancario	136	6	0
61557	000084705570168	000084705570168	2019-08-12 19:35:50.845182+00	2019-01-14	-3500	1	2		pago movil interbancario	136	6	0
61558	000084706765972	000084706765972	2019-08-12 19:35:50.845182+00	2019-01-15	5000	1	1		pago movil interbancario	136	6	0
61559	000025527730649	000025527730649	2019-08-12 19:35:50.845182+00	2019-01-15	-4500	1	2		pago a terceros via internet	136	6	0
61560	000026902462498	000026902462498	2019-08-12 19:35:50.845182+00	2019-01-15	-1303.17004	1	2		pago luz electrica via internet	136	6	0
61561	000062000030333	000062000030333	2019-08-12 19:35:50.845182+00	2019-01-15	-2000	1	2		transferencia de fondos via internet	136	6	0
61562	000052500497289	000052500497289	2019-08-12 19:35:50.845182+00	2019-01-16	-0.100000001	1	2		comision por recepcion servicios especiales	136	6	0
61563	000052300497289	000052300497289	2019-08-12 19:35:50.845182+00	2019-01-16	-1000	1	2		orden de pago segun nota	136	6	0
61564	000023900491979	000023900491979	2019-08-12 19:35:50.845182+00	2019-01-16	-100	1	2		recargo comision bcv res 10	136	6	0
61565	000052500491979	000052500491979	2019-08-12 19:35:50.845182+00	2019-01-16	-2.0999999	1	2		comision por recepcion servicios especiales	136	6	0
61566	000052300491979	000052300491979	2019-08-12 19:35:50.845182+00	2019-01-16	-21078.4395	1	2		orden de pago segun nota	136	6	0
61567	000023900491977	000023900491977	2019-08-12 19:35:50.845182+00	2019-01-16	-100	1	2		recargo comision bcv res 10	136	6	0
61568	000052500491977	000052500491977	2019-08-12 19:35:50.845182+00	2019-01-16	-3.08999991	1	2		comision por recepcion servicios especiales	136	6	0
61569	000052300491977	000052300491977	2019-08-12 19:35:50.845182+00	2019-01-16	-30960.5703	1	2		orden de pago segun nota	136	6	0
61570	000084405921567	000084405921567	2019-08-12 19:35:50.845182+00	2019-01-16	-45	1	2		comision pago movil interbancario	136	6	0
61571	000084705921567	000084705921567	2019-08-12 19:35:50.845182+00	2019-01-16	-15000	1	2		pago movil interbancario	136	6	0
61572	000023900488948	000023900488948	2019-08-12 19:35:50.845182+00	2019-01-16	-100	1	2		recargo comision bcv res 10	136	6	0
61573	000052500488948	000052500488948	2019-08-12 19:35:50.845182+00	2019-01-16	-7	1	2		comision por recepcion servicios especiales	136	6	0
61574	000052300488948	000052300488948	2019-08-12 19:35:50.845182+00	2019-01-16	-70000	1	2		orden de pago segun nota	136	6	0
61575	000025572361444	000025572361444	2019-08-12 19:35:50.845182+00	2019-01-16	-98000	1	2		pago a terceros via internet	136	6	0
61576	000025572359437	000025572359437	2019-08-12 19:35:50.845182+00	2019-01-16	-98000	1	2		pago a terceros via internet	136	6	0
61577	000047900042282	000047900042282	2019-08-12 19:35:50.845182+00	2019-01-16	600000	1	1		pago a proveedores en linea	136	6	0
61578	000052537177489	000052537177489	2019-08-12 19:35:50.845182+00	2019-01-16	-12.0799999	1	2		comision por recepcion servicios especiales	136	6	0
61579	000034437177489	000034437177489	2019-08-12 19:35:50.845182+00	2019-01-16	-509	1	2		pago tarjetas de credito otros bancos	136	6	0
61580	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-16	0.0700000003	1	1		abono de intereses	136	6	0
61581	000098200760375	000098200760375	2019-08-12 19:35:50.845182+00	2019-01-16	-1890	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61582	000098200432333	000098200432333	2019-08-12 19:35:50.845182+00	2019-01-16	-23800	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61583	000098200024991	000098200024991	2019-08-12 19:35:50.845182+00	2019-01-17	-80000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61584	000098200099525	000098200099525	2019-08-12 19:35:50.845182+00	2019-01-17	-1515	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61585	000084405985428	000084405985428	2019-08-12 19:35:50.845182+00	2019-01-17	-45	1	2		comision pago movil interbancario	136	6	0
61586	000084705985428	000084705985428	2019-08-12 19:35:50.845182+00	2019-01-17	-15000	1	2		pago movil interbancario	136	6	0
61587	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-17	0.0299999993	1	1		abono de intereses	136	6	0
61588	000098200634905	000098200634905	2019-08-12 19:35:50.845182+00	2019-01-17	-978	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61589	000098200618256	000098200618256	2019-08-12 19:35:50.845182+00	2019-01-17	-17245	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61590	000098200390911	000098200390911	2019-08-12 19:35:50.845182+00	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61591	000084405116488	000084405116488	2019-08-12 19:35:50.845182+00	2019-01-18	-45	1	2		comision pago movil interbancario	136	6	0
61592	000084705116488	000084705116488	2019-08-12 19:35:50.845182+00	2019-01-18	-15000	1	2		pago movil interbancario	136	6	0
61593	000098200016131	000098200016131	2019-08-12 19:35:50.845182+00	2019-01-18	-3275	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61594	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-18	0.0299999993	1	1		abono de intereses	136	6	0
61595	000098200676766	000098200676766	2019-08-12 19:35:50.845182+00	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61596	000098200313473	000098200313473	2019-08-12 19:35:50.845182+00	2019-01-18	-2450	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61597	000084405319580	000084405319580	2019-08-12 19:35:50.845182+00	2019-01-21	-18	1	2		comision pago movil interbancario	136	6	0
61598	000084705319580	000084705319580	2019-08-12 19:35:50.845182+00	2019-01-21	-6000	1	2		pago movil interbancario	136	6	0
61599	000098200097701	000098200097701	2019-08-12 19:35:50.845182+00	2019-01-21	-1100	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61600	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-21	0.0299999993	1	1		abono de intereses	136	6	0
61601	000075001475584	000075001475584	2019-08-12 19:35:50.845182+00	2019-01-21	-6600	1	2		consumo tarjeta de pago abra 24	136	6	0
61602	000098200000643	000098200000643	2019-08-12 19:35:50.845182+00	2019-01-21	-9950	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61603	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-21	0.00999999978	1	1		abono de intereses	136	6	0
61604	000098200033811	000098200033811	2019-08-12 19:35:50.845182+00	2019-01-21	-1800	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61605	000098200020903	000098200020903	2019-08-12 19:35:50.845182+00	2019-01-21	-3000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61606	000098200002139	000098200002139	2019-08-12 19:35:50.845182+00	2019-01-21	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61607	000098200364705	000098200364705	2019-08-12 19:35:50.845182+00	2019-01-21	-34049	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61608	000075002458359	000075002458359	2019-08-12 19:35:50.845182+00	2019-01-21	-3550	1	2		consumo tarjeta de pago abra 24	136	6	0
61609	000098200763075	000098200763075	2019-08-12 19:35:50.845182+00	2019-01-21	-2429.61011	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61610	000098200584507	000098200584507	2019-08-12 19:35:50.845182+00	2019-01-21	-3980	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61611	000084405321668	000084405321668	2019-08-12 19:35:50.845182+00	2019-01-21	-27	1	2		comision pago movil interbancario	136	6	0
61612	000084705321668	000084705321668	2019-08-12 19:35:50.845182+00	2019-01-21	-9000	1	2		pago movil interbancario	136	6	0
61613	000098200621417	000098200621417	2019-08-12 19:35:50.845182+00	2019-01-22	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61614	000098200332362	000098200332362	2019-08-12 19:35:50.845182+00	2019-01-22	-1646	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61615	000098200521548	000098200521548	2019-08-12 19:35:50.845182+00	2019-01-22	-2215.52002	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61616	000047900096455	000047900096455	2019-08-12 19:35:50.845182+00	2019-01-24	250000	1	1		pago a proveedores en linea	136	6	0
61617	000098200406895	000098200406895	2019-08-12 19:35:50.845182+00	2019-01-24	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61618	000098200003454	000098200003454	2019-08-12 19:35:50.845182+00	2019-01-24	-4400	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61619	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-24	0.0399999991	1	1		abono de intereses	136	6	0
61620	000023900761564	000023900761564	2019-08-12 19:35:50.845182+00	2019-01-24	-100	1	2		recargo comision bcv res 10	136	6	0
61621	000052500761564	000052500761564	2019-08-12 19:35:50.845182+00	2019-01-24	-10	1	2		comision por recepcion servicios especiales	136	6	0
61622	000052300761564	000052300761564	2019-08-12 19:35:50.845182+00	2019-01-24	-100000	1	2		orden de pago segun nota	136	6	0
61623	000084403743636	000084403743636	2019-08-12 19:35:50.845182+00	2019-01-24	-45	1	2		comision pago movil interbancario	136	6	0
61624	000084703743636	000084703743636	2019-08-12 19:35:50.845182+00	2019-01-24	-15000	1	2		pago movil interbancario	136	6	0
61625	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-25	0.159999996	1	1		abono de intereses	136	6	0
61626	000047900030886	000047900030886	2019-08-12 19:35:50.845182+00	2019-01-25	513000	1	1		pago a proveedores en linea	136	6	0
61627	000098200500822	000098200500822	2019-08-12 19:35:50.845182+00	2019-01-25	-1650	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61628	000098200019916	000098200019916	2019-08-12 19:35:50.845182+00	2019-01-25	-17610	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61629	000098200700070	000098200700070	2019-08-12 19:35:50.845182+00	2019-01-25	-2650	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61630	000084405829027	000084405829027	2019-08-12 19:35:50.845182+00	2019-01-25	-30	1	2		comision pago movil interbancario	136	6	0
61631	000084705829027	000084705829027	2019-08-12 19:35:50.845182+00	2019-01-25	-10000	1	2		pago movil interbancario	136	6	0
61632	000052500907082	000052500907082	2019-08-12 19:35:50.845182+00	2019-01-25	-0.0399999991	1	2		comision por recepcion servicios especiales	136	6	0
61633	000052300907082	000052300907082	2019-08-12 19:35:50.845182+00	2019-01-25	-400	1	2		orden de pago segun nota	136	6	0
61634	000052500907081	000052500907081	2019-08-12 19:35:50.845182+00	2019-01-25	-0.0399999991	1	2		comision por recepcion servicios especiales	136	6	0
61635	000052300907081	000052300907081	2019-08-12 19:35:50.845182+00	2019-01-25	-400	1	2		orden de pago segun nota	136	6	0
61636	000098200399789	000098200399789	2019-08-12 19:35:50.845182+00	2019-01-25	-2980.23999	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61637	000098200000381	000098200000381	2019-08-12 19:35:50.845182+00	2019-01-25	-49858.6992	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61638	000084405777779	000084405777779	2019-08-12 19:35:50.845182+00	2019-01-25	-2.0999999	1	2		comision pago movil interbancario	136	6	0
61639	000084705777779	000084705777779	2019-08-12 19:35:50.845182+00	2019-01-25	-700	1	2		pago movil interbancario	136	6	0
61640	000098200139921	000098200139921	2019-08-12 19:35:50.845182+00	2019-01-28	-2000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61641	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-28	0.140000001	1	1		abono de intereses	136	6	0
61642	000098200689550	000098200689550	2019-08-12 19:35:50.845182+00	2019-01-28	-12600	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61643	000098200817491	000098200817491	2019-08-12 19:35:50.845182+00	2019-01-28	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61644	000098200817361	000098200817361	2019-08-12 19:35:50.845182+00	2019-01-28	-7200	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61645	000023900007290	000023900007290	2019-08-12 19:35:50.845182+00	2019-01-28	-100	1	2		recargo comision bcv res 10	136	6	0
61646	000052500007290	000052500007290	2019-08-12 19:35:50.845182+00	2019-01-28	-30	1	2		comision por recepcion servicios especiales	136	6	0
61647	000052300007290	000052300007290	2019-08-12 19:35:50.845182+00	2019-01-28	-300000	1	2		orden de pago segun nota	136	6	0
61648	000084405930757	000084405930757	2019-08-12 19:35:50.845182+00	2019-01-28	-24	1	2		comision pago movil interbancario	136	6	0
61649	000084705930757	000084705930757	2019-08-12 19:35:50.845182+00	2019-01-28	-8000	1	2		pago movil interbancario	136	6	0
61650	000098200932648	000098200932648	2019-08-12 19:35:50.845182+00	2019-01-28	-3690	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61651	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-28	0.0199999996	1	1		abono de intereses	136	6	0
61652	000098200000712	000098200000712	2019-08-12 19:35:50.845182+00	2019-01-28	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61653	000023900160932	000023900160932	2019-08-12 19:35:50.845182+00	2019-01-28	-100	1	2		recargo comision bcv res 10	136	6	0
61654	000052500160932	000052500160932	2019-08-12 19:35:50.845182+00	2019-01-28	-17.5	1	2		comision por recepcion servicios especiales	136	6	0
61655	000052300160932	000052300160932	2019-08-12 19:35:50.845182+00	2019-01-28	-175000	1	2		orden de pago segun nota	136	6	0
61656	000098200000778	000098200000778	2019-08-12 19:35:50.845182+00	2019-01-29	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61657	000084405227299	000084405227299	2019-08-12 19:35:50.845182+00	2019-01-29	-1.20000005	1	2		comision pago movil interbancario	136	6	0
61658	000084705227299	000084705227299	2019-08-12 19:35:50.845182+00	2019-01-29	-400	1	2		pago movil interbancario	136	6	0
61659	000084405221442	000084405221442	2019-08-12 19:35:50.845182+00	2019-01-29	-15	1	2		comision pago movil interbancario	136	6	0
61660	000084705221442	000084705221442	2019-08-12 19:35:50.845182+00	2019-01-29	-5000	1	2		pago movil interbancario	136	6	0
61661	000098200784898	000098200784898	2019-08-12 19:35:50.845182+00	2019-01-29	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61662	000098200867941	000098200867941	2019-08-12 19:35:50.845182+00	2019-01-29	-3400	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61663	000098200862380	000098200862380	2019-08-12 19:35:50.845182+00	2019-01-29	-1999	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61664	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-29	0.00999999978	1	1		abono de intereses	136	6	0
61665	000000000000000	000000000000000	2019-08-12 19:35:50.845182+00	2019-01-30	0.00999999978	1	1		abono de intereses	136	6	0
61666	000075001656579	000075001656579	2019-08-12 19:35:50.845182+00	2019-01-30	-1125	1	2		consumo tarjeta de pago abra 24	136	6	0
61667	000098200000226	000098200000226	2019-08-12 19:35:50.845182+00	2019-01-30	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61668	000084405341070	000084405341070	2019-08-12 19:35:50.845182+00	2019-01-30	-45	1	2		comision pago movil interbancario	136	6	0
61669	000084705341070	000084705341070	2019-08-12 19:35:50.845182+00	2019-01-30	-15000	1	2		pago movil interbancario	136	6	0
61670	000084705548172	000084705548172	2019-08-12 19:35:50.845182+00	2019-01-31	-1000	1	2		pago movil interbancario	136	6	0
61671	000098200000341	000098200000341	2019-08-12 19:35:50.845182+00	2019-01-31	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
68738	301130916	301130916	2019-08-19 20:54:56.131102+00	2019-03-01	-1000	1	2	operacion	retiro de pos catsw	140	8	0
61672	000098200138854	000098200138854	2019-08-12 19:35:50.845182+00	2019-01-31	-5300	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61673	000098200155784	000098200155784	2019-08-12 19:35:50.845182+00	2019-01-31	-800	1	2		consumo tarjeta llave mercantil maestro nac.	136	6	0
61674	000075001042219	000075001042219	2019-08-12 19:35:50.845182+00	2019-01-31	-800	1	2		consumo tarjeta de pago abra 24	136	6	0
61675	000071600000000	000071600000000	2019-08-12 19:35:50.845182+00	2019-01-31	-4.84000015	1	2		emision de estados de cuenta	136	6	0
61676	000084405548172	000084405548172	2019-08-12 19:35:50.845182+00	2019-01-31	-3	1	2		comision pago movil interbancario	136	6	0
68739	804588	804588	2019-08-19 20:54:56.131102+00	2019-03-01	15000	1	1	operacion	abono pago movil bnc	140	8	0
68740	814796	814796	2019-08-19 20:54:56.131102+00	2019-03-01	6600	1	1	operacion	abono pago movil bnc	140	8	0
68741	141642738	141642738	2019-08-19 20:54:56.131102+00	2019-03-01	-2000	1	2	operacion	retiro tdd taquilla	140	8	0
68742	821273	821273	2019-08-19 20:54:56.131102+00	2019-03-01	10000	1	1	operacion	abono pago movil bnc	140	8	0
68743	853333	853333	2019-08-19 20:54:56.131102+00	2019-03-02	10000	1	1	operacion	abono pago movil bnc	140	8	0
68744	302165140	302165140	2019-08-19 20:54:56.131102+00	2019-03-02	-3400	1	2	operacion	retiro de pos catsw	140	8	0
68745	302194314	302194314	2019-08-19 20:54:56.131102+00	2019-03-02	-900	1	2	operacion	retiro de pos catsw	140	8	0
68746	302200325	302200325	2019-08-19 20:54:56.131102+00	2019-03-02	-11200	1	2	operacion	retiro de pos catsw	140	8	0
68747	304193915	304193915	2019-08-19 20:54:56.131102+00	2019-03-04	-8800	1	2	operacion	retiro de pos catsw	140	8	0
68748	2988907	2988907	2019-08-19 20:54:56.131102+00	2019-03-05	-9000	1	2	operacion	cargo pago movil bnc	140	8	0
68749	2988907	2988907	2019-08-19 20:54:56.131102+00	2019-03-05	-27	1	2	operacion	comisi?n pago movil	140	8	0
68750	314173824	314173824	2019-08-19 20:54:56.131102+00	2019-03-14	-2000	1	2	operacion	retiro de pos catsw	140	8	0
68751	314222023	314222023	2019-08-19 20:54:56.131102+00	2019-03-14	-7480	1	2	operacion	retiro de pos catsw	140	8	0
68752	302020	302020	2019-08-19 20:54:56.131102+00	2019-03-20	15000	1	1	operacion	abono pago movil bnc	140	8	0
68753	320142154	320142154	2019-08-19 20:54:56.131102+00	2019-03-20	-7100	1	2	operacion	retiro de pos catsw	140	8	0
68754	320142246	320142246	2019-08-19 20:54:56.131102+00	2019-03-20	-4200	1	2	operacion	retiro de pos catsw	140	8	0
68755	320202417	320202417	2019-08-19 20:54:56.131102+00	2019-03-20	-1200	1	2	operacion	retiro de pos catsw	140	8	0
68756	321121922	321121922	2019-08-19 20:54:56.131102+00	2019-03-21	-2000	1	2	operacion	retiro de pos catsw	140	8	0
68757	321144620	321144620	2019-08-19 20:54:56.131102+00	2019-03-21	-1000	1	2	operacion	retiro de pos catsw	140	8	0
68758	0	0	2019-08-19 20:54:56.131102+00	2019-03-31	126.059998	1	1	operacion	ints. mensual de su cuenta	140	8	0
69221	04522676689	04522676689	2019-08-20 21:23:38.354222+00	2019-02-14	-3520	1	2	operacion	compra pos cta/cte	143	5	0
69222	04500663660	04500663660	2019-08-20 21:23:38.354222+00	2019-02-14	-14619.9502	1	2	operacion	compra pos cta/cte	143	5	0
69223	84705456185	84705456185	2019-08-20 21:23:38.354222+00	2019-02-15	12500	1	1	operacion	banesco pago movil	143	5	0
69224	70233133929	70233133929	2019-08-20 21:23:38.354222+00	2019-02-15	-12000	1	2	operacion	trans.ctas	143	5	0
69225	04657280044	04657280044	2019-08-20 21:23:38.354222+00	2019-02-15	-1000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69226	00000699973	00000699973	2019-08-20 21:23:38.354222+00	2019-02-18	150000	1	1	operacion	trf desde otro bco  00000000000000935672 0105	143	5	0
69227	02192861261	02192861261	2019-08-20 21:23:38.354222+00	2019-02-18	-100000	1	2	operacion	trans.ctas	143	5	0
69228	04920555401	04920555401	2019-08-20 21:23:38.354222+00	2019-02-18	-2600	1	2	operacion	compra pos cta/cte	143	5	0
69229	00000354400	00000354400	2019-08-20 21:23:38.354222+00	2019-02-19	75000	1	1	operacion	trf desde otro bco  00000000000000183077 0105	143	5	0
69230	05023856918	05023856918	2019-08-20 21:23:38.354222+00	2019-02-19	-100000	1	2	operacion	banesco pago movil	143	5	0
69231	05023856918	05023856918	2019-08-20 21:23:38.354222+00	2019-02-19	-300	1	2	operacion	banesco pago movil	143	5	0
69232	02196324024	02196324024	2019-08-20 21:23:38.354222+00	2019-02-19	600000	1	1	operacion	trans.ctas	143	5	0
69233	65514864929	65514864929	2019-08-20 21:23:38.354222+00	2019-02-19	-40000	1	2	operacion	trans.ctas	143	5	0
69234	02195260940	02195260940	2019-08-20 21:23:38.354222+00	2019-02-19	-100000	1	2	operacion	trans.ctas	143	5	0
69235	40001494752	40001494752	2019-08-20 21:23:38.354222+00	2019-02-19	-105000	1	2	operacion	compra pos cta/cte	143	5	0
69236	05070060102	05070060102	2019-08-20 21:23:38.354222+00	2019-02-19	-5600	1	2	operacion	compra pos cta/cte central madeirense ma	143	5	0
69237	05022013858	05022013858	2019-08-20 21:23:38.354222+00	2019-02-19	-5500	1	2	operacion	compra pos cta/cte	143	5	0
69238	38531694929	38531694929	2019-08-20 21:23:38.354222+00	2019-02-20	-140000	1	2	operacion	trf transfer/otros bancos     0115	143	5	0
69239	38531694929	38531694929	2019-08-20 21:23:38.354222+00	2019-02-20	-140	1	2	operacion	comision trf otros bcos	143	5	0
69240	38531694929	38531694929	2019-08-20 21:23:38.354222+00	2019-02-20	-531	1	2	operacion	cce/recargo tx alto valor	143	5	0
69241	02198827866	02198827866	2019-08-20 21:23:38.354222+00	2019-02-20	-118960	1	2	operacion	trans.ctas	143	5	0
69242	05119002456	05119002456	2019-08-20 21:23:38.354222+00	2019-02-20	-4800	1	2	operacion	compra pos cta/cte	143	5	0
69243	05120352099	05120352099	2019-08-20 21:23:38.354222+00	2019-02-20	-5500	1	2	operacion	compra pos cta/cte	143	5	0
69244	02952627091	02952627091	2019-08-20 21:23:38.354222+00	2019-02-21	-28.4400005	1	2	operacion	pago cantv	143	5	0
69245	05224164358	05224164358	2019-08-20 21:23:38.354222+00	2019-02-21	-20000	1	2	operacion	banesco pago movil	143	5	0
69246	05224164358	05224164358	2019-08-20 21:23:38.354222+00	2019-02-21	-60	1	2	operacion	banesco pago movil	143	5	0
69247	05224133871	05224133871	2019-08-20 21:23:38.354222+00	2019-02-21	-62000	1	2	operacion	banesco pago movil	143	5	0
69248	05224133871	05224133871	2019-08-20 21:23:38.354222+00	2019-02-21	-186	1	2	operacion	banesco pago movil	143	5	0
69249	05224133973	05224133973	2019-08-20 21:23:38.354222+00	2019-02-21	-100000	1	2	operacion	banesco pago movil	143	5	0
69250	05224133973	05224133973	2019-08-20 21:23:38.354222+00	2019-02-21	-300	1	2	operacion	banesco pago movil	143	5	0
69251	05224048472	05224048472	2019-08-20 21:23:38.354222+00	2019-02-21	-10000	1	2	operacion	banesco pago movil	143	5	0
69252	05224048472	05224048472	2019-08-20 21:23:38.354222+00	2019-02-21	-30	1	2	operacion	banesco pago movil	143	5	0
69253	05224020556	05224020556	2019-08-20 21:23:38.354222+00	2019-02-21	-13	1	2	operacion	com. banesco pago movil	143	5	0
69254	02201303966	02201303966	2019-08-20 21:23:38.354222+00	2019-02-21	372000	1	1	operacion	trans.ctas	143	5	0
69255	02202006073	02202006073	2019-08-20 21:23:38.354222+00	2019-02-21	-30000	1	2	operacion	trans.ctas	143	5	0
69256	05257280020	05257280020	2019-08-20 21:23:38.354222+00	2019-02-21	-3000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
68759	0	0	2019-08-19 20:55:09.745608+00	2019-08-01	-296	1	2	operacion	comi. envio estado de cuenta	141	8	0
68760	0	0	2019-08-19 20:55:09.745608+00	2019-07-31	-833	1	2	operacion	comision de mantenimiento de c	141	8	0
68761	0	0	2019-08-19 20:55:09.745608+00	2019-03-29	-185.429993	1	2	operacion	comision de mantenimiento de c	141	8	0
68762	0	0	2019-08-19 20:55:09.745608+00	2019-03-22	-51.9199982	1	2	operacion	c.comi.env.edo.cta  c 22/03/19	141	8	0
68763	217970564	217970564	2019-08-19 20:55:09.745608+00	2019-03-20	-1500	1	2	operacion	pago tarj credito internet	141	8	0
68764	0	0	2019-08-19 20:55:09.745608+00	2019-03-01	-12.0799999	1	2	operacion	comi. envio estado de cuenta	141	8	0
68765	0	0	2019-08-19 20:55:09.745608+00	2019-04-30	-833	1	2	operacion	comision de mantenimiento de c	141	8	0
68766	230102353	230102353	2019-08-19 20:55:09.745608+00	2019-04-25	-35	1	2	operacion	comision por transferencia	141	8	0
68767	230102353	230102353	2019-08-19 20:55:09.745608+00	2019-04-25	-35000	1	2	operacion	te0230102353transf.banesco ban	141	8	0
68768	229546621	229546621	2019-08-19 20:55:09.745608+00	2019-04-24	-11308.2598	1	2	operacion	pago tarj credito internet	141	8	0
68769	0	0	2019-08-19 20:55:09.745608+00	2019-04-24	-296	1	2	operacion	comision envio estado de cta.	141	8	0
68770	0	0	2019-08-19 20:55:09.745608+00	2019-04-24	-647.570007	1	2	operacion	comision de mantenimiento de c	141	8	0
68771	66767	66767	2019-08-19 20:55:09.745608+00	2019-04-24	50000	1	1	operacion	cr cce tran:banco mercantil	141	8	0
69257	05219905527	05219905527	2019-08-20 21:23:38.354222+00	2019-02-21	-5500	1	2	operacion	compra pos cta/cte	143	5	0
69258	05223420002	05223420002	2019-08-20 21:23:38.354222+00	2019-02-21	-19000	1	2	operacion	compra pos cta/cte dr. vilma andreina be	143	5	0
69259	05324290583	05324290583	2019-08-20 21:23:38.354222+00	2019-02-22	-5500	1	2	operacion	banesco pago movil	143	5	0
69260	05324199602	05324199602	2019-08-20 21:23:38.354222+00	2019-02-22	-55000	1	2	operacion	banesco pago movil	143	5	0
69261	05324199602	05324199602	2019-08-20 21:23:38.354222+00	2019-02-22	-165	1	2	operacion	banesco pago movil	143	5	0
69262	05324199963	05324199963	2019-08-20 21:23:38.354222+00	2019-02-22	-65000	1	2	operacion	banesco pago movil	143	5	0
69263	05324199963	05324199963	2019-08-20 21:23:38.354222+00	2019-02-22	-195	1	2	operacion	banesco pago movil	143	5	0
69264	04147927663	04147927663	2019-08-20 21:23:38.354222+00	2019-02-22	-2000	1	2	operacion	movistar cargo c/cta.	143	5	0
69265	05357280027	05357280027	2019-08-20 21:23:38.354222+00	2019-02-22	-2200	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69266	05319942153	05319942153	2019-08-20 21:23:38.354222+00	2019-02-22	-3350	1	2	operacion	compra pos cta/cte	143	5	0
69267	05424471135	05424471135	2019-08-20 21:23:38.354222+00	2019-02-25	-30000	1	2	operacion	banesco pago movil	143	5	0
69268	05406940005	05406940005	2019-08-20 21:23:38.354222+00	2019-02-25	-6534	1	2	operacion	compra pos cta/cte margarita bowling cen	143	5	0
69269	05657280032	05657280032	2019-08-20 21:23:38.354222+00	2019-02-25	-1000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69270	05657280033	05657280033	2019-08-20 21:23:38.354222+00	2019-02-25	-1000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69271	05670040072	05670040072	2019-08-20 21:23:38.354222+00	2019-02-25	-21219.9199	1	2	operacion	compra pos cta/cte central madeirense ma	143	5	0
69272	05724877085	05724877085	2019-08-20 21:23:38.354222+00	2019-02-26	-100000	1	2	operacion	banesco pago movil	143	5	0
69273	05724877085	05724877085	2019-08-20 21:23:38.354222+00	2019-02-26	-300	1	2	operacion	banesco pago movil	143	5	0
69274	05724877365	05724877365	2019-08-20 21:23:38.354222+00	2019-02-26	-80000	1	2	operacion	banesco pago movil	143	5	0
69275	05724877365	05724877365	2019-08-20 21:23:38.354222+00	2019-02-26	-240	1	2	operacion	banesco pago movil	143	5	0
69276	02211035549	02211035549	2019-08-20 21:23:38.354222+00	2019-02-26	340000	1	1	operacion	trans.ctas	143	5	0
69277	02211045535	02211045535	2019-08-20 21:23:38.354222+00	2019-02-26	-41080.1797	1	2	operacion	trans.ctas	143	5	0
69278	05711767757	05711767757	2019-08-20 21:23:38.354222+00	2019-02-26	-3300	1	2	operacion	compra pos cta/cte	143	5	0
69279	05778890033	05778890033	2019-08-20 21:23:38.354222+00	2019-02-26	-4200	1	2	operacion	compra pos cta/cte maggies	143	5	0
69280	05760540101	05760540101	2019-08-20 21:23:38.354222+00	2019-02-26	-7525.87012	1	2	operacion	compra pos cta/cte automercado paraiso	143	5	0
69281	05723231734	05723231734	2019-08-20 21:23:38.354222+00	2019-02-26	-3300	1	2	operacion	compra pos cta/cte	143	5	0
69282	05824914364	05824914364	2019-08-20 21:23:38.354222+00	2019-02-27	-20000	1	2	operacion	banesco pago movil	143	5	0
69283	05824914364	05824914364	2019-08-20 21:23:38.354222+00	2019-02-27	-60	1	2	operacion	banesco pago movil	143	5	0
69284	02212398251	02212398251	2019-08-20 21:23:38.354222+00	2019-02-27	-18000	1	2	operacion	trans.ctas	143	5	0
69285	05812350098	05812350098	2019-08-20 21:23:38.354222+00	2019-02-27	-6000	1	2	operacion	compra pos cta/cte panaderia pizzeria el	143	5	0
69286	00000001696	00000001696	2019-08-20 21:23:38.354222+00	2019-02-27	-4719	1	2	operacion	compra pos cta/cte	143	5	0
69287	40001227376	40001227376	2019-08-20 21:23:38.354222+00	2019-02-27	-9800	1	2	operacion	compra pos cta/cte	143	5	0
69288	40001227376	40001227376	2019-08-20 21:23:38.354222+00	2019-02-27	9800	1	1	operacion	rv compra cta/cte-540001227376	143	5	0
69289	00000194031	00000194031	2019-08-20 21:23:38.354222+00	2019-02-27	-18020	1	2	operacion	compra pos cta/cte	143	5	0
69290	05823495711	05823495711	2019-08-20 21:23:38.354222+00	2019-02-27	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69291	05823619099	05823619099	2019-08-20 21:23:38.354222+00	2019-02-27	-2142	1	2	operacion	compra pos cta/cte	143	5	0
69292	05925197920	05925197920	2019-08-20 21:23:38.354222+00	2019-02-28	-13000	1	2	operacion	banesco pago movil	143	5	0
69293	05925197920	05925197920	2019-08-20 21:23:38.354222+00	2019-02-28	-39	1	2	operacion	banesco pago movil	143	5	0
69294	05925185916	05925185916	2019-08-20 21:23:38.354222+00	2019-02-28	-13	1	2	operacion	com. banesco pago movil	143	5	0
69295	05925186753	05925186753	2019-08-20 21:23:38.354222+00	2019-02-28	-13	1	2	operacion	com. banesco pago movil	143	5	0
69296	05925179897	05925179897	2019-08-20 21:23:38.354222+00	2019-02-28	-13	1	2	operacion	com. banesco pago movil	143	5	0
69297	05925181444	05925181444	2019-08-20 21:23:38.354222+00	2019-02-28	-13	1	2	operacion	com. banesco pago movil	143	5	0
69298	02215140723	02215140723	2019-08-20 21:23:38.354222+00	2019-02-28	-35000	1	2	operacion	trans.ctas	143	5	0
69299	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-02-28	-13	1	2	operacion	com.serv.mtto cta	143	5	0
69300	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-02-28	-26	1	2	operacion	emision de estado de cuenta	143	5	0
69301	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-02-28	0.419999987	1	1	operacion	intereses	143	5	0
69302	05957280014	05957280014	2019-08-20 21:23:38.354222+00	2019-02-28	-1000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69303	05957280014	05957280014	2019-08-20 21:23:38.354222+00	2019-02-28	1000	1	1	operacion	rv compra cta/cte-905957280014	143	5	0
69304	05957280016	05957280016	2019-08-20 21:23:38.354222+00	2019-02-28	-1000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
68772	84705570987	84705570987	2019-08-19 20:55:57.792274+00	2019-01-02	2000	1	1	operacion	banesco pago movil	129	1	0
68773	56327109929	56327109929	2019-08-19 20:55:57.792274+00	2019-01-02	-2300	1	2	operacion	trans.ctas	129	1	0
68774	02099440737	02099440737	2019-08-19 20:55:57.792274+00	2019-01-02	-12500	1	2	operacion	trans.ctas	129	1	0
68775	02103748219	02103748219	2019-08-19 20:55:57.792274+00	2019-01-03	78500	1	1	operacion	trans.ctas	129	1	0
68776	00418551733	00418551733	2019-08-19 20:55:57.792274+00	2019-01-04	-7000	1	2	operacion	banesco pago movil	129	1	0
68777	00418551733	00418551733	2019-08-19 20:55:57.792274+00	2019-01-04	-21	1	2	operacion	banesco pago movil	129	1	0
68778	00418496108	00418496108	2019-08-19 20:55:57.792274+00	2019-01-04	-7000	1	2	operacion	banesco pago movil	129	1	0
68779	00418496108	00418496108	2019-08-19 20:55:57.792274+00	2019-01-04	-21	1	2	operacion	banesco pago movil	129	1	0
68780	00418496358	00418496358	2019-08-19 20:55:57.792274+00	2019-01-04	-15000	1	2	operacion	banesco pago movil	129	1	0
68781	00418496358	00418496358	2019-08-19 20:55:57.792274+00	2019-01-04	-45	1	2	operacion	banesco pago movil	129	1	0
68782	02104427876	02104427876	2019-08-19 20:55:57.792274+00	2019-01-04	-25700	1	2	operacion	trans.ctas	129	1	0
68783	02104568339	02104568339	2019-08-19 20:55:57.792274+00	2019-01-04	-12500	1	2	operacion	trans.ctas	129	1	0
68784	02105335406	02105335406	2019-08-19 20:55:57.792274+00	2019-01-04	64000	1	1	operacion	trans.ctas	129	1	0
68785	00413609971	00413609971	2019-08-19 20:55:57.792274+00	2019-01-04	-15000	1	2	operacion	compra pos cta/cte	129	1	0
68786	00457280032	00457280032	2019-08-19 20:55:57.792274+00	2019-01-04	-300	1	2	operacion	compra pos cta/cte pan de paris	129	1	0
68787	00457280004	00457280004	2019-08-19 20:55:57.792274+00	2019-01-04	-884.099976	1	2	operacion	compra pos cta/cte pan de paris	129	1	0
68788	00578890028	00578890028	2019-08-19 20:55:57.792274+00	2019-01-07	-642	1	2	operacion	compra pos cta/cte maggies	129	1	0
68789	00528980008	00528980008	2019-08-19 20:55:57.792274+00	2019-01-07	-350	1	2	operacion	compra pos cta/cte vanadis	129	1	0
68790	00528980005	00528980005	2019-08-19 20:55:57.792274+00	2019-01-07	-6800	1	2	operacion	compra pos cta/cte vanadis	129	1	0
68791	00748890053	00748890053	2019-08-19 20:55:57.792274+00	2019-01-07	-650	1	2	operacion	compra pos cta/cte soluciones catering	129	1	0
68792	00748890051	00748890051	2019-08-19 20:55:57.792274+00	2019-01-07	-1600	1	2	operacion	compra pos cta/cte soluciones catering	129	1	0
68793	00513984004	00513984004	2019-08-19 20:55:57.792274+00	2019-01-07	-1000	1	2	operacion	compra pos cta/cte	129	1	0
68794	00000002523	00000002523	2019-08-19 20:55:57.792274+00	2019-01-07	-6353	1	2	operacion	compra pos cta/cte	129	1	0
68795	00000097542	00000097542	2019-08-19 20:55:57.792274+00	2019-01-07	-1450	1	2	operacion	compra pos cta/cte	129	1	0
68796	40001312776	40001312776	2019-08-19 20:55:57.792274+00	2019-01-07	-23654	1	2	operacion	compra pos cta/cte	129	1	0
68797	00718715368	00718715368	2019-08-19 20:55:57.792274+00	2019-01-07	-4800	1	2	operacion	banesco pago movil	129	1	0
68798	00518567277	00518567277	2019-08-19 20:55:57.792274+00	2019-01-07	-15000	1	2	operacion	banesco pago movil	129	1	0
68799	00718740377	00718740377	2019-08-19 20:55:57.792274+00	2019-01-07	-20000	1	2	operacion	banesco pago movil	129	1	0
68800	00718715368	00718715368	2019-08-19 20:55:57.792274+00	2019-01-07	-14.3999996	1	2	operacion	banesco pago movil	129	1	0
68801	00518567277	00518567277	2019-08-19 20:55:57.792274+00	2019-01-07	-45	1	2	operacion	banesco pago movil	129	1	0
68802	00718740377	00718740377	2019-08-19 20:55:57.792274+00	2019-01-07	-60	1	2	operacion	banesco pago movil	129	1	0
68803	02109530045	02109530045	2019-08-19 20:55:57.792274+00	2019-01-07	111100	1	1	operacion	trans.ctas	129	1	0
68804	02108299285	02108299285	2019-08-19 20:55:57.792274+00	2019-01-07	105000	1	1	operacion	trans.ctas a tercero en banesco	129	1	0
68805	02105830548	02105830548	2019-08-19 20:55:57.792274+00	2019-01-07	-24000	1	2	operacion	trans.ctas	129	1	0
68806	02109534875	02109534875	2019-08-19 20:55:57.792274+00	2019-01-07	-110000	1	2	operacion	trans.ctas	129	1	0
68807	28335442929	28335442929	2019-08-19 20:55:57.792274+00	2019-01-08	-20000	1	2	operacion	trf transfer/otros bancos     0115	129	1	0
68808	28335442929	28335442929	2019-08-19 20:55:57.792274+00	2019-01-08	-2	1	2	operacion	comision trf otros bcos	129	1	0
68809	28335442929	28335442929	2019-08-19 20:55:57.792274+00	2019-01-08	-100	1	2	operacion	cce/recargo tx alto valor	129	1	0
68810	00857280033	00857280033	2019-08-19 20:55:57.792274+00	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	129	1	0
68811	00872790019	00872790019	2019-08-19 20:55:57.792274+00	2019-01-08	-912	1	2	operacion	compra pos cta/cte hogar plaza	129	1	0
68812	00857280082	00857280082	2019-08-19 20:55:57.792274+00	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	129	1	0
68813	40001064374	40001064374	2019-08-19 20:55:57.792274+00	2019-01-08	-5626.5	1	2	operacion	compra pos cta/cte	129	1	0
68814	40001480280	40001480280	2019-08-19 20:55:57.792274+00	2019-01-08	-1500	1	2	operacion	compra pos cta/cte	129	1	0
68815	00823750046	00823750046	2019-08-19 20:55:57.792274+00	2019-01-08	-4199.25	1	2	operacion	compra pos cta/cte inversiones awm	129	1	0
68816	00823494739	00823494739	2019-08-19 20:55:57.792274+00	2019-01-08	-950	1	2	operacion	compra pos cta/cte	129	1	0
68817	00919010849	00919010849	2019-08-19 20:55:57.792274+00	2019-01-09	-500	1	2	operacion	banesco pago movil	129	1	0
68818	00919010849	00919010849	2019-08-19 20:55:57.792274+00	2019-01-09	-1.5	1	2	operacion	banesco pago movil	129	1	0
68819	00914358191	00914358191	2019-08-19 20:55:57.792274+00	2019-01-09	-4248	1	2	operacion	compra pos cta/cte	129	1	0
68820	00917335943	00917335943	2019-08-19 20:55:57.792274+00	2019-01-09	-575	1	2	operacion	compra pos cta/cte	129	1	0
68821	00948890048	00948890048	2019-08-19 20:55:57.792274+00	2019-01-09	-2450	1	2	operacion	compra pos cta/cte soluciones catering	129	1	0
68822	00972790047	00972790047	2019-08-19 20:55:57.792274+00	2019-01-09	-642	1	2	operacion	compra pos cta/cte hogar plaza	129	1	0
68823	00920331382	00920331382	2019-08-19 20:55:57.792274+00	2019-01-09	-450	1	2	operacion	compra pos cta/cte	129	1	0
68824	00978890027	00978890027	2019-08-19 20:55:57.792274+00	2019-01-09	-8991	1	2	operacion	compra pos cta/cte maggies	129	1	0
68825	00188610398	00188610398	2019-08-19 20:55:57.792274+00	2019-01-10	-478.600006	1	2	operacion	movistar cargo c/cta.	129	1	0
68826	01012678693	01012678693	2019-08-19 20:55:57.792274+00	2019-01-10	-525	1	2	operacion	compra pos cta/cte	129	1	0
68827	01072050030	01072050030	2019-08-19 20:55:57.792274+00	2019-01-10	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	129	1	0
68828	01078890119	01078890119	2019-08-19 20:55:57.792274+00	2019-01-10	-642	1	2	operacion	compra pos cta/cte maggies	129	1	0
68829	01119266959	01119266959	2019-08-19 20:55:57.792274+00	2019-01-11	-22000	1	2	operacion	banesco pago movil	129	1	0
62801	000084705321668	000084705321668	2019-08-15 22:26:18.922768+00	2019-01-21	-9000	1	2		pago movil interbancario	142	5	0
68830	01119266959	01119266959	2019-08-19 20:55:57.792274+00	2019-01-11	-66	1	2	operacion	banesco pago movil	129	1	0
68831	02118008007	02118008007	2019-08-19 20:55:57.792274+00	2019-01-11	24500	1	1	operacion	trans.ctas	129	1	0
68832	01172790007	01172790007	2019-08-19 20:55:57.792274+00	2019-01-11	-280	1	2	operacion	compra pos cta/cte hogar plaza	129	1	0
68833	01172790038	01172790038	2019-08-19 20:55:57.792274+00	2019-01-11	-724	1	2	operacion	compra pos cta/cte hogar plaza	129	1	0
68834	01120335023	01120335023	2019-08-19 20:55:57.792274+00	2019-01-11	-1150	1	2	operacion	compra pos cta/cte	129	1	0
68835	84705545687	84705545687	2019-08-19 20:55:57.792274+00	2019-01-14	2000	1	1	operacion	banesco pago movil	129	1	0
68836	01419586556	01419586556	2019-08-19 20:55:57.792274+00	2019-01-14	-25000	1	2	operacion	banesco pago movil	129	1	0
68837	01419586556	01419586556	2019-08-19 20:55:57.792274+00	2019-01-14	-75	1	2	operacion	banesco pago movil	129	1	0
68838	01419586617	01419586617	2019-08-19 20:55:57.792274+00	2019-01-14	-4500	1	2	operacion	banesco pago movil	129	1	0
68839	01419586617	01419586617	2019-08-19 20:55:57.792274+00	2019-01-14	-13.5	1	2	operacion	banesco pago movil	129	1	0
68840	01419586711	01419586711	2019-08-19 20:55:57.792274+00	2019-01-14	-500	1	2	operacion	banesco pago movil	129	1	0
68841	01419586711	01419586711	2019-08-19 20:55:57.792274+00	2019-01-14	-1.5	1	2	operacion	banesco pago movil	129	1	0
68842	01219410111	01219410111	2019-08-19 20:55:57.792274+00	2019-01-14	-2.42000008	1	2	operacion	com. banesco pago movil	129	1	0
68843	01219410154	01219410154	2019-08-19 20:55:57.792274+00	2019-01-14	-550	1	2	operacion	banesco pago movil	129	1	0
68844	01219410154	01219410154	2019-08-19 20:55:57.792274+00	2019-01-14	-1.64999998	1	2	operacion	banesco pago movil	129	1	0
68845	02123164465	02123164465	2019-08-19 20:55:57.792274+00	2019-01-14	230000	1	1	operacion	trans.ctas	129	1	0
68846	02123225085	02123225085	2019-08-19 20:55:57.792274+00	2019-01-14	-7759.35986	1	2	operacion	trans.ctas	129	1	0
68847	01214070130	01214070130	2019-08-19 20:55:57.792274+00	2019-01-14	-1100	1	2	operacion	compra pos cta/cte	129	1	0
68848	40001208628	40001208628	2019-08-19 20:55:57.792274+00	2019-01-14	-1000	1	2	operacion	compra pos cta/cte	129	1	0
68849	01219174026	01219174026	2019-08-19 20:55:57.792274+00	2019-01-14	-1700	1	2	operacion	compra pos cta/cte	129	1	0
68850	01478890042	01478890042	2019-08-19 20:55:57.792274+00	2019-01-14	-784	1	2	operacion	compra pos cta/cte maggies	129	1	0
68851	01405460099	01405460099	2019-08-19 20:55:57.792274+00	2019-01-14	-3970	1	2	operacion	compra pos cta/cte prolicor pampatar	129	1	0
68852	01405460100	01405460100	2019-08-19 20:55:57.792274+00	2019-01-14	-970	1	2	operacion	compra pos cta/cte prolicor pampatar	129	1	0
68853	02952623593	02952623593	2019-08-19 20:55:57.792274+00	2019-01-15	-14.29	1	2	operacion	pago cantv	129	1	0
68854	02952627091	02952627091	2019-08-19 20:55:57.792274+00	2019-01-15	-14.2200003	1	2	operacion	pago cantv	129	1	0
68855	01519636220	01519636220	2019-08-19 20:55:57.792274+00	2019-01-15	-5000	1	2	operacion	banesco pago movil	129	1	0
68856	01519636220	01519636220	2019-08-19 20:55:57.792274+00	2019-01-15	-15	1	2	operacion	banesco pago movil	129	1	0
68857	01519619854	01519619854	2019-08-19 20:55:57.792274+00	2019-01-15	-20000	1	2	operacion	banesco pago movil	129	1	0
68858	01519619854	01519619854	2019-08-19 20:55:57.792274+00	2019-01-15	-60	1	2	operacion	banesco pago movil	129	1	0
68859	01519625026	01519625026	2019-08-19 20:55:57.792274+00	2019-01-15	-5000	1	2	operacion	banesco pago movil	129	1	0
68860	01519625026	01519625026	2019-08-19 20:55:57.792274+00	2019-01-15	-15	1	2	operacion	banesco pago movil	129	1	0
68861	40001433624	40001433624	2019-08-19 20:55:57.792274+00	2019-01-15	-45000	1	2	operacion	compra pos cta/cte	129	1	0
68862	01557280005	01557280005	2019-08-19 20:55:57.792274+00	2019-01-15	-2375	1	2	operacion	compra pos cta/cte pan de paris	129	1	0
68863	10744921641	10744921641	2019-08-19 20:55:57.792274+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	129	1	0
68864	10744921641	10744921641	2019-08-19 20:55:57.792274+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	129	1	0
68865	10744658893	10744658893	2019-08-19 20:55:57.792274+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	129	1	0
68866	10744658893	10744658893	2019-08-19 20:55:57.792274+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	129	1	0
68867	10744675788	10744675788	2019-08-19 20:55:57.792274+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	129	1	0
68868	10744675788	10744675788	2019-08-19 20:55:57.792274+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	129	1	0
68869	23451592929	23451592929	2019-08-19 20:55:57.792274+00	2019-01-16	-35000	1	2	operacion	trf transfer/otros bancos     0115	129	1	0
68870	23451592929	23451592929	2019-08-19 20:55:57.792274+00	2019-01-16	-3.5	1	2	operacion	comision trf otros bcos	129	1	0
68871	23451592929	23451592929	2019-08-19 20:55:57.792274+00	2019-01-16	-100	1	2	operacion	cce/recargo tx alto valor	129	1	0
68872	01628260004	01628260004	2019-08-19 20:55:57.792274+00	2019-01-16	-600	1	2	operacion	compra pos cta/cte pasteleria charlies	129	1	0
68873	01612603817	01612603817	2019-08-19 20:55:57.792274+00	2019-01-16	-1150	1	2	operacion	compra pos cta/cte	129	1	0
68874	01624530118	01624530118	2019-08-19 20:55:57.792274+00	2019-01-16	-6935	1	2	operacion	compra pos cta/cte fressier	129	1	0
68875	01621830999	01621830999	2019-08-19 20:55:57.792274+00	2019-01-16	-2872.95996	1	2	operacion	compra pos cta/cte	129	1	0
68876	10751757933	10751757933	2019-08-19 20:55:57.792274+00	2019-01-17	-10000	1	2	operacion	trf transfer/otros bancos     0174	129	1	0
68877	10751757933	10751757933	2019-08-19 20:55:57.792274+00	2019-01-17	-1	1	2	operacion	comision trf otros bcos	129	1	0
68878	84705985428	84705985428	2019-08-19 20:55:57.792274+00	2019-01-17	15000	1	1	operacion	banesco pago movil	129	1	0
68879	01719875599	01719875599	2019-08-19 20:55:57.792274+00	2019-01-17	-250	1	2	operacion	banesco pago movil	129	1	0
68880	01719875599	01719875599	2019-08-19 20:55:57.792274+00	2019-01-17	-0.75	1	2	operacion	banesco pago movil	129	1	0
68881	39927655929	39927655929	2019-08-19 20:55:57.792274+00	2019-01-17	-33650	1	2	operacion	trans.ctas	129	1	0
68882	01712260004	01712260004	2019-08-19 20:55:57.792274+00	2019-01-17	-28500	1	2	operacion	compra pos cta/cte solovision	129	1	0
68883	84705116488	84705116488	2019-08-19 20:55:57.792274+00	2019-01-18	15000	1	1	operacion	banesco pago movil	129	1	0
68884	02137045016	02137045016	2019-08-19 20:55:57.792274+00	2019-01-21	55000	1	1	operacion	trans.ctas	129	1	0
68885	02120458568	02120458568	2019-08-19 20:55:57.792274+00	2019-01-21	-1900	1	2	operacion	compra pos cta/cte	129	1	0
68886	21206669929	21206669929	2019-08-19 20:55:57.792274+00	2019-01-22	-30000	1	2	operacion	trf transfer/otros bancos     0115	129	1	0
68887	21206669929	21206669929	2019-08-19 20:55:57.792274+00	2019-01-22	-3	1	2	operacion	comision trf otros bcos	129	1	0
68888	21206669929	21206669929	2019-08-19 20:55:57.792274+00	2019-01-22	-100	1	2	operacion	cce/recargo tx alto valor	129	1	0
68889	02220292636	02220292636	2019-08-19 20:55:57.792274+00	2019-01-22	-350	1	2	operacion	banesco pago movil	129	1	0
68890	02220292636	02220292636	2019-08-19 20:55:57.792274+00	2019-01-22	-1.04999995	1	2	operacion	banesco pago movil	129	1	0
68891	02320437544	02320437544	2019-08-19 20:55:57.792274+00	2019-01-23	-600	1	2	operacion	banesco pago movil	129	1	0
68892	02320422903	02320422903	2019-08-19 20:55:57.792274+00	2019-01-23	-500	1	2	operacion	banesco pago movil	129	1	0
68893	02372050015	02372050015	2019-08-19 20:55:57.792274+00	2019-01-23	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	129	1	0
68894	00000115774	00000115774	2019-08-19 20:55:57.792274+00	2019-01-25	100000	1	1	operacion	trf desde otro bco  00000000000000761564 0105	129	1	0
68895	02820937077	02820937077	2019-08-19 20:55:57.792274+00	2019-01-28	-30000	1	2	operacion	banesco pago movil	129	1	0
68896	02820937077	02820937077	2019-08-19 20:55:57.792274+00	2019-01-28	-90	1	2	operacion	banesco pago movil	129	1	0
68897	02672790049	02672790049	2019-08-19 20:55:57.792274+00	2019-01-28	-3861	1	2	operacion	compra pos cta/cte hogar plaza	129	1	0
68898	02814597731	02814597731	2019-08-19 20:55:57.792274+00	2019-01-28	-500	1	2	operacion	compra pos cta/cte	129	1	0
68899	02921057358	02921057358	2019-08-19 20:55:57.792274+00	2019-01-29	-30000	1	2	operacion	banesco pago movil	129	1	0
68900	02921057358	02921057358	2019-08-19 20:55:57.792274+00	2019-01-29	-90	1	2	operacion	banesco pago movil	129	1	0
68901	02151475233	02151475233	2019-08-19 20:55:57.792274+00	2019-01-29	-50911.3281	1	2	operacion	trans.ctas	129	1	0
68902	02912882560	02912882560	2019-08-19 20:55:57.792274+00	2019-01-29	-500	1	2	operacion	compra pos cta/cte	129	1	0
68903	02972050051	02972050051	2019-08-19 20:55:57.792274+00	2019-01-29	-3200	1	2	operacion	compra pos cta/cte est servicios los rob	129	1	0
68904	84705341070	84705341070	2019-08-19 20:55:57.792274+00	2019-01-30	15000	1	1	operacion	banesco pago movil	129	1	0
68905	03021297865	03021297865	2019-08-19 20:55:57.792274+00	2019-01-30	-500	1	2	operacion	banesco pago movil	129	1	0
68906	03021297865	03021297865	2019-08-19 20:55:57.792274+00	2019-01-30	-1.5	1	2	operacion	banesco pago movil	129	1	0
68907	03021283394	03021283394	2019-08-19 20:55:57.792274+00	2019-01-30	-3000	1	2	operacion	banesco pago movil	129	1	0
68908	02153741862	02153741862	2019-08-19 20:55:57.792274+00	2019-01-30	-30000	1	2	operacion	trans.ctas	129	1	0
68909	03121389130	03121389130	2019-08-19 20:55:57.792274+00	2019-01-31	-30000	1	2	operacion	banesco pago movil	129	1	0
68910	03121389130	03121389130	2019-08-19 20:55:57.792274+00	2019-01-31	-90	1	2	operacion	banesco pago movil	129	1	0
68911	02156183145	02156183145	2019-08-19 20:55:57.792274+00	2019-01-31	300000	1	1	operacion	trans.ctas	129	1	0
68912	02157086977	02157086977	2019-08-19 20:55:57.792274+00	2019-01-31	-40000	1	2	operacion	trans.ctas	129	1	0
68913	00000000000	00000000000	2019-08-19 20:55:57.792274+00	2019-01-31	-0.170000002	1	2	operacion	intereses por sobregiro	129	1	0
68914	00000000000	00000000000	2019-08-19 20:55:57.792274+00	2019-01-31	-2.42000008	1	2	operacion	com.serv.mtto cta	129	1	0
68915	00000000000	00000000000	2019-08-19 20:55:57.792274+00	2019-01-31	-4.84000015	1	2	operacion	emision de estado de cuenta	129	1	0
68916	00000000000	00000000000	2019-08-19 20:55:57.792274+00	2019-01-31	0.50999999	1	1	operacion	intereses	129	1	0
68917	03119277959	03119277959	2019-08-19 20:55:57.792274+00	2019-01-31	-10695	1	2	operacion	compra pos cta/cte	129	1	0
68918	03119985260	03119985260	2019-08-19 20:55:57.792274+00	2019-01-31	-3000	1	2	operacion	compra pos cta/cte	129	1	0
68919	00000000403	00000000403	2019-08-19 20:55:57.792274+00	2019-01-31	-3760	1	2	operacion	compra pos cta/cte	129	1	0
69305	05912350108	05912350108	2019-08-20 21:23:38.354222+00	2019-02-28	-4500	1	2	operacion	compra pos cta/cte panaderia pizzeria el	143	5	0
69306	34915015929	34915015929	2019-08-20 21:23:38.354222+00	2019-03-06	-200000	1	2	operacion	trf transfer/otros bancos     0115	143	5	0
69307	34915015929	34915015929	2019-08-20 21:23:38.354222+00	2019-03-06	-200	1	2	operacion	comision trf otros bcos	143	5	0
69308	34915015929	34915015929	2019-08-20 21:23:38.354222+00	2019-03-06	-531	1	2	operacion	cce/recargo tx alto valor	143	5	0
69309	06526086833	06526086833	2019-08-20 21:23:38.354222+00	2019-03-06	-40000	1	2	operacion	banesco pago movil	143	5	0
69310	06526086833	06526086833	2019-08-20 21:23:38.354222+00	2019-03-06	-120	1	2	operacion	banesco pago movil	143	5	0
69311	06526020264	06526020264	2019-08-20 21:23:38.354222+00	2019-03-06	-10000	1	2	operacion	banesco pago movil	143	5	0
69312	06526020264	06526020264	2019-08-20 21:23:38.354222+00	2019-03-06	-30	1	2	operacion	banesco pago movil	143	5	0
69313	06526009521	06526009521	2019-08-20 21:23:38.354222+00	2019-03-06	-150000	1	2	operacion	banesco pago movil	143	5	0
69314	06526009521	06526009521	2019-08-20 21:23:38.354222+00	2019-03-06	-450	1	2	operacion	banesco pago movil	143	5	0
69315	06425881926	06425881926	2019-08-20 21:23:38.354222+00	2019-03-06	-100000	1	2	operacion	banesco pago movil	143	5	0
69316	06425881926	06425881926	2019-08-20 21:23:38.354222+00	2019-03-06	-300	1	2	operacion	banesco pago movil	143	5	0
69317	06425882014	06425882014	2019-08-20 21:23:38.354222+00	2019-03-06	-100000	1	2	operacion	banesco pago movil	143	5	0
69318	06425882014	06425882014	2019-08-20 21:23:38.354222+00	2019-03-06	-300	1	2	operacion	banesco pago movil	143	5	0
69319	02222601975	02222601975	2019-08-20 21:23:38.354222+00	2019-03-06	28000	1	1	operacion	trans.ctas	143	5	0
69320	02222615568	02222615568	2019-08-20 21:23:38.354222+00	2019-03-06	-17880	1	2	operacion	trans.ctas	143	5	0
69321	02222894959	02222894959	2019-08-20 21:23:38.354222+00	2019-03-06	2000000	1	1	operacion	trans.ctas	143	5	0
69322	06412481478	06412481478	2019-08-20 21:23:38.354222+00	2019-03-06	-1350	1	2	operacion	compra pos cta/cte	143	5	0
69323	00000000447	00000000447	2019-08-20 21:23:38.354222+00	2019-03-06	-6690	1	2	operacion	compra pos cta/cte	143	5	0
69324	06415683005	06415683005	2019-08-20 21:23:38.354222+00	2019-03-06	-1350	1	2	operacion	compra pos cta/cte	143	5	0
69325	06423900030	06423900030	2019-08-20 21:23:38.354222+00	2019-03-06	-34610	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69326	06423900020	06423900020	2019-08-20 21:23:38.354222+00	2019-03-06	-6650	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69327	40001230668	40001230668	2019-08-20 21:23:38.354222+00	2019-03-06	-3500	1	2	operacion	compra pos cta/cte	143	5	0
69328	06422015330	06422015330	2019-08-20 21:23:38.354222+00	2019-03-06	-35000	1	2	operacion	compra pos cta/cte	143	5	0
69329	06557280024	06557280024	2019-08-20 21:23:38.354222+00	2019-03-06	-1000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69330	00000000485	00000000485	2019-08-20 21:23:38.354222+00	2019-03-06	-9098	1	2	operacion	compra pos cta/cte	143	5	0
69331	06557280045	06557280045	2019-08-20 21:23:38.354222+00	2019-03-06	-2650	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69332	06626285081	06626285081	2019-08-20 21:23:38.354222+00	2019-03-07	-3300	1	2	operacion	banesco pago movil	143	5	0
69333	06626256856	06626256856	2019-08-20 21:23:38.354222+00	2019-03-07	-67000	1	2	operacion	banesco pago movil	143	5	0
69334	06626256856	06626256856	2019-08-20 21:23:38.354222+00	2019-03-07	-201	1	2	operacion	banesco pago movil	143	5	0
69335	02227229450	02227229450	2019-08-20 21:23:38.354222+00	2019-03-07	-502500	1	2	operacion	trans.ctas	143	5	0
69336	06611881871	06611881871	2019-08-20 21:23:38.354222+00	2019-03-07	-3250	1	2	operacion	compra pos cta/cte	143	5	0
69337	06657280055	06657280055	2019-08-20 21:23:38.354222+00	2019-03-07	-6650	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
68920	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-02	0.00999999978	1	1		abono de intereses	130	1	0
68921	000075002178541	000075002178541	2019-08-19 20:56:05.142835+00	2019-01-02	-4500	1	2		consumo tarjeta de pago abra 24	130	1	0
68922	000073700518026	000073700518026	2019-08-19 20:56:05.142835+00	2019-01-02	-626.059998	1	2		pago master card via internet	130	1	0
68923	000018700359339	000018700359339	2019-08-19 20:56:05.142835+00	2019-01-02	-900	1	2		pago visa via internet	130	1	0
68924	000098200873077	000098200873077	2019-08-19 20:56:05.142835+00	2019-01-02	-2390	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68925	000025549770625	000025549770625	2019-08-19 20:56:05.142835+00	2019-01-02	-1425.70996	1	2		pago a terceros via internet	130	1	0
68926	000025546702066	000025546702066	2019-08-19 20:56:05.142835+00	2019-01-02	-1390.28003	1	2		pago a terceros via internet	130	1	0
68927	000098200149240	000098200149240	2019-08-19 20:56:05.142835+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68928	000098200601647	000098200601647	2019-08-19 20:56:05.142835+00	2019-01-02	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68929	000025574276442	000025574276442	2019-08-19 20:56:05.142835+00	2019-01-02	-2997.67993	1	2		pago a terceros via internet	130	1	0
68930	000023900441230	000023900441230	2019-08-19 20:56:05.142835+00	2019-01-02	-100	1	2		recargo comision bcv res 10	130	1	0
68931	000052500441230	000052500441230	2019-08-19 20:56:05.142835+00	2019-01-02	-1.14999998	1	2		comision por recepcion servicios especiales	130	1	0
68932	000052300441230	000052300441230	2019-08-19 20:56:05.142835+00	2019-01-02	-11500	1	2		orden de pago segun nota	130	1	0
68933	000084405594977	000084405594977	2019-08-19 20:56:05.142835+00	2019-01-02	-6	1	2		comision pago movil interbancario	130	1	0
68934	000084705594977	000084705594977	2019-08-19 20:56:05.142835+00	2019-01-02	-2000	1	2		pago movil interbancario	130	1	0
68936	000084405570987	000084405570987	2019-08-19 20:56:05.142835+00	2019-01-02	-6	1	2		comision pago movil interbancario	130	1	0
68937	000084705570987	000084705570987	2019-08-19 20:56:05.142835+00	2019-01-02	-2000	1	2		pago movil interbancario	130	1	0
68938	000098200848561	000098200848561	2019-08-19 20:56:05.142835+00	2019-01-02	-200	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68939	000098200847391	000098200847391	2019-08-19 20:56:05.142835+00	2019-01-02	-1350	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68940	000098200894339	000098200894339	2019-08-19 20:56:05.142835+00	2019-01-02	-2975	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68941	000098200620595	000098200620595	2019-08-19 20:56:05.142835+00	2019-01-02	-46398	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68942	000098200120273	000098200120273	2019-08-19 20:56:05.142835+00	2019-01-02	-2327.87988	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68943	000098200685057	000098200685057	2019-08-19 20:56:05.142835+00	2019-01-02	-850	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68944	000075001165201	000075001165201	2019-08-19 20:56:05.142835+00	2019-01-02	-11160	1	2		consumo tarjeta de pago abra 24	130	1	0
68945	000075001092787	000075001092787	2019-08-19 20:56:05.142835+00	2019-01-02	-18699	1	2		consumo tarjeta de pago abra 24	130	1	0
68946	000098200859256	000098200859256	2019-08-19 20:56:05.142835+00	2019-01-02	-13370	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68947	000098200002200	000098200002200	2019-08-19 20:56:05.142835+00	2019-01-02	-3551.8501	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68948	000084405496441	000084405496441	2019-08-19 20:56:05.142835+00	2019-01-02	-6	1	2		comision pago movil interbancario	130	1	0
68949	000084705496441	000084705496441	2019-08-19 20:56:05.142835+00	2019-01-02	-2000	1	2		pago movil interbancario	130	1	0
68950	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-02	0.0900000036	1	1		abono de intereses	130	1	0
68951	000084405433991	000084405433991	2019-08-19 20:56:05.142835+00	2019-01-02	-6	1	2		comision pago movil interbancario	130	1	0
68952	000084705433991	000084705433991	2019-08-19 20:56:05.142835+00	2019-01-02	-2000	1	2		pago movil interbancario	130	1	0
68953	000098200332818	000098200332818	2019-08-19 20:56:05.142835+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68954	000098200657891	000098200657891	2019-08-19 20:56:05.142835+00	2019-01-02	-966.299988	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68955	000098200830267	000098200830267	2019-08-19 20:56:05.142835+00	2019-01-02	-1462	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68956	000025596883766	000025596883766	2019-08-19 20:56:05.142835+00	2019-01-02	-4800	1	2		pago a terceros via internet	130	1	0
68957	000098200086242	000098200086242	2019-08-19 20:56:05.142835+00	2019-01-02	-1201	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68958	000098200901176	000098200901176	2019-08-19 20:56:05.142835+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68959	000098200984636	000098200984636	2019-08-19 20:56:05.142835+00	2019-01-02	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68960	000084405328536	000084405328536	2019-08-19 20:56:05.142835+00	2019-01-02	-6	1	2		comision pago movil interbancario	130	1	0
68961	000084705328536	000084705328536	2019-08-19 20:56:05.142835+00	2019-01-02	-2000	1	2		pago movil interbancario	130	1	0
68962	000098200678115	000098200678115	2019-08-19 20:56:05.142835+00	2019-01-02	-8876.90039	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68963	000098200545369	000098200545369	2019-08-19 20:56:05.142835+00	2019-01-03	-960	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68964	000098200301451	000098200301451	2019-08-19 20:56:05.142835+00	2019-01-03	-259	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68965	000084405649402	000084405649402	2019-08-19 20:56:05.142835+00	2019-01-03	-6	1	2		comision pago movil interbancario	130	1	0
68966	000084705649402	000084705649402	2019-08-19 20:56:05.142835+00	2019-01-03	-2000	1	2		pago movil interbancario	130	1	0
68967	000075001957984	000075001957984	2019-08-19 20:56:05.142835+00	2019-01-03	-612.150024	1	2		consumo tarjeta de pago abra 24	130	1	0
68968	000098200598857	000098200598857	2019-08-19 20:56:05.142835+00	2019-01-03	-400	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68969	000098200251242	000098200251242	2019-08-19 20:56:05.142835+00	2019-01-04	-3510	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68970	000084706943527	000084706943527	2019-08-19 20:56:05.142835+00	2019-01-07	12000	1	1		pago movil interbancario	130	1	0
68971	000084706942576	000084706942576	2019-08-19 20:56:05.142835+00	2019-01-07	4800	1	1		pago movil interbancario	130	1	0
68972	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-07	0.0199999996	1	1		abono de intereses	130	1	0
68973	000062000074590	000062000074590	2019-08-19 20:56:05.142835+00	2019-01-07	-2000	1	2		transferencia de fondos via internet	130	1	0
68974	000084706804526	000084706804526	2019-08-19 20:56:05.142835+00	2019-01-07	15000	1	1		pago movil interbancario	130	1	0
68975	000025595008088	000025595008088	2019-08-19 20:56:05.142835+00	2019-01-07	-19000	1	2		pago a terceros via internet	130	1	0
68976	000084706962833	000084706962833	2019-08-19 20:56:05.142835+00	2019-01-07	20000	1	1		pago movil interbancario	130	1	0
68977	000098200010073	000098200010073	2019-08-19 20:56:05.142835+00	2019-01-07	-1500	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68978	000098200651844	000098200651844	2019-08-19 20:56:05.142835+00	2019-01-07	-487	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68979	000023900974328	000023900974328	2019-08-19 20:56:05.142835+00	2019-01-07	-100	1	2		recargo comision bcv res 10	130	1	0
68980	000052500974328	000052500974328	2019-08-19 20:56:05.142835+00	2019-01-07	-1.5	1	2		comision por recepcion servicios especiales	130	1	0
68981	000052300974328	000052300974328	2019-08-19 20:56:05.142835+00	2019-01-07	-15000	1	2		orden de pago segun nota	130	1	0
68982	000084405944335	000084405944335	2019-08-19 20:56:05.142835+00	2019-01-07	-45	1	2		comision pago movil interbancario	130	1	0
68983	000084705944335	000084705944335	2019-08-19 20:56:05.142835+00	2019-01-07	-15000	1	2		pago movil interbancario	130	1	0
68984	000084706454174	000084706454174	2019-08-19 20:56:05.142835+00	2019-01-11	22000	1	1		pago movil interbancario	130	1	0
68985	000084405472720	000084405472720	2019-08-19 20:56:05.142835+00	2019-01-11	-0.899999976	1	2		comision pago movil interbancario	130	1	0
68986	000084705472720	000084705472720	2019-08-19 20:56:05.142835+00	2019-01-11	-300	1	2		pago movil interbancario	130	1	0
68987	000098200463233	000098200463233	2019-08-19 20:56:05.142835+00	2019-01-11	-3380	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68988	000098200916217	000098200916217	2019-08-19 20:56:05.142835+00	2019-01-11	-1344	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68989	000025589322876	000025589322876	2019-08-19 20:56:05.142835+00	2019-01-11	-22000	1	2		pago a terceros via internet	130	1	0
68990	000098200508017	000098200508017	2019-08-19 20:56:05.142835+00	2019-01-14	-784	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68991	000018700359339	000018700359339	2019-08-19 20:56:05.142835+00	2019-01-14	-82.25	1	2		pago visa via internet	130	1	0
68992	000073700518026	000073700518026	2019-08-19 20:56:05.142835+00	2019-01-14	-890	1	2		pago master card via internet	130	1	0
68993	000084706713755	000084706713755	2019-08-19 20:56:05.142835+00	2019-01-14	4500	1	1		pago movil interbancario	130	1	0
68994	000084405694419	000084405694419	2019-08-19 20:56:05.142835+00	2019-01-14	-1.76999998	1	2		comision pago movil interbancario	130	1	0
68995	000084705694419	000084705694419	2019-08-19 20:56:05.142835+00	2019-01-14	-590	1	2		pago movil interbancario	130	1	0
68996	000084405658457	000084405658457	2019-08-19 20:56:05.142835+00	2019-01-14	-6	1	2		comision pago movil interbancario	130	1	0
68997	000084705658457	000084705658457	2019-08-19 20:56:05.142835+00	2019-01-14	-2000	1	2		pago movil interbancario	130	1	0
68998	000098200381761	000098200381761	2019-08-19 20:56:05.142835+00	2019-01-14	-1448	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
68999	000025556666080	000025556666080	2019-08-19 20:56:05.142835+00	2019-01-14	4000	1	1		pago a terceros via internet	130	1	0
69000	000084405570168	000084405570168	2019-08-19 20:56:05.142835+00	2019-01-14	-10.5	1	2		comision pago movil interbancario	130	1	0
69001	000084705570168	000084705570168	2019-08-19 20:56:05.142835+00	2019-01-14	-3500	1	2		pago movil interbancario	130	1	0
69002	000084706765972	000084706765972	2019-08-19 20:56:05.142835+00	2019-01-15	5000	1	1		pago movil interbancario	130	1	0
69003	000025527730649	000025527730649	2019-08-19 20:56:05.142835+00	2019-01-15	-4500	1	2		pago a terceros via internet	130	1	0
69004	000026902462498	000026902462498	2019-08-19 20:56:05.142835+00	2019-01-15	-1303.17004	1	2		pago luz electrica via internet	130	1	0
69005	000062000030333	000062000030333	2019-08-19 20:56:05.142835+00	2019-01-15	-2000	1	2		transferencia de fondos via internet	130	1	0
69006	000052500497289	000052500497289	2019-08-19 20:56:05.142835+00	2019-01-16	-0.100000001	1	2		comision por recepcion servicios especiales	130	1	0
69007	000052300497289	000052300497289	2019-08-19 20:56:05.142835+00	2019-01-16	-1000	1	2		orden de pago segun nota	130	1	0
69008	000023900491979	000023900491979	2019-08-19 20:56:05.142835+00	2019-01-16	-100	1	2		recargo comision bcv res 10	130	1	0
69009	000052500491979	000052500491979	2019-08-19 20:56:05.142835+00	2019-01-16	-2.0999999	1	2		comision por recepcion servicios especiales	130	1	0
69010	000052300491979	000052300491979	2019-08-19 20:56:05.142835+00	2019-01-16	-21078.4395	1	2		orden de pago segun nota	130	1	0
69011	000023900491977	000023900491977	2019-08-19 20:56:05.142835+00	2019-01-16	-100	1	2		recargo comision bcv res 10	130	1	0
62665	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-02	0.00999999978	1	1		abono de intereses	142	5	0
62666	000075002178541	000075002178541	2019-08-15 22:26:18.922768+00	2019-01-02	-4500	1	2		consumo tarjeta de pago abra 24	142	5	0
62667	000073700518026	000073700518026	2019-08-15 22:26:18.922768+00	2019-01-02	-626.059998	1	2		pago master card via internet	142	5	0
62668	000018700359339	000018700359339	2019-08-15 22:26:18.922768+00	2019-01-02	-900	1	2		pago visa via internet	142	5	0
62669	000098200873077	000098200873077	2019-08-15 22:26:18.922768+00	2019-01-02	-2390	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62670	000025549770625	000025549770625	2019-08-15 22:26:18.922768+00	2019-01-02	-1425.70996	1	2		pago a terceros via internet	142	5	0
62671	000025546702066	000025546702066	2019-08-15 22:26:18.922768+00	2019-01-02	-1390.28003	1	2		pago a terceros via internet	142	5	0
62672	000098200149240	000098200149240	2019-08-15 22:26:18.922768+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62673	000098200601647	000098200601647	2019-08-15 22:26:18.922768+00	2019-01-02	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62674	000025574276442	000025574276442	2019-08-15 22:26:18.922768+00	2019-01-02	-2997.67993	1	2		pago a terceros via internet	142	5	0
62675	000023900441230	000023900441230	2019-08-15 22:26:18.922768+00	2019-01-02	-100	1	2		recargo comision bcv res 10	142	5	0
62676	000052500441230	000052500441230	2019-08-15 22:26:18.922768+00	2019-01-02	-1.14999998	1	2		comision por recepcion servicios especiales	142	5	0
62677	000052300441230	000052300441230	2019-08-15 22:26:18.922768+00	2019-01-02	-11500	1	2		orden de pago segun nota	142	5	0
62678	000084405594977	000084405594977	2019-08-15 22:26:18.922768+00	2019-01-02	-6	1	2		comision pago movil interbancario	142	5	0
62679	000084705594977	000084705594977	2019-08-15 22:26:18.922768+00	2019-01-02	-2000	1	2		pago movil interbancario	142	5	0
62681	000084405570987	000084405570987	2019-08-15 22:26:18.922768+00	2019-01-02	-6	1	2		comision pago movil interbancario	142	5	0
62682	000084705570987	000084705570987	2019-08-15 22:26:18.922768+00	2019-01-02	-2000	1	2		pago movil interbancario	142	5	0
62683	000098200848561	000098200848561	2019-08-15 22:26:18.922768+00	2019-01-02	-200	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62684	000098200847391	000098200847391	2019-08-15 22:26:18.922768+00	2019-01-02	-1350	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62685	000098200894339	000098200894339	2019-08-15 22:26:18.922768+00	2019-01-02	-2975	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62686	000098200620595	000098200620595	2019-08-15 22:26:18.922768+00	2019-01-02	-46398	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62687	000098200120273	000098200120273	2019-08-15 22:26:18.922768+00	2019-01-02	-2327.87988	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62688	000098200685057	000098200685057	2019-08-15 22:26:18.922768+00	2019-01-02	-850	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62689	000075001165201	000075001165201	2019-08-15 22:26:18.922768+00	2019-01-02	-11160	1	2		consumo tarjeta de pago abra 24	142	5	0
62690	000075001092787	000075001092787	2019-08-15 22:26:18.922768+00	2019-01-02	-18699	1	2		consumo tarjeta de pago abra 24	142	5	0
62691	000098200859256	000098200859256	2019-08-15 22:26:18.922768+00	2019-01-02	-13370	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62692	000098200002200	000098200002200	2019-08-15 22:26:18.922768+00	2019-01-02	-3551.8501	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62693	000084405496441	000084405496441	2019-08-15 22:26:18.922768+00	2019-01-02	-6	1	2		comision pago movil interbancario	142	5	0
62694	000084705496441	000084705496441	2019-08-15 22:26:18.922768+00	2019-01-02	-2000	1	2		pago movil interbancario	142	5	0
62695	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-02	0.0900000036	1	1		abono de intereses	142	5	0
62696	000084405433991	000084405433991	2019-08-15 22:26:18.922768+00	2019-01-02	-6	1	2		comision pago movil interbancario	142	5	0
62697	000084705433991	000084705433991	2019-08-15 22:26:18.922768+00	2019-01-02	-2000	1	2		pago movil interbancario	142	5	0
62698	000098200332818	000098200332818	2019-08-15 22:26:18.922768+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62699	000098200657891	000098200657891	2019-08-15 22:26:18.922768+00	2019-01-02	-966.299988	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62700	000098200830267	000098200830267	2019-08-15 22:26:18.922768+00	2019-01-02	-1462	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62701	000025596883766	000025596883766	2019-08-15 22:26:18.922768+00	2019-01-02	-4800	1	2		pago a terceros via internet	142	5	0
62702	000098200086242	000098200086242	2019-08-15 22:26:18.922768+00	2019-01-02	-1201	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62703	000098200901176	000098200901176	2019-08-15 22:26:18.922768+00	2019-01-02	-259	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62704	000098200984636	000098200984636	2019-08-15 22:26:18.922768+00	2019-01-02	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62705	000084405328536	000084405328536	2019-08-15 22:26:18.922768+00	2019-01-02	-6	1	2		comision pago movil interbancario	142	5	0
62706	000084705328536	000084705328536	2019-08-15 22:26:18.922768+00	2019-01-02	-2000	1	2		pago movil interbancario	142	5	0
62707	000098200678115	000098200678115	2019-08-15 22:26:18.922768+00	2019-01-02	-8876.90039	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62708	000098200545369	000098200545369	2019-08-15 22:26:18.922768+00	2019-01-03	-960	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62709	000098200301451	000098200301451	2019-08-15 22:26:18.922768+00	2019-01-03	-259	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62710	000084405649402	000084405649402	2019-08-15 22:26:18.922768+00	2019-01-03	-6	1	2		comision pago movil interbancario	142	5	0
62711	000084705649402	000084705649402	2019-08-15 22:26:18.922768+00	2019-01-03	-2000	1	2		pago movil interbancario	142	5	0
62712	000075001957984	000075001957984	2019-08-15 22:26:18.922768+00	2019-01-03	-612.150024	1	2		consumo tarjeta de pago abra 24	142	5	0
62713	000098200598857	000098200598857	2019-08-15 22:26:18.922768+00	2019-01-03	-400	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62714	000098200251242	000098200251242	2019-08-15 22:26:18.922768+00	2019-01-04	-3510	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62715	000084706943527	000084706943527	2019-08-15 22:26:18.922768+00	2019-01-07	12000	1	1		pago movil interbancario	142	5	0
62716	000084706942576	000084706942576	2019-08-15 22:26:18.922768+00	2019-01-07	4800	1	1		pago movil interbancario	142	5	0
62717	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-07	0.0199999996	1	1		abono de intereses	142	5	0
62718	000062000074590	000062000074590	2019-08-15 22:26:18.922768+00	2019-01-07	-2000	1	2		transferencia de fondos via internet	142	5	0
62719	000084706804526	000084706804526	2019-08-15 22:26:18.922768+00	2019-01-07	15000	1	1		pago movil interbancario	142	5	0
62720	000025595008088	000025595008088	2019-08-15 22:26:18.922768+00	2019-01-07	-19000	1	2		pago a terceros via internet	142	5	0
62721	000084706962833	000084706962833	2019-08-15 22:26:18.922768+00	2019-01-07	20000	1	1		pago movil interbancario	142	5	0
62722	000098200010073	000098200010073	2019-08-15 22:26:18.922768+00	2019-01-07	-1500	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62723	000098200651844	000098200651844	2019-08-15 22:26:18.922768+00	2019-01-07	-487	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62724	000023900974328	000023900974328	2019-08-15 22:26:18.922768+00	2019-01-07	-100	1	2		recargo comision bcv res 10	142	5	0
62725	000052500974328	000052500974328	2019-08-15 22:26:18.922768+00	2019-01-07	-1.5	1	2		comision por recepcion servicios especiales	142	5	0
62726	000052300974328	000052300974328	2019-08-15 22:26:18.922768+00	2019-01-07	-15000	1	2		orden de pago segun nota	142	5	0
62727	000084405944335	000084405944335	2019-08-15 22:26:18.922768+00	2019-01-07	-45	1	2		comision pago movil interbancario	142	5	0
62728	000084705944335	000084705944335	2019-08-15 22:26:18.922768+00	2019-01-07	-15000	1	2		pago movil interbancario	142	5	0
62729	000084706454174	000084706454174	2019-08-15 22:26:18.922768+00	2019-01-11	22000	1	1		pago movil interbancario	142	5	0
62730	000084405472720	000084405472720	2019-08-15 22:26:18.922768+00	2019-01-11	-0.899999976	1	2		comision pago movil interbancario	142	5	0
62731	000084705472720	000084705472720	2019-08-15 22:26:18.922768+00	2019-01-11	-300	1	2		pago movil interbancario	142	5	0
62732	000098200463233	000098200463233	2019-08-15 22:26:18.922768+00	2019-01-11	-3380	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62733	000098200916217	000098200916217	2019-08-15 22:26:18.922768+00	2019-01-11	-1344	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62734	000025589322876	000025589322876	2019-08-15 22:26:18.922768+00	2019-01-11	-22000	1	2		pago a terceros via internet	142	5	0
62735	000098200508017	000098200508017	2019-08-15 22:26:18.922768+00	2019-01-14	-784	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62736	000018700359339	000018700359339	2019-08-15 22:26:18.922768+00	2019-01-14	-82.25	1	2		pago visa via internet	142	5	0
62737	000073700518026	000073700518026	2019-08-15 22:26:18.922768+00	2019-01-14	-890	1	2		pago master card via internet	142	5	0
62738	000084706713755	000084706713755	2019-08-15 22:26:18.922768+00	2019-01-14	4500	1	1		pago movil interbancario	142	5	0
62739	000084405694419	000084405694419	2019-08-15 22:26:18.922768+00	2019-01-14	-1.76999998	1	2		comision pago movil interbancario	142	5	0
62740	000084705694419	000084705694419	2019-08-15 22:26:18.922768+00	2019-01-14	-590	1	2		pago movil interbancario	142	5	0
62741	000084405658457	000084405658457	2019-08-15 22:26:18.922768+00	2019-01-14	-6	1	2		comision pago movil interbancario	142	5	0
62742	000084705658457	000084705658457	2019-08-15 22:26:18.922768+00	2019-01-14	-2000	1	2		pago movil interbancario	142	5	0
62743	000098200381761	000098200381761	2019-08-15 22:26:18.922768+00	2019-01-14	-1448	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62744	000025556666080	000025556666080	2019-08-15 22:26:18.922768+00	2019-01-14	4000	1	1		pago a terceros via internet	142	5	0
62745	000084405570168	000084405570168	2019-08-15 22:26:18.922768+00	2019-01-14	-10.5	1	2		comision pago movil interbancario	142	5	0
62746	000084705570168	000084705570168	2019-08-15 22:26:18.922768+00	2019-01-14	-3500	1	2		pago movil interbancario	142	5	0
62747	000084706765972	000084706765972	2019-08-15 22:26:18.922768+00	2019-01-15	5000	1	1		pago movil interbancario	142	5	0
62748	000025527730649	000025527730649	2019-08-15 22:26:18.922768+00	2019-01-15	-4500	1	2		pago a terceros via internet	142	5	0
62749	000026902462498	000026902462498	2019-08-15 22:26:18.922768+00	2019-01-15	-1303.17004	1	2		pago luz electrica via internet	142	5	0
62750	000062000030333	000062000030333	2019-08-15 22:26:18.922768+00	2019-01-15	-2000	1	2		transferencia de fondos via internet	142	5	0
62751	000052500497289	000052500497289	2019-08-15 22:26:18.922768+00	2019-01-16	-0.100000001	1	2		comision por recepcion servicios especiales	142	5	0
62752	000052300497289	000052300497289	2019-08-15 22:26:18.922768+00	2019-01-16	-1000	1	2		orden de pago segun nota	142	5	0
62753	000023900491979	000023900491979	2019-08-15 22:26:18.922768+00	2019-01-16	-100	1	2		recargo comision bcv res 10	142	5	0
62754	000052500491979	000052500491979	2019-08-15 22:26:18.922768+00	2019-01-16	-2.0999999	1	2		comision por recepcion servicios especiales	142	5	0
62755	000052300491979	000052300491979	2019-08-15 22:26:18.922768+00	2019-01-16	-21078.4395	1	2		orden de pago segun nota	142	5	0
62756	000023900491977	000023900491977	2019-08-15 22:26:18.922768+00	2019-01-16	-100	1	2		recargo comision bcv res 10	142	5	0
62757	000052500491977	000052500491977	2019-08-15 22:26:18.922768+00	2019-01-16	-3.08999991	1	2		comision por recepcion servicios especiales	142	5	0
62758	000052300491977	000052300491977	2019-08-15 22:26:18.922768+00	2019-01-16	-30960.5703	1	2		orden de pago segun nota	142	5	0
62759	000084405921567	000084405921567	2019-08-15 22:26:18.922768+00	2019-01-16	-45	1	2		comision pago movil interbancario	142	5	0
62760	000084705921567	000084705921567	2019-08-15 22:26:18.922768+00	2019-01-16	-15000	1	2		pago movil interbancario	142	5	0
62761	000023900488948	000023900488948	2019-08-15 22:26:18.922768+00	2019-01-16	-100	1	2		recargo comision bcv res 10	142	5	0
62762	000052500488948	000052500488948	2019-08-15 22:26:18.922768+00	2019-01-16	-7	1	2		comision por recepcion servicios especiales	142	5	0
62763	000052300488948	000052300488948	2019-08-15 22:26:18.922768+00	2019-01-16	-70000	1	2		orden de pago segun nota	142	5	0
62764	000025572361444	000025572361444	2019-08-15 22:26:18.922768+00	2019-01-16	-98000	1	2		pago a terceros via internet	142	5	0
62765	000025572359437	000025572359437	2019-08-15 22:26:18.922768+00	2019-01-16	-98000	1	2		pago a terceros via internet	142	5	0
62766	000047900042282	000047900042282	2019-08-15 22:26:18.922768+00	2019-01-16	600000	1	1		pago a proveedores en linea	142	5	0
62767	000052537177489	000052537177489	2019-08-15 22:26:18.922768+00	2019-01-16	-12.0799999	1	2		comision por recepcion servicios especiales	142	5	0
62768	000034437177489	000034437177489	2019-08-15 22:26:18.922768+00	2019-01-16	-509	1	2		pago tarjetas de credito otros bancos	142	5	0
62769	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-16	0.0700000003	1	1		abono de intereses	142	5	0
62770	000098200760375	000098200760375	2019-08-15 22:26:18.922768+00	2019-01-16	-1890	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62771	000098200432333	000098200432333	2019-08-15 22:26:18.922768+00	2019-01-16	-23800	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62772	000098200024991	000098200024991	2019-08-15 22:26:18.922768+00	2019-01-17	-80000	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62773	000098200099525	000098200099525	2019-08-15 22:26:18.922768+00	2019-01-17	-1515	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62774	000084405985428	000084405985428	2019-08-15 22:26:18.922768+00	2019-01-17	-45	1	2		comision pago movil interbancario	142	5	0
62775	000084705985428	000084705985428	2019-08-15 22:26:18.922768+00	2019-01-17	-15000	1	2		pago movil interbancario	142	5	0
62776	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-17	0.0299999993	1	1		abono de intereses	142	5	0
62777	000098200634905	000098200634905	2019-08-15 22:26:18.922768+00	2019-01-17	-978	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62778	000098200618256	000098200618256	2019-08-15 22:26:18.922768+00	2019-01-17	-17245	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62779	000098200390911	000098200390911	2019-08-15 22:26:18.922768+00	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62780	000084405116488	000084405116488	2019-08-15 22:26:18.922768+00	2019-01-18	-45	1	2		comision pago movil interbancario	142	5	0
62781	000084705116488	000084705116488	2019-08-15 22:26:18.922768+00	2019-01-18	-15000	1	2		pago movil interbancario	142	5	0
62782	000098200016131	000098200016131	2019-08-15 22:26:18.922768+00	2019-01-18	-3275	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62783	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-18	0.0299999993	1	1		abono de intereses	142	5	0
62784	000098200676766	000098200676766	2019-08-15 22:26:18.922768+00	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62785	000098200313473	000098200313473	2019-08-15 22:26:18.922768+00	2019-01-18	-2450	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62786	000084405319580	000084405319580	2019-08-15 22:26:18.922768+00	2019-01-21	-18	1	2		comision pago movil interbancario	142	5	0
62787	000084705319580	000084705319580	2019-08-15 22:26:18.922768+00	2019-01-21	-6000	1	2		pago movil interbancario	142	5	0
62788	000098200097701	000098200097701	2019-08-15 22:26:18.922768+00	2019-01-21	-1100	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62789	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-21	0.0299999993	1	1		abono de intereses	142	5	0
62790	000075001475584	000075001475584	2019-08-15 22:26:18.922768+00	2019-01-21	-6600	1	2		consumo tarjeta de pago abra 24	142	5	0
62791	000098200000643	000098200000643	2019-08-15 22:26:18.922768+00	2019-01-21	-9950	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62792	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-21	0.00999999978	1	1		abono de intereses	142	5	0
62793	000098200033811	000098200033811	2019-08-15 22:26:18.922768+00	2019-01-21	-1800	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62794	000098200020903	000098200020903	2019-08-15 22:26:18.922768+00	2019-01-21	-3000	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62795	000098200002139	000098200002139	2019-08-15 22:26:18.922768+00	2019-01-21	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62796	000098200364705	000098200364705	2019-08-15 22:26:18.922768+00	2019-01-21	-34049	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62797	000075002458359	000075002458359	2019-08-15 22:26:18.922768+00	2019-01-21	-3550	1	2		consumo tarjeta de pago abra 24	142	5	0
62798	000098200763075	000098200763075	2019-08-15 22:26:18.922768+00	2019-01-21	-2429.61011	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62799	000098200584507	000098200584507	2019-08-15 22:26:18.922768+00	2019-01-21	-3980	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62800	000084405321668	000084405321668	2019-08-15 22:26:18.922768+00	2019-01-21	-27	1	2		comision pago movil interbancario	142	5	0
62802	000098200621417	000098200621417	2019-08-15 22:26:18.922768+00	2019-01-22	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62803	000098200332362	000098200332362	2019-08-15 22:26:18.922768+00	2019-01-22	-1646	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62804	000098200521548	000098200521548	2019-08-15 22:26:18.922768+00	2019-01-22	-2215.52002	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62805	000047900096455	000047900096455	2019-08-15 22:26:18.922768+00	2019-01-24	250000	1	1		pago a proveedores en linea	142	5	0
62806	000098200406895	000098200406895	2019-08-15 22:26:18.922768+00	2019-01-24	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62807	000098200003454	000098200003454	2019-08-15 22:26:18.922768+00	2019-01-24	-4400	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62808	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-24	0.0399999991	1	1		abono de intereses	142	5	0
62809	000023900761564	000023900761564	2019-08-15 22:26:18.922768+00	2019-01-24	-100	1	2		recargo comision bcv res 10	142	5	0
62810	000052500761564	000052500761564	2019-08-15 22:26:18.922768+00	2019-01-24	-10	1	2		comision por recepcion servicios especiales	142	5	0
62811	000052300761564	000052300761564	2019-08-15 22:26:18.922768+00	2019-01-24	-100000	1	2		orden de pago segun nota	142	5	0
62812	000084403743636	000084403743636	2019-08-15 22:26:18.922768+00	2019-01-24	-45	1	2		comision pago movil interbancario	142	5	0
62813	000084703743636	000084703743636	2019-08-15 22:26:18.922768+00	2019-01-24	-15000	1	2		pago movil interbancario	142	5	0
62814	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-25	0.159999996	1	1		abono de intereses	142	5	0
62815	000047900030886	000047900030886	2019-08-15 22:26:18.922768+00	2019-01-25	513000	1	1		pago a proveedores en linea	142	5	0
62816	000098200500822	000098200500822	2019-08-15 22:26:18.922768+00	2019-01-25	-1650	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62817	000098200019916	000098200019916	2019-08-15 22:26:18.922768+00	2019-01-25	-17610	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62818	000098200700070	000098200700070	2019-08-15 22:26:18.922768+00	2019-01-25	-2650	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62819	000084405829027	000084405829027	2019-08-15 22:26:18.922768+00	2019-01-25	-30	1	2		comision pago movil interbancario	142	5	0
62820	000084705829027	000084705829027	2019-08-15 22:26:18.922768+00	2019-01-25	-10000	1	2		pago movil interbancario	142	5	0
62821	000052500907082	000052500907082	2019-08-15 22:26:18.922768+00	2019-01-25	-0.0399999991	1	2		comision por recepcion servicios especiales	142	5	0
62822	000052300907082	000052300907082	2019-08-15 22:26:18.922768+00	2019-01-25	-400	1	2		orden de pago segun nota	142	5	0
62823	000052500907081	000052500907081	2019-08-15 22:26:18.922768+00	2019-01-25	-0.0399999991	1	2		comision por recepcion servicios especiales	142	5	0
62824	000052300907081	000052300907081	2019-08-15 22:26:18.922768+00	2019-01-25	-400	1	2		orden de pago segun nota	142	5	0
62825	000098200399789	000098200399789	2019-08-15 22:26:18.922768+00	2019-01-25	-2980.23999	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62826	000098200000381	000098200000381	2019-08-15 22:26:18.922768+00	2019-01-25	-49858.6992	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62827	000084405777779	000084405777779	2019-08-15 22:26:18.922768+00	2019-01-25	-2.0999999	1	2		comision pago movil interbancario	142	5	0
62828	000084705777779	000084705777779	2019-08-15 22:26:18.922768+00	2019-01-25	-700	1	2		pago movil interbancario	142	5	0
62829	000098200139921	000098200139921	2019-08-15 22:26:18.922768+00	2019-01-28	-2000	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62830	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-28	0.140000001	1	1		abono de intereses	142	5	0
62831	000098200689550	000098200689550	2019-08-15 22:26:18.922768+00	2019-01-28	-12600	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62832	000098200817491	000098200817491	2019-08-15 22:26:18.922768+00	2019-01-28	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62833	000098200817361	000098200817361	2019-08-15 22:26:18.922768+00	2019-01-28	-7200	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62834	000023900007290	000023900007290	2019-08-15 22:26:18.922768+00	2019-01-28	-100	1	2		recargo comision bcv res 10	142	5	0
62835	000052500007290	000052500007290	2019-08-15 22:26:18.922768+00	2019-01-28	-30	1	2		comision por recepcion servicios especiales	142	5	0
62836	000052300007290	000052300007290	2019-08-15 22:26:18.922768+00	2019-01-28	-300000	1	2		orden de pago segun nota	142	5	0
62837	000084405930757	000084405930757	2019-08-15 22:26:18.922768+00	2019-01-28	-24	1	2		comision pago movil interbancario	142	5	0
62838	000084705930757	000084705930757	2019-08-15 22:26:18.922768+00	2019-01-28	-8000	1	2		pago movil interbancario	142	5	0
62839	000098200932648	000098200932648	2019-08-15 22:26:18.922768+00	2019-01-28	-3690	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62840	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-28	0.0199999996	1	1		abono de intereses	142	5	0
62841	000098200000712	000098200000712	2019-08-15 22:26:18.922768+00	2019-01-28	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62842	000023900160932	000023900160932	2019-08-15 22:26:18.922768+00	2019-01-28	-100	1	2		recargo comision bcv res 10	142	5	0
62843	000052500160932	000052500160932	2019-08-15 22:26:18.922768+00	2019-01-28	-17.5	1	2		comision por recepcion servicios especiales	142	5	0
62844	000052300160932	000052300160932	2019-08-15 22:26:18.922768+00	2019-01-28	-175000	1	2		orden de pago segun nota	142	5	0
62845	000098200000778	000098200000778	2019-08-15 22:26:18.922768+00	2019-01-29	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62846	000084405227299	000084405227299	2019-08-15 22:26:18.922768+00	2019-01-29	-1.20000005	1	2		comision pago movil interbancario	142	5	0
62847	000084705227299	000084705227299	2019-08-15 22:26:18.922768+00	2019-01-29	-400	1	2		pago movil interbancario	142	5	0
62848	000084405221442	000084405221442	2019-08-15 22:26:18.922768+00	2019-01-29	-15	1	2		comision pago movil interbancario	142	5	0
62849	000084705221442	000084705221442	2019-08-15 22:26:18.922768+00	2019-01-29	-5000	1	2		pago movil interbancario	142	5	0
62850	000098200784898	000098200784898	2019-08-15 22:26:18.922768+00	2019-01-29	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62851	000098200867941	000098200867941	2019-08-15 22:26:18.922768+00	2019-01-29	-3400	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62852	000098200862380	000098200862380	2019-08-15 22:26:18.922768+00	2019-01-29	-1999	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62853	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-29	0.00999999978	1	1		abono de intereses	142	5	0
62854	000000000000000	000000000000000	2019-08-15 22:26:18.922768+00	2019-01-30	0.00999999978	1	1		abono de intereses	142	5	0
62855	000075001656579	000075001656579	2019-08-15 22:26:18.922768+00	2019-01-30	-1125	1	2		consumo tarjeta de pago abra 24	142	5	0
62856	000098200000226	000098200000226	2019-08-15 22:26:18.922768+00	2019-01-30	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62857	000084405341070	000084405341070	2019-08-15 22:26:18.922768+00	2019-01-30	-45	1	2		comision pago movil interbancario	142	5	0
62858	000084705341070	000084705341070	2019-08-15 22:26:18.922768+00	2019-01-30	-15000	1	2		pago movil interbancario	142	5	0
62859	000084705548172	000084705548172	2019-08-15 22:26:18.922768+00	2019-01-31	-1000	1	2		pago movil interbancario	142	5	0
62860	000098200000341	000098200000341	2019-08-15 22:26:18.922768+00	2019-01-31	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62861	000098200138854	000098200138854	2019-08-15 22:26:18.922768+00	2019-01-31	-5300	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62862	000098200155784	000098200155784	2019-08-15 22:26:18.922768+00	2019-01-31	-800	1	2		consumo tarjeta llave mercantil maestro nac.	142	5	0
62863	000075001042219	000075001042219	2019-08-15 22:26:18.922768+00	2019-01-31	-800	1	2		consumo tarjeta de pago abra 24	142	5	0
62864	000071600000000	000071600000000	2019-08-15 22:26:18.922768+00	2019-01-31	-4.84000015	1	2		emision de estados de cuenta	142	5	0
62865	000084405548172	000084405548172	2019-08-15 22:26:18.922768+00	2019-01-31	-3	1	2		comision pago movil interbancario	142	5	0
62866	84705570987	84705570987	2019-08-15 22:26:35.438547+00	2019-01-02	2000	1	1	operacion	banesco pago movil	143	5	0
62867	56327109929	56327109929	2019-08-15 22:26:35.438547+00	2019-01-02	-2300	1	2	operacion	trans.ctas	143	5	0
62868	02099440737	02099440737	2019-08-15 22:26:35.438547+00	2019-01-02	-12500	1	2	operacion	trans.ctas	143	5	0
62869	02103748219	02103748219	2019-08-15 22:26:35.438547+00	2019-01-03	78500	1	1	operacion	trans.ctas	143	5	0
62870	00418551733	00418551733	2019-08-15 22:26:35.438547+00	2019-01-04	-7000	1	2	operacion	banesco pago movil	143	5	0
62871	00418551733	00418551733	2019-08-15 22:26:35.438547+00	2019-01-04	-21	1	2	operacion	banesco pago movil	143	5	0
62872	00418496108	00418496108	2019-08-15 22:26:35.438547+00	2019-01-04	-7000	1	2	operacion	banesco pago movil	143	5	0
62873	00418496108	00418496108	2019-08-15 22:26:35.438547+00	2019-01-04	-21	1	2	operacion	banesco pago movil	143	5	0
62874	00418496358	00418496358	2019-08-15 22:26:35.438547+00	2019-01-04	-15000	1	2	operacion	banesco pago movil	143	5	0
62875	00418496358	00418496358	2019-08-15 22:26:35.438547+00	2019-01-04	-45	1	2	operacion	banesco pago movil	143	5	0
62876	02104427876	02104427876	2019-08-15 22:26:35.438547+00	2019-01-04	-25700	1	2	operacion	trans.ctas	143	5	0
62877	02104568339	02104568339	2019-08-15 22:26:35.438547+00	2019-01-04	-12500	1	2	operacion	trans.ctas	143	5	0
62878	02105335406	02105335406	2019-08-15 22:26:35.438547+00	2019-01-04	64000	1	1	operacion	trans.ctas	143	5	0
62879	00413609971	00413609971	2019-08-15 22:26:35.438547+00	2019-01-04	-15000	1	2	operacion	compra pos cta/cte	143	5	0
62880	00457280032	00457280032	2019-08-15 22:26:35.438547+00	2019-01-04	-300	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
62881	00457280004	00457280004	2019-08-15 22:26:35.438547+00	2019-01-04	-884.099976	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
62882	00578890028	00578890028	2019-08-15 22:26:35.438547+00	2019-01-07	-642	1	2	operacion	compra pos cta/cte maggies	143	5	0
62883	00528980008	00528980008	2019-08-15 22:26:35.438547+00	2019-01-07	-350	1	2	operacion	compra pos cta/cte vanadis	143	5	0
62884	00528980005	00528980005	2019-08-15 22:26:35.438547+00	2019-01-07	-6800	1	2	operacion	compra pos cta/cte vanadis	143	5	0
62885	00748890053	00748890053	2019-08-15 22:26:35.438547+00	2019-01-07	-650	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
62886	00748890051	00748890051	2019-08-15 22:26:35.438547+00	2019-01-07	-1600	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
62887	00513984004	00513984004	2019-08-15 22:26:35.438547+00	2019-01-07	-1000	1	2	operacion	compra pos cta/cte	143	5	0
62888	00000002523	00000002523	2019-08-15 22:26:35.438547+00	2019-01-07	-6353	1	2	operacion	compra pos cta/cte	143	5	0
62889	00000097542	00000097542	2019-08-15 22:26:35.438547+00	2019-01-07	-1450	1	2	operacion	compra pos cta/cte	143	5	0
62890	40001312776	40001312776	2019-08-15 22:26:35.438547+00	2019-01-07	-23654	1	2	operacion	compra pos cta/cte	143	5	0
62891	00718715368	00718715368	2019-08-15 22:26:35.438547+00	2019-01-07	-4800	1	2	operacion	banesco pago movil	143	5	0
62892	00518567277	00518567277	2019-08-15 22:26:35.438547+00	2019-01-07	-15000	1	2	operacion	banesco pago movil	143	5	0
62893	00718740377	00718740377	2019-08-15 22:26:35.438547+00	2019-01-07	-20000	1	2	operacion	banesco pago movil	143	5	0
62894	00718715368	00718715368	2019-08-15 22:26:35.438547+00	2019-01-07	-14.3999996	1	2	operacion	banesco pago movil	143	5	0
62895	00518567277	00518567277	2019-08-15 22:26:35.438547+00	2019-01-07	-45	1	2	operacion	banesco pago movil	143	5	0
62896	00718740377	00718740377	2019-08-15 22:26:35.438547+00	2019-01-07	-60	1	2	operacion	banesco pago movil	143	5	0
62897	02109530045	02109530045	2019-08-15 22:26:35.438547+00	2019-01-07	111100	1	1	operacion	trans.ctas	143	5	0
62898	02108299285	02108299285	2019-08-15 22:26:35.438547+00	2019-01-07	105000	1	1	operacion	trans.ctas a tercero en banesco	143	5	0
62899	02105830548	02105830548	2019-08-15 22:26:35.438547+00	2019-01-07	-24000	1	2	operacion	trans.ctas	143	5	0
62900	02109534875	02109534875	2019-08-15 22:26:35.438547+00	2019-01-07	-110000	1	2	operacion	trans.ctas	143	5	0
62901	28335442929	28335442929	2019-08-15 22:26:35.438547+00	2019-01-08	-20000	1	2	operacion	trf transfer/otros bancos     0115	143	5	0
62902	28335442929	28335442929	2019-08-15 22:26:35.438547+00	2019-01-08	-2	1	2	operacion	comision trf otros bcos	143	5	0
62903	28335442929	28335442929	2019-08-15 22:26:35.438547+00	2019-01-08	-100	1	2	operacion	cce/recargo tx alto valor	143	5	0
62904	00857280033	00857280033	2019-08-15 22:26:35.438547+00	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
62905	00872790019	00872790019	2019-08-15 22:26:35.438547+00	2019-01-08	-912	1	2	operacion	compra pos cta/cte hogar plaza	143	5	0
62906	00857280082	00857280082	2019-08-15 22:26:35.438547+00	2019-01-08	-800	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
62907	40001064374	40001064374	2019-08-15 22:26:35.438547+00	2019-01-08	-5626.5	1	2	operacion	compra pos cta/cte	143	5	0
62908	40001480280	40001480280	2019-08-15 22:26:35.438547+00	2019-01-08	-1500	1	2	operacion	compra pos cta/cte	143	5	0
62909	00823750046	00823750046	2019-08-15 22:26:35.438547+00	2019-01-08	-4199.25	1	2	operacion	compra pos cta/cte inversiones awm	143	5	0
62910	00823494739	00823494739	2019-08-15 22:26:35.438547+00	2019-01-08	-950	1	2	operacion	compra pos cta/cte	143	5	0
62911	00919010849	00919010849	2019-08-15 22:26:35.438547+00	2019-01-09	-500	1	2	operacion	banesco pago movil	143	5	0
62912	00919010849	00919010849	2019-08-15 22:26:35.438547+00	2019-01-09	-1.5	1	2	operacion	banesco pago movil	143	5	0
62913	00914358191	00914358191	2019-08-15 22:26:35.438547+00	2019-01-09	-4248	1	2	operacion	compra pos cta/cte	143	5	0
62914	00917335943	00917335943	2019-08-15 22:26:35.438547+00	2019-01-09	-575	1	2	operacion	compra pos cta/cte	143	5	0
62915	00948890048	00948890048	2019-08-15 22:26:35.438547+00	2019-01-09	-2450	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
62916	00972790047	00972790047	2019-08-15 22:26:35.438547+00	2019-01-09	-642	1	2	operacion	compra pos cta/cte hogar plaza	143	5	0
62917	00920331382	00920331382	2019-08-15 22:26:35.438547+00	2019-01-09	-450	1	2	operacion	compra pos cta/cte	143	5	0
62918	00978890027	00978890027	2019-08-15 22:26:35.438547+00	2019-01-09	-8991	1	2	operacion	compra pos cta/cte maggies	143	5	0
62919	00188610398	00188610398	2019-08-15 22:26:35.438547+00	2019-01-10	-478.600006	1	2	operacion	movistar cargo c/cta.	143	5	0
62920	01012678693	01012678693	2019-08-15 22:26:35.438547+00	2019-01-10	-525	1	2	operacion	compra pos cta/cte	143	5	0
62921	01072050030	01072050030	2019-08-15 22:26:35.438547+00	2019-01-10	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	143	5	0
62922	01078890119	01078890119	2019-08-15 22:26:35.438547+00	2019-01-10	-642	1	2	operacion	compra pos cta/cte maggies	143	5	0
62923	01119266959	01119266959	2019-08-15 22:26:35.438547+00	2019-01-11	-22000	1	2	operacion	banesco pago movil	143	5	0
62924	01119266959	01119266959	2019-08-15 22:26:35.438547+00	2019-01-11	-66	1	2	operacion	banesco pago movil	143	5	0
62925	02118008007	02118008007	2019-08-15 22:26:35.438547+00	2019-01-11	24500	1	1	operacion	trans.ctas	143	5	0
62926	01172790007	01172790007	2019-08-15 22:26:35.438547+00	2019-01-11	-280	1	2	operacion	compra pos cta/cte hogar plaza	143	5	0
62927	01172790038	01172790038	2019-08-15 22:26:35.438547+00	2019-01-11	-724	1	2	operacion	compra pos cta/cte hogar plaza	143	5	0
62928	01120335023	01120335023	2019-08-15 22:26:35.438547+00	2019-01-11	-1150	1	2	operacion	compra pos cta/cte	143	5	0
62929	84705545687	84705545687	2019-08-15 22:26:35.438547+00	2019-01-14	2000	1	1	operacion	banesco pago movil	143	5	0
62930	01419586556	01419586556	2019-08-15 22:26:35.438547+00	2019-01-14	-25000	1	2	operacion	banesco pago movil	143	5	0
62931	01419586556	01419586556	2019-08-15 22:26:35.438547+00	2019-01-14	-75	1	2	operacion	banesco pago movil	143	5	0
62932	01419586617	01419586617	2019-08-15 22:26:35.438547+00	2019-01-14	-4500	1	2	operacion	banesco pago movil	143	5	0
62933	01419586617	01419586617	2019-08-15 22:26:35.438547+00	2019-01-14	-13.5	1	2	operacion	banesco pago movil	143	5	0
62934	01419586711	01419586711	2019-08-15 22:26:35.438547+00	2019-01-14	-500	1	2	operacion	banesco pago movil	143	5	0
62935	01419586711	01419586711	2019-08-15 22:26:35.438547+00	2019-01-14	-1.5	1	2	operacion	banesco pago movil	143	5	0
62936	01219410111	01219410111	2019-08-15 22:26:35.438547+00	2019-01-14	-2.42000008	1	2	operacion	com. banesco pago movil	143	5	0
62937	01219410154	01219410154	2019-08-15 22:26:35.438547+00	2019-01-14	-550	1	2	operacion	banesco pago movil	143	5	0
62938	01219410154	01219410154	2019-08-15 22:26:35.438547+00	2019-01-14	-1.64999998	1	2	operacion	banesco pago movil	143	5	0
62939	02123164465	02123164465	2019-08-15 22:26:35.438547+00	2019-01-14	230000	1	1	operacion	trans.ctas	143	5	0
62940	02123225085	02123225085	2019-08-15 22:26:35.438547+00	2019-01-14	-7759.35986	1	2	operacion	trans.ctas	143	5	0
62941	01214070130	01214070130	2019-08-15 22:26:35.438547+00	2019-01-14	-1100	1	2	operacion	compra pos cta/cte	143	5	0
62942	40001208628	40001208628	2019-08-15 22:26:35.438547+00	2019-01-14	-1000	1	2	operacion	compra pos cta/cte	143	5	0
62943	01219174026	01219174026	2019-08-15 22:26:35.438547+00	2019-01-14	-1700	1	2	operacion	compra pos cta/cte	143	5	0
62944	01478890042	01478890042	2019-08-15 22:26:35.438547+00	2019-01-14	-784	1	2	operacion	compra pos cta/cte maggies	143	5	0
62945	01405460099	01405460099	2019-08-15 22:26:35.438547+00	2019-01-14	-3970	1	2	operacion	compra pos cta/cte prolicor pampatar	143	5	0
62946	01405460100	01405460100	2019-08-15 22:26:35.438547+00	2019-01-14	-970	1	2	operacion	compra pos cta/cte prolicor pampatar	143	5	0
62947	02952623593	02952623593	2019-08-15 22:26:35.438547+00	2019-01-15	-14.29	1	2	operacion	pago cantv	143	5	0
62948	02952627091	02952627091	2019-08-15 22:26:35.438547+00	2019-01-15	-14.2200003	1	2	operacion	pago cantv	143	5	0
62949	01519636220	01519636220	2019-08-15 22:26:35.438547+00	2019-01-15	-5000	1	2	operacion	banesco pago movil	143	5	0
62950	01519636220	01519636220	2019-08-15 22:26:35.438547+00	2019-01-15	-15	1	2	operacion	banesco pago movil	143	5	0
62951	01519619854	01519619854	2019-08-15 22:26:35.438547+00	2019-01-15	-20000	1	2	operacion	banesco pago movil	143	5	0
62952	01519619854	01519619854	2019-08-15 22:26:35.438547+00	2019-01-15	-60	1	2	operacion	banesco pago movil	143	5	0
62953	01519625026	01519625026	2019-08-15 22:26:35.438547+00	2019-01-15	-5000	1	2	operacion	banesco pago movil	143	5	0
62954	01519625026	01519625026	2019-08-15 22:26:35.438547+00	2019-01-15	-15	1	2	operacion	banesco pago movil	143	5	0
62955	40001433624	40001433624	2019-08-15 22:26:35.438547+00	2019-01-15	-45000	1	2	operacion	compra pos cta/cte	143	5	0
62956	01557280005	01557280005	2019-08-15 22:26:35.438547+00	2019-01-15	-2375	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
62957	10744921641	10744921641	2019-08-15 22:26:35.438547+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	143	5	0
62958	10744921641	10744921641	2019-08-15 22:26:35.438547+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	143	5	0
62959	10744658893	10744658893	2019-08-15 22:26:35.438547+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	143	5	0
62960	10744658893	10744658893	2019-08-15 22:26:35.438547+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	143	5	0
62961	10744675788	10744675788	2019-08-15 22:26:35.438547+00	2019-01-16	-508.299988	1	2	operacion	ptc pago tdc otros bancos     0116	143	5	0
62962	10744675788	10744675788	2019-08-15 22:26:35.438547+00	2019-01-16	-0.0500000007	1	2	operacion	comision ptc otros bcos	143	5	0
62963	23451592929	23451592929	2019-08-15 22:26:35.438547+00	2019-01-16	-35000	1	2	operacion	trf transfer/otros bancos     0115	143	5	0
62964	23451592929	23451592929	2019-08-15 22:26:35.438547+00	2019-01-16	-3.5	1	2	operacion	comision trf otros bcos	143	5	0
62965	23451592929	23451592929	2019-08-15 22:26:35.438547+00	2019-01-16	-100	1	2	operacion	cce/recargo tx alto valor	143	5	0
62966	01628260004	01628260004	2019-08-15 22:26:35.438547+00	2019-01-16	-600	1	2	operacion	compra pos cta/cte pasteleria charlies	143	5	0
62967	01612603817	01612603817	2019-08-15 22:26:35.438547+00	2019-01-16	-1150	1	2	operacion	compra pos cta/cte	143	5	0
62968	01624530118	01624530118	2019-08-15 22:26:35.438547+00	2019-01-16	-6935	1	2	operacion	compra pos cta/cte fressier	143	5	0
62969	01621830999	01621830999	2019-08-15 22:26:35.438547+00	2019-01-16	-2872.95996	1	2	operacion	compra pos cta/cte	143	5	0
62970	10751757933	10751757933	2019-08-15 22:26:35.438547+00	2019-01-17	-10000	1	2	operacion	trf transfer/otros bancos     0174	143	5	0
62971	10751757933	10751757933	2019-08-15 22:26:35.438547+00	2019-01-17	-1	1	2	operacion	comision trf otros bcos	143	5	0
62972	84705985428	84705985428	2019-08-15 22:26:35.438547+00	2019-01-17	15000	1	1	operacion	banesco pago movil	143	5	0
62973	01719875599	01719875599	2019-08-15 22:26:35.438547+00	2019-01-17	-250	1	2	operacion	banesco pago movil	143	5	0
62974	01719875599	01719875599	2019-08-15 22:26:35.438547+00	2019-01-17	-0.75	1	2	operacion	banesco pago movil	143	5	0
62975	39927655929	39927655929	2019-08-15 22:26:35.438547+00	2019-01-17	-33650	1	2	operacion	trans.ctas	143	5	0
62976	01712260004	01712260004	2019-08-15 22:26:35.438547+00	2019-01-17	-28500	1	2	operacion	compra pos cta/cte solovision	143	5	0
62977	84705116488	84705116488	2019-08-15 22:26:35.438547+00	2019-01-18	15000	1	1	operacion	banesco pago movil	143	5	0
62978	02137045016	02137045016	2019-08-15 22:26:35.438547+00	2019-01-21	55000	1	1	operacion	trans.ctas	143	5	0
62979	02120458568	02120458568	2019-08-15 22:26:35.438547+00	2019-01-21	-1900	1	2	operacion	compra pos cta/cte	143	5	0
62980	21206669929	21206669929	2019-08-15 22:26:35.438547+00	2019-01-22	-30000	1	2	operacion	trf transfer/otros bancos     0115	143	5	0
62981	21206669929	21206669929	2019-08-15 22:26:35.438547+00	2019-01-22	-3	1	2	operacion	comision trf otros bcos	143	5	0
62982	21206669929	21206669929	2019-08-15 22:26:35.438547+00	2019-01-22	-100	1	2	operacion	cce/recargo tx alto valor	143	5	0
62983	02220292636	02220292636	2019-08-15 22:26:35.438547+00	2019-01-22	-350	1	2	operacion	banesco pago movil	143	5	0
62984	02220292636	02220292636	2019-08-15 22:26:35.438547+00	2019-01-22	-1.04999995	1	2	operacion	banesco pago movil	143	5	0
62985	02320437544	02320437544	2019-08-15 22:26:35.438547+00	2019-01-23	-600	1	2	operacion	banesco pago movil	143	5	0
62986	02320422903	02320422903	2019-08-15 22:26:35.438547+00	2019-01-23	-500	1	2	operacion	banesco pago movil	143	5	0
62987	02372050015	02372050015	2019-08-15 22:26:35.438547+00	2019-01-23	-2200	1	2	operacion	compra pos cta/cte est servicios los rob	143	5	0
62988	00000115774	00000115774	2019-08-15 22:26:35.438547+00	2019-01-25	100000	1	1	operacion	trf desde otro bco  00000000000000761564 0105	143	5	0
62989	02820937077	02820937077	2019-08-15 22:26:35.438547+00	2019-01-28	-30000	1	2	operacion	banesco pago movil	143	5	0
62990	02820937077	02820937077	2019-08-15 22:26:35.438547+00	2019-01-28	-90	1	2	operacion	banesco pago movil	143	5	0
62991	02672790049	02672790049	2019-08-15 22:26:35.438547+00	2019-01-28	-3861	1	2	operacion	compra pos cta/cte hogar plaza	143	5	0
62992	02814597731	02814597731	2019-08-15 22:26:35.438547+00	2019-01-28	-500	1	2	operacion	compra pos cta/cte	143	5	0
62993	02921057358	02921057358	2019-08-15 22:26:35.438547+00	2019-01-29	-30000	1	2	operacion	banesco pago movil	143	5	0
62994	02921057358	02921057358	2019-08-15 22:26:35.438547+00	2019-01-29	-90	1	2	operacion	banesco pago movil	143	5	0
62995	02151475233	02151475233	2019-08-15 22:26:35.438547+00	2019-01-29	-50911.3281	1	2	operacion	trans.ctas	143	5	0
62996	02912882560	02912882560	2019-08-15 22:26:35.438547+00	2019-01-29	-500	1	2	operacion	compra pos cta/cte	143	5	0
62997	02972050051	02972050051	2019-08-15 22:26:35.438547+00	2019-01-29	-3200	1	2	operacion	compra pos cta/cte est servicios los rob	143	5	0
62998	84705341070	84705341070	2019-08-15 22:26:35.438547+00	2019-01-30	15000	1	1	operacion	banesco pago movil	143	5	0
62999	03021297865	03021297865	2019-08-15 22:26:35.438547+00	2019-01-30	-500	1	2	operacion	banesco pago movil	143	5	0
63000	03021297865	03021297865	2019-08-15 22:26:35.438547+00	2019-01-30	-1.5	1	2	operacion	banesco pago movil	143	5	0
63001	03021283394	03021283394	2019-08-15 22:26:35.438547+00	2019-01-30	-3000	1	2	operacion	banesco pago movil	143	5	0
63002	02153741862	02153741862	2019-08-15 22:26:35.438547+00	2019-01-30	-30000	1	2	operacion	trans.ctas	143	5	0
63003	03121389130	03121389130	2019-08-15 22:26:35.438547+00	2019-01-31	-30000	1	2	operacion	banesco pago movil	143	5	0
63004	03121389130	03121389130	2019-08-15 22:26:35.438547+00	2019-01-31	-90	1	2	operacion	banesco pago movil	143	5	0
63005	02156183145	02156183145	2019-08-15 22:26:35.438547+00	2019-01-31	300000	1	1	operacion	trans.ctas	143	5	0
63006	02157086977	02157086977	2019-08-15 22:26:35.438547+00	2019-01-31	-40000	1	2	operacion	trans.ctas	143	5	0
63007	00000000000	00000000000	2019-08-15 22:26:35.438547+00	2019-01-31	-0.170000002	1	2	operacion	intereses por sobregiro	143	5	0
63008	00000000000	00000000000	2019-08-15 22:26:35.438547+00	2019-01-31	-2.42000008	1	2	operacion	com.serv.mtto cta	143	5	0
63009	00000000000	00000000000	2019-08-15 22:26:35.438547+00	2019-01-31	-4.84000015	1	2	operacion	emision de estado de cuenta	143	5	0
63010	00000000000	00000000000	2019-08-15 22:26:35.438547+00	2019-01-31	0.50999999	1	1	operacion	intereses	143	5	0
63011	03119277959	03119277959	2019-08-15 22:26:35.438547+00	2019-01-31	-10695	1	2	operacion	compra pos cta/cte	143	5	0
63012	03119985260	03119985260	2019-08-15 22:26:35.438547+00	2019-01-31	-3000	1	2	operacion	compra pos cta/cte	143	5	0
63013	00000000403	00000000403	2019-08-15 22:26:35.438547+00	2019-01-31	-3760	1	2	operacion	compra pos cta/cte	143	5	0
63014	301130916	301130916	2019-08-15 22:27:00.65782+00	2019-03-01	-1000	1	2	operacion	retiro de pos catsw	144	5	0
63015	804588	804588	2019-08-15 22:27:00.65782+00	2019-03-01	15000	1	1	operacion	abono pago movil bnc	144	5	0
63016	814796	814796	2019-08-15 22:27:00.65782+00	2019-03-01	6600	1	1	operacion	abono pago movil bnc	144	5	0
63017	141642738	141642738	2019-08-15 22:27:00.65782+00	2019-03-01	-2000	1	2	operacion	retiro tdd taquilla	144	5	0
63018	821273	821273	2019-08-15 22:27:00.65782+00	2019-03-01	10000	1	1	operacion	abono pago movil bnc	144	5	0
63019	853333	853333	2019-08-15 22:27:00.65782+00	2019-03-02	10000	1	1	operacion	abono pago movil bnc	144	5	0
63020	302165140	302165140	2019-08-15 22:27:00.65782+00	2019-03-02	-3400	1	2	operacion	retiro de pos catsw	144	5	0
63021	302194314	302194314	2019-08-15 22:27:00.65782+00	2019-03-02	-900	1	2	operacion	retiro de pos catsw	144	5	0
63022	302200325	302200325	2019-08-15 22:27:00.65782+00	2019-03-02	-11200	1	2	operacion	retiro de pos catsw	144	5	0
63023	304193915	304193915	2019-08-15 22:27:00.65782+00	2019-03-04	-8800	1	2	operacion	retiro de pos catsw	144	5	0
63024	2988907	2988907	2019-08-15 22:27:00.65782+00	2019-03-05	-9000	1	2	operacion	cargo pago movil bnc	144	5	0
63025	2988907	2988907	2019-08-15 22:27:00.65782+00	2019-03-05	-27	1	2	operacion	comisi?n pago movil	144	5	0
63026	314173824	314173824	2019-08-15 22:27:00.65782+00	2019-03-14	-2000	1	2	operacion	retiro de pos catsw	144	5	0
63027	314222023	314222023	2019-08-15 22:27:00.65782+00	2019-03-14	-7480	1	2	operacion	retiro de pos catsw	144	5	0
63028	302020	302020	2019-08-15 22:27:00.65782+00	2019-03-20	15000	1	1	operacion	abono pago movil bnc	144	5	0
63029	320142154	320142154	2019-08-15 22:27:00.65782+00	2019-03-20	-7100	1	2	operacion	retiro de pos catsw	144	5	0
63030	320142246	320142246	2019-08-15 22:27:00.65782+00	2019-03-20	-4200	1	2	operacion	retiro de pos catsw	144	5	0
63031	320202417	320202417	2019-08-15 22:27:00.65782+00	2019-03-20	-1200	1	2	operacion	retiro de pos catsw	144	5	0
63032	321121922	321121922	2019-08-15 22:27:00.65782+00	2019-03-21	-2000	1	2	operacion	retiro de pos catsw	144	5	0
63033	321144620	321144620	2019-08-15 22:27:00.65782+00	2019-03-21	-1000	1	2	operacion	retiro de pos catsw	144	5	0
63034	0	0	2019-08-15 22:27:00.65782+00	2019-03-31	126.059998	1	1	operacion	ints. mensual de su cuenta	144	5	0
69012	000052500491977	000052500491977	2019-08-19 20:56:05.142835+00	2019-01-16	-3.08999991	1	2		comision por recepcion servicios especiales	130	1	0
69013	000052300491977	000052300491977	2019-08-19 20:56:05.142835+00	2019-01-16	-30960.5703	1	2		orden de pago segun nota	130	1	0
69014	000084405921567	000084405921567	2019-08-19 20:56:05.142835+00	2019-01-16	-45	1	2		comision pago movil interbancario	130	1	0
69015	000084705921567	000084705921567	2019-08-19 20:56:05.142835+00	2019-01-16	-15000	1	2		pago movil interbancario	130	1	0
69016	000023900488948	000023900488948	2019-08-19 20:56:05.142835+00	2019-01-16	-100	1	2		recargo comision bcv res 10	130	1	0
69017	000052500488948	000052500488948	2019-08-19 20:56:05.142835+00	2019-01-16	-7	1	2		comision por recepcion servicios especiales	130	1	0
69018	000052300488948	000052300488948	2019-08-19 20:56:05.142835+00	2019-01-16	-70000	1	2		orden de pago segun nota	130	1	0
69019	000025572361444	000025572361444	2019-08-19 20:56:05.142835+00	2019-01-16	-98000	1	2		pago a terceros via internet	130	1	0
69020	000025572359437	000025572359437	2019-08-19 20:56:05.142835+00	2019-01-16	-98000	1	2		pago a terceros via internet	130	1	0
69021	000047900042282	000047900042282	2019-08-19 20:56:05.142835+00	2019-01-16	600000	1	1		pago a proveedores en linea	130	1	0
69022	000052537177489	000052537177489	2019-08-19 20:56:05.142835+00	2019-01-16	-12.0799999	1	2		comision por recepcion servicios especiales	130	1	0
69023	000034437177489	000034437177489	2019-08-19 20:56:05.142835+00	2019-01-16	-509	1	2		pago tarjetas de credito otros bancos	130	1	0
69024	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-16	0.0700000003	1	1		abono de intereses	130	1	0
69025	000098200760375	000098200760375	2019-08-19 20:56:05.142835+00	2019-01-16	-1890	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69026	000098200432333	000098200432333	2019-08-19 20:56:05.142835+00	2019-01-16	-23800	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69027	000098200024991	000098200024991	2019-08-19 20:56:05.142835+00	2019-01-17	-80000	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69028	000098200099525	000098200099525	2019-08-19 20:56:05.142835+00	2019-01-17	-1515	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69029	000084405985428	000084405985428	2019-08-19 20:56:05.142835+00	2019-01-17	-45	1	2		comision pago movil interbancario	130	1	0
69030	000084705985428	000084705985428	2019-08-19 20:56:05.142835+00	2019-01-17	-15000	1	2		pago movil interbancario	130	1	0
69031	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-17	0.0299999993	1	1		abono de intereses	130	1	0
69032	000098200634905	000098200634905	2019-08-19 20:56:05.142835+00	2019-01-17	-978	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69033	000098200618256	000098200618256	2019-08-19 20:56:05.142835+00	2019-01-17	-17245	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69034	000098200390911	000098200390911	2019-08-19 20:56:05.142835+00	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69035	000084405116488	000084405116488	2019-08-19 20:56:05.142835+00	2019-01-18	-45	1	2		comision pago movil interbancario	130	1	0
69036	000084705116488	000084705116488	2019-08-19 20:56:05.142835+00	2019-01-18	-15000	1	2		pago movil interbancario	130	1	0
69037	000098200016131	000098200016131	2019-08-19 20:56:05.142835+00	2019-01-18	-3275	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69038	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-18	0.0299999993	1	1		abono de intereses	130	1	0
69039	000098200676766	000098200676766	2019-08-19 20:56:05.142835+00	2019-01-18	-978	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69040	000098200313473	000098200313473	2019-08-19 20:56:05.142835+00	2019-01-18	-2450	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69041	000084405319580	000084405319580	2019-08-19 20:56:05.142835+00	2019-01-21	-18	1	2		comision pago movil interbancario	130	1	0
69042	000084705319580	000084705319580	2019-08-19 20:56:05.142835+00	2019-01-21	-6000	1	2		pago movil interbancario	130	1	0
69043	000098200097701	000098200097701	2019-08-19 20:56:05.142835+00	2019-01-21	-1100	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69044	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-21	0.0299999993	1	1		abono de intereses	130	1	0
69045	000075001475584	000075001475584	2019-08-19 20:56:05.142835+00	2019-01-21	-6600	1	2		consumo tarjeta de pago abra 24	130	1	0
69046	000098200000643	000098200000643	2019-08-19 20:56:05.142835+00	2019-01-21	-9950	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69047	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-21	0.00999999978	1	1		abono de intereses	130	1	0
69048	000098200033811	000098200033811	2019-08-19 20:56:05.142835+00	2019-01-21	-1800	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69049	000098200020903	000098200020903	2019-08-19 20:56:05.142835+00	2019-01-21	-3000	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69050	000098200002139	000098200002139	2019-08-19 20:56:05.142835+00	2019-01-21	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69051	000098200364705	000098200364705	2019-08-19 20:56:05.142835+00	2019-01-21	-34049	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69052	000075002458359	000075002458359	2019-08-19 20:56:05.142835+00	2019-01-21	-3550	1	2		consumo tarjeta de pago abra 24	130	1	0
69053	000098200763075	000098200763075	2019-08-19 20:56:05.142835+00	2019-01-21	-2429.61011	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69054	000098200584507	000098200584507	2019-08-19 20:56:05.142835+00	2019-01-21	-3980	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69055	000084405321668	000084405321668	2019-08-19 20:56:05.142835+00	2019-01-21	-27	1	2		comision pago movil interbancario	130	1	0
69056	000084705321668	000084705321668	2019-08-19 20:56:05.142835+00	2019-01-21	-9000	1	2		pago movil interbancario	130	1	0
69057	000098200621417	000098200621417	2019-08-19 20:56:05.142835+00	2019-01-22	-1900	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69058	000098200332362	000098200332362	2019-08-19 20:56:05.142835+00	2019-01-22	-1646	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69059	000098200521548	000098200521548	2019-08-19 20:56:05.142835+00	2019-01-22	-2215.52002	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69060	000047900096455	000047900096455	2019-08-19 20:56:05.142835+00	2019-01-24	250000	1	1		pago a proveedores en linea	130	1	0
69061	000098200406895	000098200406895	2019-08-19 20:56:05.142835+00	2019-01-24	-2200	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69062	000098200003454	000098200003454	2019-08-19 20:56:05.142835+00	2019-01-24	-4400	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69063	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-24	0.0399999991	1	1		abono de intereses	130	1	0
69064	000023900761564	000023900761564	2019-08-19 20:56:05.142835+00	2019-01-24	-100	1	2		recargo comision bcv res 10	130	1	0
69065	000052500761564	000052500761564	2019-08-19 20:56:05.142835+00	2019-01-24	-10	1	2		comision por recepcion servicios especiales	130	1	0
69066	000052300761564	000052300761564	2019-08-19 20:56:05.142835+00	2019-01-24	-100000	1	2		orden de pago segun nota	130	1	0
69067	000084403743636	000084403743636	2019-08-19 20:56:05.142835+00	2019-01-24	-45	1	2		comision pago movil interbancario	130	1	0
69068	000084703743636	000084703743636	2019-08-19 20:56:05.142835+00	2019-01-24	-15000	1	2		pago movil interbancario	130	1	0
69069	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-25	0.159999996	1	1		abono de intereses	130	1	0
69070	000047900030886	000047900030886	2019-08-19 20:56:05.142835+00	2019-01-25	513000	1	1		pago a proveedores en linea	130	1	0
69071	000098200500822	000098200500822	2019-08-19 20:56:05.142835+00	2019-01-25	-1650	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69072	000098200019916	000098200019916	2019-08-19 20:56:05.142835+00	2019-01-25	-17610	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69073	000098200700070	000098200700070	2019-08-19 20:56:05.142835+00	2019-01-25	-2650	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69074	000084405829027	000084405829027	2019-08-19 20:56:05.142835+00	2019-01-25	-30	1	2		comision pago movil interbancario	130	1	0
69075	000084705829027	000084705829027	2019-08-19 20:56:05.142835+00	2019-01-25	-10000	1	2		pago movil interbancario	130	1	0
69076	000052500907082	000052500907082	2019-08-19 20:56:05.142835+00	2019-01-25	-0.0399999991	1	2		comision por recepcion servicios especiales	130	1	0
69077	000052300907082	000052300907082	2019-08-19 20:56:05.142835+00	2019-01-25	-400	1	2		orden de pago segun nota	130	1	0
69078	000052500907081	000052500907081	2019-08-19 20:56:05.142835+00	2019-01-25	-0.0399999991	1	2		comision por recepcion servicios especiales	130	1	0
69079	000052300907081	000052300907081	2019-08-19 20:56:05.142835+00	2019-01-25	-400	1	2		orden de pago segun nota	130	1	0
69080	000098200399789	000098200399789	2019-08-19 20:56:05.142835+00	2019-01-25	-2980.23999	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69081	000098200000381	000098200000381	2019-08-19 20:56:05.142835+00	2019-01-25	-49858.6992	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69082	000084405777779	000084405777779	2019-08-19 20:56:05.142835+00	2019-01-25	-2.0999999	1	2		comision pago movil interbancario	130	1	0
69083	000084705777779	000084705777779	2019-08-19 20:56:05.142835+00	2019-01-25	-700	1	2		pago movil interbancario	130	1	0
69084	000098200139921	000098200139921	2019-08-19 20:56:05.142835+00	2019-01-28	-2000	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69085	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-28	0.140000001	1	1		abono de intereses	130	1	0
69086	000098200689550	000098200689550	2019-08-19 20:56:05.142835+00	2019-01-28	-12600	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69087	000098200817491	000098200817491	2019-08-19 20:56:05.142835+00	2019-01-28	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69088	000098200817361	000098200817361	2019-08-19 20:56:05.142835+00	2019-01-28	-7200	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69089	000023900007290	000023900007290	2019-08-19 20:56:05.142835+00	2019-01-28	-100	1	2		recargo comision bcv res 10	130	1	0
69090	000052500007290	000052500007290	2019-08-19 20:56:05.142835+00	2019-01-28	-30	1	2		comision por recepcion servicios especiales	130	1	0
69091	000052300007290	000052300007290	2019-08-19 20:56:05.142835+00	2019-01-28	-300000	1	2		orden de pago segun nota	130	1	0
69092	000084405930757	000084405930757	2019-08-19 20:56:05.142835+00	2019-01-28	-24	1	2		comision pago movil interbancario	130	1	0
69093	000084705930757	000084705930757	2019-08-19 20:56:05.142835+00	2019-01-28	-8000	1	2		pago movil interbancario	130	1	0
69094	000098200932648	000098200932648	2019-08-19 20:56:05.142835+00	2019-01-28	-3690	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69095	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-28	0.0199999996	1	1		abono de intereses	130	1	0
69096	000098200000712	000098200000712	2019-08-19 20:56:05.142835+00	2019-01-28	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69097	000023900160932	000023900160932	2019-08-19 20:56:05.142835+00	2019-01-28	-100	1	2		recargo comision bcv res 10	130	1	0
69098	000052500160932	000052500160932	2019-08-19 20:56:05.142835+00	2019-01-28	-17.5	1	2		comision por recepcion servicios especiales	130	1	0
69099	000052300160932	000052300160932	2019-08-19 20:56:05.142835+00	2019-01-28	-175000	1	2		orden de pago segun nota	130	1	0
69100	000098200000778	000098200000778	2019-08-19 20:56:05.142835+00	2019-01-29	-3500	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69101	000084405227299	000084405227299	2019-08-19 20:56:05.142835+00	2019-01-29	-1.20000005	1	2		comision pago movil interbancario	130	1	0
69102	000084705227299	000084705227299	2019-08-19 20:56:05.142835+00	2019-01-29	-400	1	2		pago movil interbancario	130	1	0
69103	000084405221442	000084405221442	2019-08-19 20:56:05.142835+00	2019-01-29	-15	1	2		comision pago movil interbancario	130	1	0
69104	000084705221442	000084705221442	2019-08-19 20:56:05.142835+00	2019-01-29	-5000	1	2		pago movil interbancario	130	1	0
69105	000098200784898	000098200784898	2019-08-19 20:56:05.142835+00	2019-01-29	-1000	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69106	000098200867941	000098200867941	2019-08-19 20:56:05.142835+00	2019-01-29	-3400	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69107	000098200862380	000098200862380	2019-08-19 20:56:05.142835+00	2019-01-29	-1999	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69108	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-29	0.00999999978	1	1		abono de intereses	130	1	0
69109	000000000000000	000000000000000	2019-08-19 20:56:05.142835+00	2019-01-30	0.00999999978	1	1		abono de intereses	130	1	0
69110	000075001656579	000075001656579	2019-08-19 20:56:05.142835+00	2019-01-30	-1125	1	2		consumo tarjeta de pago abra 24	130	1	0
69111	000098200000226	000098200000226	2019-08-19 20:56:05.142835+00	2019-01-30	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69112	000084405341070	000084405341070	2019-08-19 20:56:05.142835+00	2019-01-30	-45	1	2		comision pago movil interbancario	130	1	0
69113	000084705341070	000084705341070	2019-08-19 20:56:05.142835+00	2019-01-30	-15000	1	2		pago movil interbancario	130	1	0
69114	000084705548172	000084705548172	2019-08-19 20:56:05.142835+00	2019-01-31	-1000	1	2		pago movil interbancario	130	1	0
69115	000098200000341	000098200000341	2019-08-19 20:56:05.142835+00	2019-01-31	-1241	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69116	000098200138854	000098200138854	2019-08-19 20:56:05.142835+00	2019-01-31	-5300	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69117	000098200155784	000098200155784	2019-08-19 20:56:05.142835+00	2019-01-31	-800	1	2		consumo tarjeta llave mercantil maestro nac.	130	1	0
69118	000075001042219	000075001042219	2019-08-19 20:56:05.142835+00	2019-01-31	-800	1	2		consumo tarjeta de pago abra 24	130	1	0
69119	000071600000000	000071600000000	2019-08-19 20:56:05.142835+00	2019-01-31	-4.84000015	1	2		emision de estados de cuenta	130	1	0
69120	000084405548172	000084405548172	2019-08-19 20:56:05.142835+00	2019-01-31	-3	1	2		comision pago movil interbancario	130	1	0
69338	06657280071	06657280071	2019-08-20 21:23:38.354222+00	2019-03-07	-1000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69339	06618634510	06618634510	2019-08-20 21:23:38.354222+00	2019-03-07	-1650	1	2	operacion	compra pos cta/cte	143	5	0
69340	06619950909	06619950909	2019-08-20 21:23:38.354222+00	2019-03-07	-31400	1	2	operacion	compra pos cta/cte	143	5	0
69341	00000000804	00000000804	2019-08-20 21:23:38.354222+00	2019-03-08	-19448	1	2	operacion	compra pos cta/cte	143	5	0
69342	06757280012	06757280012	2019-08-20 21:23:38.354222+00	2019-03-08	-3900	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69343	06720308817	06720308817	2019-08-20 21:23:38.354222+00	2019-03-08	-1500	1	2	operacion	compra pos cta/cte	143	5	0
69344	06720896742	06720896742	2019-08-20 21:23:38.354222+00	2019-03-08	-3300	1	2	operacion	compra pos cta/cte	143	5	0
69345	06826330975	06826330975	2019-08-20 21:23:38.354222+00	2019-03-11	-1400	1	2	operacion	banesco pago movil	143	5	0
69121	301130916	301130916	2019-08-19 20:56:12.063943+00	2019-03-01	-1000	1	2	operacion	retiro de pos catsw	131	1	0
69122	804588	804588	2019-08-19 20:56:12.063943+00	2019-03-01	15000	1	1	operacion	abono pago movil bnc	131	1	0
69123	814796	814796	2019-08-19 20:56:12.063943+00	2019-03-01	6600	1	1	operacion	abono pago movil bnc	131	1	0
69124	141642738	141642738	2019-08-19 20:56:12.063943+00	2019-03-01	-2000	1	2	operacion	retiro tdd taquilla	131	1	0
69125	821273	821273	2019-08-19 20:56:12.063943+00	2019-03-01	10000	1	1	operacion	abono pago movil bnc	131	1	0
69126	853333	853333	2019-08-19 20:56:12.063943+00	2019-03-02	10000	1	1	operacion	abono pago movil bnc	131	1	0
69127	302165140	302165140	2019-08-19 20:56:12.063943+00	2019-03-02	-3400	1	2	operacion	retiro de pos catsw	131	1	0
69128	302194314	302194314	2019-08-19 20:56:12.063943+00	2019-03-02	-900	1	2	operacion	retiro de pos catsw	131	1	0
69129	302200325	302200325	2019-08-19 20:56:12.063943+00	2019-03-02	-11200	1	2	operacion	retiro de pos catsw	131	1	0
69130	304193915	304193915	2019-08-19 20:56:12.063943+00	2019-03-04	-8800	1	2	operacion	retiro de pos catsw	131	1	0
69131	2988907	2988907	2019-08-19 20:56:12.063943+00	2019-03-05	-9000	1	2	operacion	cargo pago movil bnc	131	1	0
69132	2988907	2988907	2019-08-19 20:56:12.063943+00	2019-03-05	-27	1	2	operacion	comisi?n pago movil	131	1	0
69133	314173824	314173824	2019-08-19 20:56:12.063943+00	2019-03-14	-2000	1	2	operacion	retiro de pos catsw	131	1	0
69134	314222023	314222023	2019-08-19 20:56:12.063943+00	2019-03-14	-7480	1	2	operacion	retiro de pos catsw	131	1	0
69135	302020	302020	2019-08-19 20:56:12.063943+00	2019-03-20	15000	1	1	operacion	abono pago movil bnc	131	1	0
69136	320142154	320142154	2019-08-19 20:56:12.063943+00	2019-03-20	-7100	1	2	operacion	retiro de pos catsw	131	1	0
69137	320142246	320142246	2019-08-19 20:56:12.063943+00	2019-03-20	-4200	1	2	operacion	retiro de pos catsw	131	1	0
69138	320202417	320202417	2019-08-19 20:56:12.063943+00	2019-03-20	-1200	1	2	operacion	retiro de pos catsw	131	1	0
69139	321121922	321121922	2019-08-19 20:56:12.063943+00	2019-03-21	-2000	1	2	operacion	retiro de pos catsw	131	1	0
69140	321144620	321144620	2019-08-19 20:56:12.063943+00	2019-03-21	-1000	1	2	operacion	retiro de pos catsw	131	1	0
69141	0	0	2019-08-19 20:56:12.063943+00	2019-03-31	126.059998	1	1	operacion	ints. mensual de su cuenta	131	1	0
69346	07026358946	07026358946	2019-08-20 21:23:38.354222+00	2019-03-11	-82800	1	2	operacion	banesco pago movil	143	5	0
69347	06826339814	06826339814	2019-08-20 21:23:38.354222+00	2019-03-11	-2100	1	2	operacion	banesco pago movil	143	5	0
69348	06926342056	06926342056	2019-08-20 21:23:38.354222+00	2019-03-11	-2800	1	2	operacion	banesco pago movil	143	5	0
69349	06926345036	06926345036	2019-08-20 21:23:38.354222+00	2019-03-11	-2800	1	2	operacion	banesco pago movil	143	5	0
69350	31258349929	31258349929	2019-08-20 21:23:38.354222+00	2019-03-11	-32000	1	2	operacion	trans.ctas	143	5	0
69351	06864010066	06864010066	2019-08-20 21:23:38.354222+00	2019-03-11	-3300	1	2	operacion	compra pos cta/cte mc donald´s (sam-marg	143	5	0
69352	40001412888	40001412888	2019-08-20 21:23:38.354222+00	2019-03-11	-7800	1	2	operacion	compra pos cta/cte	143	5	0
69353	06860010115	06860010115	2019-08-20 21:23:38.354222+00	2019-03-11	-22710	1	2	operacion	compra pos cta/cte total wine (punta de	143	5	0
69354	00000001056	00000001056	2019-08-20 21:23:38.354222+00	2019-03-11	-31912	1	2	operacion	compra pos cta/cte	143	5	0
69355	06960010023	06960010023	2019-08-20 21:23:38.354222+00	2019-03-11	-48930	1	2	operacion	compra pos cta/cte total wine (punta de	143	5	0
69356	06972050036	06972050036	2019-08-20 21:23:38.354222+00	2019-03-11	-18410	1	2	operacion	compra pos cta/cte est servicios los rob	143	5	0
69357	07023900002	07023900002	2019-08-20 21:23:38.354222+00	2019-03-11	-1980	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69358	07072050080	07072050080	2019-08-20 21:23:38.354222+00	2019-03-11	-1550	1	2	operacion	compra pos cta/cte est servicios los rob	143	5	0
69359	07020820793	07020820793	2019-08-20 21:23:38.354222+00	2019-03-11	-10000	1	2	operacion	compra pos cta/cte	143	5	0
69360	40001354629	40001354629	2019-08-20 21:23:38.354222+00	2019-03-11	-16938.4297	1	2	operacion	compra pos cta/cte	143	5	0
69361	07126391467	07126391467	2019-08-20 21:23:38.354222+00	2019-03-12	-32000	1	2	operacion	banesco pago movil	143	5	0
69362	07126391489	07126391489	2019-08-20 21:23:38.354222+00	2019-03-12	-32000	1	2	operacion	banesco pago movil	143	5	0
69363	86130606929	86130606929	2019-08-20 21:23:38.354222+00	2019-03-12	-12000	1	2	operacion	trans.ctas	143	5	0
69364	53721580929	53721580929	2019-08-20 21:23:38.354222+00	2019-03-12	-37015	1	2	operacion	trans.ctas	143	5	0
69365	07111886662	07111886662	2019-08-20 21:23:38.354222+00	2019-03-12	-3500	1	2	operacion	compra pos cta/cte	143	5	0
69366	07116527646	07116527646	2019-08-20 21:23:38.354222+00	2019-03-12	-2600	1	2	operacion	compra pos cta/cte	143	5	0
69367	07120008319	07120008319	2019-08-20 21:23:38.354222+00	2019-03-12	-1600	1	2	operacion	compra pos cta/cte	143	5	0
69368	07120013845	07120013845	2019-08-20 21:23:38.354222+00	2019-03-12	-2250	1	2	operacion	compra pos cta/cte	143	5	0
69369	00000002976	00000002976	2019-08-20 21:23:38.354222+00	2019-03-12	-5430	1	2	operacion	compra pos cta/cte	143	5	0
69370	07122257093	07122257093	2019-08-20 21:23:38.354222+00	2019-03-12	-30000	1	2	operacion	compra pos cta/cte	143	5	0
69371	07122848892	07122848892	2019-08-20 21:23:38.354222+00	2019-03-12	-12000	1	2	operacion	compra pos cta/cte	143	5	0
69372	07226495489	07226495489	2019-08-20 21:23:38.354222+00	2019-03-13	-2800	1	2	operacion	banesco pago movil	143	5	0
69373	07226424737	07226424737	2019-08-20 21:23:38.354222+00	2019-03-13	-1400	1	2	operacion	banesco pago movil	143	5	0
69374	02232470932	02232470932	2019-08-20 21:23:38.354222+00	2019-03-13	-12500	1	2	operacion	trans.ctas	143	5	0
69375	07212316572	07212316572	2019-08-20 21:23:38.354222+00	2019-03-13	-2100	1	2	operacion	compra pos cta/cte	143	5	0
69376	00000003288	00000003288	2019-08-20 21:23:38.354222+00	2019-03-13	-21250	1	2	operacion	compra pos cta/cte	143	5	0
69377	07326672318	07326672318	2019-08-20 21:23:38.354222+00	2019-03-14	-13	1	2	operacion	com. banesco pago movil	143	5	0
69378	07326543974	07326543974	2019-08-20 21:23:38.354222+00	2019-03-14	-2800	1	2	operacion	banesco pago movil	143	5	0
69379	07370900012	07370900012	2019-08-20 21:23:38.354222+00	2019-03-14	-900	1	2	operacion	compra pos cta/cte nogales ca	143	5	0
69380	07323181419	07323181419	2019-08-20 21:23:38.354222+00	2019-03-14	-2700	1	2	operacion	compra pos cta/cte	143	5	0
69381	07323181852	07323181852	2019-08-20 21:23:38.354222+00	2019-03-14	-1400	1	2	operacion	compra pos cta/cte	143	5	0
69382	07426729861	07426729861	2019-08-20 21:23:38.354222+00	2019-03-15	-2000	1	2	operacion	banesco pago movil	143	5	0
69383	81918316929	81918316929	2019-08-20 21:23:38.354222+00	2019-03-15	-7050	1	2	operacion	trans.ctas	143	5	0
69384	00000002217	00000002217	2019-08-20 21:23:38.354222+00	2019-03-15	-27960	1	2	operacion	compra pos cta/cte	143	5	0
69385	07416225376	07416225376	2019-08-20 21:23:38.354222+00	2019-03-15	-2000	1	2	operacion	compra pos cta/cte	143	5	0
69142	0	0	2019-08-19 20:56:18.749821+00	2019-08-01	-296	1	2	operacion	comi. envio estado de cuenta	132	1	0
69143	0	0	2019-08-19 20:56:18.749821+00	2019-07-31	-833	1	2	operacion	comision de mantenimiento de c	132	1	0
69144	0	0	2019-08-19 20:56:18.749821+00	2019-03-29	-185.429993	1	2	operacion	comision de mantenimiento de c	132	1	0
69145	0	0	2019-08-19 20:56:18.749821+00	2019-03-22	-51.9199982	1	2	operacion	c.comi.env.edo.cta  c 22/03/19	132	1	0
69146	217970564	217970564	2019-08-19 20:56:18.749821+00	2019-03-20	-1500	1	2	operacion	pago tarj credito internet	132	1	0
69147	0	0	2019-08-19 20:56:18.749821+00	2019-03-01	-12.0799999	1	2	operacion	comi. envio estado de cuenta	132	1	0
69148	0	0	2019-08-19 20:56:18.749821+00	2019-04-30	-833	1	2	operacion	comision de mantenimiento de c	132	1	0
69149	230102353	230102353	2019-08-19 20:56:18.749821+00	2019-04-25	-35	1	2	operacion	comision por transferencia	132	1	0
69150	230102353	230102353	2019-08-19 20:56:18.749821+00	2019-04-25	-35000	1	2	operacion	te0230102353transf.banesco ban	132	1	0
69151	229546621	229546621	2019-08-19 20:56:18.749821+00	2019-04-24	-11308.2598	1	2	operacion	pago tarj credito internet	132	1	0
69152	0	0	2019-08-19 20:56:18.749821+00	2019-04-24	-296	1	2	operacion	comision envio estado de cta.	132	1	0
69153	0	0	2019-08-19 20:56:18.749821+00	2019-04-24	-647.570007	1	2	operacion	comision de mantenimiento de c	132	1	0
69154	66767	66767	2019-08-19 20:56:18.749821+00	2019-04-24	50000	1	1	operacion	cr cce tran:banco mercantil	132	1	0
69386	07419344390	07419344390	2019-08-20 21:23:38.354222+00	2019-03-15	-2000	1	2	operacion	compra pos cta/cte	143	5	0
69387	07420445324	07420445324	2019-08-20 21:23:38.354222+00	2019-03-15	-1650	1	2	operacion	compra pos cta/cte	143	5	0
69388	84705058541	84705058541	2019-08-20 21:23:38.354222+00	2019-03-18	9700	1	1	operacion	banesco pago movil	143	5	0
69389	07727328540	07727328540	2019-08-20 21:23:38.354222+00	2019-03-18	-177000	1	2	operacion	banesco pago movil	143	5	0
69390	07727328540	07727328540	2019-08-20 21:23:38.354222+00	2019-03-18	-531	1	2	operacion	banesco pago movil	143	5	0
69391	07727290053	07727290053	2019-08-20 21:23:38.354222+00	2019-03-18	-3000	1	2	operacion	banesco pago movil	143	5	0
69392	07727217468	07727217468	2019-08-20 21:23:38.354222+00	2019-03-18	-20000	1	2	operacion	banesco pago movil	143	5	0
69393	07727217468	07727217468	2019-08-20 21:23:38.354222+00	2019-03-18	-60	1	2	operacion	banesco pago movil	143	5	0
69394	07627116616	07627116616	2019-08-20 21:23:38.354222+00	2019-03-18	-13	1	2	operacion	com. banesco pago movil	143	5	0
69395	07627116704	07627116704	2019-08-20 21:23:38.354222+00	2019-03-18	-34000	1	2	operacion	banesco pago movil	143	5	0
69396	07627116704	07627116704	2019-08-20 21:23:38.354222+00	2019-03-18	-102	1	2	operacion	banesco pago movil	143	5	0
69397	07526990826	07526990826	2019-08-20 21:23:38.354222+00	2019-03-18	-21000	1	2	operacion	banesco pago movil	143	5	0
69398	07526990826	07526990826	2019-08-20 21:23:38.354222+00	2019-03-18	-63	1	2	operacion	banesco pago movil	143	5	0
69399	02242869335	02242869335	2019-08-20 21:23:38.354222+00	2019-03-18	620000	1	1	operacion	trans.ctas	143	5	0
69400	02242910106	02242910106	2019-08-20 21:23:38.354222+00	2019-03-18	-76250	1	2	operacion	trans.ctas	143	5	0
69401	02242919917	02242919917	2019-08-20 21:23:38.354222+00	2019-03-18	-137250	1	2	operacion	trans.ctas	143	5	0
69402	02240641982	02240641982	2019-08-20 21:23:38.354222+00	2019-03-18	10000	1	1	operacion	trans.ctas	143	5	0
69403	02240650509	02240650509	2019-08-20 21:23:38.354222+00	2019-03-18	-10000	1	2	operacion	trans.ctas	143	5	0
69404	02240675917	02240675917	2019-08-20 21:23:38.354222+00	2019-03-18	10000	1	1	operacion	trans.ctas	143	5	0
69405	02240692892	02240692892	2019-08-20 21:23:38.354222+00	2019-03-18	-6000	1	2	operacion	trans.ctas	143	5	0
69406	02239884580	02239884580	2019-08-20 21:23:38.354222+00	2019-03-18	30000	1	1	operacion	trans.ctas	143	5	0
69407	07512665891	07512665891	2019-08-20 21:23:38.354222+00	2019-03-18	-8250	1	2	operacion	compra pos cta/cte	143	5	0
69408	00000003880	00000003880	2019-08-20 21:23:38.354222+00	2019-03-18	-1916	1	2	operacion	compra pos cta/cte	143	5	0
69409	07500020037	07500020037	2019-08-20 21:23:38.354222+00	2019-03-18	-32170	1	2	operacion	compra pos cta/cte farmacia la restinga	143	5	0
69410	00000191353	00000191353	2019-08-20 21:23:38.354222+00	2019-03-18	-22090	1	2	operacion	compra pos cta/cte	143	5	0
69411	07613971849	07613971849	2019-08-20 21:23:38.354222+00	2019-03-18	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69412	07600020035	07600020035	2019-08-20 21:23:38.354222+00	2019-03-18	-8400	1	2	operacion	compra pos cta/cte farmacia la restinga	143	5	0
69413	07600670006	07600670006	2019-08-20 21:23:38.354222+00	2019-03-18	-10000	1	2	operacion	compra pos cta/cte mundo escolar	143	5	0
69414	07600670006	07600670006	2019-08-20 21:23:38.354222+00	2019-03-18	10000	1	1	operacion	rv compra cta/cte-907600670006	143	5	0
69415	07600670007	07600670007	2019-08-20 21:23:38.354222+00	2019-03-18	-10000	1	2	operacion	compra pos cta/cte mundo escolar	143	5	0
69416	07616287913	07616287913	2019-08-20 21:23:38.354222+00	2019-03-18	-3000	1	2	operacion	compra pos cta/cte	143	5	0
69417	07600670007	07600670007	2019-08-20 21:23:38.354222+00	2019-03-18	10000	1	1	operacion	rv compra cta/cte-907600670007	143	5	0
69418	00000200302	00000200302	2019-08-20 21:23:38.354222+00	2019-03-18	-25940	1	2	operacion	compra pos cta/cte	143	5	0
69419	07700736816	07700736816	2019-08-20 21:23:38.354222+00	2019-03-18	-14290	1	2	operacion	compra pos cta/cte	143	5	0
69420	07700737646	07700737646	2019-08-20 21:23:38.354222+00	2019-03-18	-2400	1	2	operacion	compra pos cta/cte	143	5	0
69421	02952627091	02952627091	2019-08-20 21:23:38.354222+00	2019-03-20	-14.2200003	1	2	operacion	pago cantv	143	5	0
69422	07927554818	07927554818	2019-08-20 21:23:38.354222+00	2019-03-20	-15000	1	2	operacion	banesco pago movil	143	5	0
69423	07927554818	07927554818	2019-08-20 21:23:38.354222+00	2019-03-20	-45	1	2	operacion	banesco pago movil	143	5	0
69424	07827490569	07827490569	2019-08-20 21:23:38.354222+00	2019-03-20	-20000	1	2	operacion	banesco pago movil	143	5	0
69425	07827490569	07827490569	2019-08-20 21:23:38.354222+00	2019-03-20	-60	1	2	operacion	banesco pago movil	143	5	0
69426	07827388186	07827388186	2019-08-20 21:23:38.354222+00	2019-03-20	-60000	1	2	operacion	banesco pago movil	143	5	0
69427	07827388186	07827388186	2019-08-20 21:23:38.354222+00	2019-03-20	-180	1	2	operacion	banesco pago movil	143	5	0
69428	07827367008	07827367008	2019-08-20 21:23:38.354222+00	2019-03-20	-55000	1	2	operacion	banesco pago movil	143	5	0
69429	07827367008	07827367008	2019-08-20 21:23:38.354222+00	2019-03-20	-165	1	2	operacion	banesco pago movil	143	5	0
69430	07827368745	07827368745	2019-08-20 21:23:38.354222+00	2019-03-20	-1000	1	2	operacion	banesco pago movil	143	5	0
69431	07827368745	07827368745	2019-08-20 21:23:38.354222+00	2019-03-20	-3	1	2	operacion	banesco pago movil	143	5	0
69432	07857280012	07857280012	2019-08-20 21:23:38.354222+00	2019-03-20	-3916.25	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69433	40001277350	40001277350	2019-08-20 21:23:38.354222+00	2019-03-20	-6400	1	2	operacion	compra pos cta/cte	143	5	0
69155	0	0	2019-08-19 22:35:01.885921+00	2019-08-01	-296	1	2	operacion	comi. envio estado de cuenta	151	5	0
69156	0	0	2019-08-19 22:35:01.885921+00	2019-07-31	-833	1	2	operacion	comision de mantenimiento de c	151	5	0
69157	0	0	2019-08-19 22:35:01.885921+00	2019-03-29	-185.429993	1	2	operacion	comision de mantenimiento de c	151	5	0
69158	0	0	2019-08-19 22:35:01.885921+00	2019-03-22	-51.9199982	1	2	operacion	c.comi.env.edo.cta  c 22/03/19	151	5	0
69159	217970564	217970564	2019-08-19 22:35:01.885921+00	2019-03-20	-1500	1	2	operacion	pago tarj credito internet	151	5	0
69160	0	0	2019-08-19 22:35:01.885921+00	2019-03-01	-12.0799999	1	2	operacion	comi. envio estado de cuenta	151	5	0
69161	0	0	2019-08-19 22:35:01.885921+00	2019-04-30	-833	1	2	operacion	comision de mantenimiento de c	151	5	0
69162	230102353	230102353	2019-08-19 22:35:01.885921+00	2019-04-25	-35	1	2	operacion	comision por transferencia	151	5	0
69163	230102353	230102353	2019-08-19 22:35:01.885921+00	2019-04-25	-35000	1	2	operacion	te0230102353transf.banesco ban	151	5	0
69164	229546621	229546621	2019-08-19 22:35:01.885921+00	2019-04-24	-11308.2598	1	2	operacion	pago tarj credito internet	151	5	0
69165	0	0	2019-08-19 22:35:01.885921+00	2019-04-24	-296	1	2	operacion	comision envio estado de cta.	151	5	0
69166	0	0	2019-08-19 22:35:01.885921+00	2019-04-24	-647.570007	1	2	operacion	comision de mantenimiento de c	151	5	0
69167	66767	66767	2019-08-19 22:35:01.885921+00	2019-04-24	50000	1	1	operacion	cr cce tran:banco mercantil	151	5	0
69168	10813245925	10813245925	2019-08-20 21:23:38.354222+00	2019-02-01	-26000	1	2	operacion	trf transfer/otros bancos     0174	143	5	0
69169	10813245925	10813245925	2019-08-20 21:23:38.354222+00	2019-02-01	-2.5999999	1	2	operacion	comision trf otros bcos	143	5	0
69170	10813245925	10813245925	2019-08-20 21:23:38.354222+00	2019-02-01	-100	1	2	operacion	cce/recargo tx alto valor	143	5	0
69171	00001030774	00001030774	2019-08-20 21:23:38.354222+00	2019-02-01	0.170000002	1	1	operacion	rev. intereses por sobregiro	143	5	0
69172	03221445306	03221445306	2019-08-20 21:23:38.354222+00	2019-02-01	-55000	1	2	operacion	banesco pago movil	143	5	0
69173	03221445306	03221445306	2019-08-20 21:23:38.354222+00	2019-02-01	-165	1	2	operacion	banesco pago movil	143	5	0
69174	03221493952	03221493952	2019-08-20 21:23:38.354222+00	2019-02-01	-5000	1	2	operacion	banesco pago movil	143	5	0
69175	03221493952	03221493952	2019-08-20 21:23:38.354222+00	2019-02-01	-15	1	2	operacion	banesco pago movil	143	5	0
69176	02157883060	02157883060	2019-08-20 21:23:38.354222+00	2019-02-01	8000	1	1	operacion	trans.ctas	143	5	0
69177	02158143041	02158143041	2019-08-20 21:23:38.354222+00	2019-02-01	-72000	1	2	operacion	trans.ctas	143	5	0
69178	03257280021	03257280021	2019-08-20 21:23:38.354222+00	2019-02-01	-2450.25	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69179	03278890050	03278890050	2019-08-20 21:23:38.354222+00	2019-02-01	-3760	1	2	operacion	compra pos cta/cte maggies	143	5	0
69180	03521767140	03521767140	2019-08-20 21:23:38.354222+00	2019-02-04	-2000	1	2	operacion	banesco pago movil	143	5	0
69181	03521760030	03521760030	2019-08-20 21:23:38.354222+00	2019-02-04	-10000	1	2	operacion	banesco pago movil	143	5	0
69182	03521760030	03521760030	2019-08-20 21:23:38.354222+00	2019-02-04	-30	1	2	operacion	banesco pago movil	143	5	0
69183	02163227142	02163227142	2019-08-20 21:23:38.354222+00	2019-02-04	-1500	1	2	operacion	trans.ctas	143	5	0
69184	03307548201	03307548201	2019-08-20 21:23:38.354222+00	2019-02-04	-12300	1	2	operacion	compra pos cta/cte	143	5	0
69185	03319478269	03319478269	2019-08-20 21:23:38.354222+00	2019-02-04	-1000	1	2	operacion	compra pos cta/cte	143	5	0
69186	03412302331	03412302331	2019-08-20 21:23:38.354222+00	2019-02-04	-600	1	2	operacion	compra pos cta/cte	143	5	0
69187	03478890049	03478890049	2019-08-20 21:23:38.354222+00	2019-02-04	-17298	1	2	operacion	compra pos cta/cte maggies	143	5	0
69188	03416392063	03416392063	2019-08-20 21:23:38.354222+00	2019-02-04	-950	1	2	operacion	compra pos cta/cte	143	5	0
69189	03523412309	03523412309	2019-08-20 21:23:38.354222+00	2019-02-04	-3520	1	2	operacion	compra pos cta/cte	143	5	0
69190	00000466659	00000466659	2019-08-20 21:23:38.354222+00	2019-02-06	80000	1	1	operacion	trf desde otro bco  00000000000000791870 0105	143	5	0
69191	02168363826	02168363826	2019-08-20 21:23:38.354222+00	2019-02-06	-56000	1	2	operacion	trans.ctas	143	5	0
69192	02168603921	02168603921	2019-08-20 21:23:38.354222+00	2019-02-06	-6000	1	2	operacion	trans.ctas	143	5	0
69193	00000000395	00000000395	2019-08-20 21:23:38.354222+00	2019-02-06	-11631	1	2	operacion	compra pos cta/cte	143	5	0
69194	03822228114	03822228114	2019-08-20 21:23:38.354222+00	2019-02-07	-3520	1	2	operacion	banesco pago movil	143	5	0
69195	03857280029	03857280029	2019-08-20 21:23:38.354222+00	2019-02-07	-3650	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69196	00000437260	00000437260	2019-08-20 21:23:38.354222+00	2019-02-08	150000	1	1	operacion	trf desde otro bco  00000000000000307681 0105	143	5	0
69197	02952623593	02952623593	2019-08-20 21:23:38.354222+00	2019-02-08	-34.4799995	1	2	operacion	pago cantv (ra) 07022019	143	5	0
69198	03922292187	03922292187	2019-08-20 21:23:38.354222+00	2019-02-08	-33000	1	2	operacion	banesco pago movil	143	5	0
69199	02174907177	02174907177	2019-08-20 21:23:38.354222+00	2019-02-08	-9000	1	2	operacion	trans.ctas	143	5	0
69200	02174915271	02174915271	2019-08-20 21:23:38.354222+00	2019-02-08	-26000	1	2	operacion	trans.ctas	143	5	0
69201	03978890225	03978890225	2019-08-20 21:23:38.354222+00	2019-02-08	-39800	1	2	operacion	compra pos cta/cte maggies	143	5	0
66980	122605768	122605768	2019-08-19 18:10:30.617043+00	2019-07-04	-20000	1	2	operacion	tranf. entre ctas. internet	150	6	0
66981	122605768	122605768	2019-08-19 18:10:30.617043+00	2019-07-04	-400	1	2	operacion	cobro aut.itf	150	6	0
66982	181938565	181938565	2019-08-19 18:10:30.617043+00	2019-07-04	-730625	1	2	operacion	tranf. entre ctas. internet	150	6	0
66983	181938565	181938565	2019-08-19 18:10:30.617043+00	2019-07-04	-14612.5	1	2	operacion	cobro aut.itf	150	6	0
66984	110115376	110115376	2019-08-19 18:10:30.617043+00	2019-07-08	745237.5	1	1	operacion	tranf. entre ctas. internet	150	6	0
66985	1310001471	1310001471	2019-08-19 18:10:30.617043+00	2019-07-25	39320096	1	1	operacion	abono por creditos directos	150	6	0
66986	152834009	152834009	2019-08-19 18:10:30.617043+00	2019-07-25	-38000000	1	2	operacion	tranf. entre ctas. internet	150	6	0
66987	152834009	152834009	2019-08-19 18:10:30.617043+00	2019-07-25	-760000	1	2	operacion	cobro aut.itf	150	6	0
66988	152834009	152834009	2019-08-19 18:10:30.617043+00	2019-07-25	-38000	1	2	operacion	comision tranferencias bncnet	150	6	0
66989	152834009	152834009	2019-08-19 18:10:30.617043+00	2019-07-25	-760	1	2	operacion	cobro aut.itf	150	6	0
66990	152834009	152834009	2019-08-19 18:10:30.617043+00	2019-07-25	-3517	1	2	operacion	costo trasf. alto valor - lbtr	150	6	0
66991	152834009	152834009	2019-08-19 18:10:30.617043+00	2019-07-25	-70.3399963	1	2	operacion	cobro aut.itf	150	6	0
66992	0	0	2019-08-19 18:10:30.617043+00	2019-07-31	-833	1	2	operacion	comisi?n mantenimiento cuenta	150	6	0
66993	0	0	2019-08-19 18:10:30.617043+00	2019-07-31	-16.6599998	1	2	operacion	cobro aut.itf	150	6	0
69434	07816117228	07816117228	2019-08-20 21:23:38.354222+00	2019-03-20	-5499	1	2	operacion	compra pos cta/cte	143	5	0
69435	07823750003	07823750003	2019-08-20 21:23:38.354222+00	2019-03-20	-16128.5	1	2	operacion	compra pos cta/cte inversiones awm	143	5	0
69436	07912584302	07912584302	2019-08-20 21:23:38.354222+00	2019-03-20	-2000	1	2	operacion	compra pos cta/cte	143	5	0
69437	00000081092	00000081092	2019-08-20 21:23:38.354222+00	2019-03-21	400000	1	1	operacion	trf desde otro bco  00000000000000702374 0105	143	5	0
69438	08027890180	08027890180	2019-08-20 21:23:38.354222+00	2019-03-21	-32500	1	2	operacion	banesco pago movil	143	5	0
69439	08027890180	08027890180	2019-08-20 21:23:38.354222+00	2019-03-21	-97.5	1	2	operacion	banesco pago movil	143	5	0
69440	08027763515	08027763515	2019-08-20 21:23:38.354222+00	2019-03-21	-100000	1	2	operacion	banesco pago movil	143	5	0
69441	08027763515	08027763515	2019-08-20 21:23:38.354222+00	2019-03-21	-300	1	2	operacion	banesco pago movil	143	5	0
69442	08027751517	08027751517	2019-08-20 21:23:38.354222+00	2019-03-21	-22500	1	2	operacion	banesco pago movil	143	5	0
69443	08027751517	08027751517	2019-08-20 21:23:38.354222+00	2019-03-21	-67.5	1	2	operacion	banesco pago movil	143	5	0
69444	02247710171	02247710171	2019-08-20 21:23:38.354222+00	2019-03-21	-275000	1	2	operacion	trans.ctas	143	5	0
69445	02249066683	02249066683	2019-08-20 21:23:38.354222+00	2019-03-21	50000	1	1	operacion	trans.ctas	143	5	0
69446	08017979772	08017979772	2019-08-20 21:23:38.354222+00	2019-03-21	-2000	1	2	operacion	compra pos cta/cte	143	5	0
69447	00000759167	00000759167	2019-08-20 21:23:38.354222+00	2019-03-22	400000	1	1	operacion	trf desde otro bco  00000000000000028834 0105	143	5	0
69448	08128101322	08128101322	2019-08-20 21:23:38.354222+00	2019-03-22	-10000	1	2	operacion	banesco pago movil	143	5	0
69449	08128101322	08128101322	2019-08-20 21:23:38.354222+00	2019-03-22	-30	1	2	operacion	banesco pago movil	143	5	0
69450	08128067216	08128067216	2019-08-20 21:23:38.354222+00	2019-03-22	-5250	1	2	operacion	banesco pago movil	143	5	0
69451	08128007154	08128007154	2019-08-20 21:23:38.354222+00	2019-03-22	-2500	1	2	operacion	banesco pago movil	143	5	0
69452	08128007154	08128007154	2019-08-20 21:23:38.354222+00	2019-03-22	-7.5	1	2	operacion	banesco pago movil	143	5	0
69453	08127978940	08127978940	2019-08-20 21:23:38.354222+00	2019-03-22	-60	1	2	operacion	com. banesco pago movil	143	5	0
69454	96831659929	96831659929	2019-08-20 21:23:38.354222+00	2019-03-22	-50000	1	2	operacion	trans.ctas	143	5	0
69455	08157280084	08157280084	2019-08-20 21:23:38.354222+00	2019-03-22	-3900	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69456	40001204993	40001204993	2019-08-20 21:23:38.354222+00	2019-03-22	-19900	1	2	operacion	compra pos cta/cte	143	5	0
69457	40001222659	40001222659	2019-08-20 21:23:38.354222+00	2019-03-22	-13200	1	2	operacion	compra pos cta/cte	143	5	0
69458	00000200107	00000200107	2019-08-20 21:23:38.354222+00	2019-03-22	-18720	1	2	operacion	compra pos cta/cte	143	5	0
69459	08122120251	08122120251	2019-08-20 21:23:38.354222+00	2019-03-22	-10450	1	2	operacion	compra pos cta/cte	143	5	0
69460	08428610954	08428610954	2019-08-20 21:23:38.354222+00	2019-03-25	-77365	1	2	operacion	banesco pago movil	143	5	0
69461	08428610954	08428610954	2019-08-20 21:23:38.354222+00	2019-03-25	-232.100006	1	2	operacion	banesco pago movil	143	5	0
69462	02252597471	02252597471	2019-08-20 21:23:38.354222+00	2019-03-25	-12000	1	2	operacion	trans.ctas	143	5	0
69463	02256155522	02256155522	2019-08-20 21:23:38.354222+00	2019-03-25	100000	1	1	operacion	trans.ctas	143	5	0
69464	08216380002	08216380002	2019-08-20 21:23:38.354222+00	2019-03-25	-200000	1	2	operacion	compra pos cta/cte centro clinico del ca	143	5	0
69465	08245500012	08245500012	2019-08-20 21:23:38.354222+00	2019-03-25	-1600	1	2	operacion	compra pos cta/cte andrades panaderia y	143	5	0
69466	08215581328	08215581328	2019-08-20 21:23:38.354222+00	2019-03-25	-2000	1	2	operacion	compra pos cta/cte	143	5	0
69467	08314932946	08314932946	2019-08-20 21:23:38.354222+00	2019-03-25	-10450	1	2	operacion	compra pos cta/cte	143	5	0
69468	08420164778	08420164778	2019-08-20 21:23:38.354222+00	2019-03-25	-5000	1	2	operacion	compra pos cta/cte	143	5	0
69469	00000350484	00000350484	2019-08-20 21:23:38.354222+00	2019-03-26	400000	1	1	operacion	trf desde otro bco  00000000000000439912 0105	143	5	0
69470	08528623057	08528623057	2019-08-20 21:23:38.354222+00	2019-03-26	-5060	1	2	operacion	banesco pago movil	143	5	0
69471	08528630906	08528630906	2019-08-20 21:23:38.354222+00	2019-03-26	-2000	1	2	operacion	banesco pago movil	143	5	0
69472	02256326078	02256326078	2019-08-20 21:23:38.354222+00	2019-03-26	-390000	1	2	operacion	trans.ctas	143	5	0
69473	08520603924	08520603924	2019-08-20 21:23:38.354222+00	2019-03-26	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69474	08612195536	08612195536	2019-08-20 21:23:38.354222+00	2019-03-27	-3500	1	2	operacion	compra pos cta/cte	143	5	0
69475	08716582779	08716582779	2019-08-20 21:23:38.354222+00	2019-03-28	-5060	1	2	operacion	compra pos cta/cte	143	5	0
69476	08700741377	08700741377	2019-08-20 21:23:38.354222+00	2019-03-28	-2500	1	2	operacion	compra pos cta/cte	143	5	0
69477	08829032086	08829032086	2019-08-20 21:23:38.354222+00	2019-03-29	-2500	1	2	operacion	banesco pago movil	143	5	0
69478	08829032086	08829032086	2019-08-20 21:23:38.354222+00	2019-03-29	-7.5	1	2	operacion	banesco pago movil	143	5	0
69479	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-03-29	-65.2300034	1	2	operacion	intereses por sobregiro	143	5	0
69480	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-03-29	-60	1	2	operacion	com.serv.mtto cta	143	5	0
69481	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-03-29	-120	1	2	operacion	emision de estado de cuenta	143	5	0
69482	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-03-29	1.88999999	1	1	operacion	intereses	143	5	0
69483	08812887944	08812887944	2019-08-20 21:23:38.354222+00	2019-03-29	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69484	08816639420	08816639420	2019-08-20 21:23:38.354222+00	2019-03-29	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69485	02263582265	02263582265	2019-08-20 21:23:38.354222+00	2019-04-01	-36000	1	2	operacion	trans.ctas	143	5	0
69486	60606936929	60606936929	2019-08-20 21:23:38.354222+00	2019-04-01	-6000	1	2	operacion	trans.ctas	143	5	0
69487	08920105535	08920105535	2019-08-20 21:23:38.354222+00	2019-04-01	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69488	57641711929	57641711929	2019-08-20 21:23:38.354222+00	2019-04-02	-3000	1	2	operacion	trans.ctas	143	5	0
69489	84705208890	84705208890	2019-08-20 21:23:38.354222+00	2019-04-03	120000	1	1	operacion	banesco pago movil	143	5	0
69490	09329814165	09329814165	2019-08-20 21:23:38.354222+00	2019-04-03	-25000	1	2	operacion	banesco pago movil	143	5	0
69491	09429897386	09429897386	2019-08-20 21:23:38.354222+00	2019-04-04	-200000	1	2	operacion	banesco pago movil	143	5	0
69492	09429897386	09429897386	2019-08-20 21:23:38.354222+00	2019-04-04	-600	1	2	operacion	banesco pago movil	143	5	0
69493	02269851380	02269851380	2019-08-20 21:23:38.354222+00	2019-04-04	2983598.5	1	1	operacion	trans.ctas	143	5	0
69494	02270065126	02270065126	2019-08-20 21:23:38.354222+00	2019-04-04	-145434.109	1	2	operacion	trans.ctas	143	5	0
69495	02270089916	02270089916	2019-08-20 21:23:38.354222+00	2019-04-04	-133926.156	1	2	operacion	trans.ctas	143	5	0
69496	09302728954	09302728954	2019-08-20 21:23:38.354222+00	2019-04-04	-32010	1	2	operacion	compra pos cta/cte	143	5	0
69497	09423900003	09423900003	2019-08-20 21:23:38.354222+00	2019-04-04	-10600	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69498	09457280014	09457280014	2019-08-20 21:23:38.354222+00	2019-04-04	-3900	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69499	09413067646	09413067646	2019-08-20 21:23:38.354222+00	2019-04-04	-3000	1	2	operacion	compra pos cta/cte	143	5	0
69500	09493240013	09493240013	2019-08-20 21:23:38.354222+00	2019-04-04	-97526	1	2	operacion	compra pos cta/cte bonsai sushi sambil p	143	5	0
69501	40001345468	40001345468	2019-08-20 21:23:38.354222+00	2019-04-04	-146200	1	2	operacion	compra pos cta/cte	143	5	0
69502	09421005218	09421005218	2019-08-20 21:23:38.354222+00	2019-04-04	-1650	1	2	operacion	compra pos cta/cte	143	5	0
69503	09440350025	09440350025	2019-08-20 21:23:38.354222+00	2019-04-04	-69630	1	2	operacion	compra pos cta/cte el fondeadero restaur	143	5	0
69504	11035054230	11035054230	2019-08-20 21:23:38.354222+00	2019-04-05	-117000	1	2	operacion	trf transfer/otros bancos     0174	143	5	0
69505	11035054230	11035054230	2019-08-20 21:23:38.354222+00	2019-04-05	-117	1	2	operacion	comision trf otros bcos	143	5	0
69506	11035068219	11035068219	2019-08-20 21:23:38.354222+00	2019-04-05	-200000	1	2	operacion	trf transfer/otros bancos     0115	143	5	0
69507	11035068219	11035068219	2019-08-20 21:23:38.354222+00	2019-04-05	-200	1	2	operacion	comision trf otros bcos	143	5	0
69508	09530041350	09530041350	2019-08-20 21:23:38.354222+00	2019-04-05	-40000	1	2	operacion	banesco pago movil	143	5	0
69509	09530041350	09530041350	2019-08-20 21:23:38.354222+00	2019-04-05	-120	1	2	operacion	banesco pago movil	143	5	0
69510	09530017233	09530017233	2019-08-20 21:23:38.354222+00	2019-04-05	-50000	1	2	operacion	banesco pago movil	143	5	0
69511	09530017233	09530017233	2019-08-20 21:23:38.354222+00	2019-04-05	-150	1	2	operacion	banesco pago movil	143	5	0
69512	02271760379	02271760379	2019-08-20 21:23:38.354222+00	2019-04-05	-20000	1	2	operacion	trans.ctas	143	5	0
69513	14305941929	14305941929	2019-08-20 21:23:38.354222+00	2019-04-05	-350000	1	2	operacion	trans.ctas	143	5	0
69514	17733622929	17733622929	2019-08-20 21:23:38.354222+00	2019-04-05	-525000	1	2	operacion	trans.ctas	143	5	0
69515	09523900016	09523900016	2019-08-20 21:23:38.354222+00	2019-04-05	-12600	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69516	09514000200	09514000200	2019-08-20 21:23:38.354222+00	2019-04-05	-420000	1	2	operacion	compra pos cta/cte	143	5	0
69517	09572790036	09572790036	2019-08-20 21:23:38.354222+00	2019-04-05	-4231	1	2	operacion	compra pos cta/cte hogar plaza	143	5	0
69518	09830655600	09830655600	2019-08-20 21:23:38.354222+00	2019-04-08	-70000	1	2	operacion	banesco pago movil	143	5	0
69519	09830655600	09830655600	2019-08-20 21:23:38.354222+00	2019-04-08	-210	1	2	operacion	banesco pago movil	143	5	0
69520	09830570140	09830570140	2019-08-20 21:23:38.354222+00	2019-04-08	-9500	1	2	operacion	banesco pago movil	143	5	0
69521	09630380094	09630380094	2019-08-20 21:23:38.354222+00	2019-04-08	-100000	1	2	operacion	banesco pago movil	143	5	0
69522	09630380094	09630380094	2019-08-20 21:23:38.354222+00	2019-04-08	-300	1	2	operacion	banesco pago movil	143	5	0
69523	09730431561	09730431561	2019-08-20 21:23:38.354222+00	2019-04-08	-10000	1	2	operacion	banesco pago movil	143	5	0
69524	09730419136	09730419136	2019-08-20 21:23:38.354222+00	2019-04-08	-1300	1	2	operacion	banesco pago movil	143	5	0
69525	02274360990	02274360990	2019-08-20 21:23:38.354222+00	2019-04-08	-46800	1	2	operacion	trans.ctas	143	5	0
69526	02276206634	02276206634	2019-08-20 21:23:38.354222+00	2019-04-08	-13100	1	2	operacion	trans.ctas	143	5	0
69527	09606002471	09606002471	2019-08-20 21:23:38.354222+00	2019-04-08	-46494.5	1	2	operacion	compra pos cta/cte	143	5	0
69528	09672790009	09672790009	2019-08-20 21:23:38.354222+00	2019-04-08	-6017	1	2	operacion	compra pos cta/cte hogar plaza	143	5	0
69529	09671950035	09671950035	2019-08-20 21:23:38.354222+00	2019-04-08	-47085.5391	1	2	operacion	compra pos cta/cte sigo supermarket (par	143	5	0
69530	09764310002	09764310002	2019-08-20 21:23:38.354222+00	2019-04-08	-10560	1	2	operacion	compra pos cta/cte frente a la bahia	143	5	0
69531	09823900019	09823900019	2019-08-20 21:23:38.354222+00	2019-04-08	-6600	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69532	00000839868	00000839868	2019-08-20 21:23:38.354222+00	2019-04-09	36000	1	1	operacion	trf desde otro bco          v006155707   0108	143	5	0
69533	09930851737	09930851737	2019-08-20 21:23:38.354222+00	2019-04-09	-60	1	2	operacion	com. banesco pago movil	143	5	0
69534	09936310233	09936310233	2019-08-20 21:23:38.354222+00	2019-04-09	-3000	1	2	operacion	retiro atm cta/cte	143	5	0
69535	09936310233	09936310233	2019-08-20 21:23:38.354222+00	2019-04-09	-90	1	2	operacion	c.serv.cajero aut.	143	5	0
69536	09917847714	09917847714	2019-08-20 21:23:38.354222+00	2019-04-09	-24000	1	2	operacion	compra pos cta/cte	143	5	0
69537	84705285585	84705285585	2019-08-20 21:23:38.354222+00	2019-04-10	200000	1	1	operacion	banesco pago movil	143	5	0
69538	00001151912	00001151912	2019-08-20 21:23:38.354222+00	2019-04-10	50000	1	1	operacion	banesco pago movil	143	5	0
69539	02280809594	02280809594	2019-08-20 21:23:38.354222+00	2019-04-10	-24979.5605	1	2	operacion	trans.ctas	143	5	0
69540	02281416925	02281416925	2019-08-20 21:23:38.354222+00	2019-04-10	-158000	1	2	operacion	trans.ctas	143	5	0
69541	11053362639	11053362639	2019-08-20 21:23:38.354222+00	2019-04-11	-200000	1	2	operacion	trf transfer/otros bancos     0174	143	5	0
69542	11053362639	11053362639	2019-08-20 21:23:38.354222+00	2019-04-11	-200	1	2	operacion	comision trf otros bcos	143	5	0
69543	02283777791	02283777791	2019-08-20 21:23:38.354222+00	2019-04-11	170000	1	1	operacion	trans.ctas	143	5	0
69544	02283792136	02283792136	2019-08-20 21:23:38.354222+00	2019-04-11	-170000	1	2	operacion	trans.ctas	143	5	0
69545	84705561381	84705561381	2019-08-20 21:23:38.354222+00	2019-04-12	200000	1	1	operacion	banesco pago movil	143	5	0
69546	10231330302	10231330302	2019-08-20 21:23:38.354222+00	2019-04-12	-30000	1	2	operacion	banesco pago movil	143	5	0
69547	10231330302	10231330302	2019-08-20 21:23:38.354222+00	2019-04-12	-90	1	2	operacion	banesco pago movil	143	5	0
69548	76959636929	76959636929	2019-08-20 21:23:38.354222+00	2019-04-12	-170000	1	2	operacion	trans.ctas	143	5	0
69549	84705812880	84705812880	2019-08-20 21:23:38.354222+00	2019-04-15	60000	1	1	operacion	banesco pago movil	143	5	0
69550	10532007275	10532007275	2019-08-20 21:23:38.354222+00	2019-04-15	-2400	1	2	operacion	banesco pago movil	143	5	0
69551	10331590732	10331590732	2019-08-20 21:23:38.354222+00	2019-04-15	-60	1	2	operacion	com. banesco pago movil	143	5	0
69552	31032899929	31032899929	2019-08-20 21:23:38.354222+00	2019-04-15	-15000	1	2	operacion	trans.ctas	143	5	0
69553	19242415929	19242415929	2019-08-20 21:23:38.354222+00	2019-04-15	-15000	1	2	operacion	trans.ctas	143	5	0
69554	54848014929	54848014929	2019-08-20 21:23:38.354222+00	2019-04-15	-41000	1	2	operacion	trans.ctas	143	5	0
69555	02290196308	02290196308	2019-08-20 21:23:38.354222+00	2019-04-15	675000	1	1	operacion	trans.ctas	143	5	0
69556	02290306347	02290306347	2019-08-20 21:23:38.354222+00	2019-04-15	-198000	1	2	operacion	trans.ctas	143	5	0
69557	10315463841	10315463841	2019-08-20 21:23:38.354222+00	2019-04-15	-4500	1	2	operacion	compra pos cta/cte	143	5	0
69558	10321844109	10321844109	2019-08-20 21:23:38.354222+00	2019-04-15	-4500	1	2	operacion	compra pos cta/cte	143	5	0
69559	10582720001	10582720001	2019-08-20 21:23:38.354222+00	2019-04-15	-9000	1	2	operacion	compra pos cta/cte 0295 ink	143	5	0
69560	10632281491	10632281491	2019-08-20 21:23:38.354222+00	2019-04-16	-22500	1	2	operacion	banesco pago movil	143	5	0
69561	10632281491	10632281491	2019-08-20 21:23:38.354222+00	2019-04-16	-67.5	1	2	operacion	banesco pago movil	143	5	0
69562	10632272011	10632272011	2019-08-20 21:23:38.354222+00	2019-04-16	-3000	1	2	operacion	banesco pago movil	143	5	0
69563	10632121595	10632121595	2019-08-20 21:23:38.354222+00	2019-04-16	-3200	1	2	operacion	banesco pago movil	143	5	0
69564	10632118207	10632118207	2019-08-20 21:23:38.354222+00	2019-04-16	-35000	1	2	operacion	banesco pago movil	143	5	0
69565	10632118207	10632118207	2019-08-20 21:23:38.354222+00	2019-04-16	-105	1	2	operacion	banesco pago movil	143	5	0
69566	02292910850	02292910850	2019-08-20 21:23:38.354222+00	2019-04-16	-250000	1	2	operacion	trans.ctas	143	5	0
69567	10615431703	10615431703	2019-08-20 21:23:38.354222+00	2019-04-16	-15000	1	2	operacion	compra pos cta/cte	143	5	0
69568	10616025623	10616025623	2019-08-20 21:23:38.354222+00	2019-04-16	-8400	1	2	operacion	compra pos cta/cte	143	5	0
69569	10600144453	10600144453	2019-08-20 21:23:38.354222+00	2019-04-16	-15000	1	2	operacion	compra pos cta/cte	143	5	0
69570	36874170000	36874170000	2019-08-20 21:23:38.354222+00	2019-04-16	-9000	1	2	operacion	compra pos cta/cte	143	5	0
69571	00000201931	00000201931	2019-08-20 21:23:38.354222+00	2019-04-17	-85900	1	2	operacion	compra pos cta/cte	143	5	0
69572	00001109908	00001109908	2019-08-20 21:23:38.354222+00	2019-04-22	4000	1	1	operacion	banesco pago movil	143	5	0
69573	11133101059	11133101059	2019-08-20 21:23:38.354222+00	2019-04-22	-75000	1	2	operacion	banesco pago movil	143	5	0
69574	11133101059	11133101059	2019-08-20 21:23:38.354222+00	2019-04-22	-225	1	2	operacion	banesco pago movil	143	5	0
69575	11033006777	11033006777	2019-08-20 21:23:38.354222+00	2019-04-22	-3000	1	2	operacion	banesco pago movil	143	5	0
69576	11032925587	11032925587	2019-08-20 21:23:38.354222+00	2019-04-22	-2400	1	2	operacion	banesco pago movil	143	5	0
69577	10932874229	10932874229	2019-08-20 21:23:38.354222+00	2019-04-22	-28000	1	2	operacion	banesco pago movil	143	5	0
69578	10932874229	10932874229	2019-08-20 21:23:38.354222+00	2019-04-22	-84	1	2	operacion	banesco pago movil	143	5	0
69579	10832655306	10832655306	2019-08-20 21:23:38.354222+00	2019-04-22	-13710.7695	1	2	operacion	banesco pago movil	143	5	0
69580	10832655306	10832655306	2019-08-20 21:23:38.354222+00	2019-04-22	-41.1300011	1	2	operacion	banesco pago movil	143	5	0
69581	02296172865	02296172865	2019-08-20 21:23:38.354222+00	2019-04-22	240000	1	1	operacion	trans.ctas	143	5	0
69582	02298335485	02298335485	2019-08-20 21:23:38.354222+00	2019-04-22	480000	1	1	operacion	trans.ctas	143	5	0
69583	02300072512	02300072512	2019-08-20 21:23:38.354222+00	2019-04-22	-4000	1	2	operacion	trans.ctas	143	5	0
69584	02300483530	02300483530	2019-08-20 21:23:38.354222+00	2019-04-22	56500	1	1	operacion	trans.ctas	143	5	0
69585	02300514677	02300514677	2019-08-20 21:23:38.354222+00	2019-04-22	-26500	1	2	operacion	trans.ctas	143	5	0
69586	02300521599	02300521599	2019-08-20 21:23:38.354222+00	2019-04-22	-30000	1	2	operacion	trans.ctas	143	5	0
69587	02300778651	02300778651	2019-08-20 21:23:38.354222+00	2019-04-22	150000	1	1	operacion	trans.ctas	143	5	0
69588	02301026278	02301026278	2019-08-20 21:23:38.354222+00	2019-04-22	-50000	1	2	operacion	trans.ctas	143	5	0
69589	10813377472	10813377472	2019-08-20 21:23:38.354222+00	2019-04-22	-3000	1	2	operacion	compra pos cta/cte	143	5	0
69590	10882150014	10882150014	2019-08-20 21:23:38.354222+00	2019-04-22	-2970	1	2	operacion	compra pos cta/cte unik hotel margarita	143	5	0
69591	10912580006	10912580006	2019-08-20 21:23:38.354222+00	2019-04-22	-60000	1	2	operacion	compra pos cta/cte jesus enrique valerio	143	5	0
69592	10982150017	10982150017	2019-08-20 21:23:38.354222+00	2019-04-22	-6600	1	2	operacion	compra pos cta/cte unik hotel margarita	143	5	0
69593	10970020026	10970020026	2019-08-20 21:23:38.354222+00	2019-04-22	-48605.8984	1	2	operacion	compra pos cta/cte central madeirense ma	143	5	0
69594	10922303803	10922303803	2019-08-20 21:23:38.354222+00	2019-04-22	-31090	1	2	operacion	compra pos cta/cte	143	5	0
69595	10922509450	10922509450	2019-08-20 21:23:38.354222+00	2019-04-22	-15000	1	2	operacion	compra pos cta/cte	143	5	0
69596	10922509450	10922509450	2019-08-20 21:23:38.354222+00	2019-04-22	15000	1	1	operacion	rv compra cta/cte-910922509450	143	5	0
69597	10922510179	10922510179	2019-08-20 21:23:38.354222+00	2019-04-22	-7500	1	2	operacion	compra pos cta/cte	143	5	0
69598	11019016534	11019016534	2019-08-20 21:23:38.354222+00	2019-04-22	-359395	1	2	operacion	compra pos cta/cte	143	5	0
69599	00000192350	00000192350	2019-08-20 21:23:38.354222+00	2019-04-22	-3500	1	2	operacion	compra pos cta/cte	143	5	0
69600	11023216070	11023216070	2019-08-20 21:23:38.354222+00	2019-04-22	-7500	1	2	operacion	compra pos cta/cte	143	5	0
69601	11115320852	11115320852	2019-08-20 21:23:38.354222+00	2019-04-22	-4500	1	2	operacion	compra pos cta/cte	143	5	0
69602	11100670001	11100670001	2019-08-20 21:23:38.354222+00	2019-04-22	-12000	1	2	operacion	compra pos cta/cte mundo escolar	143	5	0
69603	11170010015	11170010015	2019-08-20 21:23:38.354222+00	2019-04-22	-14781	1	2	operacion	compra pos cta/cte sigo la vela	143	5	0
69604	11117035642	11117035642	2019-08-20 21:23:38.354222+00	2019-04-22	-7500	1	2	operacion	compra pos cta/cte	143	5	0
69605	11117371357	11117371357	2019-08-20 21:23:38.354222+00	2019-04-22	-32340	1	2	operacion	compra pos cta/cte	143	5	0
69606	11340350012	11340350012	2019-08-20 21:23:38.354222+00	2019-04-23	-33748	1	2	operacion	compra pos cta/cte el fondeadero restaur	143	5	0
69607	11433764328	11433764328	2019-08-20 21:23:38.354222+00	2019-04-24	-1600	1	2	operacion	banesco pago movil	143	5	0
69608	11412518860	11412518860	2019-08-20 21:23:38.354222+00	2019-04-24	-3000	1	2	operacion	compra pos cta/cte	143	5	0
69609	11534056050	11534056050	2019-08-20 21:23:38.354222+00	2019-04-25	-40000	1	2	operacion	banesco pago movil	143	5	0
69610	11534056050	11534056050	2019-08-20 21:23:38.354222+00	2019-04-25	-120	1	2	operacion	banesco pago movil	143	5	0
69611	11533967041	11533967041	2019-08-20 21:23:38.354222+00	2019-04-25	-4000	1	2	operacion	banesco pago movil	143	5	0
69612	11533851765	11533851765	2019-08-20 21:23:38.354222+00	2019-04-25	-4800	1	2	operacion	banesco pago movil	143	5	0
69613	11557280030	11557280030	2019-08-20 21:23:38.354222+00	2019-04-25	-4500	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69614	00000010742	00000010742	2019-08-20 21:23:38.354222+00	2019-04-25	-9460	1	2	operacion	compra pos cta/cte	143	5	0
69615	00000783092	00000783092	2019-08-20 21:23:38.354222+00	2019-04-26	35000	1	1	operacion	trf desde otro bco       te0230102353    0116	143	5	0
69616	02952627091	02952627091	2019-08-20 21:23:38.354222+00	2019-04-26	-14.2200003	1	2	operacion	pago cantv	143	5	0
69617	02309506568	02309506568	2019-08-20 21:23:38.354222+00	2019-04-26	1140000	1	1	operacion	trans.ctas a tercero en banesco	143	5	0
69618	02309635905	02309635905	2019-08-20 21:23:38.354222+00	2019-04-26	-218100.094	1	2	operacion	trans.ctas	143	5	0
69619	02309644788	02309644788	2019-08-20 21:23:38.354222+00	2019-04-26	-12750	1	2	operacion	trans.ctas	143	5	0
69620	10000024624	10000024624	2019-08-20 21:23:38.354222+00	2019-04-26	-15609.7197	1	2	operacion	electricidad cargo c/cta.	143	5	0
69621	02309749820	02309749820	2019-08-20 21:23:38.354222+00	2019-04-26	-40000	1	2	operacion	trans.ctas	143	5	0
69622	11657280083	11657280083	2019-08-20 21:23:38.354222+00	2019-04-26	-2000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69623	11672050043	11672050043	2019-08-20 21:23:38.354222+00	2019-04-26	-33600	1	2	operacion	compra pos cta/cte est servicios los rob	143	5	0
69624	11623006231	11623006231	2019-08-20 21:23:38.354222+00	2019-04-26	-11050	1	2	operacion	compra pos cta/cte	143	5	0
69625	11606870010	11606870010	2019-08-20 21:23:38.354222+00	2019-04-26	-10500	1	2	operacion	compra pos cta/cte club mampatare	143	5	0
69626	84703671532	84703671532	2019-08-20 21:23:38.354222+00	2019-04-29	40000	1	1	operacion	banesco pago movil	143	5	0
69627	11934767095	11934767095	2019-08-20 21:23:38.354222+00	2019-04-29	-10000	1	2	operacion	banesco pago movil	143	5	0
69628	11934767095	11934767095	2019-08-20 21:23:38.354222+00	2019-04-29	-30	1	2	operacion	banesco pago movil	143	5	0
69629	11934631090	11934631090	2019-08-20 21:23:38.354222+00	2019-04-29	-4000	1	2	operacion	banesco pago movil	143	5	0
69630	11734421077	11734421077	2019-08-20 21:23:38.354222+00	2019-04-29	-22000	1	2	operacion	banesco pago movil	143	5	0
69631	11734412866	11734412866	2019-08-20 21:23:38.354222+00	2019-04-29	-200000	1	2	operacion	banesco pago movil	143	5	0
69632	11734412866	11734412866	2019-08-20 21:23:38.354222+00	2019-04-29	-600	1	2	operacion	banesco pago movil	143	5	0
69633	11734387971	11734387971	2019-08-20 21:23:38.354222+00	2019-04-29	-62700	1	2	operacion	banesco pago movil	143	5	0
69634	11734387971	11734387971	2019-08-20 21:23:38.354222+00	2019-04-29	-188.100006	1	2	operacion	banesco pago movil	143	5	0
69635	11734309436	11734309436	2019-08-20 21:23:38.354222+00	2019-04-29	-200000	1	2	operacion	banesco pago movil	143	5	0
69636	11734309436	11734309436	2019-08-20 21:23:38.354222+00	2019-04-29	-600	1	2	operacion	banesco pago movil	143	5	0
69637	02313776054	02313776054	2019-08-20 21:23:38.354222+00	2019-04-29	-45000	1	2	operacion	trans.ctas	143	5	0
69638	02315016062	02315016062	2019-08-20 21:23:38.354222+00	2019-04-29	-147600	1	2	operacion	trans.ctas	143	5	0
69639	56048365929	56048365929	2019-08-20 21:23:38.354222+00	2019-04-29	-7000	1	2	operacion	trans.ctas	143	5	0
69640	11712968028	11712968028	2019-08-20 21:23:38.354222+00	2019-04-29	-2600	1	2	operacion	compra pos cta/cte	143	5	0
69641	11718932643	11718932643	2019-08-20 21:23:38.354222+00	2019-04-29	-48600	1	2	operacion	compra pos cta/cte	143	5	0
69642	11718935208	11718935208	2019-08-20 21:23:38.354222+00	2019-04-29	-3500	1	2	operacion	compra pos cta/cte	143	5	0
69643	00000011161	00000011161	2019-08-20 21:23:38.354222+00	2019-04-29	-3900	1	2	operacion	compra pos cta/cte	143	5	0
69644	40001400989	40001400989	2019-08-20 21:23:38.354222+00	2019-04-29	-2400	1	2	operacion	compra pos cta/cte	143	5	0
69645	11869790008	11869790008	2019-08-20 21:23:38.354222+00	2019-04-29	-28200	1	2	operacion	compra pos cta/cte villa 2013 tu pizzeri	143	5	0
69646	11869790010	11869790010	2019-08-20 21:23:38.354222+00	2019-04-29	-980	1	2	operacion	compra pos cta/cte villa 2013 tu pizzeri	143	5	0
69647	11869790011	11869790011	2019-08-20 21:23:38.354222+00	2019-04-29	-2000	1	2	operacion	compra pos cta/cte villa 2013 tu pizzeri	143	5	0
69648	11815493864	11815493864	2019-08-20 21:23:38.354222+00	2019-04-29	-4500	1	2	operacion	compra pos cta/cte	143	5	0
69649	11823405826	11823405826	2019-08-20 21:23:38.354222+00	2019-04-29	-7500	1	2	operacion	compra pos cta/cte	143	5	0
69650	11823658967	11823658967	2019-08-20 21:23:38.354222+00	2019-04-29	-37627	1	2	operacion	compra pos cta/cte	143	5	0
69651	11801432084	11801432084	2019-08-20 21:23:38.354222+00	2019-04-29	-27690	1	2	operacion	compra pos cta/cte	143	5	0
69652	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-04-30	-774.52002	1	2	operacion	intereses por sobregiro	143	5	0
69653	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-04-30	-60	1	2	operacion	com.serv.mtto cta	143	5	0
69654	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-04-30	-120	1	2	operacion	emision de estado de cuenta	143	5	0
69655	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-04-30	2.13000011	1	1	operacion	intereses	143	5	0
69656	12015238138	12015238138	2019-08-20 21:23:38.354222+00	2019-04-30	-1500	1	2	operacion	compra pos cta/cte	143	5	0
69657	12235272159	12235272159	2019-08-20 21:23:38.354222+00	2019-05-02	-150000	1	2	operacion	banesco pago movil	143	5	0
69658	12235272159	12235272159	2019-08-20 21:23:38.354222+00	2019-05-02	-450	1	2	operacion	banesco pago movil	143	5	0
69659	12235272305	12235272305	2019-08-20 21:23:38.354222+00	2019-05-02	-150000	1	2	operacion	banesco pago movil	143	5	0
69660	12235272305	12235272305	2019-08-20 21:23:38.354222+00	2019-05-02	-450	1	2	operacion	banesco pago movil	143	5	0
69661	12235263572	12235263572	2019-08-20 21:23:38.354222+00	2019-05-02	-200000	1	2	operacion	banesco pago movil	143	5	0
69662	12235263572	12235263572	2019-08-20 21:23:38.354222+00	2019-05-02	-600	1	2	operacion	banesco pago movil	143	5	0
69663	12135075818	12135075818	2019-08-20 21:23:38.354222+00	2019-05-02	-200000	1	2	operacion	banesco pago movil	143	5	0
69664	12135075818	12135075818	2019-08-20 21:23:38.354222+00	2019-05-02	-600	1	2	operacion	banesco pago movil	143	5	0
69665	12135076220	12135076220	2019-08-20 21:23:38.354222+00	2019-05-02	-300000	1	2	operacion	banesco pago movil	143	5	0
69666	12135076220	12135076220	2019-08-20 21:23:38.354222+00	2019-05-02	-900	1	2	operacion	banesco pago movil	143	5	0
69667	02319254166	02319254166	2019-08-20 21:23:38.354222+00	2019-05-02	-270000	1	2	operacion	trans.ctas	143	5	0
69668	02317389146	02317389146	2019-08-20 21:23:38.354222+00	2019-05-02	5113051.5	1	1	operacion	trans.ctas	143	5	0
69669	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-05-02	-182.570007	1	2	operacion	intereses por sobregiro	143	5	0
69670	12123736808	12123736808	2019-08-20 21:23:38.354222+00	2019-05-02	-5000	1	2	operacion	compra pos cta/cte	143	5	0
69671	12212447861	12212447861	2019-08-20 21:23:38.354222+00	2019-05-02	-11800	1	2	operacion	compra pos cta/cte	143	5	0
69672	12223900022	12223900022	2019-08-20 21:23:38.354222+00	2019-05-02	-4500	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69673	40001291943	40001291943	2019-08-20 21:23:38.354222+00	2019-05-02	-302200	1	2	operacion	compra pos cta/cte	143	5	0
69674	12335635820	12335635820	2019-08-20 21:23:38.354222+00	2019-05-03	-481000	1	2	operacion	banesco pago movil	143	5	0
69675	12335635820	12335635820	2019-08-20 21:23:38.354222+00	2019-05-03	-1443	1	2	operacion	banesco pago movil	143	5	0
69676	12335593773	12335593773	2019-08-20 21:23:38.354222+00	2019-05-03	-5000	1	2	operacion	banesco pago movil	143	5	0
69677	12335544885	12335544885	2019-08-20 21:23:38.354222+00	2019-05-03	-6000	1	2	operacion	banesco pago movil	143	5	0
69678	12335447918	12335447918	2019-08-20 21:23:38.354222+00	2019-05-03	-5000	1	2	operacion	banesco pago movil	143	5	0
69679	12335453331	12335453331	2019-08-20 21:23:38.354222+00	2019-05-03	-3000	1	2	operacion	banesco pago movil	143	5	0
69680	12335453331	12335453331	2019-08-20 21:23:38.354222+00	2019-05-03	-9	1	2	operacion	banesco pago movil	143	5	0
69681	02321510384	02321510384	2019-08-20 21:23:38.354222+00	2019-05-03	-1200000	1	2	operacion	trans.ctas	143	5	0
69682	02322042191	02322042191	2019-08-20 21:23:38.354222+00	2019-05-03	-354000	1	2	operacion	trans.ctas	143	5	0
69683	02322053978	02322053978	2019-08-20 21:23:38.354222+00	2019-05-03	-236000	1	2	operacion	trans.ctas	143	5	0
69684	12202730460	12202730460	2019-08-20 21:23:38.354222+00	2019-05-03	-95140	1	2	operacion	compra pos cta/cte	143	5	0
69685	00000011772	00000011772	2019-08-20 21:23:38.354222+00	2019-05-03	-19590	1	2	operacion	compra pos cta/cte	143	5	0
69686	40001060853	40001060853	2019-08-20 21:23:38.354222+00	2019-05-03	-12000	1	2	operacion	compra pos cta/cte	143	5	0
69687	40001262927	40001262927	2019-08-20 21:23:38.354222+00	2019-05-03	-12000	1	2	operacion	compra pos cta/cte	143	5	0
69688	12435715220	12435715220	2019-08-20 21:23:38.354222+00	2019-05-06	-50000	1	2	operacion	banesco pago movil	143	5	0
69689	12435715220	12435715220	2019-08-20 21:23:38.354222+00	2019-05-06	-150	1	2	operacion	banesco pago movil	143	5	0
69690	12435721244	12435721244	2019-08-20 21:23:38.354222+00	2019-05-06	-5000	1	2	operacion	banesco pago movil	143	5	0
69691	12636148267	12636148267	2019-08-20 21:23:38.354222+00	2019-05-06	-11000	1	2	operacion	banesco pago movil	143	5	0
69692	12636121540	12636121540	2019-08-20 21:23:38.354222+00	2019-05-06	-57000	1	2	operacion	banesco pago movil	143	5	0
69693	12636121540	12636121540	2019-08-20 21:23:38.354222+00	2019-05-06	-171	1	2	operacion	banesco pago movil	143	5	0
69694	12536055026	12536055026	2019-08-20 21:23:38.354222+00	2019-05-06	-500000	1	2	operacion	banesco pago movil	143	5	0
69695	12536055026	12536055026	2019-08-20 21:23:38.354222+00	2019-05-06	-1500	1	2	operacion	banesco pago movil	143	5	0
69696	12435885139	12435885139	2019-08-20 21:23:38.354222+00	2019-05-06	-60	1	2	operacion	com. banesco pago movil	143	5	0
69697	12435792254	12435792254	2019-08-20 21:23:38.354222+00	2019-05-06	-5000	1	2	operacion	banesco pago movil	143	5	0
69698	12413523520	12413523520	2019-08-20 21:23:38.354222+00	2019-05-06	-45810	1	2	operacion	compra pos cta/cte	143	5	0
69699	12447410010	12447410010	2019-08-20 21:23:38.354222+00	2019-05-06	-58000	1	2	operacion	compra pos cta/cte parque el agua	143	5	0
69700	12519349012	12519349012	2019-08-20 21:23:38.354222+00	2019-05-06	-10620	1	2	operacion	compra pos cta/cte	143	5	0
69701	12521655024	12521655024	2019-08-20 21:23:38.354222+00	2019-05-06	-42473.2617	1	2	operacion	compra pos cta/cte	143	5	0
69702	12521660188	12521660188	2019-08-20 21:23:38.354222+00	2019-05-06	-700	1	2	operacion	compra pos cta/cte	143	5	0
69703	12521791919	12521791919	2019-08-20 21:23:38.354222+00	2019-05-06	-16800	1	2	operacion	compra pos cta/cte	143	5	0
69704	12521859902	12521859902	2019-08-20 21:23:38.354222+00	2019-05-06	-6250	1	2	operacion	compra pos cta/cte	143	5	0
69705	12657280012	12657280012	2019-08-20 21:23:38.354222+00	2019-05-06	-2000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69706	12612730892	12612730892	2019-08-20 21:23:38.354222+00	2019-05-06	-5990	1	2	operacion	compra pos cta/cte	143	5	0
69707	12628260034	12628260034	2019-08-20 21:23:38.354222+00	2019-05-06	-9065	1	2	operacion	compra pos cta/cte pasteleria charlies	143	5	0
69708	12619273270	12619273270	2019-08-20 21:23:38.354222+00	2019-05-06	-17100	1	2	operacion	compra pos cta/cte	143	5	0
69709	12620339661	12620339661	2019-08-20 21:23:38.354222+00	2019-05-06	-17900	1	2	operacion	compra pos cta/cte	143	5	0
69710	12673010012	12673010012	2019-08-20 21:23:38.354222+00	2019-05-06	-30345	1	2	operacion	compra pos cta/cte burgers	143	5	0
69711	12673010013	12673010013	2019-08-20 21:23:38.354222+00	2019-05-06	-3000	1	2	operacion	compra pos cta/cte burgers	143	5	0
69712	11136225592	11136225592	2019-08-20 21:23:38.354222+00	2019-05-07	-15000	1	2	operacion	trf transfer/otros bancos     0116	143	5	0
69713	11136225592	11136225592	2019-08-20 21:23:38.354222+00	2019-05-07	-15	1	2	operacion	comision trf otros bcos	143	5	0
69714	12712000858	12712000858	2019-08-20 21:23:38.354222+00	2019-05-07	-75000	1	2	operacion	compra pos cta/cte	143	5	0
69715	91410080000	91410080000	2019-08-20 21:23:38.354222+00	2019-05-07	-7040	1	2	operacion	compra pos cta/cte	143	5	0
69716	91410080000	91410080000	2019-08-20 21:23:38.354222+00	2019-05-07	7040	1	1	operacion	rv compra cta/cte-691410080000	143	5	0
69717	91440080000	91440080000	2019-08-20 21:23:38.354222+00	2019-05-07	-7040	1	2	operacion	compra pos cta/cte	143	5	0
69718	91440080000	91440080000	2019-08-20 21:23:38.354222+00	2019-05-07	7040	1	1	operacion	rv compra cta/cte-691440080000	143	5	0
69719	12836717432	12836717432	2019-08-20 21:23:38.354222+00	2019-05-08	-13200	1	2	operacion	banesco pago movil	143	5	0
69720	12813187843	12813187843	2019-08-20 21:23:38.354222+00	2019-05-08	-5990	1	2	operacion	compra pos cta/cte	143	5	0
69721	12819073388	12819073388	2019-08-20 21:23:38.354222+00	2019-05-08	-13350	1	2	operacion	compra pos cta/cte	143	5	0
69722	12936988848	12936988848	2019-08-20 21:23:38.354222+00	2019-05-09	-50000	1	2	operacion	banesco pago movil	143	5	0
69723	12936988848	12936988848	2019-08-20 21:23:38.354222+00	2019-05-09	-150	1	2	operacion	banesco pago movil	143	5	0
69724	00000104630	00000104630	2019-08-20 21:23:38.354222+00	2019-05-09	-17400	1	2	operacion	compra pos cta/cte	143	5	0
69725	13337877233	13337877233	2019-08-20 21:23:38.354222+00	2019-05-13	-53000	1	2	operacion	banesco pago movil	143	5	0
69726	13337877233	13337877233	2019-08-20 21:23:38.354222+00	2019-05-13	-159	1	2	operacion	banesco pago movil	143	5	0
69727	13337828474	13337828474	2019-08-20 21:23:38.354222+00	2019-05-13	-1500	1	2	operacion	banesco pago movil	143	5	0
69728	13337828474	13337828474	2019-08-20 21:23:38.354222+00	2019-05-13	-6	1	2	operacion	banesco pago movil	143	5	0
69729	02338491475	02338491475	2019-08-20 21:23:38.354222+00	2019-05-13	109000	1	1	operacion	trans.ctas	143	5	0
69730	13259400085	13259400085	2019-08-20 21:23:38.354222+00	2019-05-13	-35900	1	2	operacion	compra pos cta/cte charlies cream	143	5	0
69731	13312147942	13312147942	2019-08-20 21:23:38.354222+00	2019-05-13	-15400	1	2	operacion	compra pos cta/cte	143	5	0
69732	13357280043	13357280043	2019-08-20 21:23:38.354222+00	2019-05-13	-2500	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69733	84705953444	84705953444	2019-08-20 21:23:38.354222+00	2019-05-14	30000	1	1	operacion	banesco pago movil	143	5	0
69734	29241059929	29241059929	2019-08-20 21:23:38.354222+00	2019-05-14	-10000	1	2	operacion	trans.ctas	143	5	0
69735	84705196847	84705196847	2019-08-20 21:23:38.354222+00	2019-05-15	75000	1	1	operacion	banesco pago movil	143	5	0
69736	13538357786	13538357786	2019-08-20 21:23:38.354222+00	2019-05-15	-9000	1	2	operacion	banesco pago movil	143	5	0
69737	55734312929	55734312929	2019-08-20 21:23:38.354222+00	2019-05-15	-82500	1	2	operacion	trans.ctas	143	5	0
69738	13638722903	13638722903	2019-08-20 21:23:38.354222+00	2019-05-16	-4000	1	2	operacion	banesco pago movil	143	5	0
69739	14039612505	14039612505	2019-08-20 21:23:38.354222+00	2019-05-20	-25000	1	2	operacion	banesco pago movil	143	5	0
69740	13839213145	13839213145	2019-08-20 21:23:38.354222+00	2019-05-20	-90000	1	2	operacion	banesco pago movil	143	5	0
69741	13839213145	13839213145	2019-08-20 21:23:38.354222+00	2019-05-20	-270	1	2	operacion	banesco pago movil	143	5	0
69742	02349325109	02349325109	2019-08-20 21:23:38.354222+00	2019-05-20	116000	1	1	operacion	trans.ctas	143	5	0
69743	98409500929	98409500929	2019-08-20 21:23:38.354222+00	2019-05-20	-25000	1	2	operacion	trans.ctas	143	5	0
69744	02352174810	02352174810	2019-08-20 21:23:38.354222+00	2019-05-20	60000	1	1	operacion	trans.ctas	143	5	0
69745	14139776250	14139776250	2019-08-20 21:23:38.354222+00	2019-05-21	-15000	1	2	operacion	banesco pago movil	143	5	0
69746	84705176805	84705176805	2019-08-20 21:23:38.354222+00	2019-05-22	62000	1	1	operacion	banesco pago movil	143	5	0
69747	14240051814	14240051814	2019-08-20 21:23:38.354222+00	2019-05-22	-80000	1	2	operacion	banesco pago movil	143	5	0
69748	00000092821	00000092821	2019-08-20 21:23:38.354222+00	2019-05-24	300000	1	1	operacion	trf desde otro bco  00000000000000422374 0105	143	5	0
69749	84705675892	84705675892	2019-08-20 21:23:38.354222+00	2019-05-24	100000	1	1	operacion	banesco pago movil	143	5	0
69750	02360127660	02360127660	2019-08-20 21:23:38.354222+00	2019-05-24	-300000	1	2	operacion	trans.ctas	143	5	0
69751	11194520466	11194520466	2019-08-20 21:23:38.354222+00	2019-05-27	-85000	1	2	operacion	trf transfer/otros bancos     0128	143	5	0
69752	11194520466	11194520466	2019-08-20 21:23:38.354222+00	2019-05-27	-85	1	2	operacion	comision trf otros bcos	143	5	0
69753	02363226483	02363226483	2019-08-20 21:23:38.354222+00	2019-05-27	100000	1	1	operacion	trans.ctas	143	5	0
69754	38544858929	38544858929	2019-08-20 21:23:38.354222+00	2019-05-27	-20000	1	2	operacion	trans.ctas	143	5	0
69755	14512540626	14512540626	2019-08-20 21:23:38.354222+00	2019-05-27	-5000	1	2	operacion	compra pos cta/cte	143	5	0
69756	14516238129	14516238129	2019-08-20 21:23:38.354222+00	2019-05-27	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69757	14501018412	14501018412	2019-08-20 21:23:38.354222+00	2019-05-27	-36800	1	2	operacion	compra pos cta/cte	143	5	0
69758	14712874716	14712874716	2019-08-20 21:23:38.354222+00	2019-05-27	-16000	1	2	operacion	compra pos cta/cte	143	5	0
69759	14757280022	14757280022	2019-08-20 21:23:38.354222+00	2019-05-27	-5000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69760	02371467200	02371467200	2019-08-20 21:23:38.354222+00	2019-05-30	-28000	1	2	operacion	trans.ctas	143	5	0
69761	15142684316	15142684316	2019-08-20 21:23:38.354222+00	2019-05-31	-261000	1	2	operacion	banesco pago movil	143	5	0
69762	15142684316	15142684316	2019-08-20 21:23:38.354222+00	2019-05-31	-783	1	2	operacion	banesco pago movil	143	5	0
69763	15142689225	15142689225	2019-08-20 21:23:38.354222+00	2019-05-31	-23000	1	2	operacion	banesco pago movil	143	5	0
69764	15142689225	15142689225	2019-08-20 21:23:38.354222+00	2019-05-31	-69	1	2	operacion	banesco pago movil	143	5	0
69765	02374162221	02374162221	2019-08-20 21:23:38.354222+00	2019-05-31	1562500	1	1	operacion	trans.ctas	143	5	0
69766	02374197763	02374197763	2019-08-20 21:23:38.354222+00	2019-05-31	-276750	1	2	operacion	trans.ctas	143	5	0
69767	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-05-31	-30.5599995	1	2	operacion	intereses por sobregiro	143	5	0
69768	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-05-31	-60	1	2	operacion	com.serv.mtto cta	143	5	0
69769	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-05-31	-120	1	2	operacion	emision de estado de cuenta	143	5	0
69770	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-05-31	3.3900001	1	1	operacion	intereses	143	5	0
69771	15157280015	15157280015	2019-08-20 21:23:38.354222+00	2019-05-31	-2500	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69772	15142684316	15142684316	2019-08-20 21:23:38.354222+00	2019-06-04	261000	1	1	operacion	rv. banesco pago movil	143	5	0
69773	15142684316	15142684316	2019-08-20 21:23:38.354222+00	2019-06-04	783	1	1	operacion	rv. com. banesco pago movil	143	5	0
69774	15142689225	15142689225	2019-08-20 21:23:38.354222+00	2019-06-04	23000	1	1	operacion	rv. banesco pago movil	143	5	0
69775	15142689225	15142689225	2019-08-20 21:23:38.354222+00	2019-06-04	69	1	1	operacion	rv. com. banesco pago movil	143	5	0
69776	11221003981	11221003981	2019-08-20 21:23:38.354222+00	2019-06-04	-2000000	1	2	operacion	trf.ob 0105 v012506929 bernardo bossio 0689	143	5	0
69777	11221003981	11221003981	2019-08-20 21:23:38.354222+00	2019-06-04	-2000	1	2	operacion	comision trf otros bcos	143	5	0
69778	02952627091	02952627091	2019-08-20 21:23:38.354222+00	2019-06-04	-14.2200003	1	2	operacion	pago cantv	143	5	0
69779	15543530920	15543530920	2019-08-20 21:23:38.354222+00	2019-06-04	-100000	1	2	operacion	banesco pago movil	143	5	0
69780	15543530920	15543530920	2019-08-20 21:23:38.354222+00	2019-06-04	-300	1	2	operacion	banesco pago movil	143	5	0
69781	15443244681	15443244681	2019-08-20 21:23:38.354222+00	2019-06-04	-50000	1	2	operacion	banesco pago movil	143	5	0
69782	15443244681	15443244681	2019-08-20 21:23:38.354222+00	2019-06-04	-150	1	2	operacion	banesco pago movil	143	5	0
69783	15343083859	15343083859	2019-08-20 21:23:38.354222+00	2019-06-04	-500000	1	2	operacion	banesco pago movil	143	5	0
69784	15343083859	15343083859	2019-08-20 21:23:38.354222+00	2019-06-04	-1500	1	2	operacion	banesco pago movil	143	5	0
69785	15242788237	15242788237	2019-08-20 21:23:38.354222+00	2019-06-04	-200000	1	2	operacion	banesco pago movil	143	5	0
69786	15242788237	15242788237	2019-08-20 21:23:38.354222+00	2019-06-04	-600	1	2	operacion	banesco pago movil	143	5	0
69787	15242776229	15242776229	2019-08-20 21:23:38.354222+00	2019-06-04	-215000	1	2	operacion	banesco pago movil	143	5	0
69788	15242776229	15242776229	2019-08-20 21:23:38.354222+00	2019-06-04	-645	1	2	operacion	banesco pago movil	143	5	0
69789	02374607689	02374607689	2019-08-20 21:23:38.354222+00	2019-06-04	-120000	1	2	operacion	trf.mb 0134 v010201790 farias moreno jos 0689	143	5	0
69790	02375878555	02375878555	2019-08-20 21:23:38.354222+00	2019-06-04	-58000	1	2	operacion	trf.mb 0134 j410830158 distribuidora fel 0689	143	5	0
69791	02375962149	02375962149	2019-08-20 21:23:38.354222+00	2019-06-04	7832892	1	1	operacion	trf.mb 0134 j400941300 d2 internacional  0689	143	5	0
69792	02377700532	02377700532	2019-08-20 21:23:38.354222+00	2019-06-04	-2540000	1	2	operacion	trf.mb 0134 j405122650 academia naja bel 0689	143	5	0
69793	02377704552	02377704552	2019-08-20 21:23:38.354222+00	2019-06-04	-1143000	1	2	operacion	trf.mb 0134 v017897845 faillace martinez 0689	143	5	0
69794	92844701929	92844701929	2019-08-20 21:23:38.354222+00	2019-06-04	-108000	1	2	operacion	trf.mb 0134 v018059198 colmenarez carruy 0689	143	5	0
69795	00000106496	00000106496	2019-08-20 21:23:38.354222+00	2019-06-04	-16000	1	2	operacion	compra pos cta/cte	143	5	0
69796	15269790011	15269790011	2019-08-20 21:23:38.354222+00	2019-06-04	-50700	1	2	operacion	compra pos cta/cte villa 2013 tu pizzeri	143	5	0
69797	15281430031	15281430031	2019-08-20 21:23:38.354222+00	2019-06-04	-28360	1	2	operacion	compra pos cta/cte prolicor pampatar	143	5	0
69798	15200660664	15200660664	2019-08-20 21:23:38.354222+00	2019-06-04	-1600	1	2	operacion	compra pos cta/cte	143	5	0
69799	27180020000	27180020000	2019-08-20 21:23:38.354222+00	2019-06-04	-39160	1	2	operacion	compra pos cta/cte	143	5	0
69800	15359400025	15359400025	2019-08-20 21:23:38.354222+00	2019-06-04	-3700	1	2	operacion	compra pos cta/cte charlies cream	143	5	0
69801	15359400042	15359400042	2019-08-20 21:23:38.354222+00	2019-06-04	-65450	1	2	operacion	compra pos cta/cte charlies cream	143	5	0
69802	15314856702	15314856702	2019-08-20 21:23:38.354222+00	2019-06-04	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69803	15317176183	15317176183	2019-08-20 21:23:38.354222+00	2019-06-04	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69804	00000000539	00000000539	2019-08-20 21:23:38.354222+00	2019-06-04	-80010	1	2	operacion	compra pos cta/cte	143	5	0
69805	00000016354	00000016354	2019-08-20 21:23:38.354222+00	2019-06-04	-55339	1	2	operacion	compra pos cta/cte	143	5	0
69806	15371400025	15371400025	2019-08-20 21:23:38.354222+00	2019-06-04	-21840	1	2	operacion	compra pos cta/cte sigo bodegon (parq.co	143	5	0
69807	15371840039	15371840039	2019-08-20 21:23:38.354222+00	2019-06-04	-26138.6699	1	2	operacion	compra pos cta/cte sigo minimarket	143	5	0
69808	00000000552	00000000552	2019-08-20 21:23:38.354222+00	2019-06-04	-5950	1	2	operacion	compra pos cta/cte	143	5	0
69809	15412270955	15412270955	2019-08-20 21:23:38.354222+00	2019-06-04	-17500	1	2	operacion	compra pos cta/cte	143	5	0
69810	40001368105	40001368105	2019-08-20 21:23:38.354222+00	2019-06-04	-328600	1	2	operacion	compra pos cta/cte	143	5	0
69811	40001046456	40001046456	2019-08-20 21:23:38.354222+00	2019-06-04	-16200	1	2	operacion	compra pos cta/cte	143	5	0
69812	15460010057	15460010057	2019-08-20 21:23:38.354222+00	2019-06-04	-71850	1	2	operacion	compra pos cta/cte total wine (punta de	143	5	0
69813	15512001563	15512001563	2019-08-20 21:23:38.354222+00	2019-06-04	-140000	1	2	operacion	compra pos cta/cte	143	5	0
69814	15512454512	15512454512	2019-08-20 21:23:38.354222+00	2019-06-04	-19000	1	2	operacion	compra pos cta/cte	143	5	0
69815	15559400067	15559400067	2019-08-20 21:23:38.354222+00	2019-06-04	-39050	1	2	operacion	compra pos cta/cte charlies cream	143	5	0
69816	15511240010	15511240010	2019-08-20 21:23:38.354222+00	2019-06-04	-16119.2695	1	2	operacion	compra pos cta/cte digitel porlamar	143	5	0
69817	15519224809	15519224809	2019-08-20 21:23:38.354222+00	2019-06-04	-30000	1	2	operacion	compra pos cta/cte	143	5	0
69818	15242788237	15242788237	2019-08-20 21:23:38.354222+00	2019-06-05	200000	1	1	operacion	rv. banesco pago movil	143	5	0
69819	15242788237	15242788237	2019-08-20 21:23:38.354222+00	2019-06-05	600	1	1	operacion	rv. com. banesco pago movil	143	5	0
69820	15503444817	15503444817	2019-08-20 21:23:38.354222+00	2019-06-05	-136840	1	2	operacion	compra pos cta/cte	143	5	0
69821	15605595632	15605595632	2019-08-20 21:23:38.354222+00	2019-06-05	-295000	1	2	operacion	compra pos cta/cte	143	5	0
69822	15606144943	15606144943	2019-08-20 21:23:38.354222+00	2019-06-05	-145000	1	2	operacion	compra pos cta/cte	143	5	0
69823	15606144959	15606144959	2019-08-20 21:23:38.354222+00	2019-06-05	-180000	1	2	operacion	compra pos cta/cte	143	5	0
69824	15606949907	15606949907	2019-08-20 21:23:38.354222+00	2019-06-05	-240000	1	2	operacion	compra pos cta/cte	143	5	0
69825	15820032050	15820032050	2019-08-20 21:23:38.354222+00	2019-06-07	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69826	16144963565	16144963565	2019-08-20 21:23:38.354222+00	2019-06-10	-140000	1	2	operacion	banesco pago movil	143	5	0
69827	16144963565	16144963565	2019-08-20 21:23:38.354222+00	2019-06-10	-420	1	2	operacion	banesco pago movil	143	5	0
69828	16144943767	16144943767	2019-08-20 21:23:38.354222+00	2019-06-10	-60000	1	2	operacion	banesco pago movil	143	5	0
69829	16144943767	16144943767	2019-08-20 21:23:38.354222+00	2019-06-10	-180	1	2	operacion	banesco pago movil	143	5	0
69830	16144888978	16144888978	2019-08-20 21:23:38.354222+00	2019-06-10	-10000	1	2	operacion	banesco pago movil	143	5	0
69831	16144888978	16144888978	2019-08-20 21:23:38.354222+00	2019-06-10	-30	1	2	operacion	banesco pago movil	143	5	0
69832	16044725553	16044725553	2019-08-20 21:23:38.354222+00	2019-06-10	-4000	1	2	operacion	banesco pago movil	143	5	0
69833	02389463431	02389463431	2019-08-20 21:23:38.354222+00	2019-06-10	200000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69834	02387997111	02387997111	2019-08-20 21:23:38.354222+00	2019-06-10	-10000	1	2	operacion	trf.mb 0134 j300188779 pan de paris, c.a 0689	143	5	0
69835	15917781444	15917781444	2019-08-20 21:23:38.354222+00	2019-06-10	-2000	1	2	operacion	compra pos cta/cte	143	5	0
69836	15960600015	15960600015	2019-08-20 21:23:38.354222+00	2019-06-10	-46400	1	2	operacion	compra pos cta/cte farmacia milagros	143	5	0
69837	00000005422	00000005422	2019-08-20 21:23:38.354222+00	2019-06-10	-8000	1	2	operacion	compra pos cta/cte	143	5	0
69838	00000001319	00000001319	2019-08-20 21:23:38.354222+00	2019-06-10	-46900	1	2	operacion	compra pos cta/cte	143	5	0
69839	16014344261	16014344261	2019-08-20 21:23:38.354222+00	2019-06-10	-10000	1	2	operacion	compra pos cta/cte	143	5	0
69840	00000180041	00000180041	2019-08-20 21:23:38.354222+00	2019-06-10	-18720	1	2	operacion	compra pos cta/cte	143	5	0
69841	16022010687	16022010687	2019-08-20 21:23:38.354222+00	2019-06-10	-12000	1	2	operacion	compra pos cta/cte	143	5	0
69842	16022394631	16022394631	2019-08-20 21:23:38.354222+00	2019-06-10	-7800	1	2	operacion	compra pos cta/cte	143	5	0
69843	16157280026	16157280026	2019-08-20 21:23:38.354222+00	2019-06-10	-3500	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69844	16114003788	16114003788	2019-08-20 21:23:38.354222+00	2019-06-10	-6000	1	2	operacion	compra pos cta/cte	143	5	0
69845	16120003942	16120003942	2019-08-20 21:23:38.354222+00	2019-06-10	-8500	1	2	operacion	compra pos cta/cte	143	5	0
69846	84705053098	84705053098	2019-08-20 21:23:38.354222+00	2019-06-12	20000	1	1	operacion	banesco pago movil	143	5	0
69847	84705267178	84705267178	2019-08-20 21:23:38.354222+00	2019-06-12	150000	1	1	operacion	banesco pago movil	143	5	0
69848	16345494161	16345494161	2019-08-20 21:23:38.354222+00	2019-06-12	-200000	1	2	operacion	banesco pago movil	143	5	0
69849	16345494161	16345494161	2019-08-20 21:23:38.354222+00	2019-06-12	-600	1	2	operacion	banesco pago movil	143	5	0
69850	16345417024	16345417024	2019-08-20 21:23:38.354222+00	2019-06-12	-2000	1	2	operacion	banesco pago movil	143	5	0
69851	16345417024	16345417024	2019-08-20 21:23:38.354222+00	2019-06-12	-6	1	2	operacion	banesco pago movil	143	5	0
69852	02393664926	02393664926	2019-08-20 21:23:38.354222+00	2019-06-12	206600	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69853	65517597929	65517597929	2019-08-20 21:23:38.354222+00	2019-06-12	-64000	1	2	operacion	trf.mb 0134 v011437061 castillo marcos j 0689	143	5	0
69854	38427911929	38427911929	2019-08-20 21:23:38.354222+00	2019-06-12	-40000	1	2	operacion	trf.mb 0134 v015565827 diaz duarte maria 0689	143	5	0
69855	50510407929	50510407929	2019-08-20 21:23:38.354222+00	2019-06-12	-32000	1	2	operacion	trf.mb 0134 v011437061 castillo marcos j 0689	143	5	0
69856	16312026253	16312026253	2019-08-20 21:23:38.354222+00	2019-06-12	-17500	1	2	operacion	compra pos cta/cte	143	5	0
69857	16445905134	16445905134	2019-08-20 21:23:38.354222+00	2019-06-13	-250000	1	2	operacion	banesco pago movil	143	5	0
69858	16445905134	16445905134	2019-08-20 21:23:38.354222+00	2019-06-13	-750	1	2	operacion	banesco pago movil	143	5	0
69859	02396210322	02396210322	2019-08-20 21:23:38.354222+00	2019-06-13	-340000	1	2	operacion	trf.mb 0134 v004371082 alejos salmeron c 0689	143	5	0
69860	02396222373	02396222373	2019-08-20 21:23:38.354222+00	2019-06-13	-260000	1	2	operacion	trf.mb 0134 v010512358 gonzalez rivero j 0689	143	5	0
69861	02396679730	02396679730	2019-08-20 21:23:38.354222+00	2019-06-13	-373269.312	1	2	operacion	trf.mb 0134 j303624731 conjunto parque r 0689	143	5	0
69862	02395970703	02395970703	2019-08-20 21:23:38.354222+00	2019-06-13	2025255	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69863	00000001984	00000001984	2019-08-20 21:23:38.354222+00	2019-06-13	-7330	1	2	operacion	compra pos cta/cte	143	5	0
69864	11254630571	11254630571	2019-08-20 21:23:38.354222+00	2019-06-14	-30000	1	2	operacion	trf.ob 0114 v008382149 octavio velasquez 0689	143	5	0
69865	11254630571	11254630571	2019-08-20 21:23:38.354222+00	2019-06-14	-30	1	2	operacion	comision trf otros bcos	143	5	0
69866	11254630571	11254630571	2019-08-20 21:23:38.354222+00	2019-06-14	30000	1	1	operacion	trf.ob 0114 v008382149 octavio velasquez 0689	143	5	0
69867	84705766125	84705766125	2019-08-20 21:23:38.354222+00	2019-06-14	400000	1	1	operacion	banesco pago movil	143	5	0
69868	16546128257	16546128257	2019-08-20 21:23:38.354222+00	2019-06-14	-100000	1	2	operacion	banesco pago movil	143	5	0
69869	16546128257	16546128257	2019-08-20 21:23:38.354222+00	2019-06-14	-300	1	2	operacion	banesco pago movil	143	5	0
69870	02398879593	02398879593	2019-08-20 21:23:38.354222+00	2019-06-14	35000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69871	71022720929	71022720929	2019-08-20 21:23:38.354222+00	2019-06-14	-380000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69872	02398289970	02398289970	2019-08-20 21:23:38.354222+00	2019-06-14	-303750	1	2	operacion	trf.mb 0134 v017408602 brito sanchez eri 0689	143	5	0
69873	02398358354	02398358354	2019-08-20 21:23:38.354222+00	2019-06-14	-100000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69874	02398480556	02398480556	2019-08-20 21:23:38.354222+00	2019-06-14	-240000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69875	02397327329	02397327329	2019-08-20 21:23:38.354222+00	2019-06-14	-23500	1	2	operacion	trf.mb 0134 j300188779 pan de paris, c.a 0689	143	5	0
69876	16523900001	16523900001	2019-08-20 21:23:38.354222+00	2019-06-14	-4000	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69877	16504709376	16504709376	2019-08-20 21:23:38.354222+00	2019-06-14	-27720	1	2	operacion	compra pos cta/cte	143	5	0
69878	16589280003	16589280003	2019-08-20 21:23:38.354222+00	2019-06-14	-6000	1	2	operacion	compra pos cta/cte dn glass	143	5	0
69879	16514673617	16514673617	2019-08-20 21:23:38.354222+00	2019-06-14	-7260	1	2	operacion	compra pos cta/cte	143	5	0
69880	16501896157	16501896157	2019-08-20 21:23:38.354222+00	2019-06-14	-52650	1	2	operacion	compra pos cta/cte	143	5	0
69881	84703534040	84703534040	2019-08-20 21:23:38.354222+00	2019-06-21	740000	1	1	operacion	banesco pago movil	143	5	0
69882	02410504534	02410504534	2019-08-20 21:23:38.354222+00	2019-06-21	-640000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69883	17649081612	17649081612	2019-08-20 21:23:38.354222+00	2019-06-25	-8000	1	2	operacion	banesco pago movil	143	5	0
69884	17548835450	17548835450	2019-08-20 21:23:38.354222+00	2019-06-25	-60000	1	2	operacion	banesco pago movil	143	5	0
69885	17548835450	17548835450	2019-08-20 21:23:38.354222+00	2019-06-25	-180	1	2	operacion	banesco pago movil	143	5	0
69886	17548840281	17548840281	2019-08-20 21:23:38.354222+00	2019-06-25	-60000	1	2	operacion	banesco pago movil	143	5	0
69887	17548840281	17548840281	2019-08-20 21:23:38.354222+00	2019-06-25	-180	1	2	operacion	banesco pago movil	143	5	0
69888	02414079201	02414079201	2019-08-20 21:23:38.354222+00	2019-06-25	100000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69889	17318880050	17318880050	2019-08-20 21:23:38.354222+00	2019-06-25	-8250	1	2	operacion	compra pos cta/cte bakhos full print	143	5	0
69890	17415771529	17415771529	2019-08-20 21:23:38.354222+00	2019-06-25	-5000	1	2	operacion	compra pos cta/cte	143	5	0
69891	17422205128	17422205128	2019-08-20 21:23:38.354222+00	2019-06-25	-7800	1	2	operacion	compra pos cta/cte	143	5	0
69892	17516007533	17516007533	2019-08-20 21:23:38.354222+00	2019-06-25	-7800	1	2	operacion	compra pos cta/cte	143	5	0
69893	17519286749	17519286749	2019-08-20 21:23:38.354222+00	2019-06-25	-7260	1	2	operacion	compra pos cta/cte	143	5	0
69894	17519420597	17519420597	2019-08-20 21:23:38.354222+00	2019-06-25	-10000	1	2	operacion	compra pos cta/cte	143	5	0
69895	17612007600	17612007600	2019-08-20 21:23:38.354222+00	2019-06-25	-4500	1	2	operacion	compra pos cta/cte	143	5	0
69896	17612413670	17612413670	2019-08-20 21:23:38.354222+00	2019-06-25	-20000	1	2	operacion	compra pos cta/cte	143	5	0
69897	00000065085	00000065085	2019-08-20 21:23:38.354222+00	2019-06-26	98000	1	1	operacion	trf.ob 0115 v010200257 grimaldi de bossi 0689	143	5	0
69898	17749542836	17749542836	2019-08-20 21:23:38.354222+00	2019-06-26	-70000	1	2	operacion	banesco pago movil	143	5	0
69899	17749542836	17749542836	2019-08-20 21:23:38.354222+00	2019-06-26	-210	1	2	operacion	banesco pago movil	143	5	0
69900	02416663982	02416663982	2019-08-20 21:23:38.354222+00	2019-06-26	150000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69901	02417107454	02417107454	2019-08-20 21:23:38.354222+00	2019-06-26	-100000	1	2	operacion	trf.mb 0134 v006506186 ramos noriega jos 0689	143	5	0
69902	17712081723	17712081723	2019-08-20 21:23:38.354222+00	2019-06-26	-19200	1	2	operacion	compra pos cta/cte	143	5	0
69903	17757280027	17757280027	2019-08-20 21:23:38.354222+00	2019-06-26	-3500	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69904	17748890072	17748890072	2019-08-20 21:23:38.354222+00	2019-06-26	-30000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
69905	17748890075	17748890075	2019-08-20 21:23:38.354222+00	2019-06-26	-8000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
69906	17748890090	17748890090	2019-08-20 21:23:38.354222+00	2019-06-26	-3000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
69907	17700030151	17700030151	2019-08-20 21:23:38.354222+00	2019-06-26	-21550	1	2	operacion	compra pos cta/cte farmacia la restinga	143	5	0
69908	84723416620	84723416620	2019-08-20 21:23:38.354222+00	2019-06-28	350000	1	1	operacion	banesco pago movil	143	5	0
69909	84722532250	84722532250	2019-08-20 21:23:38.354222+00	2019-06-28	70000	1	1	operacion	banesco pago movil	143	5	0
69910	02422439188	02422439188	2019-08-20 21:23:38.354222+00	2019-06-28	-350000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69911	02422442636	02422442636	2019-08-20 21:23:38.354222+00	2019-06-28	-62980	1	2	operacion	trf.mb 0134 v018059198 colmenarez carruy 0689	143	5	0
69912	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-06-28	-60	1	2	operacion	com.serv.mtto cta	143	5	0
69913	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-06-28	-120	1	2	operacion	emision de estado de cuenta	143	5	0
69914	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-06-28	1.77999997	1	1	operacion	intereses	143	5	0
69915	19437022929	19437022929	2019-08-20 21:23:38.354222+00	2019-07-01	-435000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69916	02423459121	02423459121	2019-08-20 21:23:38.354222+00	2019-07-01	35000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69917	02423469848	02423469848	2019-08-20 21:23:38.354222+00	2019-07-01	-35000	1	2	operacion	trf.mb 0134 j299745332 servivet c.a. 0689	143	5	0
69918	02426096575	02426096575	2019-08-20 21:23:38.354222+00	2019-07-01	10000000	1	1	operacion	trf.mb 0134 j400941300 d2 internacional  0689	143	5	0
69919	02426281116	02426281116	2019-08-20 21:23:38.354222+00	2019-07-01	-342000	1	2	operacion	trf.mb 0134 v017408602 brito sanchez eri 0689	143	5	0
69920	18223900004	18223900004	2019-08-20 21:23:38.354222+00	2019-07-01	-4570	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69921	18248890031	18248890031	2019-08-20 21:23:38.354222+00	2019-07-01	-20000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
69922	18218009208	18218009208	2019-08-20 21:23:38.354222+00	2019-07-01	-4500	1	2	operacion	compra pos cta/cte	143	5	0
69923	40001461122	40001461122	2019-08-20 21:23:38.354222+00	2019-07-01	-448000	1	2	operacion	compra pos cta/cte	143	5	0
69924	00000204807	00000204807	2019-08-20 21:23:38.354222+00	2019-07-01	-62860	1	2	operacion	compra pos cta/cte	143	5	0
69925	02427386792	02427386792	2019-08-20 21:23:38.354222+00	2019-07-02	744831	1	1	operacion	trf.mb 0134 j400941300 d2 internacional  0689	143	5	0
69926	64235960929	64235960929	2019-08-20 21:23:38.354222+00	2019-07-02	-150000	1	2	operacion	trf.mb 0134 v006506186 ramos noriega jos 0689	143	5	0
69927	18312009359	18312009359	2019-08-20 21:23:38.354222+00	2019-07-02	-6000	1	2	operacion	compra pos cta/cte	143	5	0
69928	18316009486	18316009486	2019-08-20 21:23:38.354222+00	2019-07-02	-6000	1	2	operacion	compra pos cta/cte	143	5	0
69929	00000005409	00000005409	2019-08-20 21:23:38.354222+00	2019-07-02	-7330	1	2	operacion	compra pos cta/cte	143	5	0
69930	18318009549	18318009549	2019-08-20 21:23:38.354222+00	2019-07-02	-3000	1	2	operacion	compra pos cta/cte	143	5	0
69931	18319021312	18319021312	2019-08-20 21:23:38.354222+00	2019-07-02	-12000	1	2	operacion	compra pos cta/cte	143	5	0
69932	18321872409	18321872409	2019-08-20 21:23:38.354222+00	2019-07-02	-6000	1	2	operacion	compra pos cta/cte	143	5	0
69933	18300221046	18300221046	2019-08-20 21:23:38.354222+00	2019-07-02	-10450	1	2	operacion	compra pos cta/cte	143	5	0
69934	18300222221	18300222221	2019-08-20 21:23:38.354222+00	2019-07-02	-18448	1	2	operacion	compra pos cta/cte	143	5	0
69935	18300869242	18300869242	2019-08-20 21:23:38.354222+00	2019-07-02	-4600	1	2	operacion	compra pos cta/cte	143	5	0
69936	11303563911	11303563911	2019-08-20 21:23:38.354222+00	2019-07-03	-2000000	1	2	operacion	trf.ob 0105 v012506929 bernardo bossio 0689	143	5	0
69937	11303563911	11303563911	2019-08-20 21:23:38.354222+00	2019-07-03	-2000	1	2	operacion	comision trf otros bcos	143	5	0
69938	02430496061	02430496061	2019-08-20 21:23:38.354222+00	2019-07-03	-3140000	1	2	operacion	trf.mb 0134 j313340189 grupo inmobiliari 0689	143	5	0
69939	02430521366	02430521366	2019-08-20 21:23:38.354222+00	2019-07-03	-400167.188	1	2	operacion	trf.mb 0134 j303624731 conjunto parque r 0689	143	5	0
69940	02431144702	02431144702	2019-08-20 21:23:38.354222+00	2019-07-03	-228000	1	2	operacion	trf.mb 0134 v016540700 martinez maldonad 0689	143	5	0
69941	01990040761	01990040761	2019-08-20 21:23:38.354222+00	2019-07-03	-1583.09998	1	2	operacion	inclusion de planilla seniat c/cta	143	5	0
69942	13239954929	13239954929	2019-08-20 21:23:38.354222+00	2019-07-03	-50000	1	2	operacion	trf.mb 0134 v013668736 fuentes guevara m 0689	143	5	0
69943	66156368929	66156368929	2019-08-20 21:23:38.354222+00	2019-07-03	-157000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
69944	18412068768	18412068768	2019-08-20 21:23:38.354222+00	2019-07-03	-8000	1	2	operacion	compra pos cta/cte	143	5	0
69945	18448890050	18448890050	2019-08-20 21:23:38.354222+00	2019-07-03	-24000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
69946	18457280069	18457280069	2019-08-20 21:23:38.354222+00	2019-07-03	-7500	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69947	40001299322	40001299322	2019-08-20 21:23:38.354222+00	2019-07-03	-477400	1	2	operacion	compra pos cta/cte	143	5	0
69948	18422642537	18422642537	2019-08-20 21:23:38.354222+00	2019-07-03	-17000	1	2	operacion	compra pos cta/cte	143	5	0
69949	18400516183	18400516183	2019-08-20 21:23:38.354222+00	2019-07-03	-7419	1	2	operacion	compra pos cta/cte	143	5	0
69950	18400926226	18400926226	2019-08-20 21:23:38.354222+00	2019-07-03	-10124	1	2	operacion	compra pos cta/cte	143	5	0
69951	11305966746	11305966746	2019-08-20 21:23:38.354222+00	2019-07-04	-30000	1	2	operacion	trf.ob 0114 v008382249 octavio velasquez 0689	143	5	0
69952	11305966746	11305966746	2019-08-20 21:23:38.354222+00	2019-07-04	-30	1	2	operacion	comision trf otros bcos	143	5	0
69953	02432345380	02432345380	2019-08-20 21:23:38.354222+00	2019-07-04	-33619	1	2	operacion	trf.mb 0134 v017897845 faillace martinez 0689	143	5	0
69954	02432424837	02432424837	2019-08-20 21:23:38.354222+00	2019-07-04	-350000	1	2	operacion	trf.mb 0134 v016545562 bermudez rojas ma 0689	143	5	0
69955	18523900002	18523900002	2019-08-20 21:23:38.354222+00	2019-07-04	-34030	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69956	18510290317	18510290317	2019-08-20 21:23:38.354222+00	2019-07-04	-1500	1	2	operacion	retiro atm cta/cte	143	5	0
69957	18510290317	18510290317	2019-08-20 21:23:38.354222+00	2019-07-04	-75	1	2	operacion	c.serv.cajero aut.	143	5	0
69958	40001409236	40001409236	2019-08-20 21:23:38.354222+00	2019-07-04	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69959	18548890089	18548890089	2019-08-20 21:23:38.354222+00	2019-07-04	-10000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
69960	18518473599	18518473599	2019-08-20 21:23:38.354222+00	2019-07-04	-378420	1	2	operacion	compra pos cta/cte	143	5	0
69961	18520887210	18520887210	2019-08-20 21:23:38.354222+00	2019-07-04	-16000	1	2	operacion	compra pos cta/cte	143	5	0
69962	18523750002	18523750002	2019-08-20 21:23:38.354222+00	2019-07-04	-45591.4688	1	2	operacion	compra pos cta/cte inversiones awm	143	5	0
69963	00000021134	00000021134	2019-08-20 21:23:38.354222+00	2019-07-04	-127589	1	2	operacion	compra pos cta/cte	143	5	0
69964	18751648894	18751648894	2019-08-20 21:23:38.354222+00	2019-07-08	-500000	1	2	operacion	banesco pago movil	143	5	0
69965	18751648894	18751648894	2019-08-20 21:23:38.354222+00	2019-07-08	-1500	1	2	operacion	banesco pago movil	143	5	0
69966	01990004868	01990004868	2019-08-20 21:23:38.354222+00	2019-07-08	-5870	1	2	operacion	inclusion de planilla seniat c/cta	143	5	0
69967	01990004869	01990004869	2019-08-20 21:23:38.354222+00	2019-07-08	-5870	1	2	operacion	inclusion de planilla seniat c/cta	143	5	0
69968	48099130000	48099130000	2019-08-20 21:23:38.354222+00	2019-07-08	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69969	40001366874	40001366874	2019-08-20 21:23:38.354222+00	2019-07-08	-68400	1	2	operacion	compra pos cta/cte	143	5	0
69970	18698280003	18698280003	2019-08-20 21:23:38.354222+00	2019-07-08	-14400	1	2	operacion	compra pos cta/cte subway (sam-marg)	143	5	0
69971	40001209230	40001209230	2019-08-20 21:23:38.354222+00	2019-07-08	-76700	1	2	operacion	compra pos cta/cte	143	5	0
69972	18685940013	18685940013	2019-08-20 21:23:38.354222+00	2019-07-08	-26900	1	2	operacion	compra pos cta/cte mc donald s ( c.c la	143	5	0
69973	18618320099	18618320099	2019-08-20 21:23:38.354222+00	2019-07-08	-16000	1	2	operacion	compra pos cta/cte	143	5	0
69974	18618937800	18618937800	2019-08-20 21:23:38.354222+00	2019-07-08	-94860	1	2	operacion	compra pos cta/cte	143	5	0
69975	39479060000	39479060000	2019-08-20 21:23:38.354222+00	2019-07-08	-4000	1	2	operacion	compra pos cta/cte	143	5	0
69976	18734180002	18734180002	2019-08-20 21:23:38.354222+00	2019-07-08	-12000	1	2	operacion	compra pos cta/cte exotico floristeria	143	5	0
69977	18740640016	18740640016	2019-08-20 21:23:38.354222+00	2019-07-08	-27528	1	2	operacion	compra pos cta/cte farmavela insular	143	5	0
69978	18792240001	18792240001	2019-08-20 21:23:38.354222+00	2019-07-08	-51408	1	2	operacion	compra pos cta/cte skecher s	143	5	0
69979	18793650034	18793650034	2019-08-20 21:23:38.354222+00	2019-07-08	-78620	1	2	operacion	compra pos cta/cte prolicor terranova	143	5	0
69980	18712350013	18712350013	2019-08-20 21:23:38.354222+00	2019-07-08	-22500	1	2	operacion	compra pos cta/cte panaderia pizzeria el	143	5	0
69981	18781430090	18781430090	2019-08-20 21:23:38.354222+00	2019-07-08	-30610	1	2	operacion	compra pos cta/cte prolicor pampatar	143	5	0
69982	18821760006	18821760006	2019-08-20 21:23:38.354222+00	2019-07-08	-17980	1	2	operacion	compra pos cta/cte ferreteria el guayamu	143	5	0
69983	18815330760	18815330760	2019-08-20 21:23:38.354222+00	2019-07-08	-17500	1	2	operacion	compra pos cta/cte	143	5	0
69984	18861300001	18861300001	2019-08-20 21:23:38.354222+00	2019-07-08	-24000	1	2	operacion	compra pos cta/cte conexionn invicta	143	5	0
69985	18885940005	18885940005	2019-08-20 21:23:38.354222+00	2019-07-08	-11400	1	2	operacion	compra pos cta/cte mc donald s ( c.c la	143	5	0
69986	40001417496	40001417496	2019-08-20 21:23:38.354222+00	2019-07-08	-86900	1	2	operacion	compra pos cta/cte	143	5	0
69987	00000021411	00000021411	2019-08-20 21:23:38.354222+00	2019-07-08	-24009	1	2	operacion	compra pos cta/cte	143	5	0
69988	00000021412	00000021412	2019-08-20 21:23:38.354222+00	2019-07-08	-7950	1	2	operacion	compra pos cta/cte	143	5	0
69989	18957280010	18957280010	2019-08-20 21:23:38.354222+00	2019-07-08	-11500	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69990	18923900006	18923900006	2019-08-20 21:23:38.354222+00	2019-07-08	-26550	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
69991	18948890068	18948890068	2019-08-20 21:23:38.354222+00	2019-07-08	-10000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
69992	18918546516	18918546516	2019-08-20 21:23:38.354222+00	2019-07-08	-17500	1	2	operacion	compra pos cta/cte	143	5	0
69993	19052364605	19052364605	2019-08-20 21:23:38.354222+00	2019-07-09	-17500	1	2	operacion	banesco pago movil	143	5	0
69994	00188610398	00188610398	2019-08-20 21:23:38.354222+00	2019-07-09	-40097.3594	1	2	operacion	movistar cargo c/cta.	143	5	0
69995	19014011807	19014011807	2019-08-20 21:23:38.354222+00	2019-07-09	-6000	1	2	operacion	compra pos cta/cte	143	5	0
69996	19048890034	19048890034	2019-08-20 21:23:38.354222+00	2019-07-09	-10000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
69997	19057280033	19057280033	2019-08-20 21:23:38.354222+00	2019-07-09	-3500	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
69998	00000006321	00000006321	2019-08-20 21:23:38.354222+00	2019-07-09	-15690	1	2	operacion	compra pos cta/cte	143	5	0
69999	19040350024	19040350024	2019-08-20 21:23:38.354222+00	2019-07-09	-79420	1	2	operacion	compra pos cta/cte el fondeadero restaur	143	5	0
70000	11322028657	11322028657	2019-08-20 21:23:38.354222+00	2019-07-10	-30000	1	2	operacion	trf.ob 0114 v008382249 octavio velasquez 0689	143	5	0
70001	11322028657	11322028657	2019-08-20 21:23:38.354222+00	2019-07-10	-30	1	2	operacion	comision trf otros bcos	143	5	0
70002	84723957432	84723957432	2019-08-20 21:23:38.354222+00	2019-07-10	100000	1	1	operacion	banesco pago movil	143	5	0
70003	19152612855	19152612855	2019-08-20 21:23:38.354222+00	2019-07-10	-7400	1	2	operacion	banesco pago movil	143	5	0
70004	19152602764	19152602764	2019-08-20 21:23:38.354222+00	2019-07-10	-6000	1	2	operacion	banesco pago movil	143	5	0
70005	19152573631	19152573631	2019-08-20 21:23:38.354222+00	2019-07-10	-15000	1	2	operacion	banesco pago movil	143	5	0
70006	19152573631	19152573631	2019-08-20 21:23:38.354222+00	2019-07-10	-45	1	2	operacion	banesco pago movil	143	5	0
70007	66420154929	66420154929	2019-08-20 21:23:38.354222+00	2019-07-10	-25000	1	2	operacion	trf.mb 0134 v015565827 diaz duarte maria 0689	143	5	0
70008	02442939977	02442939977	2019-08-20 21:23:38.354222+00	2019-07-10	-30000	1	2	operacion	trf.mb 0134 v017408602 brito sanchez eri 0689	143	5	0
70009	19123900009	19123900009	2019-08-20 21:23:38.354222+00	2019-07-10	-32980	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
70010	19114012255	19114012255	2019-08-20 21:23:38.354222+00	2019-07-10	-6000	1	2	operacion	compra pos cta/cte	143	5	0
70011	19157280059	19157280059	2019-08-20 21:23:38.354222+00	2019-07-10	-12000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
70012	19148890065	19148890065	2019-08-20 21:23:38.354222+00	2019-07-10	-10000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
70013	19101006006	19101006006	2019-08-20 21:23:38.354222+00	2019-07-10	-72490	1	2	operacion	compra pos cta/cte	143	5	0
70014	19213538938	19213538938	2019-08-20 21:23:38.354222+00	2019-07-11	-18500	1	2	operacion	compra pos cta/cte	143	5	0
70015	19223900015	19223900015	2019-08-20 21:23:38.354222+00	2019-07-11	-12340	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
70016	19223900015	19223900015	2019-08-20 21:23:38.354222+00	2019-07-11	12340	1	1	operacion	rv compra cta/cte-919223900015	143	5	0
70017	19223900016	19223900016	2019-08-20 21:23:38.354222+00	2019-07-11	-12340	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
70018	00000085261	00000085261	2019-08-20 21:23:38.354222+00	2019-07-12	790000	1	1	operacion	trf.ob 0108 j296092745 inversiones nutri 0689	143	5	0
70019	00000085381	00000085381	2019-08-20 21:23:38.354222+00	2019-07-12	395000	1	1	operacion	trf.ob 0108 j296092745 inversiones nutri 0689	143	5	0
70020	02952621491	02952621491	2019-08-20 21:23:38.354222+00	2019-07-12	-5.30000019	1	2	operacion	pago cantv	143	5	0
70021	19353164906	19353164906	2019-08-20 21:23:38.354222+00	2019-07-12	-30000	1	2	operacion	banesco pago movil	143	5	0
70022	19353164906	19353164906	2019-08-20 21:23:38.354222+00	2019-07-12	-90	1	2	operacion	banesco pago movil	143	5	0
70023	19353019323	19353019323	2019-08-20 21:23:38.354222+00	2019-07-12	-600000	1	2	operacion	banesco pago movil	143	5	0
70024	19353019323	19353019323	2019-08-20 21:23:38.354222+00	2019-07-12	-1800	1	2	operacion	banesco pago movil	143	5	0
70025	02446834927	02446834927	2019-08-20 21:23:38.354222+00	2019-07-12	300000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
70026	02446208509	02446208509	2019-08-20 21:23:38.354222+00	2019-07-12	-30000	1	2	operacion	trf.mb 0134 v013668736 fuentes guevara m 0689	143	5	0
70027	02446080272	02446080272	2019-08-20 21:23:38.354222+00	2019-07-12	-30997.6797	1	2	operacion	trf.mb 0134 j403888680 tecno occidente 2 0689	143	5	0
70028	73921195929	73921195929	2019-08-20 21:23:38.354222+00	2019-07-12	-80000	1	2	operacion	trf.mb 0134 v006506186 ramos noriega jos 0689	143	5	0
70029	19312013018	19312013018	2019-08-20 21:23:38.354222+00	2019-07-12	-3000	1	2	operacion	compra pos cta/cte	143	5	0
70030	19323900009	19323900009	2019-08-20 21:23:38.354222+00	2019-07-12	-33140	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
70031	19314002535	19314002535	2019-08-20 21:23:38.354222+00	2019-07-12	-170000	1	2	operacion	compra pos cta/cte	143	5	0
70032	19314728673	19314728673	2019-08-20 21:23:38.354222+00	2019-07-12	-17500	1	2	operacion	compra pos cta/cte	143	5	0
70033	19357280062	19357280062	2019-08-20 21:23:38.354222+00	2019-07-12	-7000	1	2	operacion	compra pos cta/cte pan de paris	143	5	0
70034	19348890100	19348890100	2019-08-20 21:23:38.354222+00	2019-07-12	-18000	1	2	operacion	compra pos cta/cte soluciones catering	143	5	0
70035	19300110073	19300110073	2019-08-20 21:23:38.354222+00	2019-07-12	-104870	1	2	operacion	compra pos cta/cte farmacia la restinga	143	5	0
70036	19301830008	19301830008	2019-08-20 21:23:38.354222+00	2019-07-15	-108900	1	2	operacion	compra pos cta/cte restaurant la vaquera	143	5	0
70037	19413020359	19413020359	2019-08-20 21:23:38.354222+00	2019-07-15	-18500	1	2	operacion	compra pos cta/cte	143	5	0
70038	19418324444	19418324444	2019-08-20 21:23:38.354222+00	2019-07-15	-20000	1	2	operacion	compra pos cta/cte	143	5	0
70039	19423900061	19423900061	2019-08-20 21:23:38.354222+00	2019-07-15	-54020	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	143	5	0
70040	19423006005	19423006005	2019-08-20 21:23:38.354222+00	2019-07-15	-17000	1	2	operacion	compra pos cta/cte	143	5	0
70041	19410060061	19410060061	2019-08-20 21:23:38.354222+00	2019-07-15	-106468.031	1	2	operacion	compra pos cta/cte sigo supermercado (sa	143	5	0
70042	19510170014	19510170014	2019-08-20 21:23:38.354222+00	2019-07-15	-24131.0801	1	2	operacion	compra pos cta/cte sigo supermercado (sa	143	5	0
70043	19563340077	19563340077	2019-08-20 21:23:38.354222+00	2019-07-15	-8000	1	2	operacion	compra pos cta/cte posada villamar	143	5	0
70044	19522036136	19522036136	2019-08-20 21:23:38.354222+00	2019-07-15	-3200	1	2	operacion	compra pos cta/cte	143	5	0
70045	19612013512	19612013512	2019-08-20 21:23:38.354222+00	2019-07-15	-4000	1	2	operacion	compra pos cta/cte	143	5	0
70046	00000286272	00000286272	2019-08-20 21:23:38.354222+00	2019-07-16	150000	1	1	operacion	trf.ob 0105 v012506929 bossio grimaldi b 0689	143	5	0
70047	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-07-16	-60	1	2	operacion	com pago movil.	143	5	0
70048	19754181119	19754181119	2019-08-20 21:23:38.354222+00	2019-07-16	-17500	1	2	operacion	banesco pago movil	143	5	0
70049	02452667043	02452667043	2019-08-20 21:23:38.354222+00	2019-07-16	-126000	1	2	operacion	trf.mb 0134 v011437061 castillo marcos j 0689	143	5	0
70050	02455011676	02455011676	2019-08-20 21:23:38.354222+00	2019-07-17	920520	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
70051	84723695923	84723695923	2019-08-20 21:23:38.354222+00	2019-07-18	300000	1	1	operacion	banesco pago movil	143	5	0
70052	02457495863	02457495863	2019-08-20 21:23:38.354222+00	2019-07-18	-910000	1	2	operacion	trf.mb 0134 j303420559 colegio guayamuri 0689	143	5	0
70053	19941990078	19941990078	2019-08-20 21:23:38.354222+00	2019-07-18	-250000	1	2	operacion	compra pos cta/cte the ingrid s ferreter	143	5	0
70054	19918015106	19918015106	2019-08-20 21:23:38.354222+00	2019-07-18	-17000	1	2	operacion	compra pos cta/cte	143	5	0
70055	20356223628	20356223628	2019-08-20 21:23:38.354222+00	2019-07-22	-10000	1	2	operacion	banesco pago movil	143	5	0
70056	20356223628	20356223628	2019-08-20 21:23:38.354222+00	2019-07-22	-30	1	2	operacion	banesco pago movil	143	5	0
70057	20115015890	20115015890	2019-08-20 21:23:38.354222+00	2019-07-22	-17000	1	2	operacion	compra pos cta/cte	143	5	0
70058	20223053712	20223053712	2019-08-20 21:23:38.354222+00	2019-07-22	-4557	1	2	operacion	compra pos cta/cte	143	5	0
70059	20223577951	20223577951	2019-08-20 21:23:38.354222+00	2019-07-22	-17000	1	2	operacion	compra pos cta/cte	143	5	0
70060	84722002417	84722002417	2019-08-20 21:23:38.354222+00	2019-07-26	700000	1	1	operacion	banesco pago movil	143	5	0
70061	02469278424	02469278424	2019-08-20 21:23:38.354222+00	2019-07-26	-570000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
70062	02469287870	02469287870	2019-08-20 21:23:38.354222+00	2019-07-26	-50000	1	2	operacion	trf.mb 0134 v013668736 fuentes guevara m 0689	143	5	0
70063	20958370208	20958370208	2019-08-20 21:23:38.354222+00	2019-07-29	-48000	1	2	operacion	banesco pago movil	143	5	0
70064	20958370208	20958370208	2019-08-20 21:23:38.354222+00	2019-07-29	-144	1	2	operacion	banesco pago movil	143	5	0
70065	20958357222	20958357222	2019-08-20 21:23:38.354222+00	2019-07-29	-180000	1	2	operacion	banesco pago movil	143	5	0
70066	20958357222	20958357222	2019-08-20 21:23:38.354222+00	2019-07-29	-540	1	2	operacion	banesco pago movil	143	5	0
70067	02471646482	02471646482	2019-08-20 21:23:38.354222+00	2019-07-29	100000	1	1	operacion	trf.mb 0134 v030445106 ordas garcia ange 0689	143	5	0
70068	02472143156	02472143156	2019-08-20 21:23:38.354222+00	2019-07-29	48000	1	1	operacion	trf.mb 0134 v007432474 jimenez guerra am 0689	143	5	0
70069	21259309215	21259309215	2019-08-20 21:23:38.354222+00	2019-07-31	-100000	1	2	operacion	banesco pago movil	143	5	0
70070	21259309215	21259309215	2019-08-20 21:23:38.354222+00	2019-07-31	-300	1	2	operacion	banesco pago movil	143	5	0
70071	21259296523	21259296523	2019-08-20 21:23:38.354222+00	2019-07-31	-2000000	1	2	operacion	banesco pago movil	143	5	0
70072	21259296523	21259296523	2019-08-20 21:23:38.354222+00	2019-07-31	-6000	1	2	operacion	banesco pago movil	143	5	0
70073	02477775712	02477775712	2019-08-20 21:23:38.354222+00	2019-07-31	-2318000	1	2	operacion	trf.mb 0134 j313340189 grupo inmobiliari 0689	143	5	0
70074	02476654059	02476654059	2019-08-20 21:23:38.354222+00	2019-07-31	5000000	1	1	operacion	trf.mb 0134 j400941300 d2 internacional  0689	143	5	0
70075	02476702573	02476702573	2019-08-20 21:23:38.354222+00	2019-07-31	-495000	1	2	operacion	trf.mb 0134 v017408602 brito sanchez eri 0689	143	5	0
70076	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-07-31	-60	1	2	operacion	com.serv.mtto cta	143	5	0
70077	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-07-31	-120	1	2	operacion	emision de estado de cuenta	143	5	0
70078	00000000000	00000000000	2019-08-20 21:23:38.354222+00	2019-07-31	8.39999962	1	1	operacion	intereses	143	5	0
70079	02478510465	02478510465	2019-08-20 21:23:38.354222+00	2019-08-01	9315002	1	1	operacion	trf.mb 0134 j400941300 d2 internacional  0689	143	5	0
70080	02478571518	02478571518	2019-08-20 21:23:38.354222+00	2019-08-01	-1300000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
70081	02478667130	02478667130	2019-08-20 21:23:38.354222+00	2019-08-01	-122000	1	2	operacion	trf.mb 0134 j313340189 grupo inmobiliari 0689	143	5	0
70082	04167969171	04167969171	2019-08-20 21:23:38.354222+00	2019-08-02	-10000	1	2	operacion	pago cantv	143	5	0
70083	21460370456	21460370456	2019-08-20 21:23:38.354222+00	2019-08-02	-500000	1	2	operacion	banesco pago movil	143	5	0
70084	21460370456	21460370456	2019-08-20 21:23:38.354222+00	2019-08-02	-1500	1	2	operacion	banesco pago movil	143	5	0
70085	21460248559	21460248559	2019-08-20 21:23:38.354222+00	2019-08-02	-640000	1	2	operacion	banesco pago movil	143	5	0
70086	21460248559	21460248559	2019-08-20 21:23:38.354222+00	2019-08-02	-1920	1	2	operacion	banesco pago movil	143	5	0
70087	21460086660	21460086660	2019-08-20 21:23:38.354222+00	2019-08-02	-200000	1	2	operacion	banesco pago movil	143	5	0
70088	21460086660	21460086660	2019-08-20 21:23:38.354222+00	2019-08-02	-600	1	2	operacion	banesco pago movil	143	5	0
70089	02481574231	02481574231	2019-08-20 21:23:38.354222+00	2019-08-02	-868000	1	2	operacion	trf.mb 0134 v016540700 martinez maldonad 0689	143	5	0
70090	02481660868	02481660868	2019-08-20 21:23:38.354222+00	2019-08-02	-424068.156	1	2	operacion	trf.mb 0134 j002314761 multipiscina c.a. 0689	143	5	0
70091	02481799762	02481799762	2019-08-20 21:23:38.354222+00	2019-08-02	-36000	1	2	operacion	trf.mb 0134 v017408602 brito sanchez eri 0689	143	5	0
70092	02480657987	02480657987	2019-08-20 21:23:38.354222+00	2019-08-02	-1300000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	143	5	0
70093	02480685235	02480685235	2019-08-20 21:23:38.354222+00	2019-08-02	-490700.094	1	2	operacion	trf.mb 0134 j303624731 conjunto parque r 0689	143	5	0
70094	02480927167	02480927167	2019-08-20 21:23:38.354222+00	2019-08-02	-550000	1	2	operacion	trf.mb 0134 j297520902 lubri express, c. 0689	143	5	0
70095	21761021583	21761021583	2019-08-20 21:23:38.354222+00	2019-08-05	-12000	1	2	operacion	banesco pago movil	143	5	0
70096	21760995247	21760995247	2019-08-20 21:23:38.354222+00	2019-08-05	-2000	1	2	operacion	banesco pago movil	143	5	0
70097	21761134642	21761134642	2019-08-20 21:23:38.354222+00	2019-08-05	-500000	1	2	operacion	banesco pago movil	143	5	0
70098	21761134642	21761134642	2019-08-20 21:23:38.354222+00	2019-08-05	-1500	1	2	operacion	banesco pago movil	143	5	0
70099	02482810981	02482810981	2019-08-20 21:23:38.354222+00	2019-08-05	-1280000	1	2	operacion	trf.mb 0134 v015005360 mateus menichilli 0689	143	5	0
70100	02483885450	02483885450	2019-08-20 21:23:38.354222+00	2019-08-05	-540000	1	2	operacion	trf.mb 0134 v023590660 gonzalez rodrigue 0689	143	5	0
70101	55923323929	55923323929	2019-08-20 21:23:38.354222+00	2019-08-05	-40000	1	2	operacion	trf.mb 0134 v013668736 fuentes guevara m 0689	143	5	0
70102	11390476067	11390476067	2019-08-20 21:23:38.354222+00	2019-08-06	-155000	1	2	operacion	trf.ob 0174 j296370524 nostrum group ca 0689	143	5	0
70103	11390476067	11390476067	2019-08-20 21:23:38.354222+00	2019-08-06	-155	1	2	operacion	comision trf otros bcos	143	5	0
70104	21861424663	21861424663	2019-08-20 21:23:38.354222+00	2019-08-06	-400000	1	2	operacion	banesco pago movil	143	5	0
70105	21861424663	21861424663	2019-08-20 21:23:38.354222+00	2019-08-06	-1200	1	2	operacion	banesco pago movil	143	5	0
70106	74339520517	74339520517	2019-08-20 21:23:38.354222+00	2019-08-09	256000	1	1	operacion	banesco pago movil	143	5	0
70107	02492128181	02492128181	2019-08-20 21:23:38.354222+00	2019-08-09	-256000	1	2	operacion	trans.ctas	143	5	0
\.


--
-- Data for Name: movimientos_info; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.movimientos_info (id, categoria, subcategoria, titular, nota, estatus, activo, fecha_creacion) FROM stdin;
60911	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60912	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60913	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60914	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60915	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60916	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60917	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60918	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60919	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60920	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60921	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60922	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60923	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60924	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60925	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60927	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60928	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60929	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60930	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60931	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60932	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60933	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60934	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60935	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60936	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60937	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60938	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60939	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60940	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60941	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60942	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60943	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60944	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60945	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60946	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60947	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60948	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60949	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60950	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60951	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60952	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60953	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60954	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60955	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60956	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60957	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60958	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60959	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60960	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60961	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60962	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60963	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60964	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60965	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60966	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60967	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60968	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60969	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60970	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60971	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60972	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60973	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60974	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60975	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60976	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60977	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60978	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60979	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60980	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60981	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60982	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60983	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60984	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60985	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60986	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60987	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60988	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60989	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60990	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60991	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60992	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60993	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60994	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
60995	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60996	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60997	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60998	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
60999	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61000	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61001	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61002	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61003	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61004	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61005	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61006	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61007	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61008	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61009	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61010	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61011	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61012	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61013	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61014	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61015	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61016	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61017	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61018	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61019	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61020	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61021	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61022	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61023	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61024	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61025	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61026	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61027	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61028	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61029	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61030	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61031	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61032	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61033	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61034	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61035	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61036	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61037	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61038	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61039	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61040	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61041	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61042	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61043	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61044	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61045	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61046	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61047	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61048	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61049	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61050	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61051	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61052	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61053	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61054	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61055	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61056	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61057	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61058	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61059	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61060	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61061	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61062	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61063	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61064	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61065	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61066	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61067	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61068	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61069	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61070	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61071	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61072	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61073	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61074	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61075	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61076	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61077	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61078	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61079	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61080	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61081	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61082	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61083	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61084	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61085	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61086	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61087	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61088	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61089	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61090	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61091	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61092	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61093	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61094	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61095	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61096	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61097	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61098	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61099	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61100	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61101	1	19	\N		1	t	2019-08-09 15:51:25.375141+00
61102	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61103	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61104	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61105	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61106	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61107	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61108	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61109	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61110	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61111	2	22	\N		1	t	2019-08-09 15:51:25.375141+00
61112	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61113	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61114	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61115	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61116	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61117	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61118	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61119	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61120	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61121	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61122	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61123	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61124	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61125	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61126	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61127	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61128	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61129	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61130	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61131	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61132	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61133	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61134	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61135	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61136	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61137	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61138	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61139	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61140	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61141	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61142	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61143	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61144	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61145	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61146	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61147	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61148	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61149	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61150	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61151	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61152	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61153	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61154	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61155	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61156	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61157	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61158	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61159	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61160	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61161	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61162	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61163	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61164	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61165	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61166	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61167	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61168	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61169	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61170	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61171	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61172	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61173	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61174	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61175	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61176	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61177	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61178	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61179	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61180	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61181	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61182	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61183	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61184	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61185	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61186	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61187	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61188	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61189	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61190	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61191	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61192	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61193	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61194	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61195	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61196	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61197	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61198	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61199	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61200	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61201	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61202	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61203	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61204	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61205	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61206	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61207	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61208	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61209	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61210	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61211	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61212	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61213	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61214	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61215	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61216	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61217	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61218	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61219	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61220	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61221	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61222	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61223	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61224	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61225	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61226	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61227	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61228	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61229	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61230	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61231	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61232	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61233	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61234	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61235	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61236	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61237	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61238	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61239	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61240	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61241	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61242	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61243	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61244	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61245	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61246	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61247	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61248	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61249	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61250	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61251	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61252	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61253	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61254	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61255	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61256	1	19	\N		1	t	2019-08-09 16:10:08.989667+00
61257	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61258	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61259	2	22	\N		1	t	2019-08-09 16:10:08.989667+00
61260	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61261	1	19	\N		1	t	2019-08-09 16:10:18.090089+00
61262	1	19	\N		1	t	2019-08-09 16:10:18.090089+00
61263	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61264	1	19	\N		1	t	2019-08-09 16:10:18.090089+00
61265	1	19	\N		1	t	2019-08-09 16:10:18.090089+00
61266	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61267	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61268	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61269	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61270	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61271	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61272	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61273	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61274	1	19	\N		1	t	2019-08-09 16:10:18.090089+00
61275	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61276	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61277	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61278	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61279	2	22	\N		1	t	2019-08-09 16:10:18.090089+00
61280	1	19	\N		1	t	2019-08-09 16:10:18.090089+00
61281	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61282	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61283	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61284	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61285	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61286	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61287	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61288	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61289	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61290	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61291	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61292	2	22	\N		1	t	2019-08-09 16:10:28.179898+00
61293	1	19	\N		1	t	2019-08-09 16:10:28.179898+00
61294	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61295	1	19	\N		1	t	2019-08-10 01:05:16.674612+00
61296	1	19	\N		1	t	2019-08-10 01:05:16.674612+00
61297	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61298	1	19	\N		1	t	2019-08-10 01:05:16.674612+00
61299	1	19	\N		1	t	2019-08-10 01:05:16.674612+00
61300	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61301	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61302	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61303	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61304	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61305	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61306	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61307	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61308	1	19	\N		1	t	2019-08-10 01:05:16.674612+00
61309	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61310	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61311	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61312	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61313	2	22	\N		1	t	2019-08-10 01:05:16.674612+00
61314	1	19	\N		1	t	2019-08-10 01:05:16.674612+00
61315	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61316	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61317	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61318	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61319	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61320	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61321	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61322	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61323	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61324	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61325	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61326	2	22	\N		1	t	2019-08-11 00:57:02.099808+00
61327	1	19	\N		1	t	2019-08-11 00:57:02.099808+00
61328	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61329	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61330	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61331	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61332	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61333	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61334	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61335	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61336	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61337	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61338	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61339	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61340	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61341	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61342	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61343	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61344	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61345	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61346	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61347	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61348	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61349	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61350	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61351	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61352	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61353	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61354	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61355	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61356	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61357	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61358	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61359	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61360	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61361	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61362	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61363	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61364	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61365	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61366	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61367	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61368	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61369	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61370	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61371	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61372	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61373	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61374	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61375	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61376	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61377	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61378	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61379	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61380	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61381	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61382	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61383	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61384	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61385	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61386	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61387	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61388	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61389	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61390	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61391	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61392	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61393	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61394	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61395	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61396	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61397	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61398	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61399	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61400	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61401	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61402	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61403	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61404	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61405	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61406	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61407	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61408	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61409	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61410	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61411	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61412	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61413	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61414	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61415	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61416	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61417	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61418	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61419	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61420	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61421	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61422	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61423	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61424	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61425	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61426	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61427	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61428	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61429	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61430	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61431	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61432	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61433	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61434	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61435	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61436	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61437	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61438	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61439	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61440	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61441	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61442	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61443	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61444	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61445	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61446	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61447	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61448	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61449	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61450	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61451	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61452	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61453	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61454	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61455	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61456	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61457	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61458	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61459	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61460	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61461	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61462	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61463	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61464	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61465	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61466	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61467	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61468	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61469	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61470	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61471	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61472	1	19	\N		1	t	2019-08-12 19:01:49.971515+00
61473	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61474	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61475	2	22	\N		1	t	2019-08-12 19:01:49.971515+00
61476	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61477	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61478	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61479	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61480	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61481	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61482	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61483	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61484	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61485	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61486	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61487	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61488	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61489	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61490	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61492	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61493	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61494	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61495	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61496	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61497	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61498	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61499	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61500	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61501	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61502	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61503	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61504	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61505	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61506	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61507	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61508	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61509	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61510	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61511	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61512	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61513	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61514	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61515	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61516	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61517	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61518	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61519	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61520	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61521	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61522	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61523	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61524	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61525	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61526	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61527	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61528	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61529	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61530	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61531	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61532	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61533	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61534	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61535	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61536	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61537	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61538	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61539	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61540	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61541	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61542	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61543	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61544	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61545	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61546	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61547	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61548	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61549	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61550	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61551	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61552	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61553	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61554	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61555	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61556	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61557	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61558	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61559	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61560	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61561	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61562	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61563	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61564	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61565	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61566	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61567	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61568	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61569	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61570	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61571	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61572	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61573	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61574	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61575	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61576	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61577	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61578	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61579	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61580	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61581	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61582	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61583	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61584	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61585	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61586	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61587	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61588	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61589	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61590	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61591	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61592	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61593	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61594	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61595	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61596	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61597	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61598	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61599	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61600	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61601	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61602	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61603	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61604	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61605	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61606	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61607	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61608	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61609	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61610	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61611	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61612	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61613	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61614	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61615	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61616	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61617	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61618	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61619	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61620	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61621	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61622	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61623	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61624	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61625	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61626	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61627	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61628	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61629	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61630	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61631	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61632	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61633	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61634	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61635	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61636	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61637	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61638	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61639	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61640	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61641	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61642	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61643	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61644	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61645	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61646	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61647	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61648	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61649	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61650	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61651	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61652	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61653	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61654	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61655	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61656	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61657	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61658	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61659	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61660	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61661	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61662	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61663	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61664	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61665	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61666	1	19	\N		1	t	2019-08-12 19:35:50.973677+00
61667	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61668	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61669	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61670	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61671	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61672	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61673	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61674	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61675	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61676	2	22	\N		1	t	2019-08-12 19:35:50.973677+00
61677	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61678	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61679	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61680	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61681	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61682	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61683	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61684	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61685	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61686	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61687	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61688	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61689	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61690	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61691	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61692	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61693	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61694	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61695	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61696	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61697	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61698	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61699	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61700	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61701	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61702	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61703	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61704	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61705	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61706	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61707	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61708	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61709	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61710	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61711	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61712	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61713	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61714	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61715	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61716	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61717	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61718	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61719	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61720	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61721	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61722	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61723	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61724	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61725	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61726	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61727	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61728	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61729	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61730	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61731	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61732	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61733	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61734	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61735	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61736	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61737	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61738	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61739	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61740	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61741	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61742	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61743	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61744	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61745	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61746	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61747	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61748	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61749	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61750	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61751	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61752	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61753	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61754	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61755	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61756	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61757	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61758	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61759	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61760	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61761	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61762	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61763	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61764	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61765	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61766	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61767	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61768	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61769	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61770	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61771	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61772	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61773	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61774	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61775	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61776	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61777	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61778	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61779	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61780	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61781	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61782	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61783	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61784	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61785	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61786	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61787	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61788	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61789	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61790	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61791	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61792	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61793	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61794	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61795	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61796	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61797	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61798	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61799	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61800	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61801	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61802	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61803	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61804	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61805	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61806	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61807	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61808	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61809	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61810	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61811	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61812	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61813	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61814	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61815	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61816	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61817	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61818	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61819	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61820	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61821	1	19	\N		1	t	2019-08-13 17:53:00.709262+00
61822	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61823	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61824	2	22	\N		1	t	2019-08-13 17:53:00.709262+00
61825	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61826	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61827	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61828	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61829	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61830	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61831	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61832	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61833	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61834	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61835	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61836	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61837	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61838	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61839	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61841	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61842	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61843	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61844	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61845	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61846	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61847	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61848	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61849	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61850	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61851	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61852	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61853	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61854	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61855	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61856	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61857	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61858	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61859	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61860	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61861	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61862	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61863	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61864	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61865	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61866	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61867	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61868	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61869	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61870	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61871	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61872	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61873	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61874	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61875	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61876	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61877	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61878	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61879	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61880	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61881	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61882	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61883	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61884	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61885	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61886	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61887	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61888	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61889	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61890	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61891	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61892	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61893	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61894	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61895	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61896	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61897	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61898	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61899	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61900	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61901	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61902	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61903	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61904	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61905	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61906	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61907	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61908	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61909	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61910	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61911	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61912	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61913	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61914	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61915	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61916	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61917	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61918	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61919	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61920	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61921	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61922	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61923	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61924	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61925	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61926	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61927	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61928	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61929	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61930	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61931	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61932	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61933	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61934	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61935	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61936	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61937	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61938	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61939	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61940	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61941	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61942	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61943	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61944	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61945	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61946	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61947	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61948	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61949	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61950	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61951	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61952	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61953	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61954	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61955	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61956	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61957	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61958	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61959	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61960	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61961	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61962	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61963	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61964	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61965	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61966	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61967	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61968	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61969	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61970	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61971	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61972	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61973	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61974	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61975	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61976	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61977	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61978	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61979	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61980	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61981	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61982	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61983	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61984	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61985	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61986	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61987	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61988	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61989	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61990	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61991	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
61992	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61993	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61994	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61995	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61996	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61997	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61998	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
61999	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62000	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62001	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
62002	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62003	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62004	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62005	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62006	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62007	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62008	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62009	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62010	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62011	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62012	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62013	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62014	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
62015	1	19	\N		1	t	2019-08-13 18:12:13.742913+00
62016	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62017	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62018	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62019	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62020	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62021	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62022	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62023	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62024	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62025	2	22	\N		1	t	2019-08-13 18:12:13.742913+00
62026	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62027	1	19	\N		1	t	2019-08-13 18:34:13.71566+00
62028	1	19	\N		1	t	2019-08-13 18:34:13.71566+00
62029	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62030	1	19	\N		1	t	2019-08-13 18:34:13.71566+00
62031	1	19	\N		1	t	2019-08-13 18:34:13.71566+00
62032	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62033	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62034	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62035	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62036	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62037	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62038	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62039	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62040	1	19	\N		1	t	2019-08-13 18:34:13.71566+00
62041	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62042	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62043	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62044	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62045	2	22	\N		1	t	2019-08-13 18:34:13.71566+00
62046	1	19	\N		1	t	2019-08-13 18:34:13.71566+00
62047	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62048	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62049	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62050	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62051	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62052	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62053	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62054	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62055	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62056	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62057	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62058	2	22	\N		1	t	2019-08-13 18:42:49.944648+00
62059	1	19	\N		1	t	2019-08-13 18:42:49.944648+00
62060	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62061	1	19	\N		1	t	2019-08-13 19:12:07.436254+00
62062	1	19	\N		1	t	2019-08-13 19:12:07.436254+00
62063	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62064	1	19	\N		1	t	2019-08-13 19:12:07.436254+00
62065	1	19	\N		1	t	2019-08-13 19:12:07.436254+00
62066	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62067	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62069	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62070	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62071	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62072	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62073	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62074	1	19	\N		1	t	2019-08-13 19:12:07.436254+00
62075	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62076	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62077	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62078	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62079	2	22	\N		1	t	2019-08-13 19:12:07.436254+00
62080	1	19	\N		1	t	2019-08-13 19:12:07.436254+00
62282	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62283	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62284	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62285	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62286	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62287	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62288	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62289	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62290	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62291	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62292	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62293	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62294	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62295	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62296	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62297	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62298	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62299	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62300	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62301	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62302	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62303	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62304	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62305	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62306	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62307	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62308	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62309	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62310	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62311	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62312	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62313	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62314	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62315	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62316	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62317	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62318	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62319	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62320	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62321	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62322	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62323	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62324	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62325	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62326	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62327	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62328	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62329	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62330	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62331	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62332	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62333	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62334	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62335	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62336	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62337	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62338	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62339	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62340	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62341	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62342	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62343	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62344	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62345	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62346	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62347	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62348	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62349	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62350	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62351	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62352	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62353	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62354	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62355	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62356	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62357	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62358	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62359	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62360	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62361	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62362	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62363	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62364	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62365	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62366	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62367	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62368	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62369	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62370	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62371	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62372	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62373	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62374	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62375	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62376	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62377	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62378	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62379	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62380	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62381	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62382	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62383	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62384	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62385	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62386	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62387	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62388	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62389	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62390	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62391	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62392	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62393	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62394	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62395	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62396	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62397	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62398	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62399	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62400	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62401	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62402	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62403	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62404	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62405	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62406	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62407	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62408	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62409	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62410	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62411	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62412	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62413	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62414	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62415	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62416	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62417	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62418	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62419	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62420	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62421	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62422	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62423	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62424	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62425	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62426	1	19	\N		1	t	2019-08-15 12:53:23.044147+00
62427	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62428	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62429	2	22	\N		1	t	2019-08-15 12:53:23.044147+00
62430	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62431	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62432	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62433	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62434	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62435	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62436	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62437	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62438	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62439	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62440	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62441	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62442	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62443	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62444	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62446	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62447	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62448	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62449	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62450	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62451	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62452	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62453	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62454	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62455	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62456	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62457	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62458	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62459	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62460	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62461	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62462	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62463	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62464	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62465	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62466	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62467	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62468	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62469	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62470	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62471	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62472	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62473	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62474	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62475	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62476	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62477	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62478	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62479	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62480	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62481	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62482	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62483	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62484	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62485	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62486	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62487	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62488	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62489	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62490	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62491	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62492	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62493	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62494	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62495	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62496	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62497	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62498	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62499	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62500	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62501	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62502	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62503	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62504	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62505	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62506	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62507	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62508	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62509	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62510	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62511	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62512	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62513	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62514	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62515	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62516	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62517	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62518	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62519	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62520	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62521	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62522	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62523	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62524	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62525	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62526	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62527	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62528	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62529	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62530	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62531	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62532	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62533	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62534	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62535	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62536	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62537	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62538	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62539	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62540	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62541	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62542	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62543	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62544	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62545	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62546	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62547	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62548	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62549	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62550	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62551	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62552	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62553	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62554	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62555	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62556	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62557	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62558	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62559	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62560	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62561	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62562	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62563	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62564	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62565	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62566	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62567	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62568	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62569	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62570	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62571	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62572	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62573	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62574	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62575	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62576	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62577	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62578	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62579	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62580	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62581	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62582	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62583	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62584	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62585	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62586	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62587	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62588	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62589	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62590	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62591	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62592	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62593	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62594	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62595	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62596	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62597	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62598	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62599	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62600	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62601	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62602	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62603	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62604	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62605	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62606	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62607	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62608	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62609	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62610	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62611	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62612	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62613	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62614	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62615	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62616	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62617	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62618	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62619	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62620	1	19	\N		1	t	2019-08-15 12:53:38.061514+00
62621	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62622	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62623	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62624	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62625	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62626	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62627	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62628	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62629	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62630	2	22	\N		1	t	2019-08-15 12:53:38.061514+00
62631	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62632	1	19	\N		1	t	2019-08-15 12:53:51.561906+00
62633	1	19	\N		1	t	2019-08-15 12:53:51.561906+00
62634	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62635	1	19	\N		1	t	2019-08-15 12:53:51.561906+00
62636	1	19	\N		1	t	2019-08-15 12:53:51.561906+00
62637	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62638	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62639	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62640	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62641	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62642	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62643	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62644	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62645	1	19	\N		1	t	2019-08-15 12:53:51.561906+00
62646	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62647	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62648	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62649	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62650	2	22	\N		1	t	2019-08-15 12:53:51.561906+00
62651	1	19	\N		1	t	2019-08-15 12:53:51.561906+00
62652	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62653	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62654	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62655	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62656	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62657	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62658	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62659	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62660	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62661	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62662	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62663	2	22	\N		1	t	2019-08-15 12:53:59.095879+00
62664	1	19	\N		1	t	2019-08-15 12:53:59.095879+00
62068	2	29	\N	kkkk	1	t	2019-08-13 19:12:07.436254+00
62665	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62666	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62667	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62668	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62669	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62670	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62671	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62672	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62673	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62674	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62675	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62676	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62677	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62678	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62679	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62681	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62682	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62683	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62684	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62685	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62686	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62687	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62688	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62689	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62690	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62691	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62692	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62693	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62694	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62695	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62696	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62697	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62698	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62699	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62700	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62701	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62702	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62703	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62704	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62705	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62706	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62707	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62708	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62709	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62710	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62711	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62712	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62713	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62714	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62715	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62716	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62717	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62718	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62719	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62720	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62721	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62722	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62723	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62724	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62725	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62726	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62727	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62728	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62729	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62730	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62731	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62732	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62733	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62734	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62735	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62736	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62737	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62738	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62739	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62740	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62741	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62742	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62743	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62744	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62745	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62746	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62747	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62748	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62749	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62750	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62751	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62752	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62753	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62754	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62755	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62756	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62757	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62758	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62759	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62760	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62761	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62762	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62763	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62764	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62765	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62766	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62767	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62768	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62769	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62770	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62771	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62772	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62773	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62774	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62775	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62776	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62777	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62778	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62779	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62780	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62781	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62782	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62783	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62784	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62785	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62786	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62787	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62788	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62789	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62790	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62791	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62792	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62793	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62794	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62795	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62796	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62797	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62798	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62799	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62800	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62801	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62802	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62803	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62804	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62805	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62806	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62807	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62808	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62809	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62810	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62811	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62812	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62813	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62814	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62815	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62816	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62817	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62818	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62819	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62820	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62821	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62822	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62823	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62824	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62825	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62826	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62827	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62828	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62829	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62830	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62831	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62832	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62833	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62834	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62835	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62836	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62837	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62838	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62839	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62840	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62841	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62842	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62843	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62844	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62845	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62846	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62847	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62848	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62849	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62850	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62851	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62852	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62853	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62854	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62855	1	19	\N		1	t	2019-08-15 22:26:19.071141+00
62856	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62857	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62858	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62859	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62860	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62861	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62862	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62863	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62864	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62865	2	22	\N		1	t	2019-08-15 22:26:19.071141+00
62866	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62867	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62868	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62869	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62870	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62871	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62872	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62873	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62874	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62875	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62876	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62877	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62878	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62879	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62880	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62881	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62882	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62883	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62884	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62885	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62886	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62887	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62888	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62889	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62890	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62891	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62892	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62893	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62894	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62895	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62896	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62897	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62898	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62899	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62900	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62901	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62902	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62903	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62904	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62905	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62906	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62907	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62908	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62909	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62910	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62911	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62912	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62913	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62914	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62915	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62916	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62917	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62918	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62919	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62920	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62921	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62922	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62923	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62924	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62925	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62926	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62927	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62928	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62929	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62930	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62931	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62932	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62933	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62934	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62935	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62936	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62937	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62938	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62939	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62940	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62941	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62942	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62943	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62944	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62945	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62946	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62947	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62948	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62949	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62950	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62951	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62952	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62953	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62954	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62955	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62956	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62957	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62958	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62959	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62960	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62961	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62962	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62963	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62964	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62965	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62966	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62967	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62968	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62969	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62970	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62971	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62972	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62973	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62974	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62975	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62976	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62977	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62978	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62979	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62980	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62981	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62982	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62983	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62984	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62985	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62986	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62987	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62988	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62989	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62990	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62991	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62992	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62993	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62994	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62995	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62996	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62997	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
62998	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
62999	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63000	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63001	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63002	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63003	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63004	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63005	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
63006	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63007	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63008	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63009	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63010	1	19	\N		1	t	2019-08-15 22:26:35.622707+00
63011	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63012	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63013	2	22	\N		1	t	2019-08-15 22:26:35.622707+00
63014	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63015	1	19	\N		1	t	2019-08-15 22:27:00.742973+00
63016	1	19	\N		1	t	2019-08-15 22:27:00.742973+00
63017	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63018	1	19	\N		1	t	2019-08-15 22:27:00.742973+00
63019	1	19	\N		1	t	2019-08-15 22:27:00.742973+00
63020	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63021	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63022	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63023	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63024	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63025	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63026	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63027	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63028	1	19	\N		1	t	2019-08-15 22:27:00.742973+00
63029	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63030	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63031	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63032	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63033	2	22	\N		1	t	2019-08-15 22:27:00.742973+00
63034	1	19	\N		1	t	2019-08-15 22:27:00.742973+00
63183	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63184	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63185	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63186	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63187	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63188	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63189	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63190	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63191	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63192	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63193	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63194	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63195	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63196	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63197	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63198	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63199	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63200	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63201	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63202	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63203	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63204	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63205	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63206	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63207	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63208	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63209	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63210	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63211	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63212	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63213	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63214	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63215	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63216	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63217	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63218	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63219	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63220	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63221	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63222	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63223	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63224	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63225	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63226	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63227	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63228	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63229	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63230	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63231	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63232	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63233	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63234	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63235	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63236	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63237	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63238	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63239	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63240	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63241	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63242	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63243	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63244	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63245	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63246	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63247	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63248	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63249	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63250	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63251	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63252	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63253	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63254	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63255	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63256	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63257	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63258	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63259	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63260	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63261	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63262	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63263	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63264	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63265	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63266	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63267	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63268	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63269	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63270	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63271	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63272	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63273	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63274	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63275	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63276	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63277	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63278	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63279	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63280	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63281	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63282	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63283	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63284	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63285	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63286	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63287	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63288	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63289	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63290	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63291	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63292	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63293	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63294	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63295	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63296	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63297	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63298	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63299	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63300	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63301	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63302	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63303	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63304	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63305	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63306	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63307	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63308	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63309	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63310	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63311	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63312	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63313	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63314	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63315	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63316	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63317	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63318	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63319	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63320	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63321	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63322	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63323	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63324	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63325	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63326	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63327	1	19	\N		1	t	2019-08-19 13:44:54.733699+00
63328	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63329	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63330	2	22	\N		1	t	2019-08-19 13:44:54.733699+00
63331	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63332	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63333	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63334	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63335	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63336	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63337	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63338	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63339	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63340	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63341	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63342	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63343	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63344	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63345	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63347	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63348	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63349	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63350	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63351	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63352	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63353	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63354	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63355	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63356	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63357	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63358	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63359	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63360	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63361	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63362	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63363	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63364	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63365	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63366	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63367	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63368	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63369	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63370	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63371	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63372	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63373	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63374	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63375	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63376	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63377	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63378	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63379	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63380	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63381	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63382	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63383	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63384	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63385	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63386	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63387	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63388	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63389	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63390	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63391	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63392	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63393	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63394	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63395	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63396	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63397	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63398	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63399	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63400	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63401	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63402	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63403	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63404	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63405	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63406	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63407	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63408	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63409	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63410	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63411	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63412	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63413	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63414	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63415	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63416	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63417	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63418	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63419	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63420	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63421	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63422	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63423	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63424	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63425	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63426	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63427	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63428	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63429	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63430	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63431	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63432	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63433	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63434	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63435	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63436	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63437	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63438	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63439	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63440	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63441	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63442	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63443	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63444	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63445	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63446	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63447	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63448	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63449	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63450	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63451	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63452	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63453	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63454	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63455	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63456	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63457	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63458	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63459	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63460	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63461	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63462	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63463	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63464	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63465	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63466	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63467	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63468	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63469	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63470	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63471	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63472	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63473	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63474	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63475	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63476	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63477	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63478	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63479	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63480	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63481	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63482	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63483	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63484	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63485	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63486	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63487	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63488	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63489	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63490	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63491	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63492	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63493	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63494	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63495	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63496	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63497	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63498	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63499	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63500	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63501	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63502	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63503	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63504	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63505	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63506	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63507	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63508	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63509	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63510	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63511	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63512	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63513	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63514	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63515	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63516	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63517	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63518	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63519	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63520	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63521	1	19	\N		1	t	2019-08-19 13:47:21.665151+00
63522	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63523	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63524	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63525	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63526	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63527	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63528	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63529	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63530	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63531	2	22	\N		1	t	2019-08-19 13:47:21.665151+00
63532	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63533	1	19	\N		1	t	2019-08-19 13:48:03.385398+00
63534	1	19	\N		1	t	2019-08-19 13:48:03.385398+00
63535	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63536	1	19	\N		1	t	2019-08-19 13:48:03.385398+00
63537	1	19	\N		1	t	2019-08-19 13:48:03.385398+00
63538	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63539	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63540	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63541	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63542	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63543	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63544	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63545	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63546	1	19	\N		1	t	2019-08-19 13:48:03.385398+00
63547	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63548	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63549	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63550	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63551	2	22	\N		1	t	2019-08-19 13:48:03.385398+00
63552	1	19	\N		1	t	2019-08-19 13:48:03.385398+00
63553	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63554	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63555	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63556	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63557	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63558	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63559	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63560	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63561	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63562	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63563	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63564	2	22	\N		1	t	2019-08-19 13:48:41.704231+00
63565	1	19	\N		1	t	2019-08-19 13:48:41.704231+00
63566	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63567	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63568	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63569	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63570	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63571	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63572	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63573	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63574	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63575	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63576	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63577	2	22	\N		1	t	2019-08-19 14:00:06.732017+00
63578	1	19	\N		1	t	2019-08-19 14:00:06.732017+00
63579	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63580	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63581	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63582	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63583	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63584	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63585	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63586	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63587	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63588	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63589	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63590	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63591	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63592	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63593	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63594	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63595	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63596	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63597	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63598	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63599	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63600	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63601	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63602	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63603	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63604	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63605	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63606	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63607	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63608	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63609	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63610	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63611	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63612	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63613	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63614	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63615	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63616	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63617	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63618	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63619	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63620	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63621	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63622	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63623	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63624	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63625	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63626	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63627	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63628	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63629	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63630	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63631	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63632	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63633	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63634	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63635	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63636	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63637	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63638	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63639	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63640	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63641	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63642	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63643	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63644	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63645	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63646	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63647	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63648	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63649	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63650	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63651	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63652	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63653	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63654	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63655	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63656	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63657	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63658	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63659	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63660	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63661	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63662	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63663	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63664	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63665	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63666	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63667	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63668	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63669	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63670	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63671	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63672	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63673	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63674	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63675	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63676	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63677	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63678	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63679	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63680	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63681	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63682	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63683	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63684	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63685	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63686	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63687	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63688	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63689	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63690	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63691	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63692	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63693	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63694	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63695	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63696	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63697	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63698	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63699	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63700	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63701	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63702	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63703	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63704	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63705	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63706	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63707	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63708	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63709	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63710	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63711	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63712	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63713	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63714	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63715	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63716	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63717	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63718	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63719	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63720	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63721	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63722	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63723	1	19	\N		1	t	2019-08-19 14:02:35.969633+00
63724	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63725	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63726	2	22	\N		1	t	2019-08-19 14:02:35.969633+00
63727	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63728	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63729	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63730	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63731	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63732	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63733	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63734	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63735	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63736	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63737	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63738	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63739	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63740	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63741	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63742	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63743	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63744	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63745	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63746	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63747	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63748	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63749	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63750	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63751	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63752	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63753	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63754	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63755	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63756	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63757	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63758	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63759	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63760	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63761	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63762	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63763	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63764	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63765	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63766	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63767	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63768	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63769	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63770	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63771	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63772	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63773	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63774	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63775	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63776	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63777	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63778	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63779	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63780	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63781	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63782	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63783	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63784	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63785	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63786	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63787	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63788	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63789	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63790	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63791	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63792	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63793	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63794	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63795	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63796	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63797	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63798	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63799	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63800	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63801	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63802	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63803	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63804	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63805	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63806	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63807	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63808	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63809	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63810	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63811	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63812	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63813	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63814	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63815	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63816	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63817	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63818	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63819	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63820	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63821	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63822	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63823	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63824	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63825	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63826	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63827	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63828	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63829	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63830	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63831	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63832	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63833	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63834	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63835	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63836	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63837	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63838	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63839	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63840	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63841	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63842	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63843	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63844	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63845	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63846	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63847	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63848	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63849	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63850	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63851	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63852	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63853	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63854	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63855	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63856	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63857	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63858	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63859	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63860	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63861	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63862	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63863	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63864	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63865	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63866	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63867	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63868	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63869	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63870	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63871	1	19	\N		1	t	2019-08-19 14:09:28.717824+00
63872	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63873	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63874	2	22	\N		1	t	2019-08-19 14:09:28.717824+00
63875	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63876	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63877	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63878	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63879	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63880	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63881	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63882	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63883	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63884	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63885	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63886	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63887	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63888	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63889	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63891	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63892	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63893	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63894	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63895	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63896	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63897	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63898	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63899	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63900	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63901	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63902	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63903	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63904	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63905	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63906	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63907	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63908	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63909	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63910	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63911	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63912	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63913	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63914	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63915	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63916	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63917	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63918	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63919	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63920	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63921	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63922	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63923	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63924	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63925	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63926	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63927	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63928	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63929	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63930	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63931	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63932	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63933	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63934	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63935	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63936	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63937	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63938	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63939	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63940	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63941	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63942	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63943	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63944	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63945	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63946	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63947	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63948	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63949	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63950	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63951	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63952	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63953	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63954	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63955	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63956	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63957	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63958	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63959	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63960	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63961	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63962	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63963	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63964	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63965	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63966	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63967	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63968	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63969	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63970	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63971	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63972	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63973	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63974	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63975	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63976	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63977	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63978	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63979	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63980	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63981	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63982	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63983	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63984	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63985	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63986	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63987	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63988	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63989	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63990	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63991	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63992	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63993	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63994	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
63995	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63996	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63997	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63998	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
63999	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64000	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64001	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64002	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64003	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64004	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64005	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64006	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64007	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64008	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64009	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64010	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64011	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64012	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64013	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64014	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64015	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64016	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64017	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64018	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64019	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64020	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64021	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64022	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64023	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64024	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64025	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64026	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64027	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64028	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64029	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64030	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64031	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64032	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64033	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64034	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64035	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64036	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64037	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64038	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64039	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64040	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64041	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64042	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64043	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64044	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64045	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64046	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64047	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64048	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64049	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64050	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64051	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64052	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64053	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64054	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64055	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64056	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64057	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64058	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64059	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64060	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64061	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64062	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64063	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64064	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64065	1	19	\N		1	t	2019-08-19 14:09:48.404617+00
64066	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64067	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64068	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64069	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64070	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64071	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64072	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64073	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64074	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64075	2	22	\N		1	t	2019-08-19 14:09:48.404617+00
64076	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64077	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64078	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64079	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64080	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64081	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64082	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64083	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64084	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64085	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64086	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64087	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64088	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64089	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64090	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64091	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64092	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64093	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64094	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64095	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64096	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64097	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64098	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64099	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64100	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64101	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64102	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64103	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64104	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64105	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64106	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64107	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64108	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64109	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64110	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64111	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64112	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64113	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64114	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64115	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64116	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64117	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64118	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64119	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64120	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64121	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64122	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64123	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64124	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64125	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64126	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64127	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64128	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64129	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64130	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64131	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64132	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64133	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64134	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64135	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64136	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64137	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64138	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64139	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64140	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64141	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64142	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64143	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64144	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64145	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64146	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64147	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64148	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64149	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64150	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64151	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64152	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64153	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64154	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64155	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64156	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64157	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64158	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64159	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64160	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64161	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64162	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64163	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64164	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64165	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64166	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64167	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64168	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64169	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64170	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64171	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64172	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64173	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64174	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64175	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64176	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64177	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64178	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64179	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64180	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64181	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64182	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64183	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64184	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64185	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64186	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64187	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64188	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64189	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64190	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64191	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64192	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64193	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64194	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64195	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64196	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64197	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64198	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64199	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64200	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64201	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64202	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64203	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64204	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64205	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64206	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64207	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64208	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64209	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64210	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64211	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64212	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64213	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64214	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64215	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64216	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64217	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64218	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64219	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64220	1	19	\N		1	t	2019-08-19 14:13:06.385186+00
64221	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64222	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64223	2	22	\N		1	t	2019-08-19 14:13:06.385186+00
64224	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64225	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64226	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64227	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64228	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64229	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64230	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64231	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64232	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64233	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64234	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64235	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64236	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64237	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64238	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64240	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64241	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64242	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64243	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64244	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64245	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64246	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64247	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64248	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64249	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64250	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64251	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64252	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64253	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64254	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64255	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64256	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64257	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64258	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64259	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64260	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64261	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64262	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64263	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64264	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64265	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64266	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64267	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64268	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64269	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64270	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64271	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64272	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64273	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64274	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64275	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64276	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64277	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64278	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64279	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64280	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64281	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64282	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64283	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64284	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64285	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64286	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64287	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64288	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64289	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64290	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64291	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64292	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64293	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64294	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64295	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64296	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64297	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64298	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64299	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64300	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64301	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64302	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64303	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64304	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64305	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64306	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64307	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64308	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64309	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64310	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64311	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64312	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64313	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64314	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64315	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64316	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64317	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64318	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64319	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64320	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64321	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64322	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64323	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64324	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64325	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64326	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64327	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64328	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64329	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64330	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64331	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64332	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64333	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64334	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64335	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64336	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64337	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64338	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64339	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64340	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64341	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64342	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64343	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64344	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64345	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64346	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64347	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64348	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64349	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64350	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64351	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64352	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64353	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64354	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64355	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64356	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64357	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64358	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64359	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64360	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64361	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64362	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64363	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64364	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64365	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64366	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64367	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64368	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64369	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64370	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64371	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64372	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64373	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64374	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64375	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64376	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64377	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64378	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64379	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64380	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64381	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64382	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64383	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64384	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64385	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64386	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64387	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64388	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64389	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64390	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64391	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64392	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64393	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64394	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64395	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64396	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64397	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64398	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64399	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64400	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64401	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64402	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64403	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64404	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64405	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64406	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64407	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64408	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64409	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64410	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64411	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64412	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64413	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64414	1	19	\N		1	t	2019-08-19 14:13:32.815891+00
64415	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64416	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64417	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64418	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64419	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64420	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64421	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64422	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64423	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64424	2	22	\N		1	t	2019-08-19 14:13:32.815891+00
64425	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64426	1	19	\N		1	t	2019-08-19 14:14:00.306958+00
64427	1	19	\N		1	t	2019-08-19 14:14:00.306958+00
64428	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64429	1	19	\N		1	t	2019-08-19 14:14:00.306958+00
64430	1	19	\N		1	t	2019-08-19 14:14:00.306958+00
64431	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64432	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64433	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64434	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64435	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64436	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64437	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64438	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64439	1	19	\N		1	t	2019-08-19 14:14:00.306958+00
64440	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64441	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64442	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64443	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64444	2	22	\N		1	t	2019-08-19 14:14:00.306958+00
64445	1	19	\N		1	t	2019-08-19 14:14:00.306958+00
64446	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64447	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64448	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64449	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64450	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64451	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64452	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64453	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64454	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64455	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64456	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64457	2	22	\N		1	t	2019-08-19 14:14:59.611343+00
64458	1	19	\N		1	t	2019-08-19 14:14:59.611343+00
64459	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64460	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64461	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64462	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64463	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64464	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64465	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64466	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64467	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64468	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64469	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64470	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64471	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64472	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64473	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64474	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64475	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64476	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64477	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64478	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64479	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64480	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64481	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64482	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64483	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64484	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64485	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64486	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64487	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64488	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64489	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64490	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64491	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64492	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64493	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64494	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64495	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64496	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64497	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64498	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64499	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64500	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64501	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64502	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64503	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64504	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64505	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64506	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64507	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64508	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64509	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64510	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64511	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64512	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64513	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64514	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64515	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64516	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64517	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64518	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64519	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64520	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64521	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64522	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64523	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64524	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64525	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64526	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64527	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64528	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64529	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64530	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64531	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64532	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64533	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64534	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64535	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64536	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64537	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64538	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64539	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64540	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64541	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64542	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64543	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64544	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64545	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64546	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64547	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64548	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64549	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64550	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64551	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64552	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64553	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64554	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64555	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64556	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64557	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64558	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64559	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64560	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64561	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64562	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64563	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64564	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64565	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64566	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64567	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64568	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64569	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64570	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64571	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64572	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64573	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64574	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64575	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64576	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64577	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64578	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64579	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64580	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64581	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64582	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64583	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64584	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64585	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64586	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64587	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64588	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64589	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64590	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64591	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64592	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64593	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64594	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64595	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64596	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64597	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64598	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64599	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64600	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64601	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64602	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64603	1	19	\N		1	t	2019-08-19 14:17:20.335256+00
64604	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64605	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64606	2	22	\N		1	t	2019-08-19 14:17:20.335256+00
64607	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64608	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64609	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64610	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64611	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64612	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64613	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64614	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64615	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64616	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64617	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64618	2	22	\N		1	t	2019-08-19 14:18:28.02575+00
64619	1	19	\N		1	t	2019-08-19 14:18:28.02575+00
64620	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64621	1	19	\N		1	t	2019-08-19 14:25:31.394529+00
64622	1	19	\N		1	t	2019-08-19 14:25:31.394529+00
64623	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64624	1	19	\N		1	t	2019-08-19 14:25:31.394529+00
64625	1	19	\N		1	t	2019-08-19 14:25:31.394529+00
64626	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64627	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64628	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64629	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64630	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64631	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64632	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64633	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64634	1	19	\N		1	t	2019-08-19 14:25:31.394529+00
64635	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64636	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64637	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64638	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64639	2	22	\N		1	t	2019-08-19 14:25:31.394529+00
64640	1	19	\N		1	t	2019-08-19 14:25:31.394529+00
64641	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64642	1	19	\N		1	t	2019-08-19 14:28:39.627655+00
64643	1	19	\N		1	t	2019-08-19 14:28:39.627655+00
64644	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64645	1	19	\N		1	t	2019-08-19 14:28:39.627655+00
64646	1	19	\N		1	t	2019-08-19 14:28:39.627655+00
64647	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64648	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64649	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64650	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64651	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64652	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64653	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64654	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64655	1	19	\N		1	t	2019-08-19 14:28:39.627655+00
64656	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64657	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64658	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64659	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64660	2	22	\N		1	t	2019-08-19 14:28:39.627655+00
64661	1	19	\N		1	t	2019-08-19 14:28:39.627655+00
64662	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64663	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64664	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64665	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64666	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64667	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64668	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64669	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64670	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64671	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64672	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64673	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64674	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64675	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64676	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64677	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64678	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64679	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64680	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64681	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64682	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64683	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64684	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64685	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64686	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64687	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64688	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64689	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64690	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64691	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64692	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64693	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64694	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64695	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64696	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64697	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64698	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64699	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64700	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64701	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64702	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64703	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64704	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64705	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64706	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64707	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64708	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64709	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64710	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64711	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64712	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64713	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64714	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64715	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64716	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64717	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64718	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64719	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64720	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64721	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64722	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64723	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64724	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64725	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64726	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64727	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64728	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64729	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64730	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64731	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64732	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64733	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64734	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64735	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64736	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64737	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64738	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64739	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64740	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64741	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64742	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64743	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64744	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64745	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64746	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64747	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64748	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64749	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64750	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64751	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64752	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64753	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64754	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64755	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64756	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64757	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64758	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64759	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64760	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64761	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64762	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64763	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64764	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64765	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64766	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64767	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64768	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64769	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64770	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64771	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64772	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64773	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64774	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64775	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64776	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64777	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64778	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64779	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64780	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64781	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64782	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64783	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64784	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64785	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64786	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64787	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64788	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64789	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64790	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64791	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64792	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64793	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64794	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64795	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64796	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64797	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64798	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64799	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64800	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64801	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64802	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64803	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64804	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64805	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64806	1	19	\N		1	t	2019-08-19 14:32:11.3246+00
64807	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64808	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64809	2	22	\N		1	t	2019-08-19 14:32:11.3246+00
64810	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64811	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64812	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64813	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64814	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64815	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64816	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64817	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64818	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64819	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64820	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64821	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64822	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64823	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64824	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64826	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64827	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64828	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64829	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64830	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64831	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64832	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64833	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64834	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64835	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64836	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64837	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64838	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64839	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64840	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64841	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64842	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64843	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64844	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64845	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64846	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64847	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64848	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64849	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64850	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64851	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64852	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64853	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64854	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64855	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64856	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64857	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64858	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64859	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64860	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64861	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64862	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64863	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64864	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64865	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64866	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64867	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64868	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64869	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64870	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64871	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64872	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64873	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64874	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64875	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64876	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64877	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64878	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64879	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64880	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64881	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64882	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64883	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64884	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64885	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64886	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64887	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64888	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64889	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64890	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64891	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64892	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64893	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64894	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64895	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64896	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64897	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64898	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64899	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64900	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64901	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64902	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64903	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64904	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64905	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64906	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64907	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64908	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64909	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64910	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64911	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64912	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64913	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64914	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64915	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64916	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64917	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64918	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64919	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64920	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64921	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64922	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64923	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64924	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64925	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64926	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64927	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64928	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64929	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64930	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64931	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64932	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64933	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64934	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64935	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64936	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64937	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64938	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64939	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64940	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64941	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64942	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64943	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64944	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64945	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64946	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64947	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64948	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64949	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64950	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64951	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64952	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64953	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64954	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64955	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64956	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64957	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64958	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64959	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64960	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64961	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64962	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64963	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64964	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64965	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64966	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64967	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64968	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64969	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64970	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64971	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64972	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64973	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64974	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64975	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64976	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64977	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64978	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64979	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64980	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64981	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64982	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64983	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64984	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64985	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64986	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
64987	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64988	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64989	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64990	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64991	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64992	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64993	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64994	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64995	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64996	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64997	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64998	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
64999	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
65000	1	19	\N		1	t	2019-08-19 14:32:50.450009+00
65001	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65002	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65003	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65004	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65005	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65006	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65007	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65008	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65009	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65010	2	22	\N		1	t	2019-08-19 14:32:50.450009+00
65011	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65012	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65013	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65014	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65015	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65016	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65017	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65018	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65019	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65020	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65021	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65022	2	22	\N		1	t	2019-08-19 14:33:51.6665+00
65023	1	19	\N		1	t	2019-08-19 14:33:51.6665+00
65206	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65207	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65208	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65209	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65210	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65211	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65212	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65213	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65214	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65215	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65216	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65217	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65218	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65219	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65220	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65221	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65222	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65223	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65224	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65225	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65226	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65227	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65228	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65229	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65230	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65231	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65232	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65233	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65234	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65235	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65236	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65237	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65238	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65239	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65240	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65241	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65242	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65243	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65244	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65245	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65246	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65247	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65248	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65249	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65250	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65251	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65252	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65253	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65254	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65255	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65256	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65257	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65258	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65259	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65260	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65261	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65262	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65263	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65264	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65265	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65266	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65267	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65268	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65269	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65270	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65271	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65272	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65273	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65274	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65275	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65276	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65277	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65278	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65279	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65280	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65281	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65282	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65283	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65284	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65285	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65286	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65287	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65288	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65289	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65290	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65291	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65292	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65293	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65294	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65295	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65296	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65297	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65298	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65299	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65300	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65301	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65302	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65303	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65304	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65305	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65306	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65307	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65308	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65309	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65310	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65311	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65312	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65313	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65314	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65315	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65316	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65317	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65318	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65319	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65320	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65321	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65322	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65323	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65324	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65325	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65326	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65327	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65328	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65329	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65330	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65331	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65332	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65333	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65334	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65335	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65336	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65337	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65338	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65339	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65340	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65341	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65342	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65343	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65344	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65345	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65346	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65347	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65348	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65349	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65350	1	19	\N		1	t	2019-08-19 15:08:41.158182+00
65351	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65352	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65353	2	22	\N		1	t	2019-08-19 15:08:41.158182+00
65354	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65355	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65356	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65357	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65358	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65359	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65360	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65361	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65362	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65363	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65364	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65365	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65366	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65367	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65368	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65370	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65371	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65372	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65373	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65374	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65375	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65376	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65377	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65378	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65379	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65380	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65381	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65382	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65383	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65384	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65385	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65386	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65387	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65388	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65389	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65390	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65391	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65392	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65393	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65394	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65395	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65396	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65397	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65398	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65399	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65400	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65401	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65402	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65403	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65404	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65405	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65406	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65407	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65408	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65409	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65410	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65411	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65412	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65413	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65414	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65415	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65416	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65417	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65418	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65419	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65420	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65421	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65422	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65423	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65424	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65425	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65426	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65427	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65428	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65429	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65430	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65431	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65432	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65433	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65434	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65435	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65436	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65437	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65438	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65439	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65440	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65441	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65442	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65443	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65444	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65445	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65446	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65447	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65448	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65449	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65450	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65451	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65452	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65453	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65454	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65455	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65456	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65457	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65458	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65459	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65460	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65461	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65462	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65463	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65464	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65465	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65466	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65467	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65468	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65469	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65470	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65471	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65472	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65473	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65474	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65475	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65476	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65477	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65478	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65479	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65480	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65481	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65482	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65483	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65484	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65485	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65486	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65487	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65488	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65489	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65490	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65491	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65492	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65493	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65494	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65495	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65496	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65497	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65498	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65499	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65500	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65501	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65502	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65503	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65504	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65505	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65506	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65507	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65508	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65509	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65510	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65511	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65512	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65513	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65514	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65515	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65516	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65517	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65518	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65519	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65520	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65521	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65522	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65523	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65524	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65525	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65526	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65527	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65528	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65529	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65530	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65531	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65532	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65533	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65534	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65535	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65536	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65537	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65538	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65539	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65540	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65541	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65542	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65543	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65544	1	19	\N		1	t	2019-08-19 15:11:21.646088+00
65545	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65546	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65547	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65548	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65549	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65550	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65551	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65552	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65553	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65554	2	22	\N		1	t	2019-08-19 15:11:21.646088+00
65555	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65556	1	19	\N		1	t	2019-08-19 15:11:58.090469+00
65557	1	19	\N		1	t	2019-08-19 15:11:58.090469+00
65558	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65559	1	19	\N		1	t	2019-08-19 15:11:58.090469+00
65560	1	19	\N		1	t	2019-08-19 15:11:58.090469+00
65561	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65562	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65563	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65564	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65565	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65566	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65567	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65568	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65569	1	19	\N		1	t	2019-08-19 15:11:58.090469+00
65570	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65571	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65572	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65573	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65574	2	22	\N		1	t	2019-08-19 15:11:58.090469+00
65575	1	19	\N		1	t	2019-08-19 15:11:58.090469+00
65576	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65577	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65578	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65579	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65580	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65581	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65582	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65583	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65584	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65585	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65586	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65587	2	22	\N		1	t	2019-08-19 15:12:25.955852+00
65588	1	19	\N		1	t	2019-08-19 15:12:25.955852+00
65589	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65590	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65591	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65592	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65593	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65594	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65595	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65596	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65597	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65598	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65599	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65600	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65601	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65602	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65603	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65604	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65605	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65606	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65607	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65608	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65609	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65610	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65611	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65612	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65613	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65614	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65615	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65616	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65617	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65618	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65619	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65620	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65621	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65622	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65623	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65624	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65625	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65626	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65627	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65628	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65629	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65630	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65631	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65632	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65633	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65634	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65635	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65636	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65637	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65638	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65639	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65640	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65641	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65642	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65643	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65644	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65645	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65646	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65647	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65648	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65649	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65650	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65651	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65652	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65653	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65654	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65655	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65656	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65657	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65658	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65659	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65660	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65661	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65662	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65663	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65664	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65665	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65666	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65667	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65668	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65669	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65670	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65671	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65672	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65673	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65674	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65675	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65676	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65677	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65678	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65679	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65680	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65681	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65682	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65683	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65684	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65685	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65686	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65687	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65688	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65689	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65690	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65691	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65692	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65693	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65694	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65695	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65696	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65697	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65698	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65699	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65700	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65701	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65702	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65703	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65704	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65705	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65706	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65707	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65708	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65709	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65710	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65711	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65712	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65713	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65714	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65715	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65716	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65717	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65718	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65719	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65720	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65721	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65722	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65723	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65724	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65725	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65726	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65727	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65728	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65729	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65730	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65731	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65732	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65733	1	19	\N		1	t	2019-08-19 15:12:48.194209+00
65734	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65735	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65736	2	22	\N		1	t	2019-08-19 15:12:48.194209+00
65737	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65738	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65739	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65740	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65741	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65742	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65743	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65744	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65745	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65746	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65747	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65748	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65749	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65750	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65751	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65753	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65754	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65755	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65756	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65757	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65758	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65759	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65760	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65761	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65762	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65763	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65764	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65765	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65766	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65767	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65768	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65769	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65770	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65771	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65772	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65773	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65774	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65775	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65776	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65777	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65778	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65779	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65780	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65781	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65782	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65783	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65784	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65785	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65786	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65787	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65788	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65789	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65790	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65791	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65792	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65793	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65794	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65795	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65796	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65797	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65798	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65799	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65800	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65801	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65802	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65803	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65804	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65805	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65806	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65807	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65808	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65809	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65810	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65811	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65812	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65813	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65814	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65815	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65816	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65817	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65818	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65819	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65820	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65821	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65822	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65823	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65824	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65825	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65826	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65827	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65828	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65829	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65830	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65831	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65832	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65833	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65834	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65835	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65836	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65837	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65838	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65839	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65840	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65841	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65842	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65843	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65844	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65845	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65846	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65847	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65848	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65849	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65850	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65851	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65852	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65853	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65854	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65855	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65856	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65857	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65858	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65859	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65860	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65861	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65862	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65863	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65864	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65865	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65866	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65867	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65868	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65869	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65870	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65871	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65872	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65873	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65874	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65875	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65876	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65877	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65878	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65879	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65880	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65881	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65882	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65883	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65884	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65885	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65886	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65887	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65888	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65889	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65890	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65891	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65892	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65893	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65894	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65895	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65896	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65897	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65898	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65899	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65900	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65901	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65902	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65903	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65904	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65905	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65906	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65907	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65908	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65909	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65910	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65911	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65912	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65913	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65914	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65915	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65916	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65917	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65918	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65919	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65920	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65921	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65922	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65923	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65924	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65925	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65926	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65927	1	19	\N		1	t	2019-08-19 15:13:06.993166+00
65928	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65929	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65930	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65931	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65932	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65933	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65934	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65935	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65936	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65937	2	22	\N		1	t	2019-08-19 15:13:06.993166+00
65938	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65939	1	19	\N		1	t	2019-08-19 15:13:25.319784+00
65940	1	19	\N		1	t	2019-08-19 15:13:25.319784+00
65941	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65942	1	19	\N		1	t	2019-08-19 15:13:25.319784+00
65943	1	19	\N		1	t	2019-08-19 15:13:25.319784+00
65944	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65945	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65946	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65947	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65948	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65949	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65950	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65951	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65952	1	19	\N		1	t	2019-08-19 15:13:25.319784+00
65953	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65954	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65955	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65956	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65957	2	22	\N		1	t	2019-08-19 15:13:25.319784+00
65958	1	19	\N		1	t	2019-08-19 15:13:25.319784+00
65959	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65960	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65961	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65962	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65963	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65964	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65965	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65966	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65967	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65968	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65969	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65970	2	22	\N		1	t	2019-08-19 15:13:35.929714+00
65971	1	19	\N		1	t	2019-08-19 15:13:35.929714+00
65972	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65973	1	19	\N		1	t	2019-08-19 15:17:46.157955+00
65974	1	19	\N		1	t	2019-08-19 15:17:46.157955+00
65975	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65976	1	19	\N		1	t	2019-08-19 15:17:46.157955+00
65977	1	19	\N		1	t	2019-08-19 15:17:46.157955+00
65978	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65979	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65980	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65981	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65982	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65983	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65984	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65985	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65986	1	19	\N		1	t	2019-08-19 15:17:46.157955+00
65987	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65988	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65989	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65990	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65991	2	22	\N		1	t	2019-08-19 15:17:46.157955+00
65992	1	19	\N		1	t	2019-08-19 15:17:46.157955+00
65993	1	19	\N		1	t	2019-08-19 15:20:10.824557+00
65994	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
65995	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
65996	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
65997	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
65998	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
65999	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
66000	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
66001	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
66002	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
66003	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
66004	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
66005	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
66006	2	22	\N		1	t	2019-08-19 15:20:10.824557+00
66028	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66029	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66030	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66031	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66032	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66033	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66034	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66035	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66036	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66037	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66038	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66039	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66040	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66041	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66042	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66043	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66044	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66045	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66046	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66047	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66048	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66049	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66050	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66051	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66052	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66053	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66054	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66055	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66056	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66057	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66058	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66059	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66060	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66061	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66062	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66063	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66064	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66065	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66066	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66067	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66068	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66069	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66070	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66071	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66072	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66073	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66074	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66075	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66076	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66077	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66078	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66079	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66080	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66081	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66082	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66083	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66084	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66085	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66086	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66087	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66088	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66089	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66090	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66091	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66092	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66093	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66094	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66095	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66096	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66097	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66098	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66099	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66100	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66101	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66102	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66103	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66104	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66105	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66106	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66107	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66108	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66109	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66110	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66111	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66112	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66113	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66114	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66115	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66116	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66117	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66118	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66119	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66120	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66121	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66122	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66123	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66124	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66125	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66126	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66127	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66128	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66129	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66130	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66131	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66132	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66133	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66134	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66135	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66136	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66137	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66138	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66139	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66140	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66141	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66142	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66143	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66144	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66145	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66146	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66147	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66148	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66149	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66150	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66151	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66152	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66153	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66154	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66155	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66156	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66157	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66158	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66159	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66160	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66161	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66162	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66163	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66164	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66165	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66166	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66167	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66168	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66169	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66170	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66171	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66172	1	19	\N		1	t	2019-08-19 15:33:28.606188+00
66173	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66174	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66175	2	22	\N		1	t	2019-08-19 15:33:28.606188+00
66176	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66177	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66178	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66179	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66180	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66181	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66182	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66183	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66184	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66185	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66186	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66187	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66188	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66189	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66190	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66192	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66193	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66194	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66195	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66196	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66197	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66198	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66199	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66200	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66201	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66202	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66203	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66204	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66205	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66206	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66207	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66208	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66209	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66210	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66211	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66212	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66213	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66214	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66215	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66216	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66217	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66218	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66219	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66220	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66221	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66222	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66223	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66224	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66225	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66226	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66227	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66228	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66229	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66230	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66231	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66232	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66233	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66234	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66235	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66236	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66237	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66238	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66239	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66240	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66241	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66242	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66243	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66244	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66245	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66246	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66247	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66248	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66249	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66250	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66251	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66252	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66253	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66254	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66255	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66256	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66257	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66258	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66259	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66260	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66261	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66262	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66263	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66264	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66265	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66266	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66267	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66268	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66269	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66270	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66271	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66272	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66273	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66274	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66275	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66276	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66277	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66278	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66279	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66280	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66281	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66282	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66283	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66284	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66285	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66286	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66287	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66288	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66289	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66290	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66291	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66292	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66293	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66294	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66295	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66296	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66297	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66298	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66299	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66300	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66301	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66302	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66303	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66304	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66305	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66306	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66307	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66308	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66309	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66310	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66311	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66312	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66313	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66314	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66315	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66316	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66317	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66318	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66319	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66320	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66321	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66322	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66323	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66324	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66325	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66326	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66327	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66328	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66329	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66330	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66331	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66332	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66333	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66334	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66335	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66336	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66337	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66338	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66339	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66340	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66341	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66342	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66343	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66344	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66345	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66346	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66347	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66348	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66349	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66350	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66351	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66352	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66353	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66354	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66355	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66356	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66357	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66358	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66359	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66360	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66361	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66362	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66363	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66364	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66365	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66366	1	19	\N		1	t	2019-08-19 15:34:57.900942+00
66367	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66368	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66369	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66370	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66371	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66372	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66373	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66374	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66375	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66376	2	22	\N		1	t	2019-08-19 15:34:57.900942+00
66377	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66378	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66379	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66380	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66381	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66382	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66383	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66384	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66385	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66386	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66387	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66388	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66389	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66390	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66391	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66393	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66394	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66395	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66396	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66397	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66398	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66399	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66400	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66401	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66402	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66403	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66404	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66405	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66406	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66407	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66408	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66409	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66410	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66411	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66412	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66413	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66414	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66415	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66416	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66417	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66418	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66419	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66420	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66421	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66422	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66423	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66424	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66425	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66426	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66427	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66428	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66429	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66430	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66431	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66432	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66433	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66434	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66435	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66436	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66437	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66438	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66439	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66440	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66441	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66442	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66443	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66444	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66445	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66446	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66447	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66448	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66449	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66450	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66451	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66452	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66453	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66454	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66455	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66456	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66457	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66458	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66459	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66460	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66461	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66462	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66463	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66464	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66465	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66466	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66467	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66468	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66469	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66470	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66471	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66472	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66473	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66474	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66475	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66476	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66477	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66478	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66479	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66480	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66481	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66482	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66483	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66484	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66485	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66486	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66487	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66488	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66489	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66490	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66491	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66492	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66493	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66494	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66495	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66496	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66497	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66498	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66499	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66500	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66501	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66502	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66503	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66504	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66505	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66506	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66507	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66508	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66509	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66510	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66511	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66512	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66513	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66514	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66515	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66516	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66517	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66518	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66519	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66520	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66521	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66522	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66523	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66524	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66525	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66526	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66527	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66528	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66529	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66530	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66531	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66532	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66533	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66534	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66535	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66536	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66537	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66538	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66539	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66540	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66541	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66542	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66543	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66544	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66545	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66546	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66547	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66548	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66549	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66550	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66551	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66552	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66553	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66554	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66555	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66556	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66557	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66558	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66559	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66560	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66561	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66562	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66563	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66564	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66565	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66566	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66567	1	19	\N		1	t	2019-08-19 15:44:12.90261+00
66568	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66569	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66570	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66571	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66572	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66573	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66574	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66575	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66576	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66577	2	22	\N		1	t	2019-08-19 15:44:12.90261+00
66578	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66579	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66580	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66581	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66582	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66583	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66584	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66585	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66586	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66587	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66588	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66589	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66590	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66591	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66592	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66595	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66596	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66597	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66598	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66599	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66600	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66601	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66602	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66603	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66604	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66607	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66611	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66612	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66613	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66614	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66616	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66619	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66620	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66621	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66622	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66623	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66624	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66625	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66626	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66627	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66628	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66629	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66630	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66631	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66632	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66633	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66634	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66635	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66636	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66637	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66638	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66639	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66640	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66641	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66642	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66643	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66644	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66645	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66646	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66647	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66648	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66649	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66650	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66651	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66652	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66653	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66654	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66655	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66656	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66657	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66658	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66659	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66660	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66661	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66662	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66663	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66664	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66665	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66666	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66667	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66668	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66670	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66671	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66672	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66673	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66675	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66676	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66677	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66679	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66680	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66681	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66682	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66683	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66684	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66685	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66686	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66687	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66688	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66689	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66690	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66691	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66692	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66693	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66694	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66695	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66696	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66698	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66699	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66700	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66701	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66702	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66703	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66704	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66705	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66706	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66707	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66708	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66709	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66710	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66711	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66712	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66713	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66714	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66715	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66716	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66717	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66718	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66719	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66720	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66721	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66722	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66723	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66724	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66725	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66726	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66727	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66728	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66729	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66730	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66731	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66732	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66733	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66734	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66735	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66738	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66739	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66740	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66741	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66742	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66743	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66744	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66745	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66746	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66747	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66748	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66749	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66750	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66751	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66752	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66753	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66754	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66756	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66757	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66758	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66759	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66760	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66761	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66762	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66763	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66764	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66765	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66766	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66767	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66768	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66769	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66770	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66771	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66772	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66773	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66774	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66775	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66777	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66778	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66779	1	19	\N		1	t	2019-08-19 15:44:30.090673+00
66780	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66781	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66782	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66783	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66784	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66785	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66786	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66787	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66788	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66789	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66790	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66791	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66792	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66793	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66794	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66795	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66796	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66797	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66798	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66799	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66800	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66801	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66802	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66803	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66804	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66805	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66806	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66808	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66809	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66810	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66811	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66812	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66813	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66814	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66815	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66816	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66817	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66818	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66819	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66821	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66822	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66823	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66824	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66825	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66826	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66827	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66828	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66829	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66830	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66831	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66832	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66833	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66834	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66835	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66836	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66837	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66838	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66839	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66840	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66841	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66842	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66843	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66844	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66845	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66846	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66847	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66848	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66849	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66850	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66851	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66852	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66853	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66854	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66855	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66856	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66857	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66858	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66859	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66860	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66861	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66862	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66863	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66864	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66865	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66866	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66867	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66868	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66869	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66870	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66871	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66872	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66873	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66874	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66875	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66876	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66877	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66878	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66879	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66880	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66881	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66882	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66883	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66884	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66885	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66886	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66887	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66888	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66889	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66890	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66891	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66892	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66893	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66894	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66895	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66896	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66897	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66898	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66899	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66900	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66901	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66902	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66903	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66904	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66906	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66907	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66908	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66909	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66910	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66911	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66912	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66913	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66914	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66915	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66916	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66917	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66918	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66919	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66920	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66921	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66922	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66923	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66924	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66925	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66926	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66927	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66928	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66929	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66930	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66931	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66932	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66933	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66934	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66935	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66936	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66937	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66938	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66939	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66940	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66941	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66942	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66943	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66944	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66945	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66946	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66947	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66948	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66949	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66950	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66951	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66952	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66954	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66955	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66956	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66957	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66958	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66959	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66960	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66961	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66962	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66963	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66964	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66965	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66966	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66967	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66968	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66969	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66970	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66971	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66972	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66973	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66974	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66975	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66976	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66977	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66978	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66979	1	19	\N		1	t	2019-08-19 15:44:44.868785+00
66980	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66981	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66982	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66983	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66984	1	19	\N		1	t	2019-08-19 18:10:30.727858+00
66985	1	19	\N		1	t	2019-08-19 18:10:30.727858+00
66986	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66987	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66988	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66989	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66990	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66991	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66992	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66993	2	22	\N		1	t	2019-08-19 18:10:30.727858+00
66994	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
66995	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
66996	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
66997	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
66998	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
66999	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67000	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67001	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67002	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67003	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67004	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67005	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67006	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67007	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67008	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67011	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67012	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67013	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67014	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67015	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67016	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67017	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67018	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67019	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67020	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67023	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67027	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67028	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67029	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67030	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67032	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67035	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67036	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67037	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67038	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67039	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67040	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67041	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67042	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67043	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67044	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67045	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67046	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67047	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67048	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67049	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67050	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67051	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67052	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67053	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67054	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67055	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67056	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67057	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67058	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67059	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67060	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67061	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67062	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67063	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67064	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67065	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67066	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67067	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67068	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67069	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67070	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67071	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67072	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67073	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67074	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67075	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67076	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67077	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67078	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67079	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67080	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67081	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67082	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67083	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67084	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67086	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67087	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67088	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67089	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67091	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67092	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67093	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67095	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67096	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67097	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67098	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67099	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67100	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67101	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67102	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67103	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67104	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67105	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67106	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67107	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67108	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67109	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67110	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67111	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67112	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67114	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67115	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67116	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67117	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67118	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67119	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67120	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67121	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67122	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67123	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67124	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67125	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67126	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67127	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67128	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67129	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67130	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67131	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67132	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67133	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67134	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67135	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67136	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67137	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67138	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67139	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67140	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67141	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67142	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67143	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67144	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67145	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67146	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67147	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67148	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67149	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67150	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67151	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67154	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67155	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67156	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67157	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67158	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67159	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67160	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67161	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67162	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67163	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67164	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67165	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67166	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67167	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67168	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67169	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67170	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67172	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67173	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67174	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67175	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67176	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67177	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67178	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67179	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67180	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67181	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67182	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67183	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67184	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67185	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67186	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67187	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67188	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67189	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67190	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67191	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67193	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67194	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67195	1	19	\N		1	t	2019-08-19 20:02:34.22237+00
67196	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67197	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67198	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67199	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67200	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67201	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67202	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67203	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67204	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67205	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67206	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67207	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67208	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67209	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67210	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67212	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67213	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67214	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67215	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67216	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67217	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67218	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67219	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67220	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67221	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67222	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67223	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67224	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67225	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67226	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67227	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67228	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67229	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67230	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67231	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67232	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67233	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67234	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67235	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67236	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67237	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67238	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67239	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67240	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67241	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67242	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67243	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67244	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67245	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67246	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67247	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67248	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67249	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67250	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67251	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67252	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67253	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67254	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67255	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67256	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67257	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67258	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67259	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67260	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67261	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67262	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67263	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67264	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67265	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67266	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67267	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67268	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67269	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67270	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67271	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67272	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67273	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67274	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67275	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67276	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67277	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67278	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67279	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67280	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67281	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67282	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67283	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67284	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67285	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67286	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67287	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67288	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67289	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67290	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67291	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67292	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67293	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67294	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67295	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67296	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67297	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67298	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67299	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67300	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67301	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67302	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67303	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67304	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67305	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67306	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67307	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67308	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67309	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67310	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67311	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67312	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67313	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67314	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67315	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67316	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67317	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67318	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67319	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67320	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67321	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67322	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67323	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67324	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67325	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67326	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67327	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67328	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67329	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67330	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67331	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67332	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67333	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67334	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67335	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67336	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67337	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67338	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67339	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67340	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67341	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67342	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67343	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67344	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67345	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67346	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67347	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67348	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67349	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67350	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67351	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67352	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67353	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67354	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67355	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67356	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67357	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67358	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67359	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67360	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67361	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67362	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67363	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67364	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67365	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67366	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67367	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67368	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67369	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67370	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67371	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67372	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67373	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67374	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67375	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67376	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67377	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67378	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67379	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67380	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67381	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67382	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67383	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67384	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67385	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67386	1	19	\N		1	t	2019-08-19 20:02:42.240446+00
67387	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67388	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67389	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67390	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67391	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67392	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67393	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67394	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67395	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67396	2	22	\N		1	t	2019-08-19 20:02:42.240446+00
67397	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67398	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67399	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67400	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67401	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67402	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67403	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67404	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67405	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67406	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67407	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67408	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67409	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67410	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67411	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67412	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67413	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67414	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67415	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67416	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67417	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67418	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67419	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67420	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67421	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67422	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67423	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67425	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67426	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67427	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67428	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67429	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67430	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67431	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67432	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67433	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67434	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67435	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67436	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67438	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67439	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67440	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67441	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67442	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67443	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67444	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67445	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67446	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67447	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67448	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67449	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67450	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67451	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67452	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67453	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67454	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67455	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67456	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67457	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67458	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67459	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67460	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67461	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67462	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67463	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67464	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67465	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67466	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67467	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67468	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67469	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67470	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67471	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67472	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67473	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67474	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67475	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67476	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67477	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67478	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67479	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67480	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67481	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67482	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67483	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67484	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67485	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67486	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67487	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67488	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67489	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67490	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67491	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67492	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67493	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67494	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67495	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67496	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67497	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67498	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67499	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67500	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67501	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67502	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67503	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67504	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67505	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67506	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67507	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67508	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67509	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67510	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67511	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67512	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67513	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67514	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67515	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67516	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67517	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67518	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67519	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67520	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67521	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67523	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67524	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67525	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67526	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67527	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67528	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67529	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67530	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67531	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67532	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67533	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67534	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67535	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67536	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67537	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67538	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67539	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67540	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67541	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67542	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67543	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67544	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67545	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67546	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67547	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67548	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67549	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67550	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67551	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67552	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67553	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67554	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67555	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67556	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67557	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67558	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67559	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67560	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67561	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67562	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67563	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67564	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67565	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67566	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67567	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67568	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67569	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67571	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67572	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67573	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67574	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67575	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67576	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67577	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67578	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67579	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67580	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67581	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67582	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67583	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67584	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67585	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67586	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67587	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67588	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67589	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67590	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67591	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67592	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67593	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67594	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67595	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67596	1	19	\N		1	t	2019-08-19 20:02:53.566401+00
67597	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67598	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67599	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67600	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67601	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67602	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67603	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67604	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67605	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67606	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67607	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67608	2	22	\N		1	t	2019-08-19 20:06:39.801691+00
67609	1	19	\N		1	t	2019-08-19 20:06:39.801691+00
67610	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67611	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67612	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67613	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67614	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67615	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67616	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67617	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67618	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67619	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67620	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67621	2	22	\N		1	t	2019-08-19 20:07:49.851152+00
67622	1	19	\N		1	t	2019-08-19 20:07:49.851152+00
67623	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67624	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67625	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67626	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67627	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67628	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67629	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67630	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67631	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67632	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67633	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67634	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67635	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67636	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67637	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67638	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67639	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67640	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67641	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67642	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67643	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67644	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67645	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67646	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67647	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67648	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67649	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67650	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67651	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67652	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67653	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67654	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67655	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67656	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67657	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67658	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67659	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67660	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67661	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67662	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67663	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67664	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67665	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67666	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67667	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67668	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67669	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67670	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67671	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67672	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67673	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67674	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67675	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67676	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67677	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67678	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67679	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67680	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67681	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67682	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67683	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67684	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67685	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67686	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67687	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67688	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67689	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67690	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67691	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67692	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67693	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67694	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67695	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67696	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67697	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67698	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67699	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67700	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67701	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67702	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67703	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67704	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67705	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67706	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67707	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67708	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67709	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67710	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67711	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67712	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67713	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67714	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67715	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67716	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67717	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67718	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67719	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67720	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67721	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67722	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67723	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67724	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67725	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67726	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67727	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67728	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67729	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67730	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67731	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67732	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67733	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67734	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67735	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67736	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67737	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67738	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67739	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67740	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67741	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67742	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67743	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67744	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67745	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67746	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67747	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67748	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67749	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67750	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67751	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67752	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67753	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67754	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67755	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67756	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67757	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67758	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67759	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67760	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67761	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67762	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67763	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67764	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67765	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67766	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67767	1	19	\N		1	t	2019-08-19 20:08:10.647785+00
67768	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67769	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67770	2	22	\N		1	t	2019-08-19 20:08:10.647785+00
67771	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67772	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67773	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67774	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67775	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67776	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67777	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67778	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67779	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67780	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67781	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67782	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67783	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67784	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67785	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67787	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67788	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67789	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67790	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67791	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67792	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67793	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67794	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67795	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67796	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67797	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67798	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67799	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67800	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67801	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67802	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67803	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67804	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67805	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67806	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67807	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67808	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67809	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67810	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67811	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67812	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67813	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67814	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67815	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67816	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67817	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67818	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67819	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67820	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67821	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67822	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67823	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67824	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67825	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67826	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67827	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67828	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67829	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67830	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67831	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67832	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67833	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67834	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67835	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67836	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67837	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67838	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67839	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67840	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67841	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67842	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67843	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67844	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67845	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67846	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67847	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67848	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67849	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67850	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67851	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67852	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67853	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67854	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67855	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67856	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67857	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67858	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67859	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67860	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67861	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67862	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67863	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67864	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67865	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67866	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67867	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67868	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67869	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67870	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67871	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67872	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67873	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67874	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67875	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67876	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67877	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67878	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67879	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67880	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67881	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67882	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67883	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67884	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67885	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67886	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67887	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67888	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67889	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67890	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67891	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67892	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67893	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67894	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67895	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67896	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67897	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67898	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67899	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67900	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67901	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67902	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67903	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67904	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67905	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67906	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67907	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67908	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67909	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67910	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67911	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67912	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67913	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67914	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67915	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67916	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67917	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67918	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67919	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67920	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67921	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67922	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67923	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67924	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67925	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67926	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67927	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67928	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67929	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67930	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67931	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67932	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67933	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67934	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67935	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67936	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67937	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67938	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67939	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67940	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67941	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67942	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67943	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67944	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67945	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67946	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67947	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67948	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67949	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67950	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67951	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67952	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67953	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67954	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67955	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67956	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67957	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67958	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67959	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67960	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67961	1	19	\N		1	t	2019-08-19 20:08:28.025046+00
67962	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67963	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67964	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67965	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67966	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67967	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67968	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67969	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67970	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67971	2	22	\N		1	t	2019-08-19 20:08:28.025046+00
67972	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67973	1	19	\N		1	t	2019-08-19 20:08:47.302411+00
67974	1	19	\N		1	t	2019-08-19 20:08:47.302411+00
67975	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67976	1	19	\N		1	t	2019-08-19 20:08:47.302411+00
67977	1	19	\N		1	t	2019-08-19 20:08:47.302411+00
67978	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67979	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67980	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67981	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67982	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67983	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67984	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67985	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67986	1	19	\N		1	t	2019-08-19 20:08:47.302411+00
67987	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67988	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67989	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67990	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67991	2	22	\N		1	t	2019-08-19 20:08:47.302411+00
67992	1	19	\N		1	t	2019-08-19 20:08:47.302411+00
67993	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
67994	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
67995	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
67996	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
67997	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
67998	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
67999	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
68000	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
68001	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
68002	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
68003	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
68004	2	22	\N		1	t	2019-08-19 20:43:50.073687+00
68005	1	19	\N		1	t	2019-08-19 20:43:50.073687+00
68006	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68007	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68008	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68009	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68010	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68011	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68012	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68013	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68014	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68015	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68016	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68017	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68018	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68019	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68020	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68021	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68022	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68023	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68024	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68025	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68026	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68027	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68028	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68029	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68030	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68031	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68032	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68033	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68034	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68035	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68036	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68037	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68038	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68039	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68040	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68041	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68042	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68043	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68044	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68045	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68046	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68047	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68048	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68049	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68050	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68051	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68052	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68053	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68054	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68055	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68056	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68057	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68058	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68059	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68060	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68061	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68062	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68063	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68064	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68065	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68066	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68067	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68068	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68069	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68070	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68071	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68072	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68073	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68074	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68075	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68076	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68077	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68078	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68079	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68080	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68081	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68082	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68083	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68084	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68085	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68086	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68087	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68088	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68089	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68090	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68091	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68092	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68093	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68094	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68095	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68096	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68097	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68098	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68099	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68100	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68101	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68102	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68103	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68104	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68105	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68106	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68107	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68108	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68109	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68110	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68111	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68112	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68113	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68114	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68115	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68116	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68117	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68118	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68119	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68120	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68121	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68122	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68123	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68124	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68125	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68126	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68127	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68128	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68129	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68130	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68131	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68132	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68133	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68134	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68135	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68136	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68137	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68138	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68139	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68140	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68141	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68142	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68143	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68144	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68145	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68146	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68147	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68148	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68149	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68150	1	19	\N		1	t	2019-08-19 20:49:19.708238+00
68151	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68152	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68153	2	22	\N		1	t	2019-08-19 20:49:19.708238+00
68154	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68155	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68156	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68157	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68158	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68159	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68160	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68161	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68162	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68163	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68164	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68165	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68166	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68167	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68168	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68170	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68171	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68172	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68173	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68174	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68175	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68176	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68177	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68178	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68179	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68180	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68181	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68182	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68183	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68184	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68185	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68186	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68187	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68188	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68189	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68190	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68191	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68192	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68193	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68194	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68195	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68196	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68197	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68198	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68199	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68200	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68201	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68202	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68203	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68204	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68205	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68206	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68207	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68208	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68209	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68210	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68211	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68212	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68213	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68214	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68215	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68216	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68217	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68218	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68219	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68220	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68221	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68222	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68223	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68224	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68225	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68226	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68227	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68228	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68229	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68230	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68231	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68232	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68233	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68234	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68235	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68236	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68237	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68238	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68239	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68240	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68241	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68242	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68243	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68244	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68245	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68246	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68247	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68248	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68249	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68250	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68251	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68252	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68253	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68254	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68255	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68256	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68257	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68258	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68259	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68260	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68261	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68262	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68263	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68264	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68265	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68266	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68267	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68268	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68269	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68270	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68271	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68272	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68273	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68274	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68275	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68276	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68277	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68278	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68279	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68280	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68281	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68282	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68283	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68284	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68285	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68286	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68287	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68288	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68289	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68290	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68291	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68292	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68293	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68294	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68295	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68296	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68297	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68298	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68299	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68300	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68301	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68302	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68303	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68304	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68305	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68306	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68307	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68308	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68309	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68310	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68311	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68312	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68313	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68314	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68315	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68316	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68317	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68318	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68319	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68320	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68321	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68322	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68323	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68324	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68325	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68326	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68327	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68328	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68329	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68330	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68331	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68332	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68333	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68334	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68335	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68336	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68337	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68338	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68339	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68340	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68341	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68342	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68343	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68344	1	19	\N		1	t	2019-08-19 20:49:33.168342+00
68345	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68346	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68347	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68348	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68349	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68350	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68351	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68352	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68353	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68354	2	22	\N		1	t	2019-08-19 20:49:33.168342+00
68355	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68356	1	19	\N		1	t	2019-08-19 20:49:46.486161+00
68357	1	19	\N		1	t	2019-08-19 20:49:46.486161+00
68358	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68359	1	19	\N		1	t	2019-08-19 20:49:46.486161+00
68360	1	19	\N		1	t	2019-08-19 20:49:46.486161+00
68361	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68362	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68363	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68364	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68365	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68366	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68367	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68368	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68369	1	19	\N		1	t	2019-08-19 20:49:46.486161+00
68370	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68371	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68372	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68373	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68374	2	22	\N		1	t	2019-08-19 20:49:46.486161+00
68375	1	19	\N		1	t	2019-08-19 20:49:46.486161+00
68376	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68377	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68378	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68379	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68380	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68381	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68382	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68383	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68384	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68385	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68386	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68387	2	22	\N		1	t	2019-08-19 20:49:58.409846+00
68388	1	19	\N		1	t	2019-08-19 20:49:58.409846+00
68389	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68390	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68391	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68392	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68393	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68394	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68395	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68396	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68397	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68398	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68399	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68400	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68401	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68402	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68403	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68404	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68405	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68406	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68407	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68408	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68409	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68410	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68411	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68412	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68413	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68414	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68415	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68416	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68417	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68418	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68419	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68420	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68421	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68422	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68423	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68424	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68425	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68426	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68427	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68428	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68429	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68430	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68431	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68432	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68433	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68434	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68435	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68436	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68437	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68438	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68439	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68440	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68441	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68442	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68443	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68444	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68445	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68446	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68447	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68448	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68449	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68450	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68451	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68452	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68453	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68454	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68455	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68456	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68457	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68458	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68459	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68460	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68461	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68462	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68463	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68464	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68465	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68466	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68467	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68468	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68469	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68470	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68471	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68472	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68473	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68474	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68475	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68476	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68477	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68478	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68479	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68480	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68481	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68482	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68483	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68484	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68485	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68486	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68487	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68488	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68489	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68490	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68491	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68492	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68493	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68494	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68495	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68496	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68497	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68498	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68499	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68500	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68501	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68502	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68503	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68504	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68505	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68506	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68507	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68508	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68509	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68510	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68511	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68512	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68513	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68514	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68515	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68516	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68517	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68518	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68519	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68520	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68521	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68522	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68523	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68524	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68525	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68526	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68527	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68528	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68529	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68530	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68531	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68532	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68533	1	19	\N		1	t	2019-08-19 20:54:35.740638+00
68534	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68535	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68536	2	22	\N		1	t	2019-08-19 20:54:35.740638+00
68537	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68538	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68539	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68540	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68541	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68542	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68543	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68544	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68545	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68546	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68547	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68548	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68549	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68550	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68551	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68553	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68554	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68555	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68556	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68557	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68558	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68559	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68560	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68561	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68562	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68563	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68564	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68565	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68566	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68567	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68568	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68569	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68570	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68571	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68572	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68573	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68574	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68575	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68576	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68577	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68578	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68579	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68580	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68581	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68582	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68583	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68584	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68585	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68586	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68587	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68588	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68589	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68590	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68591	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68592	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68593	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68594	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68595	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68596	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68597	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68598	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68599	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68600	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68601	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68602	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68603	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68604	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68605	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68606	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68607	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68608	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68609	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68610	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68611	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68612	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68613	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68614	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68615	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68616	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68617	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68618	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68619	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68620	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68621	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68622	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68623	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68624	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68625	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68626	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68627	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68628	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68629	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68630	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68631	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68632	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68633	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68634	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68635	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68636	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68637	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68638	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68639	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68640	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68641	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68642	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68643	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68644	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68645	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68646	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68647	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68648	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68649	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68650	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68651	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68652	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68653	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68654	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68655	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68656	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68657	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68658	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68659	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68660	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68661	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68662	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68663	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68664	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68665	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68666	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68667	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68668	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68669	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68670	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68671	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68672	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68673	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68674	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68675	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68676	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68677	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68678	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68679	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68680	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68681	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68682	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68683	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68684	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68685	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68686	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68687	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68688	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68689	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68690	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68691	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68692	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68693	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68694	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68695	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68696	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68697	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68698	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68699	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68700	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68701	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68702	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68703	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68704	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68705	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68706	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68707	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68708	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68709	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68710	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68711	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68712	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68713	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68714	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68715	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68716	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68717	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68718	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68719	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68720	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68721	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68722	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68723	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68724	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68725	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68726	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68727	1	19	\N		1	t	2019-08-19 20:54:47.896976+00
68728	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68729	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68730	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68731	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68732	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68733	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68734	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68735	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68736	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68737	2	22	\N		1	t	2019-08-19 20:54:47.896976+00
68738	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68739	1	19	\N		1	t	2019-08-19 20:54:56.425506+00
68740	1	19	\N		1	t	2019-08-19 20:54:56.425506+00
68741	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68742	1	19	\N		1	t	2019-08-19 20:54:56.425506+00
68743	1	19	\N		1	t	2019-08-19 20:54:56.425506+00
68744	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68745	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68746	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68747	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68748	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68749	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68750	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68751	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68752	1	19	\N		1	t	2019-08-19 20:54:56.425506+00
68753	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68754	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68755	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68756	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68757	2	22	\N		1	t	2019-08-19 20:54:56.425506+00
68758	1	19	\N		1	t	2019-08-19 20:54:56.425506+00
68759	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68760	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68761	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68762	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68763	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68764	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68765	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68766	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68767	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68768	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68769	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68770	2	22	\N		1	t	2019-08-19 20:55:09.852329+00
68771	1	19	\N		1	t	2019-08-19 20:55:09.852329+00
68772	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68773	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68774	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68775	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68776	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68777	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68778	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68779	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68780	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68781	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68782	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68783	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68784	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68785	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68786	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68787	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68788	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68789	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68790	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68791	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68792	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68793	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68794	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68795	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68796	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68797	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68798	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68799	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68800	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68801	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68802	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68803	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68804	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68805	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68806	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68807	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68808	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68809	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68810	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68811	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68812	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68813	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68814	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68815	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68816	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68817	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68818	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68819	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68820	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68821	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68822	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68823	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68824	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68825	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68826	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68827	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68828	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68829	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68830	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68831	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68832	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68833	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68834	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68835	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68836	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68837	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68838	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68839	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68840	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68841	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68842	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68843	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68844	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68845	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68846	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68847	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68848	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68849	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68850	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68851	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68852	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68853	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68854	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68855	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68856	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68857	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68858	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68859	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68860	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68861	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68862	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68863	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68864	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68865	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68866	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68867	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68868	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68869	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68870	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68871	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68872	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68873	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68874	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68875	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68876	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68877	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68878	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68879	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68880	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68881	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68882	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68883	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68884	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68885	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68886	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68887	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68888	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68889	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68890	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68891	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68892	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68893	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68894	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68895	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68896	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68897	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68898	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68899	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68900	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68901	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68902	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68903	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68904	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68905	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68906	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68907	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68908	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68909	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68910	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68911	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68912	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68913	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68914	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68915	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68916	1	19	\N		1	t	2019-08-19 20:55:57.85812+00
68917	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68918	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68919	2	22	\N		1	t	2019-08-19 20:55:57.85812+00
68920	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68921	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68922	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68923	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68924	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68925	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68926	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68927	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68928	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68929	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68930	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68931	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68932	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68933	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68934	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68936	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68937	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68938	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68939	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68940	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68941	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68942	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68943	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68944	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68945	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68946	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68947	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68948	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68949	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68950	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68951	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68952	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68953	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68954	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68955	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68956	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68957	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68958	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68959	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68960	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68961	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68962	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68963	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68964	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68965	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68966	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68967	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68968	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68969	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68970	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68971	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68972	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68973	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68974	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68975	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68976	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68977	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68978	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68979	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68980	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68981	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68982	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68983	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68984	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68985	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68986	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68987	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68988	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68989	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68990	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68991	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68992	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68993	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68994	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
68995	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68996	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68997	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68998	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
68999	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69000	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69001	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69002	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69003	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69004	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69005	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69006	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69007	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69008	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69009	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69010	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69011	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69012	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69013	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69014	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69015	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69016	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69017	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69018	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69019	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69020	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69021	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69022	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69023	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69024	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69025	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69026	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69027	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69028	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69029	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69030	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69031	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69032	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69033	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69034	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69035	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69036	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69037	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69038	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69039	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69040	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69041	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69042	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69043	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69044	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69045	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69046	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69047	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69048	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69049	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69050	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69051	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69052	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69053	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69054	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69055	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69056	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69057	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69058	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69059	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69060	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69061	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69062	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69063	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69064	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69065	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69066	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69067	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69068	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69069	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69070	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69071	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69072	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69073	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69074	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69075	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69076	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69077	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69078	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69079	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69080	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69081	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69082	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69083	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69084	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69085	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69086	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69087	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69088	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69089	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69090	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69091	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69092	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69093	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69094	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69095	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69096	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69097	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69098	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69099	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69100	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69101	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69102	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69103	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69104	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69105	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69106	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69107	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69108	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69109	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69110	1	19	\N		1	t	2019-08-19 20:56:05.235635+00
69111	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69112	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69113	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69114	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69115	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69116	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69117	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69118	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69119	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69120	2	22	\N		1	t	2019-08-19 20:56:05.235635+00
69121	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69122	1	19	\N		1	t	2019-08-19 20:56:12.14787+00
69123	1	19	\N		1	t	2019-08-19 20:56:12.14787+00
69124	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69125	1	19	\N		1	t	2019-08-19 20:56:12.14787+00
69126	1	19	\N		1	t	2019-08-19 20:56:12.14787+00
69127	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69128	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69129	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69130	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69131	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69132	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69133	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69134	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69135	1	19	\N		1	t	2019-08-19 20:56:12.14787+00
69136	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69137	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69138	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69139	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69140	2	22	\N		1	t	2019-08-19 20:56:12.14787+00
69141	1	19	\N		1	t	2019-08-19 20:56:12.14787+00
69142	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69143	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69144	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69145	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69146	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69147	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69148	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69149	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69150	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69151	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69152	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69153	2	22	\N		1	t	2019-08-19 20:56:18.838814+00
69154	1	19	\N		1	t	2019-08-19 20:56:18.838814+00
69155	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69156	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69157	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69158	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69159	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69160	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69161	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69162	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69163	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69164	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69165	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69166	2	22	\N		1	t	2019-08-19 22:35:02.085922+00
69167	1	19	\N		1	t	2019-08-19 22:35:02.085922+00
69168	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69169	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69170	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69171	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69172	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69173	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69174	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69175	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69176	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69177	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69178	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69179	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69180	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69181	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69182	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69183	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69184	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69185	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69186	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69187	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69188	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69189	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69190	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69191	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69192	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69193	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69194	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69195	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69196	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69197	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69198	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69199	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69200	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69201	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69202	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69203	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69204	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69205	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69206	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69207	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69208	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69209	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69210	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69211	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69212	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69213	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69214	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69215	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69216	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69217	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69218	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69219	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69220	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69221	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69222	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69223	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69224	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69225	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69226	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69227	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69228	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69229	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69230	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69231	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69232	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69233	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69234	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69235	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69236	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69237	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69238	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69239	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69240	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69241	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69242	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69243	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69244	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69245	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69246	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69247	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69248	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69249	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69250	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69251	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69252	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69253	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69254	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69255	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69256	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69257	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69258	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69259	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69260	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69261	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69262	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69263	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69264	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69265	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69266	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69267	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69268	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69269	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69270	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69271	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69272	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69273	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69274	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69275	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69276	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69277	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69278	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69279	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69280	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69281	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69282	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69283	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69284	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69285	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69286	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69287	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69288	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69289	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69290	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69291	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69292	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69293	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69294	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69295	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69296	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69297	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69298	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69299	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69300	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69301	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69302	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69303	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69304	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69305	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69306	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69307	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69308	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69309	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69310	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69311	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69312	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69313	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69314	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69315	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69316	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69317	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69318	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69319	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69320	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69321	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69322	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69323	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69324	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69325	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69326	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69327	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69328	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69329	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69330	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69331	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69332	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69333	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69334	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69335	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69336	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69337	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69338	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69339	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69340	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69341	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69342	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69343	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69344	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69345	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69346	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69347	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69348	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69349	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69350	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69351	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69352	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69353	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69354	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69355	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69356	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69357	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69358	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69359	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69360	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69361	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69362	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69363	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69364	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69365	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69366	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69367	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69368	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69369	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69370	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69371	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69372	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69373	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69374	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69375	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69376	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69377	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69378	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69379	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69380	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69381	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69382	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69383	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69384	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69385	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69386	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69387	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69388	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69389	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69390	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69391	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69392	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69393	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69394	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69395	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69396	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69397	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69398	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69399	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69400	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69401	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69402	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69403	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69404	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69405	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69406	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69407	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69408	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69409	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69410	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69411	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69412	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69413	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69414	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69415	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69416	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69417	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69418	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69419	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69420	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69421	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69422	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69423	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69424	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69425	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69426	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69427	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69428	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69429	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69430	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69431	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69432	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69433	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69434	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69435	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69436	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69437	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69438	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69439	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69440	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69441	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69442	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69443	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69444	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69445	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69446	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69447	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69448	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69449	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69450	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69451	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69452	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69453	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69454	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69455	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69456	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69457	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69458	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69459	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69460	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69461	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69462	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69463	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69464	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69465	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69466	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69467	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69468	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69469	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69470	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69471	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69472	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69473	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69474	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69475	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69476	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69477	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69478	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69479	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69480	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69481	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69482	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69483	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69484	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69485	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69486	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69487	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69488	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69489	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69490	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69491	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69492	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69493	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69494	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69495	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69496	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69497	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69498	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69499	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69500	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69501	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69502	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69503	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69504	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69505	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69506	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69507	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69508	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69509	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69510	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69511	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69512	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69513	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69514	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69515	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69516	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69517	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69518	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69519	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69520	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69521	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69522	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69523	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69524	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69525	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69526	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69527	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69528	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69529	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69530	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69531	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69532	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69533	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69534	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69535	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69536	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69537	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69538	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69539	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69540	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69541	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69542	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69543	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69544	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69545	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69546	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69547	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69548	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69549	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69550	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69551	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69552	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69553	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69554	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69555	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69556	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69557	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69558	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69559	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69560	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69561	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69562	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69563	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69564	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69565	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69566	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69567	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69568	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69569	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69570	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69571	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69572	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69573	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69574	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69575	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69576	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69577	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69578	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69579	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69580	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69581	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69582	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69583	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69584	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69585	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69586	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69587	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69588	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69589	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69590	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69591	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69592	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69593	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69594	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69595	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69596	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69597	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69598	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69599	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69600	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69601	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69602	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69603	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69604	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69605	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69606	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69607	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69608	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69609	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69610	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69611	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69612	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69613	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69614	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69615	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69616	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69617	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69618	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69619	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69620	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69621	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69622	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69623	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69624	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69625	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69626	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69627	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69628	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69629	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69630	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69631	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69632	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69633	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69634	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69635	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69636	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69637	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69638	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69639	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69640	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69641	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69642	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69643	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69644	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69645	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69646	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69647	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69648	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69649	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69650	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69651	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69652	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69653	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69654	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69655	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69656	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69657	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69658	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69659	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69660	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69661	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69662	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69663	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69664	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69665	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69666	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69667	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69668	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69669	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69670	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69671	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69672	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69673	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69674	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69675	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69676	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69677	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69678	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69679	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69680	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69681	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69682	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69683	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69684	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69685	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69686	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69687	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69688	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69689	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69690	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69691	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69692	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69693	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69694	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69695	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69696	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69697	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69698	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69699	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69700	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69701	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69702	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69703	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69704	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69705	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69706	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69707	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69708	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69709	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69710	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69711	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69712	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69713	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69714	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69715	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69716	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69717	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69718	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69719	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69720	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69721	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69722	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69723	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69724	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69725	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69726	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69727	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69728	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69729	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69730	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69731	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69732	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69733	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69734	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69735	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69736	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69737	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69738	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69739	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69740	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69741	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69742	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69743	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69744	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69745	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69746	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69747	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69748	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69749	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69750	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69751	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69752	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69753	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69754	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69755	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69756	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69757	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69758	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69759	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69760	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69761	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69762	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69763	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69764	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69765	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69766	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69767	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69768	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69769	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69770	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69771	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69772	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69773	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69774	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69775	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69776	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69777	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69778	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69779	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69780	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69781	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69782	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69783	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69784	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69785	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69786	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69787	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69788	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69789	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69790	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69791	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69792	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69793	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69794	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69795	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69796	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69797	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69798	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69799	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69800	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69801	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69802	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69803	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69804	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69805	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69806	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69807	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69808	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69809	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69810	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69811	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69812	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69813	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69814	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69815	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69816	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69817	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69818	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69819	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69820	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69821	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69822	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69823	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69824	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69825	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69826	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69827	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69828	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69829	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69830	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69831	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69832	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69833	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69834	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69835	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69836	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69837	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69838	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69839	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69840	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69841	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69842	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69843	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69844	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69845	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69846	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69847	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69848	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69849	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69850	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69851	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69852	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69853	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69854	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69855	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69856	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69857	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69858	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69859	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69860	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69861	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69862	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69863	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69864	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69865	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69866	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69867	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69868	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69869	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69870	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69871	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69872	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69873	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69874	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69875	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69876	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69877	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69878	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69879	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69880	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69881	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69882	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69883	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69884	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69885	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69886	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69887	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69888	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69889	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69890	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69891	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69892	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69893	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69894	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69895	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69896	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69897	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69898	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69899	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69900	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69901	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69902	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69903	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69904	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69905	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69906	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69907	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69908	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69909	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69910	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69911	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69912	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69913	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69914	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69915	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69916	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69917	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69918	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69919	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69920	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69921	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69922	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69923	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69924	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69925	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
69926	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69927	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69928	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69929	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69930	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69931	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69932	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69933	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69934	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69935	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69936	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69937	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69938	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69939	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69940	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69941	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69942	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69943	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69944	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69945	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69946	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69947	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69948	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69949	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69950	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69951	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69952	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69953	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69954	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69955	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69956	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69957	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69958	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69959	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69960	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69961	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69962	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69963	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69964	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69965	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69966	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69967	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69968	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69969	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69970	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69971	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69972	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69973	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69974	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69975	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69976	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69977	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69978	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69979	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69980	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69981	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69982	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69983	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69984	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69985	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69986	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69987	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69988	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69989	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69990	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69991	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69992	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69993	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69994	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69995	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69996	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69997	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69998	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
69999	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70000	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70001	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70002	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70003	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70004	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70005	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70006	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70007	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70008	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70009	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70010	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70011	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70012	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70013	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70014	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70015	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70016	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70017	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70018	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70019	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70020	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70021	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70022	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70023	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70024	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70025	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70026	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70027	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70028	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70029	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70030	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70031	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70032	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70033	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70034	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70035	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70036	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70037	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70038	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70039	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70040	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70041	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70042	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70043	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70044	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70045	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70046	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70047	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70048	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70049	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70050	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70051	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70052	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70053	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70054	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70055	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70056	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70057	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70058	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70059	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70060	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70061	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70062	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70063	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70064	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70065	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70066	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70067	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70068	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70069	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70070	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70071	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70072	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70073	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70074	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70075	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70076	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70077	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70078	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70079	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70080	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70081	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70082	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70083	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70084	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70085	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70086	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70087	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70088	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70089	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70090	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70091	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70092	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70093	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70094	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70095	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70096	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70097	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70098	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70099	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70100	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70101	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70102	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70103	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70104	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70105	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
70106	1	19	\N		1	t	2019-08-20 21:23:38.594953+00
70107	2	22	\N		1	t	2019-08-20 21:23:38.594953+00
\.


--
-- Data for Name: subcategorias; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.subcategorias (id, codigo, referencia, titulo, descripcion, categoria, estatus, activo, fecha_creacion) FROM stdin;
20	INT	interes	Intereses	\N	1	1	t	2019-04-08 13:46:43.861978+00
21	COM	comision	Comisiones	\N	2	1	t	2019-04-08 13:46:43.861978+00
22	OTG	otroegreso	Otros egresos	\N	2	1	t	2019-04-08 13:46:43.861978+00
19	OTE	otroingreso	Otros ingresos	\N	1	1	t	2019-04-08 13:46:43.861978+00
23	\N	\N	Ventas	\N	1	1	t	2019-04-29 22:14:37.405701+00
24	\N	\N	Comisiones		1	1	t	2019-04-29 22:14:53.518754+00
25	\N	\N	Prestamos		1	1	t	2019-04-29 22:15:15.336373+00
26	\N	\N	Pago ISLR	\N	2	1	t	2019-04-29 22:15:43.713588+00
27	\N	\N	Nomina	\N	2	1	t	2019-04-29 22:15:57.159017+00
28	\N	\N	Servicios	\N	2	1	t	2019-04-29 22:16:13.623642+00
29	\N	\N	Intereses	\N	2	1	t	2019-04-30 13:30:01.848782+00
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
\.


--
-- Data for Name: conciliacion_reportepago; Type: TABLE DATA; Schema: conciliacion; Owner: geekhack
--

COPY conciliacion.conciliacion_reportepago (id, id_reporte, estatus, id_pago, usuario) FROM stdin;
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
1	admin	admin	Admin	\N	\N	t	admin	bb@geekhack.net.ve	\N	\N	\N	\N	2019-03-23 14:45:47.805014+00
4	01010	pb	patricia	bermudez	1	t	pb123	pb@geekhack.net.ve		1	1	1221	2019-04-25 15:10:02.016263+00
5	3232	bb	bernardo	bossio	1	t	bb123	bb@geekhack.net.ve		1	1	11	2019-04-25 15:10:35.182584+00
3	COD-123	jesus	jorge	niño	1	t	jesus	jn@geekhack.net.ve	Jorge	5	5	\N	2019-04-09 18:02:16.530542+00
8	354235	jorge	jorge	nino	1	t	123			1	1		2019-04-26 19:32:41.250398+00
7	cb	cb	Carlos	Becerra	1	t	cb123	clb@wek.io	\N	134	1	\N	2019-04-25 16:09:21.843945+00
9	testi	testi	testi	testi	1	t	testi123			1	1		2019-06-10 17:18:57.392569+00
6	AM	am	AM	AM	1	t	am123	am@wek.io	\N	134	1	\N	2019-04-25 16:08:23.26733+00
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

SELECT pg_catalog.setval('bancos.cuentas_id_seq', 151, true);


--
-- Name: movimientos_id_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.movimientos_id_seq', 70107, true);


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

SELECT pg_catalog.setval('conciliacion."conciliacion_reportePago_id_seq"', 1, false);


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

SELECT pg_catalog.setval('conciliacion.reporte_conciliacion_id_seq', 1, false);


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

