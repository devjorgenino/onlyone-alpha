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
-- Name: administracion; Type: SCHEMA; Schema: -; Owner: geekhack
--

CREATE SCHEMA administracion;


ALTER SCHEMA administracion OWNER TO geekhack;

--
-- Name: conciliacion; Type: SCHEMA; Schema: -; Owner: geekhack
--

CREATE SCHEMA conciliacion;


ALTER SCHEMA conciliacion OWNER TO geekhack;

--
-- Name: maestros; Type: SCHEMA; Schema: -; Owner: geekhack
--

CREATE SCHEMA maestros;


ALTER SCHEMA maestros OWNER TO geekhack;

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
    descripcion "char" NOT NULL,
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
    tipo_operacion text NOT NULL,
    idusuario integer NOT NULL,
    idcuenta integer NOT NULL,
    estatus boolean DEFAULT false NOT NULL,
    estatus_rep integer DEFAULT 1 NOT NULL,
    fecha_creacion date DEFAULT now() NOT NULL,
    movimiento integer,
    idbanco_tipo_operacion integer,
    fecha_pago date,
    "codigoCuenta" character varying,
    "numeroCuenta" character varying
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
-- Name: v_conciliacionreportes; Type: VIEW; Schema: conciliacion; Owner: geekhack
--

CREATE VIEW conciliacion.v_conciliacionreportes AS
 SELECT dblink.id_reporte,
    dblink.total_c,
    dblink.total_nc,
    dblink.total_ncm,
    dblink.id_pago,
    ar.id,
    ar.nombre,
    ar.doc,
    ar.email,
    ar.empresa,
    ar.numero_operacion,
    ar.tipo_operacion,
    ar.idusuario,
    ar.idcuenta,
    ar.estatus,
    ar.estatus_rep,
    ar.fecha_creacion,
    ar.movimiento,
    ar.idbanco_tipo_operacion,
    ar.fecha_pago,
    ar."codigoCuenta",
    ar."numeroCuenta"
   FROM (public.dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+'::text, 'SELECT id,total_c,total_nc, total_ncm,id_pago from conciliacion.v_cociliacionreporte'::text) dblink(id_reporte integer, total_c integer, total_nc integer, total_ncm integer, id_pago integer)
     JOIN administracion.reporte_pagos ar ON ((dblink.id_pago = ar.id)));


ALTER TABLE conciliacion.v_conciliacionreportes OWNER TO geekhack;

--
-- Name: v_conciliacionreportes_resm; Type: VIEW; Schema: conciliacion; Owner: geekhack
--

CREATE VIEW conciliacion.v_conciliacionreportes_resm AS
 SELECT v_conciliacionreportes.idcuenta,
    dblink.banco,
    count(*) AS total,
    v_conciliacionreportes.empresa,
    dblink.cuenta
   FROM (public.dblink('hostaddr=127.0.0.1 port=5432 dbname=onlyone user=geekhack password=geekHACK-12345+'::text, 'SELECT id, razon_comercial, cuenta  from  bancos.v_cuenta_descripcion '::text) dblink(id_cuenta integer, banco character varying, cuenta character varying)
     JOIN conciliacion.v_conciliacionreportes ON ((dblink.id_cuenta = v_conciliacionreportes.idcuenta)))
  GROUP BY v_conciliacionreportes.idcuenta, dblink.banco, v_conciliacionreportes.empresa, dblink.cuenta;


ALTER TABLE conciliacion.v_conciliacionreportes_resm OWNER TO geekhack;

--
-- Name: tipo_operacion; Type: TABLE; Schema: maestros; Owner: geekhack
--

CREATE TABLE maestros.tipo_operacion (
    id integer NOT NULL,
    nombre character varying(50) NOT NULL,
    estatus boolean DEFAULT true NOT NULL
);


ALTER TABLE maestros.tipo_operacion OWNER TO geekhack;

