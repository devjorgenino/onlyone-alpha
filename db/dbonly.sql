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
    fecha timestamp with time zone,
    monto real,
    divisa integer,
    tipo integer,
    operacion character varying(50),
    descripcion character varying(150),
    cuenta integer,
    usuario integer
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
          WHERE (bancos.id = cuentas.banco)), ' ', "substring"((cuentas.referencia)::text, 16, 4)) AS cuenta_detallada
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
            WHEN (cuentas.tipo = 1) THEN ("substring"((cuentas.numero)::text, 16, 4))::character varying
            WHEN (cuentas.tipo = 2) THEN ("substring"((cuentas.numero)::text, 16, 4))::character varying
            WHEN (cuentas.tipo = 3) THEN ("substring"((cuentas.numero)::text, 8, 4))::character varying
            WHEN (cuentas.tipo = 4) THEN ("substring"((cuentas.numero)::text, 8, 4))::character varying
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
-- Name: v_usuariomovimiento; Type: VIEW; Schema: bancos; Owner: postgres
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
          WHERE (categorias.id = info.categoria)) AS titulocategoria,
    ( SELECT subcategorias.titulo
           FROM bancos.subcategorias
          WHERE (subcategorias.id = info.subcategoria)) AS titulosubcategoria
   FROM ((bancos.movimientos movimiento
     JOIN bancos.movimientos_info info ON ((info.id = movimiento.id)))
     JOIN bancos.cuentas cuenta ON ((cuenta.id = movimiento.cuenta)))
  ORDER BY movimiento.id DESC;


ALTER TABLE bancos.v_usuariomovimiento OWNER TO postgres;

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
115	0105	01052222222222222224	1	2019-06-10 14:48:37.446637-04	2019-06-10	t	01052222222222222224	aba	iban	bic	1	3	1	2222	titulos	2222	2019-06-10	3333	1
116	0191	01910161491100038288	1	2019-06-10 15:07:34.203211-04	2019-06-10	t	01910161491100038288	aba	iban	bic	1	3	3	22222	titulos	26652.8496	2019-03-14	3333	1
117	0105	01050111341111094136	1	2019-07-22 10:03:35.009607-04	2019-07-22	t	01050111341111094136	aba	iban	bic	1	1	1	1000000	titulos	1000000	2019-07-22	3333	5
118	0134	01341104290003000689	1	2019-07-22 10:06:33.633353-04	2019-07-22	t	01341104290003000689	aba	iban	bic	1	1	2	1000000	titulos	8690950	2019-07-01	3333	5
\.


