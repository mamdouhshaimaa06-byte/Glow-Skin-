--
-- الخطوة 1 (local): جداول users و email_otps و photos على داتابيز glowskin الفاضية.
-- لداتابيز جديدة بس. لو الجداول موجودة عندك من قبل، استخدمي فولدر local_upgrade_from_old_db بدل الملف ده.
-- users.password_hash ممكن يبقى فاضي: أكونتات Google sign-in مالهاش باسورد.
--

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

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

CREATE SEQUENCE public.email_otps_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.email_otps_id_seq OWNED BY public.email_otps.id;

CREATE TABLE public.photos (
    id integer NOT NULL,
    user_id integer NOT NULL,
    filename character varying(100) NOT NULL,
    original_name character varying(255),
    content_type character varying(50) NOT NULL,
    size_bytes integer NOT NULL,
    created_at timestamp with time zone
);

CREATE SEQUENCE public.photos_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.photos_id_seq OWNED BY public.photos.id;

CREATE TABLE public.users (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash character varying(255),
    birthdate date,
    gender character varying(20),
    created_at timestamp with time zone,
    email_verified boolean DEFAULT false NOT NULL,
    consent_accepted boolean DEFAULT false NOT NULL,
    consent_at timestamp with time zone,
    skin_goals jsonb DEFAULT '[]'::jsonb NOT NULL,
    current_products jsonb DEFAULT '[]'::jsonb NOT NULL
);

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;

ALTER TABLE ONLY public.email_otps ALTER COLUMN id SET DEFAULT nextval('public.email_otps_id_seq'::regclass);
ALTER TABLE ONLY public.photos ALTER COLUMN id SET DEFAULT nextval('public.photos_id_seq'::regclass);
ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);

ALTER TABLE ONLY public.email_otps
    ADD CONSTRAINT email_otps_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.photos
    ADD CONSTRAINT photos_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);

CREATE INDEX ix_email_otps_email ON public.email_otps USING btree (email);
CREATE INDEX ix_photos_user_id ON public.photos USING btree (user_id);
CREATE UNIQUE INDEX ix_users_email ON public.users USING btree (email);