--
-- Name: tipo_operacion_id_seq; Type: SEQUENCE; Schema: maestros; Owner: geekhack
--

CREATE SEQUENCE maestros.tipo_operacion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE maestros.tipo_operacion_id_seq OWNER TO geekhack;

--
-- Name: tipo_operacion_id_seq; Type: SEQUENCE OWNED BY; Schema: maestros; Owner: geekhack
--

ALTER SEQUENCE maestros.tipo_operacion_id_seq OWNED BY maestros.tipo_operacion.id;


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
-- Name: tipo_operacion id; Type: DEFAULT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.tipo_operacion ALTER COLUMN id SET DEFAULT nextval('maestros.tipo_operacion_id_seq'::regclass);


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
177	10011	jn@geekhack.net.ve	1	jorge nino	p	2000	2019-08-09	2019-08-09 15:44:05.026596	f	3
174	10001	jesus-indriago@hotmail.com	1	Jesus Indriago	P	55000	2019-08-09	2019-08-09 14:55:53.073671	f	3
175	10002	jn@geekhack.net.ve	1	jorge nino	p	90000	2019-08-09	2019-08-09 14:57:42.272548	f	3
176	10006	jn@geekhack.net.ve	1	jorge nino	p	10000	2019-08-09	2019-08-09 15:29:54.666911	f	3
\.


--
-- Data for Name: reporte_pago_factura; Type: TABLE DATA; Schema: administracion; Owner: geekhack
--

COPY administracion.reporte_pago_factura (id, idpago, numero_factura, descripcion, monto) FROM stdin;
88	95	10001	pago	55000
89	96	10002	pago	90000
90	97	10004	pago	70000
91	98	10005	pago 1	2000
92	98	10006	pago2	13000
93	99	10006	pago	10000
94	100	10008	bnc pago	2021
95	100	10008	bnc pago	2298.28999999999996
96	101	10009	pago bnc 	2000
97	101	10009	pago	8000
98	102	10010	pago	200
99	102	10010	pago	3000
100	103	10012	pago	10000
101	103	10012	pago	30000
102	103	10012	pago	10000
103	104	10011	pago	2000
104	105	10013	pago	212122.119999999995
106	107	10015	abano de interes	250000
107	108	100016	pago	513000
108	109	100017	pago	500000
109	110	456456	agua	90000
110	111	789768978	holas	789555.550000000047
111	111	456456456	trytryt	85000
112	111	6678768	4567567	100000
113	112	456456	hola	9000
114	113	68678	haqui	10000
115	113	234234	aqui	10255.5499999999993
116	114	76876867	7567567	10000
117	115	589678768	gftjghjghjgf	5000
118	115	908967867	fghfghfgh	5000
119	116	1234	prueba 1 pago movil 4147927663	15000
132	121	12456	prueba pago movil 2	4200
133	121	12457	prueba pago movil 2	2400
134	122	12589	prueba pago movil 3	15000
136	124	000002	prueba referencia hora	15000
137	125	0000003	prueba nombre numero pago movil	15000
138	126	41254	prueba datos generales	20000
139	126	41254	prueba datos generales	20000
140	126	41254	prueba datos generales	10000
141	127	1250	agua	1000
142	128	1250	agua	1000
143	129	7987897	cafe	1200
144	130	12345678	desc	5120
145	131	25	desc	172852.119999999995
146	133	7896	desc	172852.119999999995
147	134	7896	desc	172852.119999999995
148	135	7896	desc	172852.119999999995
149	136	7896	desc	172852.119999999995
150	137	7896	desc	172852.119999999995
151	138	7896	desc	172852.119999999995
152	139	7896	desc	172852.119999999995
153	140	7896	desc	172852.119999999995
154	141	7896	desc	172852.119999999995
155	142	7896	desc	172852.119999999995
156	143	7896	desc	172852.119999999995
157	144	111	sed	123.450000000000003
158	146	111	sed	123.450000000000003
159	147	111	sed	123.450000000000003
160	148	111	sed	123.450000000000003
161	149	111	sed	123.450000000000003
163	151	123456	juj	1234.55999999999995
164	152	123456	juj	1234.55999999999995
165	153	123456	juj	1234.55999999999995
166	154	12	ppp	1111.1099999999999
167	155	12	ppp	1111.1099999999999
168	156	12	ppp	1111.1099999999999
169	157	12	ppp	1111.1099999999999
170	158	000015	prueba mismo banco	78000
171	159	0000012	prueba mismo banco 2	64000
172	160	00000013	prueba 3 mismo banco	50000
173	160	00000014	prueba 3 mismo banco	45000
174	160	00000015	prueba 3 mismo banco	16100
175	161	0000015	pago movil	20000
176	162	0000017	pago movil 2	4500
180	166	120000	banesco 1	105000
181	167	12000	banesco 2	24500
182	168	12000	banesco 2	24000
183	169	12000	banesco 3	15000
184	170	12000	banesco 5	20000
185	171	12000	mercantil 1 conciliado	600000
186	172	12000	mercantil 2 conciliado	4800
187	173	12000	mercantil 3 no  conciliado	4800
188	174	12000	mercantil 4 conciliado md	10000
189	175	12000	bnc 1 conciliado	1500
190	176	12000	bnc 2  no conciliado	150000.220000000001
191	177	12000	bnc 3 conciliado md	10000
192	178	12000	bnc 4 conciliado	15000
193	179	12000	bnc 5 conciliado	6600
194	180	12000	DOD	50000
195	181	12000	DOD	50000
196	182	12000	DOD	50000
197	183	12000	DOD	50000
198	184	12000	DOD	50000
199	185	3333	pago	78000
200	186	000015	prueba mismo banco	78500
201	187	0000012	prueba mismo banco 2	64000
\.