--
-- Data for Name: movimientos; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.movimientos (id, codigo, referencia, fecha_creacion, fecha, monto, divisa, tipo, operacion, descripcion, cuenta, usuario) FROM stdin;
53899	302200325	302200325	2019-06-13 11:15:10.076789-04	2019-03-01 20:00:00-04	-11200	1	2	operacion	retiro de pos catsw	116	1
53900	302194314	302194314	2019-06-13 11:15:10.076789-04	2019-03-01 20:00:00-04	-900	1	2	operacion	retiro de pos catsw	116	1
53901	302165140	302165140	2019-06-13 11:15:10.076789-04	2019-03-01 20:00:00-04	-3400	1	2	operacion	retiro de pos catsw	116	1
53902	584147927663	584147927663	2019-06-13 11:15:10.076789-04	2019-03-01 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
53903	584167969171	584167969171	2019-06-13 11:15:10.076789-04	2019-02-28 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
53904	141642738	141642738	2019-06-13 11:15:10.076789-04	2019-02-28 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
53905	584147884590	584147884590	2019-06-13 11:15:10.076789-04	2019-02-28 20:00:00-04	6600	1	1	operacion	abono pago movil bnc	116	1
53906	584147927663	584147927663	2019-06-13 11:15:10.076789-04	2019-02-28 20:00:00-04	15000	1	1	operacion	abono pago movil bnc	116	1
53907	301130916	301130916	2019-06-13 11:15:10.076789-04	2019-02-28 20:00:00-04	-1000	1	2	operacion	retiro de pos catsw	116	1
53908	0	0	2019-06-13 11:15:10.076789-04	2019-02-27 20:00:00-04	3.01999998	1	1	operacion	ints. mensual de su cuenta	116	1
53909	228235237	228235237	2019-06-13 11:15:10.076789-04	2019-02-27 20:00:00-04	-9900	1	2	operacion	retiro de pos catsw	116	1
53910	584147927663	584147927663	2019-06-13 11:15:10.076789-04	2019-02-27 20:00:00-04	13000	1	1	operacion	abono pago movil bnc	116	1
53911	120159084	120159084	2019-06-13 11:15:10.076789-04	2019-02-27 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
53912	584147927663	584147927663	2019-06-13 11:15:10.076789-04	2019-02-27 20:00:00-04	4000	1	1	operacion	abono pago movil bnc	116	1
53913	0	0	2019-06-13 11:15:10.076789-04	2019-01-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53914	0	0	2019-06-13 11:15:10.076789-04	2018-12-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53915	0	0	2019-06-13 11:15:10.076789-04	2018-11-29 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53916	0	0	2019-06-13 11:15:10.076789-04	2018-10-30 20:00:00-04	0.0599999987	1	1	operacion	ints. mensual de su cuenta	116	1
53917	584147927663	584147927663	2019-06-13 11:15:10.076789-04	2018-10-10 20:00:00-04	0	1	2	operacion	comisi?n pago movil	116	1
53918	584147927663	584147927663	2019-06-13 11:15:10.076789-04	2018-10-10 20:00:00-04	-10	1	2	operacion	cargo pago movil bnc	116	1
53919	314222023	314222023	2019-06-13 11:15:15.081857-04	2019-03-13 20:00:00-04	-7480	1	2	operacion	retiro de pos catsw	116	1
53920	314173824	314173824	2019-06-13 11:15:15.081857-04	2019-03-13 20:00:00-04	-2000	1	2	operacion	retiro de pos catsw	116	1
53921	584147927663	584147927663	2019-06-13 11:15:15.081857-04	2019-03-04 20:00:00-04	-27	1	2	operacion	comisi?n pago movil	116	1
53922	584147927663	584147927663	2019-06-13 11:15:15.081857-04	2019-03-04 20:00:00-04	-9000	1	2	operacion	cargo pago movil bnc	116	1
53923	304193915	304193915	2019-06-13 11:15:15.081857-04	2019-03-03 20:00:00-04	-8800	1	2	operacion	retiro de pos catsw	116	1
53924	302200325	302200325	2019-06-13 11:15:15.081857-04	2019-03-01 20:00:00-04	-11200	1	2	operacion	retiro de pos catsw	116	1
53925	302194314	302194314	2019-06-13 11:15:15.081857-04	2019-03-01 20:00:00-04	-900	1	2	operacion	retiro de pos catsw	116	1
53926	302165140	302165140	2019-06-13 11:15:15.081857-04	2019-03-01 20:00:00-04	-3400	1	2	operacion	retiro de pos catsw	116	1
53927	584147927663	584147927663	2019-06-13 11:15:15.081857-04	2019-03-01 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
53928	584167969171	584167969171	2019-06-13 11:15:15.081857-04	2019-02-28 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
53929	141642738	141642738	2019-06-13 11:15:15.081857-04	2019-02-28 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
53930	584147884590	584147884590	2019-06-13 11:15:15.081857-04	2019-02-28 20:00:00-04	6600	1	1	operacion	abono pago movil bnc	116	1
53931	584147927663	584147927663	2019-06-13 11:15:15.081857-04	2019-02-28 20:00:00-04	15000	1	1	operacion	abono pago movil bnc	116	1
53932	301130916	301130916	2019-06-13 11:15:15.081857-04	2019-02-28 20:00:00-04	-1000	1	2	operacion	retiro de pos catsw	116	1
53933	0	0	2019-06-13 11:15:15.081857-04	2019-02-27 20:00:00-04	3.01999998	1	1	operacion	ints. mensual de su cuenta	116	1
53934	228235237	228235237	2019-06-13 11:15:15.081857-04	2019-02-27 20:00:00-04	-9900	1	2	operacion	retiro de pos catsw	116	1
53935	584147927663	584147927663	2019-06-13 11:15:15.081857-04	2019-02-27 20:00:00-04	13000	1	1	operacion	abono pago movil bnc	116	1
53936	120159084	120159084	2019-06-13 11:15:15.081857-04	2019-02-27 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
53937	584147927663	584147927663	2019-06-13 11:15:15.081857-04	2019-02-27 20:00:00-04	4000	1	1	operacion	abono pago movil bnc	116	1
53938	0	0	2019-06-13 11:15:15.081857-04	2019-01-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53939	0	0	2019-06-13 11:15:15.081857-04	2018-12-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53940	0	0	2019-06-13 11:15:15.081857-04	2018-11-29 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53941	0	0	2019-06-13 11:15:15.081857-04	2018-10-30 20:00:00-04	0.0599999987	1	1	operacion	ints. mensual de su cuenta	116	1
53942	584147927663	584147927663	2019-06-13 11:15:15.081857-04	2018-10-10 20:00:00-04	0	1	2	operacion	comisi?n pago movil	116	1
53943	584147927663	584147927663	2019-06-13 11:15:15.081857-04	2018-10-10 20:00:00-04	-10	1	2	operacion	cargo pago movil bnc	116	1
53944	314222023	314222023	2019-06-13 11:15:17.525961-04	2019-03-13 20:00:00-04	-7480	1	2	operacion	retiro de pos catsw	116	1
53945	314173824	314173824	2019-06-13 11:15:17.525961-04	2019-03-13 20:00:00-04	-2000	1	2	operacion	retiro de pos catsw	116	1
53946	584147927663	584147927663	2019-06-13 11:15:17.525961-04	2019-03-04 20:00:00-04	-27	1	2	operacion	comisi?n pago movil	116	1
53947	584147927663	584147927663	2019-06-13 11:15:17.525961-04	2019-03-04 20:00:00-04	-9000	1	2	operacion	cargo pago movil bnc	116	1
53948	304193915	304193915	2019-06-13 11:15:17.525961-04	2019-03-03 20:00:00-04	-8800	1	2	operacion	retiro de pos catsw	116	1
53949	302200325	302200325	2019-06-13 11:15:17.525961-04	2019-03-01 20:00:00-04	-11200	1	2	operacion	retiro de pos catsw	116	1
53950	302194314	302194314	2019-06-13 11:15:17.525961-04	2019-03-01 20:00:00-04	-900	1	2	operacion	retiro de pos catsw	116	1
53951	302165140	302165140	2019-06-13 11:15:17.525961-04	2019-03-01 20:00:00-04	-3400	1	2	operacion	retiro de pos catsw	116	1
53952	584147927663	584147927663	2019-06-13 11:15:17.525961-04	2019-03-01 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
53953	584167969171	584167969171	2019-06-13 11:15:17.525961-04	2019-02-28 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
53954	141642738	141642738	2019-06-13 11:15:17.525961-04	2019-02-28 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
53897	584147927663	963	2019-06-13 11:15:10.076789-04	2019-03-04 20:00:00-04	600	1	2	operacion	cargo pago movil bnc	116	1
53895	314173824	159	2019-06-13 11:15:10.076789-04	2019-03-13 20:00:00-04	90000	1	2	operacion	retiro de pos catsw	115	1
53955	584147884590	584147884590	2019-06-13 11:15:17.525961-04	2019-02-28 20:00:00-04	6600	1	1	operacion	abono pago movil bnc	116	1
53956	584147927663	584147927663	2019-06-13 11:15:17.525961-04	2019-02-28 20:00:00-04	15000	1	1	operacion	abono pago movil bnc	116	1
53957	301130916	301130916	2019-06-13 11:15:17.525961-04	2019-02-28 20:00:00-04	-1000	1	2	operacion	retiro de pos catsw	116	1
53958	0	0	2019-06-13 11:15:17.525961-04	2019-02-27 20:00:00-04	3.01999998	1	1	operacion	ints. mensual de su cuenta	116	1
53959	228235237	228235237	2019-06-13 11:15:17.525961-04	2019-02-27 20:00:00-04	-9900	1	2	operacion	retiro de pos catsw	116	1
53960	584147927663	584147927663	2019-06-13 11:15:17.525961-04	2019-02-27 20:00:00-04	13000	1	1	operacion	abono pago movil bnc	116	1
53961	120159084	120159084	2019-06-13 11:15:17.525961-04	2019-02-27 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
53962	584147927663	584147927663	2019-06-13 11:15:17.525961-04	2019-02-27 20:00:00-04	4000	1	1	operacion	abono pago movil bnc	116	1
53963	0	0	2019-06-13 11:15:17.525961-04	2019-01-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53964	0	0	2019-06-13 11:15:17.525961-04	2018-12-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53965	0	0	2019-06-13 11:15:17.525961-04	2018-11-29 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53966	0	0	2019-06-13 11:15:17.525961-04	2018-10-30 20:00:00-04	0.0599999987	1	1	operacion	ints. mensual de su cuenta	116	1
53967	584147927663	584147927663	2019-06-13 11:15:17.525961-04	2018-10-10 20:00:00-04	0	1	2	operacion	comisi?n pago movil	116	1
53968	584147927663	584147927663	2019-06-13 11:15:17.525961-04	2018-10-10 20:00:00-04	-10	1	2	operacion	cargo pago movil bnc	116	1
53969	314222023	314222023	2019-06-13 11:15:19.04129-04	2019-03-13 20:00:00-04	-7480	1	2	operacion	retiro de pos catsw	116	1
53970	314173824	314173824	2019-06-13 11:15:19.04129-04	2019-03-13 20:00:00-04	-2000	1	2	operacion	retiro de pos catsw	116	1
53971	584147927663	584147927663	2019-06-13 11:15:19.04129-04	2019-03-04 20:00:00-04	-27	1	2	operacion	comisi?n pago movil	116	1
53972	584147927663	584147927663	2019-06-13 11:15:19.04129-04	2019-03-04 20:00:00-04	-9000	1	2	operacion	cargo pago movil bnc	116	1
53973	304193915	304193915	2019-06-13 11:15:19.04129-04	2019-03-03 20:00:00-04	-8800	1	2	operacion	retiro de pos catsw	116	1
53974	302200325	302200325	2019-06-13 11:15:19.04129-04	2019-03-01 20:00:00-04	-11200	1	2	operacion	retiro de pos catsw	116	1
53975	302194314	302194314	2019-06-13 11:15:19.04129-04	2019-03-01 20:00:00-04	-900	1	2	operacion	retiro de pos catsw	116	1
53976	302165140	302165140	2019-06-13 11:15:19.04129-04	2019-03-01 20:00:00-04	-3400	1	2	operacion	retiro de pos catsw	116	1
53977	584147927663	584147927663	2019-06-13 11:15:19.04129-04	2019-03-01 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
53978	584167969171	584167969171	2019-06-13 11:15:19.04129-04	2019-02-28 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
53979	141642738	141642738	2019-06-13 11:15:19.04129-04	2019-02-28 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
53980	584147884590	584147884590	2019-06-13 11:15:19.04129-04	2019-02-28 20:00:00-04	6600	1	1	operacion	abono pago movil bnc	116	1
53981	584147927663	584147927663	2019-06-13 11:15:19.04129-04	2019-02-28 20:00:00-04	15000	1	1	operacion	abono pago movil bnc	116	1
53982	301130916	301130916	2019-06-13 11:15:19.04129-04	2019-02-28 20:00:00-04	-1000	1	2	operacion	retiro de pos catsw	116	1
53983	0	0	2019-06-13 11:15:19.04129-04	2019-02-27 20:00:00-04	3.01999998	1	1	operacion	ints. mensual de su cuenta	116	1
53984	228235237	228235237	2019-06-13 11:15:19.04129-04	2019-02-27 20:00:00-04	-9900	1	2	operacion	retiro de pos catsw	116	1
53985	584147927663	584147927663	2019-06-13 11:15:19.04129-04	2019-02-27 20:00:00-04	13000	1	1	operacion	abono pago movil bnc	116	1
53986	120159084	120159084	2019-06-13 11:15:19.04129-04	2019-02-27 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
53987	584147927663	584147927663	2019-06-13 11:15:19.04129-04	2019-02-27 20:00:00-04	4000	1	1	operacion	abono pago movil bnc	116	1
53988	0	0	2019-06-13 11:15:19.04129-04	2019-01-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53989	0	0	2019-06-13 11:15:19.04129-04	2018-12-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53990	0	0	2019-06-13 11:15:19.04129-04	2018-11-29 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
53991	0	0	2019-06-13 11:15:19.04129-04	2018-10-30 20:00:00-04	0.0599999987	1	1	operacion	ints. mensual de su cuenta	116	1
53992	584147927663	584147927663	2019-06-13 11:15:19.04129-04	2018-10-10 20:00:00-04	0	1	2	operacion	comisi?n pago movil	116	1
53993	584147927663	584147927663	2019-06-13 11:15:19.04129-04	2018-10-10 20:00:00-04	-10	1	2	operacion	cargo pago movil bnc	116	1
53994	314222023	314222023	2019-06-13 11:15:21.149551-04	2019-03-13 20:00:00-04	-7480	1	2	operacion	retiro de pos catsw	116	1
53995	314173824	314173824	2019-06-13 11:15:21.149551-04	2019-03-13 20:00:00-04	-2000	1	2	operacion	retiro de pos catsw	116	1
53996	584147927663	584147927663	2019-06-13 11:15:21.149551-04	2019-03-04 20:00:00-04	-27	1	2	operacion	comisi?n pago movil	116	1
53997	584147927663	584147927663	2019-06-13 11:15:21.149551-04	2019-03-04 20:00:00-04	-9000	1	2	operacion	cargo pago movil bnc	116	1
53998	304193915	304193915	2019-06-13 11:15:21.149551-04	2019-03-03 20:00:00-04	-8800	1	2	operacion	retiro de pos catsw	116	1
53999	302200325	302200325	2019-06-13 11:15:21.149551-04	2019-03-01 20:00:00-04	-11200	1	2	operacion	retiro de pos catsw	116	1
54000	302194314	302194314	2019-06-13 11:15:21.149551-04	2019-03-01 20:00:00-04	-900	1	2	operacion	retiro de pos catsw	116	1
54001	302165140	302165140	2019-06-13 11:15:21.149551-04	2019-03-01 20:00:00-04	-3400	1	2	operacion	retiro de pos catsw	116	1
54002	584147927663	584147927663	2019-06-13 11:15:21.149551-04	2019-03-01 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
54003	584167969171	584167969171	2019-06-13 11:15:21.149551-04	2019-02-28 20:00:00-04	10000	1	1	operacion	abono pago movil bnc	116	1
54004	141642738	141642738	2019-06-13 11:15:21.149551-04	2019-02-28 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
54005	584147884590	584147884590	2019-06-13 11:15:21.149551-04	2019-02-28 20:00:00-04	6600	1	1	operacion	abono pago movil bnc	116	1
54006	584147927663	584147927663	2019-06-13 11:15:21.149551-04	2019-02-28 20:00:00-04	15000	1	1	operacion	abono pago movil bnc	116	1
54007	301130916	301130916	2019-06-13 11:15:21.149551-04	2019-02-28 20:00:00-04	-1000	1	2	operacion	retiro de pos catsw	116	1
54008	0	0	2019-06-13 11:15:21.149551-04	2019-02-27 20:00:00-04	3.01999998	1	1	operacion	ints. mensual de su cuenta	116	1
54009	228235237	228235237	2019-06-13 11:15:21.149551-04	2019-02-27 20:00:00-04	-9900	1	2	operacion	retiro de pos catsw	116	1
54010	584147927663	584147927663	2019-06-13 11:15:21.149551-04	2019-02-27 20:00:00-04	13000	1	1	operacion	abono pago movil bnc	116	1
54011	120159084	120159084	2019-06-13 11:15:21.149551-04	2019-02-27 20:00:00-04	-2000	1	2	operacion	retiro tdd taquilla	116	1
54012	584147927663	584147927663	2019-06-13 11:15:21.149551-04	2019-02-27 20:00:00-04	4000	1	1	operacion	abono pago movil bnc	116	1
54013	0	0	2019-06-13 11:15:21.149551-04	2019-01-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
54014	0	0	2019-06-13 11:15:21.149551-04	2018-12-30 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
54015	0	0	2019-06-13 11:15:21.149551-04	2018-11-29 20:00:00-04	0.0299999993	1	1	operacion	ints. mensual de su cuenta	116	1
54016	0	0	2019-06-13 11:15:21.149551-04	2018-10-30 20:00:00-04	0.0599999987	1	1	operacion	ints. mensual de su cuenta	116	1
54017	584147927663	584147927663	2019-06-13 11:15:21.149551-04	2018-10-10 20:00:00-04	0	1	2	operacion	comisi?n pago movil	116	1
54018	584147927663	584147927663	2019-06-13 11:15:21.149551-04	2018-10-10 20:00:00-04	-10	1	2	operacion	cargo pago movil bnc	116	1
53894	314222023	314222023	2019-06-13 11:15:10.076789-04	2019-03-13 20:00:00-04	90000	1	2	operacion	retiro de pos catsw	116	1
53896	584147927663	123	2019-06-13 11:15:10.076789-04	2019-03-04 20:00:00-04	200000	1	2	operacion	comisi?n pago movil	116	1
53898	304193915	357	2019-06-13 11:15:10.076789-04	2019-03-03 20:00:00-04	600	1	2	operacion	retiro de pos catsw	115	1
54039	15142684316	15142684316	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	261000	1	1	operacion	rv. banesco pago movil	118	5
54040	15142684316	15142684316	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	783	1	1	operacion	rv. com. banesco pago movil	118	5
54041	15142689225	15142689225	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	23000	1	1	operacion	rv. banesco pago movil	118	5
54042	15142689225	15142689225	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	69	1	1	operacion	rv. com. banesco pago movil	118	5
54043	11221003981	11221003981	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-2000000	1	2	operacion	trf.ob 0105 v012506929 bernardo bossio 0689	118	5
54044	11221003981	11221003981	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-2000	1	2	operacion	comision trf otros bcos	118	5
54045	02952627091	02952627091	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-14.2200003	1	2	operacion	pago cantv	118	5
54046	15543530920	15543530920	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-100000	1	2	operacion	banesco pago movil	118	5
54047	15543530920	15543530920	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-300	1	2	operacion	banesco pago movil	118	5
54048	15443244681	15443244681	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-50000	1	2	operacion	banesco pago movil	118	5
54049	15443244681	15443244681	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-150	1	2	operacion	banesco pago movil	118	5
54050	15343083859	15343083859	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-500000	1	2	operacion	banesco pago movil	118	5
54051	15343083859	15343083859	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-1500	1	2	operacion	banesco pago movil	118	5
54052	15242788237	15242788237	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-200000	1	2	operacion	banesco pago movil	118	5
54053	15242788237	15242788237	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-600	1	2	operacion	banesco pago movil	118	5
54054	15242776229	15242776229	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-215000	1	2	operacion	banesco pago movil	118	5
54055	15242776229	15242776229	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-645	1	2	operacion	banesco pago movil	118	5
54056	02374607689	02374607689	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-120000	1	2	operacion	trf.mb 0134 v010201790 farias moreno jos 0689	118	5
54057	02375878555	02375878555	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-58000	1	2	operacion	trf.mb 0134 j410830158 distribuidora fel 0689	118	5
54058	02375962149	02375962149	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	7832892	1	1	operacion	trf.mb 0134 j400941300 d2 internacional  0689	118	5
54059	02377700532	02377700532	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-2540000	1	2	operacion	trf.mb 0134 j405122650 academia naja bel 0689	118	5
54060	02377704552	02377704552	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-1143000	1	2	operacion	trf.mb 0134 v017897845 faillace martinez 0689	118	5
54061	92844701929	92844701929	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-108000	1	2	operacion	trf.mb 0134 v018059198 colmenarez carruy 0689	118	5
54062	00000106496	00000106496	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-16000	1	2	operacion	compra pos cta/cte	118	5
54063	15269790011	15269790011	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-50700	1	2	operacion	compra pos cta/cte villa 2013 tu pizzeri	118	5
54064	15281430031	15281430031	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-28360	1	2	operacion	compra pos cta/cte prolicor pampatar	118	5
54065	15200660664	15200660664	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-1600	1	2	operacion	compra pos cta/cte	118	5
54066	27180020000	27180020000	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-39160	1	2	operacion	compra pos cta/cte	118	5
54067	15359400025	15359400025	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-3700	1	2	operacion	compra pos cta/cte charlies cream	118	5
54068	15359400042	15359400042	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-65450	1	2	operacion	compra pos cta/cte charlies cream	118	5
54069	15314856702	15314856702	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-4000	1	2	operacion	compra pos cta/cte	118	5
54070	15317176183	15317176183	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-4000	1	2	operacion	compra pos cta/cte	118	5
54071	00000000539	00000000539	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-80010	1	2	operacion	compra pos cta/cte	118	5
54072	00000016354	00000016354	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-55339	1	2	operacion	compra pos cta/cte	118	5
54073	15371400025	15371400025	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-21840	1	2	operacion	compra pos cta/cte sigo bodegon (parq.co	118	5
54074	15371840039	15371840039	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-26138.6699	1	2	operacion	compra pos cta/cte sigo minimarket	118	5
54075	00000000552	00000000552	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-5950	1	2	operacion	compra pos cta/cte	118	5
54076	15412270955	15412270955	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-17500	1	2	operacion	compra pos cta/cte	118	5
54077	40001368105	40001368105	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-328600	1	2	operacion	compra pos cta/cte	118	5
54078	40001046456	40001046456	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-16200	1	2	operacion	compra pos cta/cte	118	5
54079	15460010057	15460010057	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-71850	1	2	operacion	compra pos cta/cte total wine (punta de	118	5
54080	15512001563	15512001563	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-140000	1	2	operacion	compra pos cta/cte	118	5
54081	15512454512	15512454512	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-19000	1	2	operacion	compra pos cta/cte	118	5
54082	15559400067	15559400067	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-39050	1	2	operacion	compra pos cta/cte charlies cream	118	5
54083	15511240010	15511240010	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-16119.2695	1	2	operacion	compra pos cta/cte digitel porlamar	118	5
54084	15519224809	15519224809	2019-07-22 10:16:05.910015-04	2019-06-03 20:00:00-04	-30000	1	2	operacion	compra pos cta/cte	118	5
54085	15242788237	15242788237	2019-07-22 10:16:05.910015-04	2019-06-04 20:00:00-04	200000	1	1	operacion	rv. banesco pago movil	118	5
54086	15242788237	15242788237	2019-07-22 10:16:05.910015-04	2019-06-04 20:00:00-04	600	1	1	operacion	rv. com. banesco pago movil	118	5
54087	15503444817	15503444817	2019-07-22 10:16:05.910015-04	2019-06-04 20:00:00-04	-136840	1	2	operacion	compra pos cta/cte	118	5
54088	15605595632	15605595632	2019-07-22 10:16:05.910015-04	2019-06-04 20:00:00-04	-295000	1	2	operacion	compra pos cta/cte	118	5
54089	15606144943	15606144943	2019-07-22 10:16:05.910015-04	2019-06-04 20:00:00-04	-145000	1	2	operacion	compra pos cta/cte	118	5
54090	15606144959	15606144959	2019-07-22 10:16:05.910015-04	2019-06-04 20:00:00-04	-180000	1	2	operacion	compra pos cta/cte	118	5
54091	15606949907	15606949907	2019-07-22 10:16:05.910015-04	2019-06-04 20:00:00-04	-240000	1	2	operacion	compra pos cta/cte	118	5
54092	15820032050	15820032050	2019-07-22 10:16:05.910015-04	2019-06-06 20:00:00-04	-4000	1	2	operacion	compra pos cta/cte	118	5
54093	16144963565	16144963565	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-140000	1	2	operacion	banesco pago movil	118	5
54094	16144963565	16144963565	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-420	1	2	operacion	banesco pago movil	118	5
54095	16144943767	16144943767	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-60000	1	2	operacion	banesco pago movil	118	5
54096	16144943767	16144943767	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-180	1	2	operacion	banesco pago movil	118	5
54097	16144888978	16144888978	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-10000	1	2	operacion	banesco pago movil	118	5
54098	16144888978	16144888978	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-30	1	2	operacion	banesco pago movil	118	5
54099	16044725553	16044725553	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-4000	1	2	operacion	banesco pago movil	118	5
54100	02389463431	02389463431	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	200000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54101	02387997111	02387997111	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-10000	1	2	operacion	trf.mb 0134 j300188779 pan de paris, c.a 0689	118	5
54102	15917781444	15917781444	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-2000	1	2	operacion	compra pos cta/cte	118	5
54103	15960600015	15960600015	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-46400	1	2	operacion	compra pos cta/cte farmacia milagros	118	5
54104	00000005422	00000005422	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-8000	1	2	operacion	compra pos cta/cte	118	5
54105	00000001319	00000001319	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-46900	1	2	operacion	compra pos cta/cte	118	5
54106	16014344261	16014344261	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-10000	1	2	operacion	compra pos cta/cte	118	5
54107	00000180041	00000180041	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-18720	1	2	operacion	compra pos cta/cte	118	5
54108	16022010687	16022010687	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-12000	1	2	operacion	compra pos cta/cte	118	5
54109	16022394631	16022394631	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-7800	1	2	operacion	compra pos cta/cte	118	5
54110	16157280026	16157280026	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-3500	1	2	operacion	compra pos cta/cte pan de paris	118	5
54111	16114003788	16114003788	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-6000	1	2	operacion	compra pos cta/cte	118	5
54112	16120003942	16120003942	2019-07-22 10:16:05.910015-04	2019-06-09 20:00:00-04	-8500	1	2	operacion	compra pos cta/cte	118	5
54113	84705053098	84705053098	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	20000	1	1	operacion	banesco pago movil	118	5
54114	84705267178	84705267178	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	150000	1	1	operacion	banesco pago movil	118	5
54115	16345494161	16345494161	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	-200000	1	2	operacion	banesco pago movil	118	5
54116	16345494161	16345494161	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	-600	1	2	operacion	banesco pago movil	118	5
54117	16345417024	16345417024	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	-2000	1	2	operacion	banesco pago movil	118	5
54118	16345417024	16345417024	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	-6	1	2	operacion	banesco pago movil	118	5
54176	84722532250	84722532250	2019-07-22 10:16:05.910015-04	2019-06-27 20:00:00-04	70000	1	1	operacion	banesco pago movil	118	5
54119	02393664926	02393664926	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	206600	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54120	65517597929	65517597929	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	-64000	1	2	operacion	trf.mb 0134 v011437061 castillo marcos j 0689	118	5
54121	38427911929	38427911929	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	-40000	1	2	operacion	trf.mb 0134 v015565827 diaz duarte maria 0689	118	5
54122	50510407929	50510407929	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	-32000	1	2	operacion	trf.mb 0134 v011437061 castillo marcos j 0689	118	5
54123	16312026253	16312026253	2019-07-22 10:16:05.910015-04	2019-06-11 20:00:00-04	-17500	1	2	operacion	compra pos cta/cte	118	5
54124	16445905134	16445905134	2019-07-22 10:16:05.910015-04	2019-06-12 20:00:00-04	-250000	1	2	operacion	banesco pago movil	118	5
54125	16445905134	16445905134	2019-07-22 10:16:05.910015-04	2019-06-12 20:00:00-04	-750	1	2	operacion	banesco pago movil	118	5
54126	02396210322	02396210322	2019-07-22 10:16:05.910015-04	2019-06-12 20:00:00-04	-340000	1	2	operacion	trf.mb 0134 v004371082 alejos salmeron c 0689	118	5
54127	02396222373	02396222373	2019-07-22 10:16:05.910015-04	2019-06-12 20:00:00-04	-260000	1	2	operacion	trf.mb 0134 v010512358 gonzalez rivero j 0689	118	5
54128	02396679730	02396679730	2019-07-22 10:16:05.910015-04	2019-06-12 20:00:00-04	-373269.312	1	2	operacion	trf.mb 0134 j303624731 conjunto parque r 0689	118	5
54129	02395970703	02395970703	2019-07-22 10:16:05.910015-04	2019-06-12 20:00:00-04	2025255	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54130	00000001984	00000001984	2019-07-22 10:16:05.910015-04	2019-06-12 20:00:00-04	-7330	1	2	operacion	compra pos cta/cte	118	5
54131	11254630571	11254630571	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-30000	1	2	operacion	trf.ob 0114 v008382149 octavio velasquez 0689	118	5
54132	11254630571	11254630571	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-30	1	2	operacion	comision trf otros bcos	118	5
54133	11254630571	11254630571	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	30000	1	1	operacion	trf.ob 0114 v008382149 octavio velasquez 0689	118	5
54134	84705766125	84705766125	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	400000	1	1	operacion	banesco pago movil	118	5
54135	16546128257	16546128257	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-100000	1	2	operacion	banesco pago movil	118	5
54136	16546128257	16546128257	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-300	1	2	operacion	banesco pago movil	118	5
54137	02398879593	02398879593	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	35000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54138	71022720929	71022720929	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-380000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54139	02398289970	02398289970	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-303750	1	2	operacion	trf.mb 0134 v017408602 brito sanchez eri 0689	118	5
54140	02398358354	02398358354	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-100000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54141	02398480556	02398480556	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-240000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54142	02397327329	02397327329	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-23500	1	2	operacion	trf.mb 0134 j300188779 pan de paris, c.a 0689	118	5
54143	16523900001	16523900001	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-4000	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	118	5
54144	16504709376	16504709376	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-27720	1	2	operacion	compra pos cta/cte	118	5
54145	16589280003	16589280003	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-6000	1	2	operacion	compra pos cta/cte dn glass	118	5
54146	16514673617	16514673617	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-7260	1	2	operacion	compra pos cta/cte	118	5
54147	16501896157	16501896157	2019-07-22 10:16:05.910015-04	2019-06-13 20:00:00-04	-52650	1	2	operacion	compra pos cta/cte	118	5
54148	84703534040	84703534040	2019-07-22 10:16:05.910015-04	2019-06-20 20:00:00-04	740000	1	1	operacion	banesco pago movil	118	5
54149	02410504534	02410504534	2019-07-22 10:16:05.910015-04	2019-06-20 20:00:00-04	-640000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54150	17649081612	17649081612	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-8000	1	2	operacion	banesco pago movil	118	5
54151	17548835450	17548835450	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-60000	1	2	operacion	banesco pago movil	118	5
54152	17548835450	17548835450	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-180	1	2	operacion	banesco pago movil	118	5
54153	17548840281	17548840281	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-60000	1	2	operacion	banesco pago movil	118	5
54154	17548840281	17548840281	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-180	1	2	operacion	banesco pago movil	118	5
54155	02414079201	02414079201	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	100000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54156	17318880050	17318880050	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-8250	1	2	operacion	compra pos cta/cte bakhos full print	118	5
54157	17415771529	17415771529	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-5000	1	2	operacion	compra pos cta/cte	118	5
54158	17422205128	17422205128	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-7800	1	2	operacion	compra pos cta/cte	118	5
54159	17516007533	17516007533	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-7800	1	2	operacion	compra pos cta/cte	118	5
54160	17519286749	17519286749	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-7260	1	2	operacion	compra pos cta/cte	118	5
54161	17519420597	17519420597	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-10000	1	2	operacion	compra pos cta/cte	118	5
54162	17612007600	17612007600	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-4500	1	2	operacion	compra pos cta/cte	118	5
54163	17612413670	17612413670	2019-07-22 10:16:05.910015-04	2019-06-24 20:00:00-04	-20000	1	2	operacion	compra pos cta/cte	118	5
54164	00000065085	00000065085	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	98000	1	1	operacion	trf.ob 0115 v010200257 grimaldi de bossi 0689	118	5
54165	17749542836	17749542836	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-70000	1	2	operacion	banesco pago movil	118	5
54166	17749542836	17749542836	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-210	1	2	operacion	banesco pago movil	118	5
54167	02416663982	02416663982	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	150000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54168	02417107454	02417107454	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-100000	1	2	operacion	trf.mb 0134 v006506186 ramos noriega jos 0689	118	5
54169	17712081723	17712081723	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-19200	1	2	operacion	compra pos cta/cte	118	5
54170	17757280027	17757280027	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-3500	1	2	operacion	compra pos cta/cte pan de paris	118	5
54171	17748890072	17748890072	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-30000	1	2	operacion	compra pos cta/cte soluciones catering	118	5
54172	17748890075	17748890075	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-8000	1	2	operacion	compra pos cta/cte soluciones catering	118	5
54173	17748890090	17748890090	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-3000	1	2	operacion	compra pos cta/cte soluciones catering	118	5
54174	17700030151	17700030151	2019-07-22 10:16:05.910015-04	2019-06-25 20:00:00-04	-21550	1	2	operacion	compra pos cta/cte farmacia la restinga	118	5
54175	84723416620	84723416620	2019-07-22 10:16:05.910015-04	2019-06-27 20:00:00-04	350000	1	1	operacion	banesco pago movil	118	5
54177	02422439188	02422439188	2019-07-22 10:16:05.910015-04	2019-06-27 20:00:00-04	-350000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54178	02422442636	02422442636	2019-07-22 10:16:05.910015-04	2019-06-27 20:00:00-04	-62980	1	2	operacion	trf.mb 0134 v018059198 colmenarez carruy 0689	118	5
54179	00000000000	00000000000	2019-07-22 10:16:05.910015-04	2019-06-27 20:00:00-04	-60	1	2	operacion	com.serv.mtto cta	118	5
54180	00000000000	00000000000	2019-07-22 10:16:05.910015-04	2019-06-27 20:00:00-04	-120	1	2	operacion	emision de estado de cuenta	118	5
54181	00000000000	00000000000	2019-07-22 10:16:05.910015-04	2019-06-27 20:00:00-04	1.77999997	1	1	operacion	intereses	118	5
54182	19437022929	19437022929	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	-435000	1	2	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54183	02423459121	02423459121	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	35000	1	1	operacion	trf.mb 0134 v011931237 quevedo martinez  0689	118	5
54184	02423469848	02423469848	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	-35000	1	2	operacion	trf.mb 0134 j299745332 servivet c.a. 0689	118	5
54185	02426096575	02426096575	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	10000000	1	1	operacion	trf.mb 0134 j400941300 d2 internacional  0689	118	5
54186	02426281116	02426281116	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	-342000	1	2	operacion	trf.mb 0134 v017408602 brito sanchez eri 0689	118	5
54187	18223900004	18223900004	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	-4570	1	2	operacion	compra pos cta/cte el bodeguero, c.a.	118	5
54188	18248890031	18248890031	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	-20000	1	2	operacion	compra pos cta/cte soluciones catering	118	5
54189	18218009208	18218009208	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	-4500	1	2	operacion	compra pos cta/cte	118	5
54190	40001461122	40001461122	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	-448000	1	2	operacion	compra pos cta/cte	118	5
54191	00000204807	00000204807	2019-07-22 10:16:05.910015-04	2019-06-30 20:00:00-04	-62860	1	2	operacion	compra pos cta/cte	118	5
\.


--
-- Data for Name: movimientos_info; Type: TABLE DATA; Schema: bancos; Owner: geekhack
--

COPY bancos.movimientos_info (id, categoria, subcategoria, titular, nota, estatus, activo, fecha_creacion) FROM stdin;
53894	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53895	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53896	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53897	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53898	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53899	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53900	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53901	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53902	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53903	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53904	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53905	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53906	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53907	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53908	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53909	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53910	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53911	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53912	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53913	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53914	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53915	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53916	1	19	\N		1	t	2019-06-13 11:15:10.123768-04
53917	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53918	2	22	\N		1	t	2019-06-13 11:15:10.123768-04
53919	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53920	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53921	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53922	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53923	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53924	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53925	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53926	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53927	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53928	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53929	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53930	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53931	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53932	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53933	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53934	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53935	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53936	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53937	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53938	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53939	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53940	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53941	1	19	\N		1	t	2019-06-13 11:15:15.119687-04
53942	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53943	2	22	\N		1	t	2019-06-13 11:15:15.119687-04
53944	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53945	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53946	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53947	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53948	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53949	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53950	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53951	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53952	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53953	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53954	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53955	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53956	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53957	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53958	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53959	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53960	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53961	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53962	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53963	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53964	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53965	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53966	1	19	\N		1	t	2019-06-13 11:15:17.552577-04
53967	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53968	2	22	\N		1	t	2019-06-13 11:15:17.552577-04
53969	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53970	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53971	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53972	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53973	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53974	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53975	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53976	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53977	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53978	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53979	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53980	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53981	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53982	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53983	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53984	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53985	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53986	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53987	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53988	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53989	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53990	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53991	1	19	\N		1	t	2019-06-13 11:15:19.064636-04
53992	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53993	2	22	\N		1	t	2019-06-13 11:15:19.064636-04
53994	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
53995	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
53996	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
53997	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
53998	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
53999	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54000	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54001	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54002	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54003	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54004	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54005	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54006	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54007	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54008	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54009	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54010	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54011	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54012	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54013	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54014	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54015	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54016	1	19	\N		1	t	2019-06-13 11:15:21.186129-04
54017	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54018	2	22	\N		1	t	2019-06-13 11:15:21.186129-04
54019	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54020	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54021	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54022	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54023	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54024	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54025	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54026	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54027	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54028	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54029	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54030	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54031	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54032	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54033	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54034	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54035	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54036	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54037	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54038	2	22	\N		1	t	2019-06-13 11:17:36.433834-04
54039	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54040	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54041	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54042	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54043	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54044	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54045	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54046	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54047	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54048	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54049	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54050	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54051	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54052	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54053	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54054	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54055	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54056	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54057	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54058	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54059	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54060	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54061	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54062	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54063	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54064	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54065	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54066	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54067	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54068	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54069	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54070	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54071	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54072	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54073	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54074	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54075	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54076	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54077	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54078	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54079	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54080	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54081	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54082	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54083	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54084	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54085	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54086	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54087	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54088	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54089	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54090	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54091	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54092	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54093	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54094	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54095	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54096	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54097	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54098	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54099	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54100	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54101	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54102	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54103	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54104	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54105	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54106	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54107	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54108	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54109	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54110	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54111	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54112	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54113	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54114	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54115	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54116	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54117	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54118	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54119	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54120	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54121	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54122	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54123	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54124	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54125	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54126	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54127	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54128	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54129	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54130	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54131	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54132	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54133	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54134	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54135	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54136	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54137	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54138	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54139	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54140	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54141	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54142	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54143	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54144	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54145	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54146	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54147	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54148	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54149	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54150	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54151	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54152	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54153	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54154	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54155	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54156	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54157	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54158	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54159	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54160	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54161	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54162	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54163	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54164	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54165	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54166	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54167	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54168	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54169	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54170	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54171	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54172	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54173	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54174	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54175	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54176	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54177	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54178	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54179	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54180	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54181	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54182	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54183	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54184	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54185	1	19	\N		1	t	2019-07-22 10:16:06.119134-04
54186	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54187	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54188	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54189	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54190	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
54191	2	22	\N		1	t	2019-07-22 10:16:06.119134-04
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
6	AM	AM	AM	AM	1	t	am123	am@wek.io	\N	134	1	\N	2019-04-25 12:08:23.26733-04
9	testi	testi	testi	testi	1	t	testi123			1	1		2019-06-10 13:18:57.392569-04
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

SELECT pg_catalog.setval('bancos.cuentas_id_seq', 118, true);


--
-- Name: movimientos_id_seq; Type: SEQUENCE SET; Schema: bancos; Owner: geekhack
--

SELECT pg_catalog.setval('bancos.movimientos_id_seq', 54191, true);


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

