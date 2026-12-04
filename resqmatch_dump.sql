--
-- PostgreSQL database dump
--

\restrict h4Vk3h0l3GUywMYAtHZ8vrbYAHRodi4h99IWqTEL91uFOpKT3vpEf2sLG36faxg

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.audit_logs (
    id integer NOT NULL,
    username character varying(50),
    event_type character varying(100),
    ip_address character varying(50),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    user_id integer,
    user_agent text,
    details text
);


ALTER TABLE public.audit_logs OWNER TO postgres;

--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.audit_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.audit_logs_id_seq OWNER TO postgres;

--
-- Name: audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.audit_logs_id_seq OWNED BY public.audit_logs.id;


--
-- Name: event_notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.event_notifications (
    id integer NOT NULL,
    recipient_user_id integer NOT NULL,
    event_id integer,
    title character varying(150) NOT NULL,
    message text NOT NULL,
    is_read boolean DEFAULT false NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.event_notifications OWNER TO postgres;

--
-- Name: event_notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.event_notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.event_notifications_id_seq OWNER TO postgres;

--
-- Name: event_notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.event_notifications_id_seq OWNED BY public.event_notifications.id;


--
-- Name: event_roster; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.event_roster (
    id integer NOT NULL,
    event_id integer,
    user_id integer,
    role_type character varying(20) NOT NULL,
    status character varying(30) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.event_roster OWNER TO postgres;

--
-- Name: event_roster_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.event_roster_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.event_roster_id_seq OWNER TO postgres;

--
-- Name: event_roster_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.event_roster_id_seq OWNED BY public.event_roster.id;


--
-- Name: events; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.events (
    id integer NOT NULL,
    event_name character varying(150) NOT NULL,
    organizer character varying(150) NOT NULL,
    event_details text NOT NULL,
    medics_requested integer NOT NULL,
    event_datetime timestamp without time zone NOT NULL,
    application_deadline timestamp without time zone NOT NULL,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    event_end_datetime timestamp without time zone
);


ALTER TABLE public.events OWNER TO postgres;

--
-- Name: events_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.events_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.events_id_seq OWNER TO postgres;

--
-- Name: events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.events_id_seq OWNED BY public.events.id;


--
-- Name: ip_blocks; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.ip_blocks (
    id integer NOT NULL,
    ip_address character varying(64) NOT NULL,
    blocked_until timestamp without time zone NOT NULL,
    reason text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.ip_blocks OWNER TO postgres;

--
-- Name: ip_blocks_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.ip_blocks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.ip_blocks_id_seq OWNER TO postgres;

--
-- Name: ip_blocks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.ip_blocks_id_seq OWNED BY public.ip_blocks.id;


--
-- Name: otps; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.otps (
    id integer NOT NULL,
    user_id integer,
    purpose character varying(20) NOT NULL,
    otp_hash text NOT NULL,
    expires_at timestamp without time zone NOT NULL,
    attempts integer DEFAULT 0,
    is_used boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.otps OWNER TO postgres;

--
-- Name: otps_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.otps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.otps_id_seq OWNER TO postgres;

--
-- Name: otps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.otps_id_seq OWNED BY public.otps.id;


--
-- Name: password_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.password_history (
    id integer NOT NULL,
    user_id integer,
    password_hash text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.password_history OWNER TO postgres;

--
-- Name: password_history_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.password_history_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.password_history_id_seq OWNER TO postgres;

--
-- Name: password_history_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.password_history_id_seq OWNED BY public.password_history.id;


--
-- Name: security_flags; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.security_flags (
    id integer NOT NULL,
    pattern character varying(50),
    target character varying(100),
    details text,
    flag_date date DEFAULT CURRENT_DATE,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    severity character varying(20) DEFAULT 'MED'::character varying
);


ALTER TABLE public.security_flags OWNER TO postgres;

--
-- Name: security_flags_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.security_flags_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.security_flags_id_seq OWNER TO postgres;

--
-- Name: security_flags_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.security_flags_id_seq OWNED BY public.security_flags.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    id integer NOT NULL,
    id_number character varying(15) NOT NULL,
    first_name character varying(50) NOT NULL,
    middle_name character varying(50),
    family_name character varying(50) NOT NULL,
    name_extension character varying(10),
    birthdate date NOT NULL,
    department character varying(100) NOT NULL,
    course character varying(100) NOT NULL,
    year_level character varying(20) NOT NULL,
    purok_street character varying(100) NOT NULL,
    barangay character varying(50) NOT NULL,
    municipality_city character varying(50) NOT NULL,
    province character varying(50) NOT NULL,
    country character varying(50) NOT NULL,
    zip_code character varying(10) NOT NULL,
    email character varying(100) NOT NULL,
    fb_name character varying(100),
    personal_contact character varying(15) NOT NULL,
    emergency_contact character varying(15) NOT NULL,
    drrm_skill text NOT NULL,
    last_training_date date,
    medical_limitations_encrypted text,
    username character varying(50) NOT NULL,
    password_hash text NOT NULL,
    auth_q1_hash text NOT NULL,
    auth_q4_hash text NOT NULL,
    auth_q6_hash text NOT NULL,
    privacy_consent_date timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    role character varying(20) DEFAULT 'user'::character varying,
    is_verified boolean DEFAULT false,
    failed_attempts integer DEFAULT 0,
    locked_until timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    consent_at timestamp with time zone
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: audit_logs id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs ALTER COLUMN id SET DEFAULT nextval('public.audit_logs_id_seq'::regclass);


--
-- Name: event_notifications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_notifications ALTER COLUMN id SET DEFAULT nextval('public.event_notifications_id_seq'::regclass);


--
-- Name: event_roster id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_roster ALTER COLUMN id SET DEFAULT nextval('public.event_roster_id_seq'::regclass);


--
-- Name: events id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.events ALTER COLUMN id SET DEFAULT nextval('public.events_id_seq'::regclass);


--
-- Name: ip_blocks id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ip_blocks ALTER COLUMN id SET DEFAULT nextval('public.ip_blocks_id_seq'::regclass);


--
-- Name: otps id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.otps ALTER COLUMN id SET DEFAULT nextval('public.otps_id_seq'::regclass);


--
-- Name: password_history id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_history ALTER COLUMN id SET DEFAULT nextval('public.password_history_id_seq'::regclass);


--
-- Name: security_flags id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.security_flags ALTER COLUMN id SET DEFAULT nextval('public.security_flags_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.audit_logs VALUES (1, 'eman01', 'LOGIN_FAILED_BAD_PASSWORD', '127.0.0.1', '2026-11-04 21:39:16.184946', NULL, NULL, NULL);
INSERT INTO public.audit_logs VALUES (2, 'eman01', 'PASSWORD_SUCCESS_PENDING_2FA', '127.0.0.1', '2026-11-04 21:39:22.488536', NULL, NULL, NULL);
INSERT INTO public.audit_logs VALUES (3, 'eman01', '2FA_SUCCESS_FULL_LOGIN', '127.0.0.1', '2026-11-04 21:39:25.160836', NULL, NULL, NULL);
INSERT INTO public.audit_logs VALUES (4, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-13 23:25:40.828692', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', '2FA verified');
INSERT INTO public.audit_logs VALUES (5, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-13 23:25:41.111307', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (6, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-13 23:30:46.822978', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', '2FA verified');
INSERT INTO public.audit_logs VALUES (7, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-13 23:30:47.089534', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (8, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 07:47:28.699191', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (9, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 07:57:07.395155', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (10, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-14 07:58:00.359541', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (11, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-14 07:58:00.862407', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (12, 'eman01', 'LOGIN_FAILED', '127.0.0.1', '2026-11-14 07:58:05.735', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (13, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 07:58:17.671341', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (14, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 08:02:17.118655', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (15, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-14 08:02:58.178812', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (16, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-14 08:02:58.695208', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (17, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 08:03:09.802405', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (18, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 08:03:15.67781', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (19, 'eman01', 'OTP_FAILED', '127.0.0.1', '2026-11-14 08:03:35.212394', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong OTP (1/3)');
INSERT INTO public.audit_logs VALUES (20, 'eman01', 'LOGIN_FAILED', '127.0.0.1', '2026-11-14 08:03:35.212394', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #1)');
INSERT INTO public.audit_logs VALUES (21, 'eman01', 'OTP_FAILED', '127.0.0.1', '2026-11-14 08:03:39.724086', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong OTP (2/3)');
INSERT INTO public.audit_logs VALUES (22, 'eman01', 'LOGIN_FAILED', '127.0.0.1', '2026-11-14 08:03:39.724086', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #2)');
INSERT INTO public.audit_logs VALUES (23, 'eman01', 'OTP_FAILED', '127.0.0.1', '2026-11-14 08:03:42.573173', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong OTP (3/3)');
INSERT INTO public.audit_logs VALUES (24, 'eman01', 'LOGIN_FAILED', '127.0.0.1', '2026-11-14 08:03:42.573173', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #3)');
INSERT INTO public.audit_logs VALUES (25, 'eman01', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-14 08:03:42.573173', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (26, 'eman01', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-14 08:03:42.573173', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (27, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 08:05:11.586437', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (28, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-14 08:05:42.286716', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (29, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-14 08:05:42.854113', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (30, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 08:16:06.362987', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (31, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-14 08:19:35.434243', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (32, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-14 08:19:35.975622', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (33, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-14 08:19:49.482737', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (34, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-14 08:44:35.425057', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (35, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-14 08:45:05.569556', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (36, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-14 08:45:06.091675', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (37, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-14 08:46:06.412854', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (38, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-15 07:17:32.338205', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (39, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-15 07:18:15.255924', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (40, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 07:18:15.618173', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (41, 'eman01', 'LOGIN_FAILED', '127.0.0.1', '2026-11-15 07:29:44.897185', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (42, 'eman01', 'LOGIN_FAILED', '127.0.0.1', '2026-11-15 07:29:48.880763', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (43, 'eman01', 'LOGIN_FAILED', '127.0.0.1', '2026-11-15 07:29:53.734079', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (44, 'eman01', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-15 07:29:53.734079', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (45, 'eman01', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-15 07:29:53.734079', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (46, 'eman01', 'RESET_REQUESTED', '127.0.0.1', '2026-11-15 07:30:26.271747', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (47, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-15 07:30:26.271747', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (48, 'eman01', 'PASSWORD_CHANGED', '127.0.0.1', '2026-11-15 07:32:28.715535', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password reset completed');
INSERT INTO public.audit_logs VALUES (49, 'eman01', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-15 07:32:28.715535', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password changed alert emailed');
INSERT INTO public.audit_logs VALUES (50, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-15 08:46:12.932242', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (51, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-15 08:48:43.005253', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (52, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:48:43.620793', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (53, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:49:44.214635', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (54, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:50:44.458352', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (55, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:51:44.731157', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (56, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:52:44.931512', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (57, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:53:45.051069', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (58, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:53:54.917257', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (59, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:54:55.077652', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (60, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:55:55.203692', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (61, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 08:56:55.426903', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (62, 'memeng123', 'REGISTERED', '127.0.0.1', '2026-11-15 09:43:10.322898', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Account created (pending OTP verification)');
INSERT INTO public.audit_logs VALUES (63, 'memeng123', 'OTP_SENT', '127.0.0.1', '2026-11-15 09:43:10.322898', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: register');
INSERT INTO public.audit_logs VALUES (64, 'memeng123', 'ACCOUNT_VERIFIED', '127.0.0.1', '2026-11-15 09:43:40.442953', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Registration OTP verified');
INSERT INTO public.audit_logs VALUES (65, 'memeng123', 'LOGIN_FAILED', '127.0.0.1', '2026-11-15 09:43:51.645247', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (66, 'memeng123', 'OTP_SENT', '127.0.0.1', '2026-11-15 09:44:00.433299', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (67, 'memeng123', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-15 09:44:31.740778', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (68, 'eman01', 'OTP_SENT', '127.0.0.1', '2026-11-15 09:46:55.532396', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (69, 'eman01', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-15 09:47:26.726445', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (70, 'eman01', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 09:47:27.247127', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (71, 'zydanz05', 'REGISTERED', '127.0.0.1', '2026-11-15 11:10:18.261991', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Account created (pending OTP verification)');
INSERT INTO public.audit_logs VALUES (72, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-15 11:10:18.261991', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: register');
INSERT INTO public.audit_logs VALUES (73, 'zydanz05', 'ACCOUNT_VERIFIED', '127.0.0.1', '2026-11-15 11:12:14.977806', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Registration OTP verified');
INSERT INTO public.audit_logs VALUES (74, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-15 11:12:28.971524', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (75, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-15 11:12:37.80645', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (76, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-15 11:12:55.256886', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (77, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-15 11:13:33.511032', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (78, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-15 11:13:46.441582', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (79, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 11:13:46.700332', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (80, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-15 11:14:44.894202', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (81, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-15 11:15:00.084576', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (82, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 11:15:00.329556', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened dashboard');
INSERT INTO public.audit_logs VALUES (83, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-15 19:15:33.07904', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (84, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-15 19:16:05.996677', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (85, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-15 19:18:35.376676', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (86, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:26:10.66645', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (87, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:26:23.591374', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (88, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:26:32.225662', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (89, 'zydanz05', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-17 11:26:32.225662', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (90, 'zydanz05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-17 11:26:32.225662', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (91, 'zydanz09', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:27:17.975679', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Unknown username');
INSERT INTO public.audit_logs VALUES (92, 'zydanz092105', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:27:37.010952', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Unknown username');
INSERT INTO public.audit_logs VALUES (93, 'zydanz092105', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:27:44.199099', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Unknown username');
INSERT INTO public.audit_logs VALUES (94, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:28:07.729523', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #4)');
INSERT INTO public.audit_logs VALUES (95, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:28:15.869955', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #5)');
INSERT INTO public.audit_logs VALUES (96, 'zydanz05', 'RESET_REQUESTED', '127.0.0.1', '2026-11-17 11:28:33.225082', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Question selected: auth_q6_hash');
INSERT INTO public.audit_logs VALUES (97, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-17 11:28:33.225082', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (98, 'zydanz05', 'PASSWORD_CHANGED', '127.0.0.1', '2026-11-17 11:29:05.546314', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password reset completed');
INSERT INTO public.audit_logs VALUES (99, 'zydanz05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-17 11:29:05.546314', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password changed alert emailed');
INSERT INTO public.audit_logs VALUES (100, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-17 11:29:34.608839', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (101, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-17 11:29:40.548676', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (102, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-17 11:30:00.468126', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (103, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-17 11:31:16.659638', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (104, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-17 11:38:45.147711', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (105, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-17 11:39:04.931197', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (106, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-17 12:02:59.651696', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (107, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-17 12:03:10.635326', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (108, 'zydanz05', 'EVENT_CREATED', '127.0.0.1', '2026-11-17 12:16:17.055942', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Created event: CEIT LSG Days');
INSERT INTO public.audit_logs VALUES (109, 'zydanz05', 'EVENT_APPLIED', '127.0.0.1', '2026-11-17 12:21:56.644465', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Applied to event 1 as requested');
INSERT INTO public.audit_logs VALUES (110, 'zydanz05', 'EVENT_ROSTER_MANAGED', '127.0.0.1', '2026-11-17 12:22:02.313264', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin action ''reject'' on roster 1');
INSERT INTO public.audit_logs VALUES (111, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-17 12:57:15.359578', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (112, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-17 12:57:34.162571', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (113, 'memeng05', 'REGISTERED', '127.0.0.1', '2026-11-20 20:35:05.17251', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Account created (pending OTP verification)');
INSERT INTO public.audit_logs VALUES (114, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-20 20:35:05.17251', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: register');
INSERT INTO public.audit_logs VALUES (115, 'memeng05', 'ACCOUNT_VERIFIED', '127.0.0.1', '2026-11-20 20:35:33.609945', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Registration OTP verified');
INSERT INTO public.audit_logs VALUES (116, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-20 20:36:02.859992', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (117, 'memeng05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-20 20:36:22.621213', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (118, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-20 20:45:47.042936', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (119, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-22 08:14:44.606751', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (120, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 08:15:00.485091', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (121, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 08:15:27.670355', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (122, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-22 08:20:33.775889', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (123, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-22 08:20:48.215692', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (124, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 08:21:06.241904', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (125, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 08:21:08.391781', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (126, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-22 08:23:41.191651', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (127, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-22 08:23:58.690347', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (128, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-22 08:24:15.41835', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (129, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-22 08:24:33.727556', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (130, 'memeng05', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-22 08:24:33.727556', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (131, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-22 08:24:33.727556', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (132, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-22 08:29:53.506159', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #4)');
INSERT INTO public.audit_logs VALUES (133, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-22 08:34:29.101491', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (134, 'memeng05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 08:34:49.791496', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (135, 'zydanz21', 'REGISTERED', '127.0.0.1', '2026-11-22 08:48:42.593398', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Account created (pending OTP verification)');
INSERT INTO public.audit_logs VALUES (136, 'zydanz21', 'OTP_SENT', '127.0.0.1', '2026-11-22 08:48:42.593398', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: register');
INSERT INTO public.audit_logs VALUES (137, 'zydanz21', 'ACCOUNT_VERIFIED', '127.0.0.1', '2026-11-22 08:49:19.95356', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Registration OTP verified');
INSERT INTO public.audit_logs VALUES (138, 'zydanz21', 'OTP_SENT', '127.0.0.1', '2026-11-22 08:50:00.677329', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (139, 'zydanz21', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 08:50:20.118431', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (140, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-22 10:13:52.840977', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (141, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 10:14:08.40416', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (142, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 10:14:11.834151', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (143, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 10:25:02.19516', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (144, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 10:25:04.234303', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (145, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 10:25:05.635108', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (146, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 10:30:40.503855', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (147, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-22 12:48:16.301121', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (148, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 12:48:33.318602', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (149, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 12:48:36.982747', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (150, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-22 12:49:57.980917', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (151, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 12:50:33.100919', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (152, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 12:50:41.457903', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (153, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-22 12:52:20.274768', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (154, 'memeng05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 12:52:43.638227', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (155, 'zydanz21', 'OTP_SENT', '127.0.0.1', '2026-11-22 12:53:08.568692', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (156, 'zydanz21', 'OTP_FAILED', '127.0.0.1', '2026-11-22 12:53:22.402315', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong OTP (1/3)');
INSERT INTO public.audit_logs VALUES (157, 'zydanz21', 'LOGIN_FAILED', '127.0.0.1', '2026-11-22 12:53:22.402315', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #1)');
INSERT INTO public.audit_logs VALUES (158, 'zydanz21', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 12:53:39.192133', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (159, 'zydanz21', 'EVENT_APPLIED', '127.0.0.1', '2026-11-22 12:53:44.334157', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Applied to event 1 as requested');
INSERT INTO public.audit_logs VALUES (160, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 12:53:51.89083', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (161, 'zydanz05', 'EVENT_ROSTER_MANAGED', '127.0.0.1', '2026-11-22 12:54:01.62782', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin action ''approve'' on roster 2');
INSERT INTO public.audit_logs VALUES (162, 'zydanz05', 'EVENT_MEMBER_ASSIGNED', '127.0.0.1', '2026-11-22 12:54:16.828768', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Assigned user 3 to event 1');
INSERT INTO public.audit_logs VALUES (163, 'zydanz05', 'EVENT_ROSTER_MANAGED', '127.0.0.1', '2026-11-22 12:54:20.624245', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin action ''remove'' on roster 2');
INSERT INTO public.audit_logs VALUES (164, 'zydanz05', 'EVENT_MEMBER_ASSIGNED', '127.0.0.1', '2026-11-22 12:54:40.042105', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Assigned user 2 to event 1');
INSERT INTO public.audit_logs VALUES (165, 'memeng05', 'EVENT_INVITE_RESPONSE', '127.0.0.1', '2026-11-22 12:54:52.514581', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'User accepted invite for event 1');
INSERT INTO public.audit_logs VALUES (166, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-22 20:55:37.875577', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (167, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-22 20:55:43.543488', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (168, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-22 20:55:56.763186', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (169, 'zydanz05', 'EVENT_MEMBER_ASSIGNED', '127.0.0.1', '2026-11-22 20:56:36.163626', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Assigned user 3 to event 1');
INSERT INTO public.audit_logs VALUES (170, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-22 20:56:41.627196', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (171, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:19:00.05464', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (172, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:19:10.345842', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (173, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:20:22.437026', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (174, 'memeng05', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-23 15:20:22.437026', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (175, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-23 15:20:22.437026', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (176, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 15:20:30.508557', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (177, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-23 15:20:44.2355', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (178, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:28:23.136298', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #4)');
INSERT INTO public.audit_logs VALUES (179, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:28:32.43867', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #5)');
INSERT INTO public.audit_logs VALUES (180, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:28:50.85974', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #6)');
INSERT INTO public.audit_logs VALUES (181, 'memeng05', 'LOCKOUT_TIER_2', '127.0.0.1', '2026-11-23 15:28:50.85974', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 36s');
INSERT INTO public.audit_logs VALUES (182, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-23 15:28:50.85974', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Lockout Tier 2 alert emailed');
INSERT INTO public.audit_logs VALUES (183, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 15:29:00.085292', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (184, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:29:26.657763', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Attempt while account locked');
INSERT INTO public.audit_logs VALUES (185, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:29:49.088196', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #7)');
INSERT INTO public.audit_logs VALUES (186, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:30:02.002322', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #8)');
INSERT INTO public.audit_logs VALUES (187, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:30:12.175474', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #9)');
INSERT INTO public.audit_logs VALUES (188, 'memeng05', 'LOCKOUT_TIER_3', '127.0.0.1', '2026-11-23 15:30:12.175474', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 72s');
INSERT INTO public.audit_logs VALUES (189, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-23 15:30:12.175474', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Lockout Tier 3 alert emailed');
INSERT INTO public.audit_logs VALUES (190, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 15:30:20.350002', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (191, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:30:36.356625', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Attempt while account locked');
INSERT INTO public.audit_logs VALUES (192, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 15:30:44.448158', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (193, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:31:01.045391', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Attempt while account locked');
INSERT INTO public.audit_logs VALUES (194, 'zydanz05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 15:42:01.116775', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (195, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-23 15:42:13.908435', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (196, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:50:24.930945', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (197, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:50:33.180009', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (198, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-23 15:53:10.102468', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (199, 'zydanz05', 'OTP_FAILED', '127.0.0.1', '2026-11-23 15:53:29.983905', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong OTP (1/3)');
INSERT INTO public.audit_logs VALUES (200, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:53:29.983905', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #3)');
INSERT INTO public.audit_logs VALUES (201, 'zydanz05', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-23 15:53:29.983905', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (202, 'zydanz05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-23 15:53:29.983905', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (203, 'zydanz05', 'OTP_FAILED', '127.0.0.1', '2026-11-23 15:53:38.014333', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong OTP (2/3)');
INSERT INTO public.audit_logs VALUES (204, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:53:38.014333', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #4)');
INSERT INTO public.audit_logs VALUES (205, 'zydanz05', 'OTP_FAILED', '127.0.0.1', '2026-11-23 15:53:40.531463', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong OTP (3/3)');
INSERT INTO public.audit_logs VALUES (206, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 15:53:40.531463', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #5)');
INSERT INTO public.audit_logs VALUES (207, 'zydanz05', 'OTP_FAILED', '127.0.0.1', '2026-11-23 15:53:58.083957', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'OTP already used or canceled after 3 wrong tries');
INSERT INTO public.audit_logs VALUES (208, 'zydanz05', 'OTP_FAILED', '127.0.0.1', '2026-11-23 15:54:02.49067', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'OTP already used or canceled after 3 wrong tries');
INSERT INTO public.audit_logs VALUES (209, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-23 15:55:01.187277', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (210, 'zydanz05', 'OTP_FAILED', '127.0.0.1', '2026-11-23 16:04:40.2257', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'OTP expired');
INSERT INTO public.audit_logs VALUES (211, ''' OR ''1''=''1', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 21:25:15.265313', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (212, ''' OR ''1''=''1', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 21:25:33.739161', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Unknown username');
INSERT INTO public.audit_logs VALUES (213, '<script>alert(1)</script>', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 21:27:27.812781', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Unknown username');
INSERT INTO public.audit_logs VALUES (214, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-23 21:27:50.743324', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (215, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-23 21:28:06.222168', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (216, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-23 21:28:08.501357', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (217, 'zydanz05', 'CSRF_REJECTED', '127.0.0.1', '2026-11-23 21:35:12.352597', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Missing or invalid CSRF on /login');
INSERT INTO public.audit_logs VALUES (218, 'zydanz05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 21:35:45.693775', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (219, 'zydanz05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 21:38:42.945715', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (220, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 21:38:52.167171', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (221, 'asdasdasdsa', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 21:39:21.324662', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Unknown username');
INSERT INTO public.audit_logs VALUES (222, 'zydanz05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-23 21:41:31.192637', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (223, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-23 21:41:40.003712', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Bad password (Attempt #10)');
INSERT INTO public.audit_logs VALUES (224, 'memeng05', 'LOCKOUT_TIER_3', '127.0.0.1', '2026-11-23 21:41:40.003712', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Locked for 72s');
INSERT INTO public.audit_logs VALUES (225, 'memeng05', 'RESET_REQUESTED', '127.0.0.1', '2026-11-23 21:42:11.097601', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (226, 'memeng05', 'RESET_REQUESTED', '127.0.0.1', '2026-11-23 21:42:33.175713', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (227, 'memeng05', 'RESET_REQUESTED', '127.0.0.1', '2026-11-23 21:42:57.167172', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (228, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-23 21:42:57.167172', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (229, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-23 21:45:13.515457', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (230, 'memeng05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-23 21:45:31.688858', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (231, 'memeng05', 'ADMIN_ACCESS_DENIED', '127.0.0.1', '2026-11-23 21:45:58.822197', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Non-admin tried opening dashboard');
INSERT INTO public.audit_logs VALUES (232, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-23 21:50:10.513987', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (233, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-23 21:50:18.670572', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (234, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-24 21:42:23.100514', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (235, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-24 21:42:38.83838', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (236, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-24 21:42:43.928824', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (237, 'zydanz05', 'EVENT_ROSTER_MANAGED', '127.0.0.1', '2026-11-24 21:42:55.852554', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin action ''remove'' on roster 4');
INSERT INTO public.audit_logs VALUES (238, 'zydanz05', 'EVENT_ROSTER_MANAGED', '127.0.0.1', '2026-11-24 21:42:57.980666', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Admin action ''remove'' on roster 5');
INSERT INTO public.audit_logs VALUES (239, 'zydanz05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-24 22:06:19.344615', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (240, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-24 22:06:27.339558', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (241, 'zydanz05', 'OTP_FAILED', '127.0.0.1', '2026-11-24 22:06:40.315972', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong OTP (1/3)');
INSERT INTO public.audit_logs VALUES (242, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-24 22:06:40.315972', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #1)');
INSERT INTO public.audit_logs VALUES (243, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-24 22:06:49.846227', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/157.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (244, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:45:52.748935', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (245, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:46:26.612906', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (246, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:46:39.61886', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (247, 'memeng05', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-25 08:46:39.61886', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (248, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-25 08:46:39.61886', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (249, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:52:18.529522', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #4)');
INSERT INTO public.audit_logs VALUES (250, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:52:31.966677', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #5)');
INSERT INTO public.audit_logs VALUES (251, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:52:48.329249', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #6)');
INSERT INTO public.audit_logs VALUES (252, 'memeng05', 'LOCKOUT_TIER_2', '127.0.0.1', '2026-11-25 08:52:48.329249', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 36s');
INSERT INTO public.audit_logs VALUES (253, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-25 08:52:48.329249', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 2 alert emailed');
INSERT INTO public.audit_logs VALUES (254, 'memeng05', 'CSRF_REJECTED', '127.0.0.1', '2026-11-25 08:53:04.308964', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Missing or invalid CSRF on /login');
INSERT INTO public.audit_logs VALUES (255, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-25 08:53:31.625705', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (256, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-25 08:54:27.363467', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (257, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:54:46.009997', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #7)');
INSERT INTO public.audit_logs VALUES (258, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:55:00.281153', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #8)');
INSERT INTO public.audit_logs VALUES (259, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:55:07.562372', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #9)');
INSERT INTO public.audit_logs VALUES (260, 'memeng05', 'LOCKOUT_TIER_3', '127.0.0.1', '2026-11-25 08:55:07.562372', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 72s');
INSERT INTO public.audit_logs VALUES (261, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-25 08:55:07.562372', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 3 alert emailed');
INSERT INTO public.audit_logs VALUES (262, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-25 08:55:15.647933', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (263, 'memeng05', 'CSRF_REJECTED', '127.0.0.1', '2026-11-25 08:55:21.376136', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Missing or invalid CSRF on /login');
INSERT INTO public.audit_logs VALUES (264, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 08:55:41.409615', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Attempt while account locked');
INSERT INTO public.audit_logs VALUES (265, 'zydanz21', 'OTP_SENT', '127.0.0.1', '2026-11-25 09:00:01.727011', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (266, ''' OR ''1''=''1', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 09:07:20.851939', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Unknown username');
INSERT INTO public.audit_logs VALUES (267, '<script>alert(1)</script>', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 09:07:56.289018', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Unknown username');
INSERT INTO public.audit_logs VALUES (268, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-25 09:08:20.274173', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (269, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-25 09:08:49.591871', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (270, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-25 09:08:51.738347', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (271, 'memeng05', 'CSRF_REJECTED', '127.0.0.1', '2026-11-25 09:10:32.76256', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Missing or invalid CSRF on /login');
INSERT INTO public.audit_logs VALUES (272, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 09:11:09.819544', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #10)');
INSERT INTO public.audit_logs VALUES (273, 'memeng05', 'LOCKOUT_TIER_3', '127.0.0.1', '2026-11-25 09:11:09.819544', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 72s');
INSERT INTO public.audit_logs VALUES (274, 'memeng05', 'RESET_REQUESTED', '127.0.0.1', '2026-11-25 09:11:31.330266', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (275, 'memeng05', 'RESET_REQUESTED', '127.0.0.1', '2026-11-25 09:12:01.273125', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (276, 'memeng05', 'RESET_REQUESTED', '127.0.0.1', '2026-11-25 09:14:07.897355', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (277, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-11-25 09:14:07.897355', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (278, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 13:55:59.911945', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (279, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-25 13:56:15.482591', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (280, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-25 13:56:29.571201', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (281, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-25 13:56:35.259451', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (282, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-25 14:21:34.636367', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (283, 'zydanz05', 'OTP_FAILED', '127.0.0.1', '2026-11-25 14:21:51.266557', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Wrong OTP (1/3)');
INSERT INTO public.audit_logs VALUES (284, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 14:21:51.266557', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Wrong Login OTP (Attempt #1)');
INSERT INTO public.audit_logs VALUES (285, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-25 14:22:11.053535', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (286, 'bennygwaps06', 'REGISTERED', '127.0.0.1', '2026-11-25 15:43:02.355623', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Account created (pending OTP verification)');
INSERT INTO public.audit_logs VALUES (287, 'bennygwaps06', 'OTP_SENT', '127.0.0.1', '2026-11-25 15:43:02.355623', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: register');
INSERT INTO public.audit_logs VALUES (288, 'bennygwaps06', 'ACCOUNT_VERIFIED', '127.0.0.1', '2026-11-25 15:43:22.885557', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Registration OTP verified');
INSERT INTO public.audit_logs VALUES (289, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:43:44.76362', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (290, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:43:57.349388', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (291, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:44:11.857659', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (292, 'bennygwaps06', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-25 15:44:11.857659', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (293, 'bennygwaps06', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-25 15:44:11.857659', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (294, 'bennygwaps06', 'RESET_REQUESTED', '127.0.0.1', '2026-11-25 15:45:30.823171', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (295, 'bennygwaps06', 'OTP_SENT', '127.0.0.1', '2026-11-25 15:45:30.823171', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (296, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:47:01.549917', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #4)');
INSERT INTO public.audit_logs VALUES (297, 'bennygwaps06', 'RESET_REQUESTED', '127.0.0.1', '2026-11-25 15:47:26.510951', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (298, 'bennygwaps06', 'OTP_SENT', '127.0.0.1', '2026-11-25 15:47:26.510951', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (299, 'zydanz21', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:48:27.489666', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (300, 'zydanz21', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:48:43.037483', 3, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (301, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:50:20.740887', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #5)');
INSERT INTO public.audit_logs VALUES (302, 'bennygwaps06', 'RESET_REQUESTED', '127.0.0.1', '2026-11-25 15:50:46.987663', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (303, 'bennygwaps06', 'OTP_SENT', '127.0.0.1', '2026-11-25 15:50:46.987663', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (304, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:51:14.736044', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #11)');
INSERT INTO public.audit_logs VALUES (305, 'memeng05', 'LOCKOUT_TIER_3', '127.0.0.1', '2026-11-25 15:51:14.736044', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 72s');
INSERT INTO public.audit_logs VALUES (306, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 15:55:21.721365', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #12)');
INSERT INTO public.audit_logs VALUES (307, 'memeng05', 'LOCKOUT_TIER_3', '127.0.0.1', '2026-11-25 15:55:21.721365', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 72s');
INSERT INTO public.audit_logs VALUES (308, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 16:03:19.592261', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #13)');
INSERT INTO public.audit_logs VALUES (309, 'memeng05', 'LOCKOUT_TIER_3', '127.0.0.1', '2026-11-25 16:03:19.592261', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 72s');
INSERT INTO public.audit_logs VALUES (310, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-25 16:05:54.498925', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (311, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-11-25 16:06:12.87833', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (312, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 08:31:19.053816', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (313, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 08:31:40.971326', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (314, 'bennygwaps06', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-26 08:31:40.971326', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (315, 'bennygwaps06', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-26 08:31:40.971326', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (316, 'bennygwaps06', 'RESET_REQUESTED', '127.0.0.1', '2026-11-26 08:32:06.932162', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Question selected: auth_q1_hash');
INSERT INTO public.audit_logs VALUES (317, 'bennygwaps06', 'OTP_SENT', '127.0.0.1', '2026-11-26 08:32:06.932162', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (318, 'bennygwaps06', 'PASSWORD_CHANGED', '127.0.0.1', '2026-11-26 08:32:46.046801', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password reset completed');
INSERT INTO public.audit_logs VALUES (319, 'bennygwaps06', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-26 08:32:46.046801', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password changed alert emailed');
INSERT INTO public.audit_logs VALUES (320, 'bennygwaps06', 'OTP_SENT', '127.0.0.1', '2026-11-26 08:33:18.66522', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (321, 'bennygwaps06', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-26 08:33:37.448136', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (322, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 08:38:07.950541', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (323, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-26 08:38:26.162692', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (324, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-26 08:38:49.32581', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (325, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-11-26 08:38:51.878953', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (326, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 08:42:36.610458', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (327, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 08:42:49.239421', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (328, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 08:42:58.450624', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (329, 'memeng05', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-26 08:42:58.450624', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (330, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-26 08:42:58.450624', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (331, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 11:24:33.130407', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #4)');
INSERT INTO public.audit_logs VALUES (332, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 11:24:58.119106', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #5)');
INSERT INTO public.audit_logs VALUES (333, 'memeng05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 11:25:08.856461', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #6)');
INSERT INTO public.audit_logs VALUES (334, 'memeng05', 'LOCKOUT_TIER_2', '127.0.0.1', '2026-11-26 11:25:08.856461', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 36s');
INSERT INTO public.audit_logs VALUES (335, 'memeng05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-26 11:25:08.856461', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 2 alert emailed');
INSERT INTO public.audit_logs VALUES (336, 'memeng05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-26 11:26:20.584326', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (337, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 11:26:42.02067', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (338, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 11:26:56.548167', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (339, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-11-26 11:27:15.381322', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (340, 'zydanz05', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-11-26 11:27:15.381322', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (341, 'zydanz05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-11-26 11:27:15.381322', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (342, 'zydanz05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-11-26 11:27:49.201704', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (343, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-11-26 11:28:10.279322', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (344, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-11-26 11:28:31.688446', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (345, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-12-04 21:49:47.294405', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (346, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-12-04 21:50:14.269229', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (347, 'zydanz05', 'LOGIN_FAILED', '127.0.0.1', '2026-12-04 21:50:32.960303', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (348, 'zydanz05', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-12-04 21:50:32.960303', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (349, 'zydanz05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-12-04 21:50:32.960303', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (350, 'zydanz05', 'CAPTCHA_FAILED', '127.0.0.1', '2026-12-04 21:51:37.644662', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /forgot-password');
INSERT INTO public.audit_logs VALUES (351, 'zydanz05', 'RESET_REQUESTED', '127.0.0.1', '2026-12-04 21:52:09.029417', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Question selected: auth_q6_hash');
INSERT INTO public.audit_logs VALUES (352, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-12-04 21:52:09.029417', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: reset');
INSERT INTO public.audit_logs VALUES (353, 'zydanz05', 'PASSWORD_CHANGED', '127.0.0.1', '2026-12-04 21:53:36.350003', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password reset completed');
INSERT INTO public.audit_logs VALUES (354, 'zydanz05', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-12-04 21:53:36.350003', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password changed alert emailed');
INSERT INTO public.audit_logs VALUES (355, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-12-04 21:53:56.723194', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (356, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-12-04 21:54:09.089358', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (357, 'zydanz05', 'ADMIN_VIEWED_DASHBOARD', '127.0.0.1', '2026-12-04 21:57:35.836385', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Admin opened security monitor');
INSERT INTO public.audit_logs VALUES (358, 'memeng05', 'OTP_SENT', '127.0.0.1', '2026-12-04 22:15:56.716898', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (359, 'memeng05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-12-04 22:16:11.666035', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (360, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-12-04 22:22:14.499744', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (361, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-12-04 22:22:27.228534', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (362, 'zydanz05', 'EVENT_UPDATED', '127.0.0.1', '2026-12-04 22:23:05.62872', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Updated event ID 1');
INSERT INTO public.audit_logs VALUES (363, 'memeng05', 'EVENT_APPLIED', '127.0.0.1', '2026-12-04 22:23:12.311174', 2, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Applied to event 1 as requested');
INSERT INTO public.audit_logs VALUES (364, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-12-04 22:29:07.358908', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #1)');
INSERT INTO public.audit_logs VALUES (365, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-12-04 22:29:37.617436', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #2)');
INSERT INTO public.audit_logs VALUES (366, 'bennygwaps06', 'LOGIN_FAILED', '127.0.0.1', '2026-12-04 22:29:53.663678', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Bad password (Attempt #3)');
INSERT INTO public.audit_logs VALUES (367, 'bennygwaps06', 'LOCKOUT_TIER_1', '127.0.0.1', '2026-12-04 22:29:53.663678', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Locked for 18s');
INSERT INTO public.audit_logs VALUES (368, 'bennygwaps06', 'ALERT_EMAIL_SENT', '127.0.0.1', '2026-12-04 22:29:53.663678', 4, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Lockout Tier 1 alert emailed');
INSERT INTO public.audit_logs VALUES (369, 'bennygwaps06', 'CAPTCHA_FAILED', '127.0.0.1', '2026-12-04 22:31:00.307309', NULL, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Invalid or missing CAPTCHA on /login');
INSERT INTO public.audit_logs VALUES (370, 'zydanz05', 'OTP_SENT', '127.0.0.1', '2026-12-04 22:33:49.624576', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: login');
INSERT INTO public.audit_logs VALUES (371, 'zydanz05', 'LOGIN_SUCCESS', '127.0.0.1', '2026-12-04 22:35:22.29133', 1, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Password and Login OTP verified');
INSERT INTO public.audit_logs VALUES (372, 'minggay09', 'REGISTERED', '127.0.0.1', '2026-12-04 23:14:36.437163', 5, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Account created (pending OTP verification)');
INSERT INTO public.audit_logs VALUES (373, 'minggay09', 'OTP_SENT', '127.0.0.1', '2026-12-04 23:14:36.437163', 5, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Purpose: register');
INSERT INTO public.audit_logs VALUES (374, 'minggay09', 'ACCOUNT_VERIFIED', '127.0.0.1', '2026-12-04 23:14:46.890129', 5, 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/158.0.0.0 Safari/537.36', 'Registration OTP verified');


--
-- Data for Name: event_notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.event_notifications VALUES (1, 3, 1, 'Event Duty Assignment Request', 'You have been requested to be assigned to ''CEIT LSG Days'' as a requested medic. Please accept or decline.', false, '2026-11-22 20:56:36.163626');
INSERT INTO public.event_notifications VALUES (3, 3, 1, 'Removed from Event Roster', 'You have been removed from ''CEIT LSG Days''.', false, '2026-11-24 21:42:57.980666');
INSERT INTO public.event_notifications VALUES (2, 2, 1, 'Removed from Event Roster', 'You have been removed from ''CEIT LSG Days''.', true, '2026-11-24 21:42:55.852554');
INSERT INTO public.event_notifications VALUES (4, 1, 1, 'New Event Application', 'Nelson Lingon (memeng05) applied to ''CEIT LSG Days'' as a requested medic.', true, '2026-12-04 22:23:12.311174');


--
-- Data for Name: event_roster; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.event_roster VALUES (1, 1, 1, 'requested', 'rejected', '2026-11-17 12:21:56.644465');
INSERT INTO public.event_roster VALUES (6, 1, 2, 'requested', 'pending_admin', '2026-12-04 22:23:12.311174');


--
-- Data for Name: events; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.events VALUES (1, 'CEIT LSG Days', 'CEIT LSG', 'CEIT LSG 3 Days event on Campus Gym', 10, '2026-12-17 08:00:00', '2026-12-05 23:59:00', 1, '2026-11-17 12:16:17.055942', NULL);


--
-- Data for Name: ip_blocks; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: otps; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.otps VALUES (28, 1, 'login', '$2b$12$eGii5s1/EJDZ1eGnHlCVoeaUpV5AeZX1WysLVQJ7fDvr/V/EU48k6', '2026-11-20 20:50:47.712387', 0, true, '2026-11-20 20:45:47.042936');
INSERT INTO public.otps VALUES (29, 1, 'login', '$2b$12$gbF.oJlS9ZCtGZAjRGsgBuU/0q8e8cHsHx26RtjQFTgqyXWNBnKLm', '2026-11-22 08:19:45.323622', 0, true, '2026-11-22 08:14:44.606751');
INSERT INTO public.otps VALUES (30, 1, 'login', '$2b$12$WagyYMoYtxcXIHNyCr5FGOm6Jp4IFvmbqI1umqnz8A0/0fZjSq7sC', '2026-11-22 08:25:48.822033', 0, true, '2026-11-22 08:20:48.215692');
INSERT INTO public.otps VALUES (31, 2, 'login', '$2b$12$sh5sI8E81U6E2Icm8mcSmuCirGpJwaA1sntlYdzZsBInxuxvXJmFu', '2026-11-22 08:39:29.710993', 0, true, '2026-11-22 08:34:29.101491');
INSERT INTO public.otps VALUES (32, 3, 'register', '$2b$12$4Q3MWVGVRubzNxfgQaT1M.n1mNEF6ZQHKevZKW801bpZJe6M7kPp.', '2026-11-22 08:53:44.651479', 0, true, '2026-11-22 08:48:42.593398');
INSERT INTO public.otps VALUES (33, 3, 'login', '$2b$12$6wUuWJ5Q3tcmq.xp5bavWuhZiVk7M6lW82zw7xi1CK22WFDRyrtm6', '2026-11-22 08:55:01.466029', 0, true, '2026-11-22 08:50:00.677329');
INSERT INTO public.otps VALUES (34, 1, 'login', '$2b$12$XgpdnmRD6EoZl1qphLl6yemfkzyq6KDcDmE1b6oH1b1t27wcaErdK', '2026-11-22 10:18:53.73239', 0, true, '2026-11-22 10:13:52.840977');
INSERT INTO public.otps VALUES (35, 1, 'login', '$2b$12$83Lv2PZDd3/7gdTT95.vnuts/veoUNZZPU7rZEPJRqo198hpFXCCC', '2026-11-22 12:53:17.27367', 0, true, '2026-11-22 12:48:16.301121');
INSERT INTO public.otps VALUES (16, 1, 'register', '$2b$12$vbZc4Qj/b2NHHtzZV2T6U.cb1wJnZtPglqNL2IakmYm0mIcaDSvD.', '2026-11-15 11:15:18.475273', 0, true, '2026-11-15 11:10:18.261991');
INSERT INTO public.otps VALUES (17, 1, 'login', '$2b$12$W3.giN/tKmQqnr3yR4BtIO6q8Apf732G88Y1/Dxj2FJJ30V9cTi7y', '2026-11-15 11:17:38.227796', 0, true, '2026-11-15 11:12:37.80645');
INSERT INTO public.otps VALUES (18, 1, 'login', '$2b$12$E.hocrGbPPclr3E6JV0hzuvQTas24NdsLgpz3RTFxcnI8S/FGnhc2', '2026-11-15 11:18:33.928793', 0, true, '2026-11-15 11:13:33.511032');
INSERT INTO public.otps VALUES (19, 1, 'login', '$2b$12$PX4UaqGKxYckw.mFqOOFmOuxI7/SybCewKyRVYXueKneSPMc5eRe6', '2026-11-15 11:19:45.315367', 0, true, '2026-11-15 11:14:44.894202');
INSERT INTO public.otps VALUES (20, 1, 'login', '$2b$12$Me.Lpk4/MRANAcDPweuFqOILHhX/MotacXAbnnDOb4OV1wIpOY/Ie', '2026-11-15 19:20:34.013496', 0, true, '2026-11-15 19:15:33.07904');
INSERT INTO public.otps VALUES (21, 1, 'reset', '$2b$12$auxrOt7hT251NEJQaJDnFu6zLX3NWS5OyjX/wUphBiYZLoGngQ5nS', '2026-11-17 11:33:34.053488', 0, true, '2026-11-17 11:28:33.225082');
INSERT INTO public.otps VALUES (22, 1, 'login', '$2b$12$CLfFZx8.domj7i.VdAYMruOGbaLIW3jPMsure.axZVGrV8poNYKw.', '2026-11-17 11:34:41.330963', 0, true, '2026-11-17 11:29:40.548676');
INSERT INTO public.otps VALUES (23, 1, 'login', '$2b$12$.7dnKpgFgf9PbHkuyDGLl..bYRyMgsdyCR9qjc6BRNbKlNeMIdCNu', '2026-11-17 11:43:45.75353', 0, true, '2026-11-17 11:38:45.147711');
INSERT INTO public.otps VALUES (24, 1, 'login', '$2b$12$y34KNYlA2MhaWtDIjYBmPeVAh1tV1OzPHh1ZyXXaFvAo9hH.dWR5y', '2026-11-17 12:08:00.286764', 0, true, '2026-11-17 12:02:59.651696');
INSERT INTO public.otps VALUES (25, 1, 'login', '$2b$12$lsyETjLN6JicSmakGY.PE.Dr34yMOkQqGBYpKC8yXyEnoQZm4PB0u', '2026-11-17 13:02:16.27548', 0, true, '2026-11-17 12:57:15.359578');
INSERT INTO public.otps VALUES (26, 2, 'register', '$2b$12$5GIE7t9aN1PITMnq4PCCQOJMjhZ5K2Ckeu.xjOhYK5yM1zAIS6jO6', '2026-11-20 20:40:05.581983', 0, true, '2026-11-20 20:35:05.17251');
INSERT INTO public.otps VALUES (27, 2, 'login', '$2b$12$UNdY.cxfAq0yxbIeauoxvuxsyU8D0WTWejGE3nllkAG2UGnUiqJ.u', '2026-11-20 20:41:03.486173', 0, true, '2026-11-20 20:36:02.859992');
INSERT INTO public.otps VALUES (36, 1, 'login', '$2b$12$lBmXE5BJmBOpjFZ45JR5LOSQ1lt3kd6rqNegw4Z8x/Pj/zKc0uZ8K', '2026-11-22 12:54:58.768712', 0, true, '2026-11-22 12:49:57.980917');
INSERT INTO public.otps VALUES (37, 2, 'login', '$2b$12$Ye6XBtvHPEgXLFOgKmjp8uLLmsuwuTL6cWOEEEcD794MaYsbZo9u6', '2026-11-22 12:57:21.061276', 0, true, '2026-11-22 12:52:20.274768');
INSERT INTO public.otps VALUES (38, 3, 'login', '$2b$12$tPA1vn4Xs1H9BMqCkMV86e4zwC./Q0eqgE2J3dURL2EVhyLx5QgUq', '2026-11-22 12:58:09.363541', 1, true, '2026-11-22 12:53:08.568692');
INSERT INTO public.otps VALUES (39, 1, 'login', '$2b$12$saqvwYRPcsh8gqR1C1WasOhIJ9eP8bZ1I1te0/EFVCGq.qMs.2wGm', '2026-11-22 21:00:38.592413', 0, true, '2026-11-22 20:55:37.875577');
INSERT INTO public.otps VALUES (40, 1, 'login', '$2b$12$OY.EClxdiNiipIeaJ7UFFuU1SBZuA4h066Q8f.KMsx0wL3T45PqIC', '2026-11-22 21:00:44.157741', 0, true, '2026-11-22 20:55:43.543488');
INSERT INTO public.otps VALUES (42, 1, 'login', '$2b$12$tVUwha0zZYr2nRksGu3.6ujJdO0JwUB2KvztSWAcBNEPliqPtIpia', '2026-11-23 15:47:14.697819', 0, true, '2026-11-23 15:42:13.908435');
INSERT INTO public.otps VALUES (48, 1, 'login', '$2b$12$0qbRdJ00g29/lPZe3trAfeRIOCI.kLPmPasleaVlK/Y7i1LwVuVrm', '2026-11-23 21:55:11.306204', 0, true, '2026-11-23 21:50:10.513987');
INSERT INTO public.otps VALUES (43, 1, 'login', '$2b$12$B0j46IqnyDxayjuVdU727u4fXXnBfms0pxtsheMbue7cZGiqu7DG6', '2026-11-23 15:58:10.88634', 3, true, '2026-11-23 15:53:10.102468');
INSERT INTO public.otps VALUES (44, 1, 'login', '$2b$12$zxipiGSYuxnVUxSPkBkG5ui2L/JSxArF75xgeIuCyhi1r4Ctf0/tu', '2026-11-23 16:00:01.964207', 0, true, '2026-11-23 15:55:01.187277');
INSERT INTO public.otps VALUES (45, 1, 'login', '$2b$12$IZtKSRRRf9Ks.pCgh1bYt.IwrtfjmZsDiOQXEpQXLmUPuQ4YMC8lG', '2026-11-23 21:32:51.657942', 0, true, '2026-11-23 21:27:50.743324');
INSERT INTO public.otps VALUES (46, 2, 'reset', '$2b$12$8ZwZBggN1Zi2I5QgMZ19tegdUAIbwEpdIxHaIbkvuQJLfjoRYRiQa', '2026-11-23 21:47:57.932196', 0, true, '2026-11-23 21:42:57.167172');
INSERT INTO public.otps VALUES (41, 2, 'login', '$2b$12$HhgTIkVPEzS0oSU8KCeqDOsEHvlxv3OQOTWoEDBRo0rQLPBc1F0zy', '2026-11-23 15:25:44.849072', 0, true, '2026-11-23 15:20:44.2355');
INSERT INTO public.otps VALUES (47, 2, 'login', '$2b$12$p0zXjVHJUL88c9BB2h5OveKZhnBKgZLY0zPjEU51WQhaWvdSlTl4m', '2026-11-23 21:50:14.301793', 0, true, '2026-11-23 21:45:13.515457');
INSERT INTO public.otps VALUES (49, 1, 'login', '$2b$12$mMu8Dt2iBCrNuvkM.RaVz.aFQTB51EL4lPA1Jo4ya5fXpWsqVu/Gy', '2026-11-24 21:47:24.095661', 0, true, '2026-11-24 21:42:23.100514');
INSERT INTO public.otps VALUES (59, 4, 'reset', '$2b$12$OtnQ6tI3XfJMWGG.4umOh.wH2TNW4aveeVP2O8r31tUqR1bM6XjfS', '2026-11-25 15:52:27.305693', 0, true, '2026-11-25 15:47:26.510951');
INSERT INTO public.otps VALUES (50, 1, 'login', '$2b$12$Z2g5WDSPXuN8aszLVNyhVu9vfvwLZ7XQQilpBlYNq.JmdQ/6u4nYu', '2026-11-24 22:11:28.117419', 1, true, '2026-11-24 22:06:27.339558');
INSERT INTO public.otps VALUES (52, 3, 'login', '$2b$12$vppLfRDHMLtxhGafbvzAJuoK/GWumKSml8tAiJqxd0I89UzU41Gq2', '2026-11-25 09:05:02.504828', 0, false, '2026-11-25 09:00:01.727011');
INSERT INTO public.otps VALUES (53, 1, 'login', '$2b$12$lL.NscKf8STDiUDoGaz8jeMKeNFxE2EWvobbr4Cs5rotHPTP3Ic8i', '2026-11-25 09:13:21.072971', 0, true, '2026-11-25 09:08:20.274173');
INSERT INTO public.otps VALUES (54, 2, 'reset', '$2b$12$uvj5d0nFjMy17pcVTS9I8uTCC9jp5lcwVJbTOqng0j1ZKZS/TOYQe', '2026-11-25 09:19:08.499961', 0, true, '2026-11-25 09:14:07.897355');
INSERT INTO public.otps VALUES (55, 1, 'login', '$2b$12$w1Q/NwaemJ4TS.3Rlpt8j.LjBWKYxcAcy1O1DxmPsOGIxhABHIFiq', '2026-11-25 14:01:16.315964', 0, true, '2026-11-25 13:56:15.482591');
INSERT INTO public.otps VALUES (56, 1, 'login', '$2b$12$eltC08g1mhEY7JNvWHSdyePKTHaevPSXblFqgsqMRfmi19Am/T4Le', '2026-11-25 14:26:35.340395', 1, true, '2026-11-25 14:21:34.636367');
INSERT INTO public.otps VALUES (57, 4, 'register', '$2b$12$6k4KjD8PmVXXwf9bnLcq1eHzcdnqyb8pf3/EdeSSGhyBCYiV2QSxq', '2026-11-25 15:48:04.394457', 0, true, '2026-11-25 15:43:02.355623');
INSERT INTO public.otps VALUES (58, 4, 'reset', '$2b$12$03roCzvl7h8Nti6neJJGvupZmbJR9Txjk1GjVmDU1RRzc83NMjzNG', '2026-11-25 15:50:31.623611', 0, true, '2026-11-25 15:45:30.823171');
INSERT INTO public.otps VALUES (60, 4, 'reset', '$2b$12$bA7FwKf18OXw/Xx6Wp2HJuO8HgGFifZNVoSI4dXCY2E87COg/wJOO', '2026-11-25 15:55:47.78239', 0, true, '2026-11-25 15:50:46.987663');
INSERT INTO public.otps VALUES (61, 4, 'reset', '$2b$12$bLcRGMyE5r8kwzkkBOCEPO/G.YY5nKe3N9Ww2nN0nvC420brh3596', '2026-11-26 08:37:07.789159', 0, true, '2026-11-26 08:32:06.932162');
INSERT INTO public.otps VALUES (62, 4, 'login', '$2b$12$nzmVOvBldDbgek7QULrfd.DKj/63qIpYuO92bbPNLz2EeXdD2s3pa', '2026-11-26 08:38:19.438782', 0, true, '2026-11-26 08:33:18.66522');
INSERT INTO public.otps VALUES (63, 1, 'login', '$2b$12$87UYA4CqIjvDyzu/I24Y3OM8K37iNe8ojqk1PSaGLi/iTsoG0k0oK', '2026-11-26 08:43:26.954897', 0, true, '2026-11-26 08:38:26.162692');
INSERT INTO public.otps VALUES (64, 1, 'login', '$2b$12$FOyzIUPWjFthAUGrdS4c.e3wvtR33kXQaFWqu7MbB1K1w4PqX6YTS', '2026-11-26 11:33:11.111609', 0, true, '2026-11-26 11:28:10.279322');
INSERT INTO public.otps VALUES (65, 1, 'reset', '$2b$12$SQ023DdbUAB3Wcw6KzxADeWL3YLGS3wgefeB9N1YVCtvQ06zh9OUC', '2026-12-04 21:57:09.870276', 0, true, '2026-12-04 21:52:09.029417');
INSERT INTO public.otps VALUES (66, 1, 'login', '$2b$12$xAlSKj3qeRgAg8JC/u0/8e2OLWzHqnQrgFupOGWu/7Gt7Mlyf/dnS', '2026-12-04 21:58:57.163114', 0, true, '2026-12-04 21:53:56.723194');
INSERT INTO public.otps VALUES (51, 2, 'login', '$2b$12$.trfMOgQoNcD7OMM.Tr1venf7i.HVvf3srO91IPGfeFtJcEHlww3a', '2026-11-25 08:58:32.44379', 0, true, '2026-11-25 08:53:31.625705');
INSERT INTO public.otps VALUES (67, 2, 'login', '$2b$12$WsJ64lL3h8snMYfUkv2TzOVB6zXo0BD08vdldPCX7FOEE/4U7YXvi', '2026-12-04 22:20:57.319821', 0, true, '2026-12-04 22:15:56.716898');
INSERT INTO public.otps VALUES (68, 1, 'login', '$2b$12$2UjOl6Cjaz5Fl8MbQY7Dy.Fs1apQTelp.f5mdBqK/BB86ddcZKebm', '2026-12-04 22:27:15.114601', 0, true, '2026-12-04 22:22:14.499744');
INSERT INTO public.otps VALUES (69, 1, 'login', '$2b$12$yarhihj6f.M5HnBo2wzkyep4IWoSBBrE6MCZ3xCsHK2skHmwyBEpy', '2026-12-04 22:38:50.228867', 0, true, '2026-12-04 22:33:49.624576');
INSERT INTO public.otps VALUES (70, 5, 'register', '$2b$12$BVtReYzoanY6DHzkk1D3tO8Hnq4JfUQwMel3asaP6d362gMcN9sZa', '2026-12-04 23:19:37.648375', 0, true, '2026-12-04 23:14:36.437163');


--
-- Data for Name: password_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.password_history VALUES (4, 1, '$2b$12$zc8CsrCrbZZDVlPhxJqCruUyn/ueGthggviCtkok00OlUq2www7Hu', '2026-11-15 11:10:18.261991');
INSERT INTO public.password_history VALUES (5, 1, '$2b$12$r2nR8trWZbpSK0UtIs.KLeGhtehPmMWhuQIDXNB185iTHrU3C5fvC', '2026-11-17 11:29:05.546314');
INSERT INTO public.password_history VALUES (6, 2, '$2b$12$hrNJczRJanI/59c5s0BiH.DC956izysd/6hMsgIhPDCkXh49UjVcu', '2026-11-20 20:35:05.17251');
INSERT INTO public.password_history VALUES (7, 3, '$2b$12$nzl8jIQsoZw3Gkc8zNIrduVuurZwBXJfDElwmYuBtMwdHupbFQuey', '2026-11-22 08:48:42.593398');
INSERT INTO public.password_history VALUES (8, 4, '$2b$12$7SgqE.Jy.Ca3kj/e.qkVfOSBW/0ZewsD/HHXDw/QKd5/fAq.1h6GG', '2026-11-25 15:43:02.355623');
INSERT INTO public.password_history VALUES (9, 4, '$2b$12$Ji2ZiRU..4V3G0FJFt24wemS3if2D/HhjgDBoiOtl8gS00oyIbgo6', '2026-11-26 08:32:46.046801');
INSERT INTO public.password_history VALUES (10, 1, '$2b$12$CsvUW7MqjCc1cR0R19.I/.jpFYE9G3991D4CTVKGaHueNAUK4TEZ6', '2026-12-04 21:53:36.350003');
INSERT INTO public.password_history VALUES (11, 5, '$2b$12$yucQ3Ua56jj5QdVBK3t6qe.394Oo/Wsw6fbTBdGXNYEpO6uPIhxN.', '2026-12-04 23:14:36.437163');


--
-- Data for Name: security_flags; Type: TABLE DATA; Schema: public; Owner: postgres
--



--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

INSERT INTO public.users VALUES (3, '2024-0103', 'John', 'Y', 'Batasan', '', '2006-06-12', 'CEIT', 'BS CpE', '2nd Year', 'Purok 5', 'Buhang', 'Magallanes', 'Agusan del Norte', 'Philippines', '8604', 'zydanz092105@gmail.com', 'JO HN', '09709543266', '09917621145', 'First Aid, Logistics', NULL, '', 'zydanz21', '$2b$12$nzl8jIQsoZw3Gkc8zNIrduVuurZwBXJfDElwmYuBtMwdHupbFQuey', '$2b$12$AOqHuZSwnXG/eLeXbrxJx.VNiOsIJNO9D834PaQaA7FKc3OullB8S', '$2b$12$XBLBx6agccylFZaoLMCowuT8UIGukYV989mfeo7YIbH8S6Fkevmr.', '$2b$12$P9G6847h5ShoxctfC6e5CO29be9el.gsW3gAFmgaufMVDWPo1TZCG', '2026-11-22 08:48:44.232032', 'user', true, 0, NULL, '2026-11-22 08:48:42.593398', NULL);
INSERT INTO public.users VALUES (2, '24112345', 'Nelson', 'P', 'Lingon', '', '2007-05-23', 'CEIT', 'BSIT', '2nd Year', 'P-3', 'Poblacion', 'Magallanes', 'Agusan del Norte', 'Philippines', '8604', 'memengsongkaban@gmail.com', NULL, '09917621145', '09639695675', 'First Aid, Basic Life Support', NULL, '', 'memeng05', '$2b$12$hrNJczRJanI/59c5s0BiH.DC956izysd/6hMsgIhPDCkXh49UjVcu', '$2b$12$HT/jO.jdHhJDttrT535N2.BuX7p.HLIN3U1IpyFPbdYyUt4W87XpK', '$2b$12$4lC3pCPL3Hfj38jwlTQCNe9zh6y2SvhWyM8wyW7E7IOFgMQ5r.V16', '$2b$12$pJ7SUL.YvM//IbqTMn0lEOV.02TUyO0esoXU48OF/jLT37grGKgI.', '2026-11-20 20:35:05.1643', 'user', true, 0, NULL, '2026-11-20 20:35:05.17251', NULL);
INSERT INTO public.users VALUES (4, '2024-0107', 'Benedict', 'A', 'Mendoza', '', '2006-05-23', 'CEIT', 'BSIT', '2nd Year', 'Purok 3', 'Marcos', 'Magallanes', 'Agusan del Norte', 'Philippines', '8604', 'dominicbenedictmendoza@gmail.com', 'Ben Mendoza', '09639695623', '09917631156', 'First Aid, Basic Life Support', '2024-05-26', 'rwE6BiI+LtzyvNpapke12bgS7c8s6x4/U0Y+uglnEEz4qA==', 'bennygwaps06', '$2b$12$Ji2ZiRU..4V3G0FJFt24wemS3if2D/HhjgDBoiOtl8gS00oyIbgo6', '$2b$12$lBkB30FN0f6i4IwT45E.E.GE9PIzy5ShF2AF.Mt99C3B6LEyDJo9S', '$2b$12$rrbxnrmVAygRq0xuZ6H4TOSBXmMe7kxDlh3aofSumvQr6SvblcK9C', '$2b$12$CfQeBdJTx9f9bKSF1iH/Reo2G/pu2BDB4ivcXWzJnfiMEuium6x5G', '2026-11-25 15:43:03.931085', 'user', true, 3, '2026-12-04 22:30:11.96783', '2026-11-25 15:43:02.355623', NULL);
INSERT INTO public.users VALUES (1, '24101038', 'Zydane Angelo', 'B.', 'Adanza', '', '2005-09-21', 'CEIT', 'BSIT', '3rd Year', 'P8', 'Sto. Rosario', 'Magallanes', 'Agusan del Norte', 'Philippines', '8604', 'zydaneadanza05@gmail.com', 'Zydane Adanza', '09639695675', '09639695675', 'First Aid, Basic Life Support, Logistics, Relief Distribution', '2024-05-26', 'v5QkPC9vSSU144+WroXcwLtct7OT5qGTX5yKfRBUlVEzG6n25g==', 'zydanz05', '$2b$12$CsvUW7MqjCc1cR0R19.I/.jpFYE9G3991D4CTVKGaHueNAUK4TEZ6', '$2b$12$r062pqdR9.Q80OAtI3rWnujZuI.rD9OlN8SEcIF/TIhZb/7qstqUG', '$2b$12$hT.HLius5J4Uvl64DcRZgeg1ax/AG/vy3e1h4dIWDQSlKRw6lTac.', '$2b$12$c/cB8hylbjGFOymgadB0AexwlzLHoLp.LnLB8qKJqg4kUd6bw1JwG', '2026-11-15 11:10:18.260131', 'admin', true, 0, NULL, '2026-11-15 11:10:18.261991', NULL);
INSERT INTO public.users VALUES (5, '2026-2009', 'Minngay', 'C', 'Songkaban', '', '2006-04-13', 'CEIT', 'BSIT', '1st Year', 'Cuenca Avenue St', 'Poblacion', 'Magallanes', 'Agusan del Norte', 'Philippines', '8604', 'jeziel041329@gmail.cm', NULL, '09639695624', '09917621145', 'First Aid, Basic Life Support, Logistics', NULL, '', 'minggay09', '$2b$12$yucQ3Ua56jj5QdVBK3t6qe.394Oo/Wsw6fbTBdGXNYEpO6uPIhxN.', '$2b$12$9rJfdp1HTvKVH2EF.CFYBeaFwM7GwmEcp3oa1yT3TNVRtd875pxK6', '$2b$12$rJosFdaCHUBmeP7dSZSJQ.QXwXmDrQ4vW.vjxG6rZ21uYV5fL41uG', '$2b$12$ePgHLpbhlWy00.11V5p5cOJFbGoJS.wAd1hTBKrakVAloorVSgBwW', '2026-12-04 23:14:37.3752', 'user', true, 0, NULL, '2026-12-04 23:14:36.437163', NULL);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 374, true);


--
-- Name: event_notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.event_notifications_id_seq', 4, true);


--
-- Name: event_roster_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.event_roster_id_seq', 6, true);


--
-- Name: events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.events_id_seq', 1, true);


--
-- Name: ip_blocks_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.ip_blocks_id_seq', 1, false);


--
-- Name: otps_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.otps_id_seq', 70, true);


--
-- Name: password_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.password_history_id_seq', 11, true);


--
-- Name: security_flags_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.security_flags_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 5, true);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: event_notifications event_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_notifications
    ADD CONSTRAINT event_notifications_pkey PRIMARY KEY (id);


--
-- Name: event_roster event_roster_event_id_user_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_roster
    ADD CONSTRAINT event_roster_event_id_user_id_key UNIQUE (event_id, user_id);


--
-- Name: event_roster event_roster_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_roster
    ADD CONSTRAINT event_roster_pkey PRIMARY KEY (id);


--
-- Name: events events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_pkey PRIMARY KEY (id);


--
-- Name: ip_blocks ip_blocks_ip_address_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ip_blocks
    ADD CONSTRAINT ip_blocks_ip_address_key UNIQUE (ip_address);


--
-- Name: ip_blocks ip_blocks_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ip_blocks
    ADD CONSTRAINT ip_blocks_pkey PRIMARY KEY (id);


--
-- Name: otps otps_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.otps
    ADD CONSTRAINT otps_pkey PRIMARY KEY (id);


--
-- Name: password_history password_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_history
    ADD CONSTRAINT password_history_pkey PRIMARY KEY (id);


--
-- Name: security_flags security_flags_pattern_target_flag_date_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.security_flags
    ADD CONSTRAINT security_flags_pattern_target_flag_date_key UNIQUE (pattern, target, flag_date);


--
-- Name: security_flags security_flags_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.security_flags
    ADD CONSTRAINT security_flags_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_id_number_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_id_number_key UNIQUE (id_number);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: idx_event_notifications_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_event_notifications_user ON public.event_notifications USING btree (recipient_user_id, created_at DESC);


--
-- Name: event_notifications event_notifications_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_notifications
    ADD CONSTRAINT event_notifications_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.events(id) ON DELETE CASCADE;


--
-- Name: event_notifications event_notifications_recipient_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_notifications
    ADD CONSTRAINT event_notifications_recipient_user_id_fkey FOREIGN KEY (recipient_user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: event_roster event_roster_event_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_roster
    ADD CONSTRAINT event_roster_event_id_fkey FOREIGN KEY (event_id) REFERENCES public.events(id) ON DELETE CASCADE;


--
-- Name: event_roster event_roster_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.event_roster
    ADD CONSTRAINT event_roster_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: events events_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.events
    ADD CONSTRAINT events_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict h4Vk3h0l3GUywMYAtHZ8vrbYAHRodi4h99IWqTEL91uFOpKT3vpEf2sLG36faxg