--
-- Data for Name: reporte_pagos; Type: TABLE DATA; Schema: administracion; Owner: geekhack
--

COPY administracion.reporte_pagos (id, nombre, doc, email, empresa, numero_operacion, tipo_operacion, idusuario, idcuenta, estatus, estatus_rep, fecha_creacion, movimiento, idbanco_tipo_operacion, fecha_pago, "codigoCuenta", "numeroCuenta") FROM stdin;
158	Gemima Moreno	V013888896	moreno.gemima@gmail.com	6	02103748219	1	1	135	f	1	2019-08-12	\N	0	2019-01-04	\N	\N
124	Gemima Moreno	V013888896	gemima_m@hotmail.com	6	102731124	1	1	133	f	1	2019-08-10	\N	0	2019-03-01	\N	\N
125	584147927663	V013888896	gemima_m@hotmail.com	6	804588	1	1	133	f	1	2019-08-10	\N	0	2019-08-01	\N	\N
159	Santiago Moreno	V014964040	moreno.gemima@gmail.com	6	021005335406	1	1	135	f	1	2019-08-12	\N	0	2019-01-04	\N	\N
121	Pedro Perez	V012777564	moreno.gemima@gmail.com	6	814796	1	1	133	f	2	2019-08-10	62062	0	2019-03-01	\N	\N
116	Gemima Moreno	V013888896	moreno.gemima@gmail.com	6	804588	1	1	133	f	2	2019-08-09	62061	0	2019-03-01	\N	\N
126	Gemima Moreno	V013888896	gemima_m@hotmail.com	6	66767	1	1	134	f	2	2019-08-11	61327	0	2019-04-24	\N	\N
122	Juan Perez	V018789456	moreno.gemima@gmail.com	6	302020	1	1	133	f	2	2019-08-10	62074	0	2019-03-20	\N	\N
161	Gemima Moreno	V013888896	moreno.gemima@gmail.com	6	000084706962833	1	1	136	f	2	2019-08-12	61532	0	2019-01-07	\N	\N
162	María	V016897632	gemima_m@hotmail.com	6	000084706713755	1	1	136	f	2	2019-08-12	61549	0	2019-01-14	\N	\N
160	Georgina Moreno	V011944885	gemima_m@hotmail.com	6	02109530045	1	1	135	f	2	2019-08-12	61359	0	2019-01-07	\N	\N
186	Gemima Moreno	V013888896	moreno.gemima@gmail.com	6	02103748219	1	1	135	f	2	2019-08-15	61331	0	2019-01-03	\N	\N
187	Santiago Moreno	V014964040	moreno.gemima@gmai.com	6	02105335406	1	1	135	f	2	2019-08-15	61340	0	2019-01-04	\N	\N
\.


