--
-- PostgreSQL database dump
--

-- Dumped from database version 10.9 (Ubuntu 10.9-0ubuntu0.18.04.1)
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
-- Name: administracion; Type: SCHEMA; Schema: -; Owner: geekhack
--

CREATE SCHEMA administracion;


ALTER SCHEMA administracion OWNER TO geekhack;

--
-- Name: seguridad; Type: SCHEMA; Schema: -; Owner: geekhack
--

CREATE SCHEMA seguridad;


ALTER SCHEMA seguridad OWNER TO geekhack;

--
-- Name: dblink; Type: EXTENSION; Schema: -; Owner: 
--

CREATE EXTENSION IF NOT EXISTS dblink WITH SCHEMA public;


--
-- Name: EXTENSION dblink; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION dblink IS 'connect to other PostgreSQL databases from within a database';


--
-- Name: sp_actualizaremailpsw(integer, integer, text); Type: FUNCTION; Schema: seguridad; Owner: geekhack
--

CREATE FUNCTION seguridad.sp_actualizaremailpsw(cod integer, iduser integer, psw text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
	case cod
		when 0 then
			update seguridad.usuario set
				clave = encode(convert_to(psw, 'utf-8'), 'base64'),
				cambio_pass = false
			where id=idUser;
			return 1;
		when 1 then
			update seguridad.usuario set
				clave = encode(convert_to(psw, 'utf-8'), 'base64'),
				cambio_pass = true
			where id=idUser;
			return 1;
		else
			return 0;
	end case;
END;

$$;


ALTER FUNCTION seguridad.sp_actualizaremailpsw(cod integer, iduser integer, psw text) OWNER TO geekhack;

--
-- Name: sp_registrarusuario(text[]); Type: FUNCTION; Schema: seguridad; Owner: geekhack
--

CREATE FUNCTION seguridad.sp_registrarusuario(arreglo text[]) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
	valor integer;
	cadena text;
	
BEGIN
	
	select count (*) into valor from seguridad.usuario where usuario = arreglo[1];
	if valor > 0 then
		return -3;
	else
		cadena:= encode(convert_to(arreglo[6], 'utf-8'), 'base64');
		insert into seguridad.usuario (empresa,role,usuario,clave,nombre,apellido,email,sexo)
		values(arreglo[7]::Integer,arreglo[5]::Integer,arreglo[1],cadena,lower(arreglo[2]), lower(arreglo[3]), lower(arreglo[4]),'');
		return 1;
	end if;

END;

$$;


ALTER FUNCTION seguridad.sp_registrarusuario(arreglo text[]) OWNER TO geekhack;

SET default_tablespace = '';

SET default_with_oids = false;

--
-- Name: facturas; Type: TABLE; Schema: administracion; Owner: geekhack
--

CREATE TABLE administracion.facturas (
    id integer NOT NULL,
    numero bigint NOT NULL,
    email character varying(30) NOT NULL,
    empresa integer NOT NULL,
    nombre_cliente character varying(30) NOT NULL,
    descripcion character varying(30) NOT NULL,
    monto double precision NOT NULL,
    fecha date NOT NULL,
    fecha_creacion timestamp without time zone DEFAULT now(),
    estatus boolean DEFAULT false NOT NULL,
    estatus_fact integer DEFAULT 1 NOT NULL
);


ALTER TABLE administracion.facturas OWNER TO geekhack;

--
-- Name: facturas_id_seq; Type: SEQUENCE; Schema: administracion; Owner: geekhack
--

CREATE SEQUENCE administracion.facturas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE administracion.facturas_id_seq OWNER TO geekhack;

--
-- Name: facturas_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: geekhack
--

ALTER SEQUENCE administracion.facturas_id_seq OWNED BY administracion.facturas.id;


--
-- Name: reporte_pagos; Type: TABLE; Schema: administracion; Owner: geekhack
--

CREATE TABLE administracion.reporte_pagos (
    id integer NOT NULL,
    nombre text NOT NULL,
    doc text NOT NULL,
    email text NOT NULL,
    empresa text NOT NULL,
    numero_operacion text NOT NULL,
    fecha_pago text NOT NULL,
    tipo_operacion text NOT NULL,
    idusuario integer NOT NULL,
    idcuenta integer NOT NULL,
    estatus boolean DEFAULT false NOT NULL,
    estatus_rep integer DEFAULT 1 NOT NULL,
    fecha_creacion date DEFAULT now() NOT NULL,
    movimiento integer
);


ALTER TABLE administracion.reporte_pagos OWNER TO geekhack;

--
-- Name: reporte_pago_externo_id_seq; Type: SEQUENCE; Schema: administracion; Owner: geekhack
--

CREATE SEQUENCE administracion.reporte_pago_externo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE administracion.reporte_pago_externo_id_seq OWNER TO geekhack;

--
-- Name: reporte_pago_externo_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: geekhack
--

ALTER SEQUENCE administracion.reporte_pago_externo_id_seq OWNED BY administracion.reporte_pagos.id;


--
-- Name: reporte_pago_factura; Type: TABLE; Schema: administracion; Owner: geekhack
--

CREATE TABLE administracion.reporte_pago_factura (
    id integer NOT NULL,
    idpago integer NOT NULL,
    numero_factura text NOT NULL,
    descripcion text,
    monto double precision
);


ALTER TABLE administracion.reporte_pago_factura OWNER TO geekhack;

--
-- Name: reporte_pago_factura_id_seq; Type: SEQUENCE; Schema: administracion; Owner: geekhack
--

CREATE SEQUENCE administracion.reporte_pago_factura_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE administracion.reporte_pago_factura_id_seq OWNER TO geekhack;

--
-- Name: reporte_pago_factura_id_seq; Type: SEQUENCE OWNED BY; Schema: administracion; Owner: geekhack
--

ALTER SEQUENCE administracion.reporte_pago_factura_id_seq OWNED BY administracion.reporte_pago_factura.id;


--
-- Name: estatus_facturas; Type: TABLE; Schema: seguridad; Owner: geekhack
--

CREATE TABLE seguridad.estatus_facturas (
    id integer NOT NULL,
    nombre character varying(30),
    estatus boolean DEFAULT true NOT NULL
);


ALTER TABLE seguridad.estatus_facturas OWNER TO geekhack;

--
-- Name: estatus_facturas_id_seq; Type: SEQUENCE; Schema: seguridad; Owner: geekhack
--

CREATE SEQUENCE seguridad.estatus_facturas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.estatus_facturas_id_seq OWNER TO geekhack;

--
-- Name: estatus_facturas_id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: geekhack
--

ALTER SEQUENCE seguridad.estatus_facturas_id_seq OWNED BY seguridad.estatus_facturas.id;


--
-- Name: estatus_reporte_pago; Type: TABLE; Schema: seguridad; Owner: geekhack
--

CREATE TABLE seguridad.estatus_reporte_pago (
    id integer NOT NULL,
    nombre character varying(30),
    estatus boolean DEFAULT true NOT NULL
);


ALTER TABLE seguridad.estatus_reporte_pago OWNER TO geekhack;

--
-- Name: estatus_reporte_pago_id_seq; Type: SEQUENCE; Schema: seguridad; Owner: geekhack
--

CREATE SEQUENCE seguridad.estatus_reporte_pago_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.estatus_reporte_pago_id_seq OWNER TO geekhack;

--
-- Name: estatus_reporte_pago_id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: geekhack
--

ALTER SEQUENCE seguridad.estatus_reporte_pago_id_seq OWNED BY seguridad.estatus_reporte_pago.id;


--
-- Name: redes; Type: TABLE; Schema: seguridad; Owner: geekhack
--

CREATE TABLE seguridad.redes (
    _id integer NOT NULL,
    facebook text,
    linkedin text,
    idusuario integer NOT NULL
);


ALTER TABLE seguridad.redes OWNER TO geekhack;

--
-- Name: roles; Type: TABLE; Schema: seguridad; Owner: geekhack
--

CREATE TABLE seguridad.roles (
    id integer NOT NULL,
    nombre character varying(15) NOT NULL
);


ALTER TABLE seguridad.roles OWNER TO geekhack;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: seguridad; Owner: geekhack
--

CREATE SEQUENCE seguridad.roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.roles_id_seq OWNER TO geekhack;

--
-- Name: roles_id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: geekhack
--

ALTER SEQUENCE seguridad.roles_id_seq OWNED BY seguridad.roles.id;


--
-- Name: usuario; Type: TABLE; Schema: seguridad; Owner: geekhack
--

CREATE TABLE seguridad.usuario (
    id integer NOT NULL,
    empresa integer NOT NULL,
    role integer NOT NULL,
    usuario character varying(20) NOT NULL,
    clave character varying(20) NOT NULL,
    nombre character varying(30) NOT NULL,
    apellido character varying(30) NOT NULL,
    email character varying(30),
    sexo character(1) NOT NULL,
    fecha_nacimiento date,
    fecha_creacion timestamp without time zone DEFAULT now(),
    estatus boolean DEFAULT true NOT NULL,
    cambio_pass boolean DEFAULT false NOT NULL
);


ALTER TABLE seguridad.usuario OWNER TO geekhack;

--
-- Name: usuario_id_seq; Type: SEQUENCE; Schema: seguridad; Owner: geekhack
--

CREATE SEQUENCE seguridad.usuario_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.usuario_id_seq OWNER TO geekhack;

--
-- Name: usuario_id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: geekhack
--

ALTER SEQUENCE seguridad.usuario_id_seq OWNED BY seguridad.usuario.id;


--
-- Name: usuario_invitado; Type: TABLE; Schema: seguridad; Owner: geekhack
--

CREATE TABLE seguridad.usuario_invitado (
    id integer NOT NULL,
    codigo character varying(50) NOT NULL,
    email character varying(30) NOT NULL,
    empresa integer NOT NULL,
    rol integer NOT NULL,
    fecha_creacion timestamp without time zone DEFAULT now(),
    estatus boolean DEFAULT true NOT NULL
);


ALTER TABLE seguridad.usuario_invitado OWNER TO geekhack;

--
-- Name: usuario_invitado_id_seq; Type: SEQUENCE; Schema: seguridad; Owner: geekhack
--

CREATE SEQUENCE seguridad.usuario_invitado_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE seguridad.usuario_invitado_id_seq OWNER TO geekhack;

--
-- Name: usuario_invitado_id_seq; Type: SEQUENCE OWNED BY; Schema: seguridad; Owner: geekhack
--

ALTER SEQUENCE seguridad.usuario_invitado_id_seq OWNED BY seguridad.usuario_invitado.id;


--
-- Name: facturas id; Type: DEFAULT; Schema: administracion; Owner: geekhack
--

ALTER TABLE ONLY administracion.facturas ALTER COLUMN id SET DEFAULT nextval('administracion.facturas_id_seq'::regclass);


--
-- Name: reporte_pago_factura id; Type: DEFAULT; Schema: administracion; Owner: geekhack
--

ALTER TABLE ONLY administracion.reporte_pago_factura ALTER COLUMN id SET DEFAULT nextval('administracion.reporte_pago_factura_id_seq'::regclass);


--
-- Name: reporte_pagos id; Type: DEFAULT; Schema: administracion; Owner: geekhack
--

ALTER TABLE ONLY administracion.reporte_pagos ALTER COLUMN id SET DEFAULT nextval('administracion.reporte_pago_externo_id_seq'::regclass);


--
-- Name: estatus_facturas id; Type: DEFAULT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.estatus_facturas ALTER COLUMN id SET DEFAULT nextval('seguridad.estatus_facturas_id_seq'::regclass);


--
-- Name: estatus_reporte_pago id; Type: DEFAULT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.estatus_reporte_pago ALTER COLUMN id SET DEFAULT nextval('seguridad.estatus_reporte_pago_id_seq'::regclass);


--
-- Name: roles id; Type: DEFAULT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.roles ALTER COLUMN id SET DEFAULT nextval('seguridad.roles_id_seq'::regclass);


--
-- Name: usuario id; Type: DEFAULT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.usuario ALTER COLUMN id SET DEFAULT nextval('seguridad.usuario_id_seq'::regclass);


--
-- Name: usuario_invitado id; Type: DEFAULT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.usuario_invitado ALTER COLUMN id SET DEFAULT nextval('seguridad.usuario_invitado_id_seq'::regclass);


--
-- Data for Name: facturas; Type: TABLE DATA; Schema: administracion; Owner: geekhack
--

COPY administracion.facturas (id, numero, email, empresa, nombre_cliente, descripcion, monto, fecha, fecha_creacion, estatus, estatus_fact) FROM stdin;
133	9999913	jesus-indriago@hotmail.com	1	jesus marcos	PAGO SERVICIOS	90000	2019-07-18	2019-07-18 17:50:25.091588	f	2
137	23333	jesus-indriago@hotmail.com	1	Jesus Indriago	hola	200	2019-07-18	2019-07-18 19:23:22.510648	f	1
139	900002	bb@geekhack.net.ve	5	Bernardo Bossio	prueba de facturas	50000	2019-07-22	2019-07-22 14:33:42.055889	f	2
132	2123213	jesus-indriago@hotmail.com	1	jesus marcos	PAGO SERVICIOS	200000	2019-07-18	2019-07-18 17:50:15.523206	f	2
134	233	jesus-indriago@hormail.com	1	Jesus Indriago	hola	200	2019-07-18	2019-07-18 19:18:54.879878	f	1
136	2333	jesus-indriago@hotmail.com	1	Jesus Indriago	hola	200	2019-07-18	2019-07-18 19:21:06.97298	f	1
138	900001	bb@geekhack.net.ve	5	Bernardo Bossio	prueba de bbg	10000	2019-07-18	2019-07-19 21:13:43.299075	f	2
140	900003	bb@geekhack.net.ve	5	Bernardo Bossio	prueba factura 3	10000	2019-06-10	2019-07-22 15:55:43.342378	f	2
\.


--
-- Data for Name: reporte_pago_factura; Type: TABLE DATA; Schema: administracion; Owner: geekhack
--

COPY administracion.reporte_pago_factura (id, idpago, numero_factura, descripcion, monto) FROM stdin;
27	46	9999913		90000
28	47	2123213		200000
29	48	144	agua	600
30	49	456	agua	200
31	49	654	cafe	400
32	50	123	hola	900
33	51	43534	fgdfgd	300
34	52	43534	fgdfgd	300
35	53	43534	fgdfgd	300
36	54	43534	fgdfgd	300
37	55	43534	fgdfgd	300
38	56	555	zsd	300
39	57	999	asda	200
40	58	7888	aqui	200
41	59	999	adas	300
42	60	969	asdas	300
43	61	969888	sadasd	132132
44	62			400
45	63	900002		50000
46	63	900001		10000
47	63	900003		10000
\.


--
-- Data for Name: reporte_pagos; Type: TABLE DATA; Schema: administracion; Owner: geekhack
--

COPY administracion.reporte_pagos (id, nombre, doc, email, empresa, numero_operacion, fecha_pago, tipo_operacion, idusuario, idcuenta, estatus, estatus_rep, fecha_creacion, movimiento) FROM stdin;
62	jjj	17408602	jesus-indriago@hotmail.com		1563222	2019-07-19	mismo banco	23	115	f	1	2019-07-19	\N
46	jjj	17408602	jesus-indriago@hotmail.com	1	159	2019-07-18	53895	23	115	f	2	2019-07-18	53895
47	jjj	17408602	jesus-indriago@hotmail.com	1	123	2019-07-18	53896	23	116	f	2	2019-07-18	53896
48	Erick	17408600	eb@geekhack.net.ve	1	963	2019-07-18	53897	1	116	f	2	2019-07-18	53897
49	erick	17408602	eb@geekhack.net.ve	1	357	2019-07-18	53898	1	115	f	2	2019-07-18	53898
63	bernardo	12506929	bb@geekhack.net.ve	5	84722532250	2019-06-28	mismo banco	21	118	f	1	2019-07-22	\N
\.


--
-- Data for Name: estatus_facturas; Type: TABLE DATA; Schema: seguridad; Owner: geekhack
--

COPY seguridad.estatus_facturas (id, nombre, estatus) FROM stdin;
1	Pendiente Por pago	t
3	Pagada	t
2	Pendiente Aprobacion de  Pago	t
\.


--
-- Data for Name: estatus_reporte_pago; Type: TABLE DATA; Schema: seguridad; Owner: geekhack
--

COPY seguridad.estatus_reporte_pago (id, nombre, estatus) FROM stdin;
1	Pendiente Por Conciliacion	t
2	Conciliado	t
3	No Conciliado	t
4	Rechazado	t
\.


--
-- Data for Name: redes; Type: TABLE DATA; Schema: seguridad; Owner: geekhack
--

COPY seguridad.redes (_id, facebook, linkedin, idusuario) FROM stdin;
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: seguridad; Owner: geekhack
--

COPY seguridad.roles (id, nombre) FROM stdin;
1	pagador
\.


--
-- Data for Name: usuario; Type: TABLE DATA; Schema: seguridad; Owner: geekhack
--

COPY seguridad.usuario (id, empresa, role, usuario, clave, nombre, apellido, email, sexo, fecha_nacimiento, fecha_creacion, estatus, cambio_pass) FROM stdin;
21	5	1	bernardobg	YmVuaTEyMw==	bernardo	bossio	bb@geekhack.net.ve	 	\N	2019-07-12 18:52:36.783251	t	t
20	5	1	PatriciaBR	MTIzNDU2Nzg5	patricia	bermudez	pb@geekhack.net.ve	 	\N	2019-07-12 18:51:28.17509	t	t
22	5	1	Jorge	MTIzNDU=	jorge	niño	jn@geekhack.net.ve	 	\N	2019-07-12 18:58:32.297939	t	t
23	1	1	jesus	MTIzNDU=	jjj	jjj	jesus-indriago@hotmail.com	 	\N	2019-07-12 20:54:33.584036	t	t
24	5	1	Binext	MTIzNDU=	erick	brito	eb@geekhack.net.ve	 	\N	2019-07-12 21:01:09.825397	t	t
1	1	1	Invitado	MTIzNDU=	Usuario	Invitado	invitado@invitado.com	 	2019-07-17	2019-07-17 13:36:28.643483	t	t
\.


--
-- Data for Name: usuario_invitado; Type: TABLE DATA; Schema: seguridad; Owner: geekhack
--

COPY seguridad.usuario_invitado (id, codigo, email, empresa, rol, fecha_creacion, estatus) FROM stdin;
65	lm0e7k85a0ythidt7tcw1hezg2dp8h	pb@geekhack.net.ve	5	1	2019-07-12 18:49:39.252555	t
66	zmqsbj5gpncbix5nnznkuas6udmlng	bb@geekhack.net.ve	5	1	2019-07-12 18:50:16.406233	t
67	s05pc6a93yu1mzevun5rx4d06p4x5u	jn@geekhack.net.ve	5	1	2019-07-12 18:58:00.194617	t
68	gpbekeca80vftxmjtjgwj4zi741c8b	ji@geekhack.net.ve	5	1	2019-07-12 19:13:26.503006	t
69	plvrkqc7gmsb449lv8438wgmjczc2v	mm@geekhack.net.ve	5	1	2019-07-12 19:16:28.288473	t
70	ihglisxwqlkbendpaiso4rc2ald3yj	jesus-indriago@hotmail.com	1	1	2019-07-12 20:53:47.179984	t
71	l2i5pen9z30xzce0mo4lmtfeag7dft	eb@geekhack.net.ve	5	1	2019-07-12 21:00:28.214611	t
72	rbgafaye9pvo7foe76dgbkfjh1910d	jesusindria@gmail.com	1	1	2019-07-15 20:32:53.179139	t
\.


--
-- Name: facturas_id_seq; Type: SEQUENCE SET; Schema: administracion; Owner: geekhack
--

SELECT pg_catalog.setval('administracion.facturas_id_seq', 140, true);


--
-- Name: reporte_pago_externo_id_seq; Type: SEQUENCE SET; Schema: administracion; Owner: geekhack
--

SELECT pg_catalog.setval('administracion.reporte_pago_externo_id_seq', 63, true);


--
-- Name: reporte_pago_factura_id_seq; Type: SEQUENCE SET; Schema: administracion; Owner: geekhack
--

SELECT pg_catalog.setval('administracion.reporte_pago_factura_id_seq', 47, true);


--
-- Name: estatus_facturas_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: geekhack
--

SELECT pg_catalog.setval('seguridad.estatus_facturas_id_seq', 3, true);


--
-- Name: estatus_reporte_pago_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: geekhack
--

SELECT pg_catalog.setval('seguridad.estatus_reporte_pago_id_seq', 4, true);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: geekhack
--

SELECT pg_catalog.setval('seguridad.roles_id_seq', 20, true);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: geekhack
--

SELECT pg_catalog.setval('seguridad.usuario_id_seq', 24, true);


--
-- Name: usuario_invitado_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: geekhack
--

SELECT pg_catalog.setval('seguridad.usuario_invitado_id_seq', 72, true);


--
-- Name: facturas facturas_numero_key; Type: CONSTRAINT; Schema: administracion; Owner: geekhack
--

ALTER TABLE ONLY administracion.facturas
    ADD CONSTRAINT facturas_numero_key UNIQUE (numero);


--
-- Name: facturas facturas_pkey; Type: CONSTRAINT; Schema: administracion; Owner: geekhack
--

ALTER TABLE ONLY administracion.facturas
    ADD CONSTRAINT facturas_pkey PRIMARY KEY (id);


--
-- Name: reporte_pagos reporte_pago_externo_pkey; Type: CONSTRAINT; Schema: administracion; Owner: geekhack
--

ALTER TABLE ONLY administracion.reporte_pagos
    ADD CONSTRAINT reporte_pago_externo_pkey PRIMARY KEY (id);


--
-- Name: reporte_pago_factura reporte_pago_factura_pkey; Type: CONSTRAINT; Schema: administracion; Owner: geekhack
--

ALTER TABLE ONLY administracion.reporte_pago_factura
    ADD CONSTRAINT reporte_pago_factura_pkey PRIMARY KEY (id);


--
-- Name: estatus_facturas estatus_facturas_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.estatus_facturas
    ADD CONSTRAINT estatus_facturas_pkey PRIMARY KEY (id);


--
-- Name: estatus_reporte_pago estatus_reporte_pago_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.estatus_reporte_pago
    ADD CONSTRAINT estatus_reporte_pago_pkey PRIMARY KEY (id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: usuario usuario_email_key; Type: CONSTRAINT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.usuario
    ADD CONSTRAINT usuario_email_key UNIQUE (email);


--
-- Name: usuario_invitado usuario_invitado_email_key; Type: CONSTRAINT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.usuario_invitado
    ADD CONSTRAINT usuario_invitado_email_key UNIQUE (email);


--
-- Name: usuario_invitado usuario_invitado_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.usuario_invitado
    ADD CONSTRAINT usuario_invitado_pkey PRIMARY KEY (id);


--
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id);


--
-- Name: usuario usuario_usuario_key; Type: CONSTRAINT; Schema: seguridad; Owner: geekhack
--

ALTER TABLE ONLY seguridad.usuario
    ADD CONSTRAINT usuario_usuario_key UNIQUE (usuario);


--
-- PostgreSQL database dump complete
--

