--
-- PostgreSQL database dump
--

\restrict xuaxt4wYqytUfFO6LQhyzHMr5QZBlcoD6j0GBwOkxaJphcdjagUhfj62bsekC5M

-- Dumped from database version 14.24
-- Dumped by pg_dump version 14.24

-- Started on 2026-11-19 15:17:09

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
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
-- TOC entry 214 (class 1259 OID 32880)
-- Name: email_otps; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.email_otps (
    id integer NOT NULL,
    email character varying(255) NOT NULL,
    purpose character varying(20) NOT NULL,
    code_hash character varying(255) NOT NULL,
    attempts integer NOT NULL,
    used boolean NOT NULL,
    created_at timestamp with time zone NOT NULL,
    expires_at timestamp with time zone NOT NULL
);


--
-- TOC entry 213 (class 1259 OID 32879)
-- Name: email_otps_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.email_otps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 3331 (class 0 OID 0)
-- Dependencies: 213
-- Name: email_otps_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.email_otps_id_seq OWNED BY public.email_otps.id;


--
-- TOC entry 210 (class 1259 OID 24688)
-- Name: photos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.photos (
    id integer NOT NULL,
    user_id integer NOT NULL,
    filename character varying(100) NOT NULL,
    original_name character varying(255),
    content_type character varying(50) NOT NULL,
    size_bytes integer NOT NULL,
    created_at timestamp with time zone
);


--
-- TOC entry 209 (class 1259 OID 24687)
-- Name: photos_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.photos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 3332 (class 0 OID 0)
-- Dependencies: 209
-- Name: photos_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.photos_id_seq OWNED BY public.photos.id;


--
-- TOC entry 212 (class 1259 OID 24696)
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255) NOT NULL,
    birthdate date,
    gender character varying(20),
    created_at timestamp with time zone,
    email_verified boolean DEFAULT false NOT NULL
);


--
-- TOC entry 211 (class 1259 OID 24695)
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 3333 (class 0 OID 0)
-- Dependencies: 211
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- TOC entry 3177 (class 2604 OID 32883)
-- Name: email_otps id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_otps ALTER COLUMN id SET DEFAULT nextval('public.email_otps_id_seq'::regclass);


--
-- TOC entry 3174 (class 2604 OID 24691)
-- Name: photos id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.photos ALTER COLUMN id SET DEFAULT nextval('public.photos_id_seq'::regclass);


--
-- TOC entry 3175 (class 2604 OID 24699)
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- TOC entry 3185 (class 2606 OID 32887)
-- Name: email_otps email_otps_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.email_otps
    ADD CONSTRAINT email_otps_pkey PRIMARY KEY (id);


--
-- TOC entry 3180 (class 2606 OID 24693)
-- Name: photos photos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_pkey PRIMARY KEY (id);


--
-- TOC entry 3183 (class 2606 OID 24703)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- TOC entry 3186 (class 1259 OID 32888)
-- Name: ix_email_otps_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_email_otps_email ON public.email_otps USING btree (email);


--
-- TOC entry 3178 (class 1259 OID 24694)
-- Name: ix_photos_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_photos_user_id ON public.photos USING btree (user_id);


--
-- TOC entry 3181 (class 1259 OID 24704)
-- Name: ix_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);


-- Completed on 2026-11-19 15:17:10

--
-- PostgreSQL database dump complete
--

\unrestrict xuaxt4wYqytUfFO6LQhyzHMr5QZBlcoD6j0GBwOkxaJphcdjagUhfj62bsekC5M