--
-- Data for Name: tipo_operacion; Type: TABLE DATA; Schema: maestros; Owner: geekhack
--

COPY maestros.tipo_operacion (id, nombre, estatus) FROM stdin;
1	TRANSFERENCIA MISMO BANCO	t
2	TRANSFERENCIA OTROS BANCOS	t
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
4	Rechazado	t
3	Conciliado con Monto Distintos	t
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
25	1	1	jesus	QXVvaDBzckI=	jesus	indriago	jesus-indriago@hotmail.com	 	\N	2019-08-09 14:52:49.93949	t	f
26	5	1	bernardobg	YmIxMjM=	bernardo	bossio	bb@geekhack.net.ve	 	\N	2019-08-12 14:02:57.544557	t	t
27	6	1	aless717	YWxlc3MxMjM=	alessandra	morales	aless717@gmail.com	 	\N	2019-08-12 14:13:26.7448	t	t
\.


--
-- Data for Name: usuario_invitado; Type: TABLE DATA; Schema: seguridad; Owner: geekhack
--

COPY seguridad.usuario_invitado (id, codigo, email, empresa, rol, fecha_creacion, estatus) FROM stdin;
141	61y3hzwe5x85az5ffz3a9fvenl8e4o	jesus-indriago@hotmail.com	1	1	2019-08-09 14:52:18.642744	t
142	yqcaetbtozosovce398kzgfc3fp7h5	bb@geekhack.net.ve	5	1	2019-08-12 14:01:07.474943	t
143	8jrb7tknl03wwyw77bb9gwnqdh0np5	aless717@gmail.com	6	1	2019-08-12 14:08:11.618021	t
\.


--
-- Name: facturas_id_seq; Type: SEQUENCE SET; Schema: administracion; Owner: geekhack
--

SELECT pg_catalog.setval('administracion.facturas_id_seq', 177, true);


--
-- Name: reporte_pago_externo_id_seq; Type: SEQUENCE SET; Schema: administracion; Owner: geekhack
--

SELECT pg_catalog.setval('administracion.reporte_pago_externo_id_seq', 187, true);


--
-- Name: reporte_pago_factura_id_seq; Type: SEQUENCE SET; Schema: administracion; Owner: geekhack
--

SELECT pg_catalog.setval('administracion.reporte_pago_factura_id_seq', 201, true);


--
-- Name: tipo_operacion_id_seq; Type: SEQUENCE SET; Schema: maestros; Owner: geekhack
--

SELECT pg_catalog.setval('maestros.tipo_operacion_id_seq', 2, true);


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

SELECT pg_catalog.setval('seguridad.usuario_id_seq', 27, true);


--
-- Name: usuario_invitado_id_seq; Type: SEQUENCE SET; Schema: seguridad; Owner: geekhack
--

SELECT pg_catalog.setval('seguridad.usuario_invitado_id_seq', 143, true);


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
-- Name: tipo_operacion tipo_operacion_pkey; Type: CONSTRAINT; Schema: maestros; Owner: geekhack
--

ALTER TABLE ONLY maestros.tipo_operacion
    ADD CONSTRAINT tipo_operacion_pkey PRIMARY KEY (id);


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

