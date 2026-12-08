--
-- PostgreSQL database dump
--

\restrict 01ytV9mhFZxM89HOb60osSEplI7LVHKYtmQdxGfbuZ5PtHYj1F8YQ3S4QsTRQ6g

-- Dumped from database version 17.11
-- Dumped by pg_dump version 18.6 (Debian 18.6-3)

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

--
-- Name: auth; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA auth;


--
-- Name: drizzle; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA drizzle;


--
-- Name: extensions; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA extensions;


--
-- Name: graphql; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql;


--
-- Name: graphql_public; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA graphql_public;


--
-- Name: pgbouncer; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA pgbouncer;


--
-- Name: realtime; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA realtime;


--
-- Name: storage; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA storage;


--
-- Name: vault; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA vault;


--
-- Name: pg_stat_statements; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_stat_statements WITH SCHEMA extensions;


--
-- Name: EXTENSION pg_stat_statements; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_stat_statements IS 'track planning and execution statistics of all SQL statements executed';


--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA extensions;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: supabase_vault; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS supabase_vault WITH SCHEMA vault;


--
-- Name: EXTENSION supabase_vault; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION supabase_vault IS 'Supabase Vault Extension';


--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA extensions;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: aal_level; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.aal_level AS ENUM (
    'aal1',
    'aal2',
    'aal3'
);


--
-- Name: code_challenge_method; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.code_challenge_method AS ENUM (
    's256',
    'plain'
);


--
-- Name: factor_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_status AS ENUM (
    'unverified',
    'verified'
);


--
-- Name: factor_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.factor_type AS ENUM (
    'totp',
    'webauthn',
    'phone',
    'recovery_code'
);


--
-- Name: oauth_authorization_status; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_authorization_status AS ENUM (
    'pending',
    'approved',
    'denied',
    'expired'
);


--
-- Name: oauth_client_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_client_type AS ENUM (
    'public',
    'confidential'
);


--
-- Name: oauth_registration_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_registration_type AS ENUM (
    'dynamic',
    'manual'
);


--
-- Name: oauth_response_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.oauth_response_type AS ENUM (
    'code'
);


--
-- Name: one_time_token_type; Type: TYPE; Schema: auth; Owner: -
--

CREATE TYPE auth.one_time_token_type AS ENUM (
    'confirmation_token',
    'reauthentication_token',
    'recovery_token',
    'email_change_token_new',
    'email_change_token_current',
    'phone_change_token'
);


--
-- Name: app_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.app_role AS ENUM (
    'admin',
    'manager',
    'accountant',
    'sales',
    'purchases',
    'storekeeper',
    'viewer',
    'clerk'
);


--
-- Name: action; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.action AS ENUM (
    'INSERT',
    'UPDATE',
    'DELETE',
    'TRUNCATE',
    'ERROR'
);


--
-- Name: equality_op; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.equality_op AS ENUM (
    'eq',
    'neq',
    'lt',
    'lte',
    'gt',
    'gte',
    'in',
    'like',
    'ilike',
    'is',
    'match',
    'imatch',
    'isdistinct'
);


--
-- Name: user_defined_filter; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.user_defined_filter AS (
	column_name text,
	op realtime.equality_op,
	value text,
	negate boolean
);


--
-- Name: wal_column; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_column AS (
	name text,
	type_name text,
	type_oid oid,
	value jsonb,
	is_pkey boolean,
	is_selectable boolean
);


--
-- Name: wal_rls; Type: TYPE; Schema: realtime; Owner: -
--

CREATE TYPE realtime.wal_rls AS (
	wal jsonb,
	is_rls_enabled boolean,
	subscription_ids uuid[],
	errors text[]
);


--
-- Name: buckettype; Type: TYPE; Schema: storage; Owner: -
--

CREATE TYPE storage.buckettype AS ENUM (
    'STANDARD',
    'ANALYTICS',
    'VECTOR'
);


--
-- Name: email(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.email() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.email', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'email')
  )::text
$$;


--
-- Name: FUNCTION email(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.email() IS 'Deprecated. Use auth.jwt() -> ''email'' instead.';


--
-- Name: jwt(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.jwt() RETURNS jsonb
    LANGUAGE sql STABLE
    AS $$
  select 
    coalesce(
        nullif(current_setting('request.jwt.claim', true), ''),
        nullif(current_setting('request.jwt.claims', true), '')
    )::jsonb
$$;


--
-- Name: role(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.role() RETURNS text
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.role', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'role')
  )::text
$$;


--
-- Name: FUNCTION role(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.role() IS 'Deprecated. Use auth.jwt() -> ''role'' instead.';


--
-- Name: uid(); Type: FUNCTION; Schema: auth; Owner: -
--

CREATE FUNCTION auth.uid() RETURNS uuid
    LANGUAGE sql STABLE
    AS $$
  select 
  coalesce(
    nullif(current_setting('request.jwt.claim.sub', true), ''),
    (nullif(current_setting('request.jwt.claims', true), '')::jsonb ->> 'sub')
  )::uuid
$$;


--
-- Name: FUNCTION uid(); Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON FUNCTION auth.uid() IS 'Deprecated. Use auth.jwt() -> ''sub'' instead.';


--
-- Name: grant_pg_cron_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_cron_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
BEGIN
  IF EXISTS (
    SELECT
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_cron'
  )
  THEN
    grant usage on schema cron to postgres with grant option;

    alter default privileges in schema cron grant all on tables to postgres with grant option;
    alter default privileges in schema cron grant all on functions to postgres with grant option;
    alter default privileges in schema cron grant all on sequences to postgres with grant option;

    alter default privileges for user supabase_admin in schema cron grant all
        on sequences to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on tables to postgres with grant option;
    alter default privileges for user supabase_admin in schema cron grant all
        on functions to postgres with grant option;

    grant all privileges on all tables in schema cron to postgres with grant option;
    revoke all on table cron.job from postgres;
    grant select on table cron.job to postgres with grant option;
    revoke trigger on cron.job_run_details from postgres;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_cron_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_cron_access() IS 'Grants access to pg_cron';


--
-- Name: grant_pg_graphql_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_graphql_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $_$
begin
    if not exists (
        select 1
        from pg_catalog.pg_event_trigger_ddl_commands() ev
        join pg_catalog.pg_extension e on ev.objid = e.oid
        where e.extname = 'pg_graphql'
    ) then
        return;
    end if;

    drop function if exists graphql_public.graphql;
    create or replace function graphql_public.graphql(
        "operationName" text default null,
        query text default null,
        variables jsonb default null,
        extensions jsonb default null
    )
        returns jsonb
        language sql
    as $$
        select graphql.resolve(
            query := query,
            variables := coalesce(variables, '{}'),
            "operationName" := "operationName",
            extensions := extensions
        );
    $$;

    -- Attach the wrapper to the extension so DROP EXTENSION cascades to it,
    -- which in turn triggers set_graphql_placeholder to reinstall the "not enabled" stub.
    alter extension pg_graphql add function graphql_public.graphql(text, text, jsonb, jsonb);

    grant usage on schema graphql to postgres, anon, authenticated, service_role;
    grant execute on function graphql.resolve to postgres, anon, authenticated, service_role;
    grant usage on schema graphql to postgres with grant option;
    grant usage on schema graphql_public to postgres with grant option;
end;
$_$;


--
-- Name: FUNCTION grant_pg_graphql_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_graphql_access() IS 'Grants access to pg_graphql';


--
-- Name: grant_pg_net_access(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.grant_pg_net_access() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM pg_event_trigger_ddl_commands() AS ev
    JOIN pg_extension AS ext
    ON ev.objid = ext.oid
    WHERE ext.extname = 'pg_net'
  )
  THEN
    IF NOT EXISTS (
      SELECT 1
      FROM pg_roles
      WHERE rolname = 'supabase_functions_admin'
    )
    THEN
      CREATE USER supabase_functions_admin NOINHERIT CREATEROLE LOGIN NOREPLICATION;
    END IF;

    GRANT USAGE ON SCHEMA net TO supabase_functions_admin, postgres, anon, authenticated, service_role;

    IF EXISTS (
      SELECT FROM pg_extension
      WHERE extname = 'pg_net'
      -- all versions in use on existing projects as of 2025-02-20
      -- version 0.12.0 onwards don't need these applied
      AND extversion IN ('0.2', '0.6', '0.7', '0.7.1', '0.8.0', '0.10.0', '0.11.0')
    ) THEN
      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SECURITY DEFINER;

      ALTER function net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;
      ALTER function net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) SET search_path = net;

      REVOKE ALL ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;
      REVOKE ALL ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) FROM PUBLIC;

      GRANT EXECUTE ON FUNCTION net.http_get(url text, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
      GRANT EXECUTE ON FUNCTION net.http_post(url text, body jsonb, params jsonb, headers jsonb, timeout_milliseconds integer) TO supabase_functions_admin, postgres, anon, authenticated, service_role;
    END IF;
  END IF;
END;
$$;


--
-- Name: FUNCTION grant_pg_net_access(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.grant_pg_net_access() IS 'Grants access to pg_net';


--
-- Name: pgrst_ddl_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_ddl_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
DECLARE
  cmd record;
BEGIN
  FOR cmd IN SELECT * FROM pg_event_trigger_ddl_commands()
  LOOP
    IF cmd.command_tag IN (
      'CREATE SCHEMA', 'ALTER SCHEMA'
    , 'CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO', 'ALTER TABLE'
    , 'CREATE FOREIGN TABLE', 'ALTER FOREIGN TABLE'
    , 'CREATE VIEW', 'ALTER VIEW'
    , 'CREATE MATERIALIZED VIEW', 'ALTER MATERIALIZED VIEW'
    , 'CREATE FUNCTION', 'ALTER FUNCTION'
    , 'CREATE TRIGGER'
    , 'CREATE TYPE', 'ALTER TYPE'
    , 'CREATE RULE'
    , 'COMMENT'
    )
    -- don't notify in case of CREATE TEMP table or other objects created on pg_temp
    AND cmd.schema_name is distinct from 'pg_temp'
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: pgrst_drop_watch(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.pgrst_drop_watch() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $$
DECLARE
  obj record;
BEGIN
  FOR obj IN SELECT * FROM pg_event_trigger_dropped_objects()
  LOOP
    IF obj.object_type IN (
      'schema'
    , 'table'
    , 'foreign table'
    , 'view'
    , 'materialized view'
    , 'function'
    , 'trigger'
    , 'type'
    , 'rule'
    )
    AND obj.is_temporary IS false -- no pg_temp objects
    THEN
      NOTIFY pgrst, 'reload schema';
    END IF;
  END LOOP;
END; $$;


--
-- Name: set_graphql_placeholder(); Type: FUNCTION; Schema: extensions; Owner: -
--

CREATE FUNCTION extensions.set_graphql_placeholder() RETURNS event_trigger
    LANGUAGE plpgsql
    SET search_path TO ''
    AS $_$
    DECLARE
    graphql_is_dropped bool;
    BEGIN
    graphql_is_dropped = (
        SELECT ev.schema_name = 'graphql_public'
        FROM pg_event_trigger_dropped_objects() AS ev
        WHERE ev.schema_name = 'graphql_public'
    );

    IF graphql_is_dropped
    THEN
        create or replace function graphql_public.graphql(
            "operationName" text default null,
            query text default null,
            variables jsonb default null,
            extensions jsonb default null
        )
            returns jsonb
            language plpgsql
            set search_path to ''
        as $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;
    END IF;

    END;
$_$;


--
-- Name: FUNCTION set_graphql_placeholder(); Type: COMMENT; Schema: extensions; Owner: -
--

COMMENT ON FUNCTION extensions.set_graphql_placeholder() IS 'Reintroduces placeholder function for graphql_public.graphql';


--
-- Name: graphql(text, text, jsonb, jsonb); Type: FUNCTION; Schema: graphql_public; Owner: -
--

CREATE FUNCTION graphql_public.graphql("operationName" text DEFAULT NULL::text, query text DEFAULT NULL::text, variables jsonb DEFAULT NULL::jsonb, extensions jsonb DEFAULT NULL::jsonb) RETURNS jsonb
    LANGUAGE plpgsql
    AS $$
            DECLARE
                server_version float;
            BEGIN
                server_version = (SELECT (SPLIT_PART((select version()), ' ', 2))::float);

                IF server_version >= 14 THEN
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql extension is not enabled.'
                            )
                        )
                    );
                ELSE
                    RETURN jsonb_build_object(
                        'errors', jsonb_build_array(
                            jsonb_build_object(
                                'message', 'pg_graphql is only available on projects running Postgres 14 onwards.'
                            )
                        )
                    );
                END IF;
            END;
        $$;


--
-- Name: get_auth(text); Type: FUNCTION; Schema: pgbouncer; Owner: -
--

CREATE FUNCTION pgbouncer.get_auth(p_usename text) RETURNS TABLE(username text, password text)
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO ''
    AS $_$
  BEGIN
      RAISE DEBUG 'PgBouncer auth request: %', p_usename;

      RETURN QUERY
      SELECT
          rolname::text,
          CASE WHEN rolvaliduntil < now()
              THEN null
              ELSE rolpassword::text
          END
      FROM pg_authid
      WHERE rolname=$1 and rolcanlogin;
  END;
  $_$;


--
-- Name: account_balance_rows(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.account_balance_rows() RETURNS TABLE(id uuid, code text, name text, kind text, holder text, branch_id uuid, opening_balance numeric, active boolean, notes text, total_in numeric, total_out numeric, balance numeric)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  with perm as (select public.can_read('finance') as f)
  select a.id, a.code, a.name, a.kind, a.holder, a.branch_id,
    case when perm.f then a.opening_balance end,
    a.active, a.notes,
    case when perm.f then coalesce(m.total_in, 0) end,
    case when perm.f then coalesce(m.total_out, 0) end,
    case when perm.f then a.opening_balance + coalesce(m.total_in, 0) - coalesce(m.total_out, 0) end
  from public.accounts a
  cross join perm
  left join (select mv.account_id, sum(mv.amount_in) as total_in, sum(mv.amount_out) as total_out from public.account_movements_base mv group by mv.account_id) m on m.account_id = a.id
  where public.is_member()
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: customer_receipts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customer_receipts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    customer_id uuid NOT NULL,
    invoice_id uuid,
    account_id uuid NOT NULL,
    amount numeric(14,2) NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT customer_receipts_amount_check CHECK ((amount > (0)::numeric))
);


--
-- Name: customers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    phone text,
    address text,
    branch_id uuid,
    opening_balance numeric(14,2) DEFAULT 0 NOT NULL,
    notes text,
    active boolean DEFAULT true NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: expense_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expense_types (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    category text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: expenses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expenses (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    amount numeric(14,2) NOT NULL,
    account_id uuid NOT NULL,
    branch_id uuid,
    expense_type_id uuid NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT expenses_amount_check CHECK ((amount > (0)::numeric))
);


--
-- Name: purchase_invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchase_invoices (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    supplier_ref text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    branch_id uuid,
    supplier_id uuid NOT NULL,
    payment_type text DEFAULT 'cash'::text NOT NULL,
    account_id uuid,
    subtotal numeric(14,2) DEFAULT 0 NOT NULL,
    discount numeric(14,2) DEFAULT 0 NOT NULL,
    total numeric(14,2) GENERATED ALWAYS AS ((subtotal - discount)) STORED,
    paid numeric(14,2) DEFAULT 0 NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT purchase_invoices_check CHECK ((discount <= subtotal)),
    CONSTRAINT purchase_invoices_check1 CHECK ((paid <= (subtotal - discount))),
    CONSTRAINT purchase_invoices_discount_check CHECK ((discount >= (0)::numeric)),
    CONSTRAINT purchase_invoices_paid_check CHECK ((paid >= (0)::numeric)),
    CONSTRAINT purchase_invoices_payment_type_check CHECK ((payment_type = ANY (ARRAY['cash'::text, 'credit'::text, 'partial'::text]))),
    CONSTRAINT purchase_invoices_subtotal_check CHECK ((subtotal >= (0)::numeric))
);


--
-- Name: purchase_returns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchase_returns (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    invoice_id uuid NOT NULL,
    supplier_id uuid,
    material_id uuid NOT NULL,
    qty numeric(14,3) NOT NULL,
    price numeric(14,2) DEFAULT 0 NOT NULL,
    amount numeric(14,2) GENERATED ALWAYS AS ((qty * price)) STORED,
    refund_account_id uuid,
    refund_amount numeric(14,2) DEFAULT 0 NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT purchase_returns_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT purchase_returns_qty_check CHECK ((qty > (0)::numeric)),
    CONSTRAINT purchase_returns_refund_amount_check CHECK ((refund_amount >= (0)::numeric))
);


--
-- Name: sales_invoices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sales_invoices (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    branch_id uuid,
    customer_id uuid NOT NULL,
    sale_type text DEFAULT 'ready'::text NOT NULL,
    delivery_date date,
    account_id uuid,
    subtotal numeric(14,2) DEFAULT 0 NOT NULL,
    discount numeric(14,2) DEFAULT 0 NOT NULL,
    total numeric(14,2) GENERATED ALWAYS AS ((subtotal - discount)) STORED,
    paid numeric(14,2) DEFAULT 0 NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT sales_invoices_check CHECK ((discount <= subtotal)),
    CONSTRAINT sales_invoices_check1 CHECK ((paid <= (subtotal - discount))),
    CONSTRAINT sales_invoices_discount_check CHECK ((discount >= (0)::numeric)),
    CONSTRAINT sales_invoices_paid_check CHECK ((paid >= (0)::numeric)),
    CONSTRAINT sales_invoices_sale_type_check CHECK ((sale_type = ANY (ARRAY['order_deposit'::text, 'ready_deposit'::text, 'ready'::text]))),
    CONSTRAINT sales_invoices_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'ready'::text, 'delivered'::text, 'cancelled'::text]))),
    CONSTRAINT sales_invoices_subtotal_check CHECK ((subtotal >= (0)::numeric))
);


--
-- Name: sales_returns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sales_returns (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    invoice_id uuid NOT NULL,
    customer_id uuid,
    product_id uuid NOT NULL,
    qty numeric(14,3) NOT NULL,
    price numeric(14,2) DEFAULT 0 NOT NULL,
    amount numeric(14,2) GENERATED ALWAYS AS ((qty * price)) STORED,
    refund_account_id uuid,
    refund_amount numeric(14,2) DEFAULT 0 NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT sales_returns_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT sales_returns_qty_check CHECK ((qty > (0)::numeric)),
    CONSTRAINT sales_returns_refund_amount_check CHECK ((refund_amount >= (0)::numeric))
);


--
-- Name: supplier_payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.supplier_payments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    supplier_id uuid NOT NULL,
    invoice_id uuid,
    account_id uuid NOT NULL,
    amount numeric(14,2) NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT supplier_payments_amount_check CHECK ((amount > (0)::numeric))
);


--
-- Name: suppliers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.suppliers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    phone text,
    address text,
    branch_id uuid,
    opening_balance numeric(14,2) DEFAULT 0 NOT NULL,
    notes text,
    active boolean DEFAULT true NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: transfers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.transfers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    from_account_id uuid NOT NULL,
    to_account_id uuid NOT NULL,
    amount numeric(14,2) NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT transfers_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT transfers_check CHECK ((from_account_id <> to_account_id))
);


--
-- Name: worker_drawings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.worker_drawings (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    worker_id uuid NOT NULL,
    account_id uuid NOT NULL,
    amount numeric(14,2) NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT worker_drawings_amount_check CHECK ((amount > (0)::numeric))
);


--
-- Name: worker_payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.worker_payments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    worker_id uuid NOT NULL,
    account_id uuid NOT NULL,
    amount numeric(14,2) NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT worker_payments_amount_check CHECK ((amount > (0)::numeric))
);


--
-- Name: worker_week_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.worker_week_lines (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    week_id uuid NOT NULL,
    worker_id uuid NOT NULL,
    days numeric(5,2) DEFAULT 0 NOT NULL,
    daily_wage numeric(14,2) DEFAULT 0 NOT NULL,
    bonus numeric(14,2) DEFAULT 0 NOT NULL,
    deduction numeric(14,2) DEFAULT 0 NOT NULL,
    drawing numeric(14,2) DEFAULT 0 NOT NULL,
    wage numeric(14,2) GENERATED ALWAYS AS ((((days * daily_wage) + bonus) - deduction)) STORED,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT worker_week_lines_bonus_check CHECK ((bonus >= (0)::numeric)),
    CONSTRAINT worker_week_lines_daily_wage_check CHECK ((daily_wage >= (0)::numeric)),
    CONSTRAINT worker_week_lines_days_check CHECK (((days >= (0)::numeric) AND (days <= (7)::numeric))),
    CONSTRAINT worker_week_lines_deduction_check CHECK ((deduction >= (0)::numeric)),
    CONSTRAINT worker_week_lines_drawing_check CHECK ((drawing >= (0)::numeric))
);


--
-- Name: worker_weeks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.worker_weeks (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    week_start date DEFAULT CURRENT_DATE NOT NULL,
    week_end date DEFAULT CURRENT_DATE NOT NULL,
    account_id uuid,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT worker_weeks_check CHECK ((week_end >= week_start))
);


--
-- Name: workers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.workers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    phone text,
    job text,
    daily_wage numeric(14,2) DEFAULT 0 NOT NULL,
    opening_balance numeric(14,2) DEFAULT 0 NOT NULL,
    branch_id uuid,
    active boolean DEFAULT true NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT workers_daily_wage_check CHECK ((daily_wage >= (0)::numeric))
);


--
-- Name: account_movements_base; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.account_movements_base WITH (security_invoker='true') AS
 SELECT s.account_id,
    s.date,
    ((('فاتورة بيع '::text || s.code) || ' - '::text) || c.name) AS description,
    (s.paid)::numeric AS amount_in,
    (0)::numeric AS amount_out,
    'sales_invoice'::text AS source,
    s.id AS source_id,
    s.created_at
   FROM (public.sales_invoices s
     JOIN public.customers c ON ((c.id = s.customer_id)))
  WHERE ((s.status <> 'cancelled'::text) AND (s.paid > (0)::numeric) AND (s.account_id IS NOT NULL))
UNION ALL
 SELECT r.account_id,
    r.date,
    ((('سند قبض '::text || r.code) || ' - '::text) || c.name) AS description,
    r.amount AS amount_in,
    0 AS amount_out,
    'customer_receipt'::text AS source,
    r.id AS source_id,
    r.created_at
   FROM (public.customer_receipts r
     JOIN public.customers c ON ((c.id = r.customer_id)))
UNION ALL
 SELECT r.refund_account_id AS account_id,
    r.date,
    ('استرداد مرتجع مبيعات '::text || r.code) AS description,
    0 AS amount_in,
    r.refund_amount AS amount_out,
    'sales_return'::text AS source,
    r.id AS source_id,
    r.created_at
   FROM public.sales_returns r
  WHERE ((r.refund_amount > (0)::numeric) AND (r.refund_account_id IS NOT NULL))
UNION ALL
 SELECT p.account_id,
    p.date,
    ((('فاتورة شراء '::text || p.code) || ' - '::text) || s.name) AS description,
    0 AS amount_in,
    p.paid AS amount_out,
    'purchase_invoice'::text AS source,
    p.id AS source_id,
    p.created_at
   FROM (public.purchase_invoices p
     JOIN public.suppliers s ON ((s.id = p.supplier_id)))
  WHERE ((p.paid > (0)::numeric) AND (p.account_id IS NOT NULL))
UNION ALL
 SELECT r.refund_account_id AS account_id,
    r.date,
    ('استرداد مرتجع مشتريات '::text || r.code) AS description,
    r.refund_amount AS amount_in,
    0 AS amount_out,
    'purchase_return'::text AS source,
    r.id AS source_id,
    r.created_at
   FROM public.purchase_returns r
  WHERE ((r.refund_amount > (0)::numeric) AND (r.refund_account_id IS NOT NULL))
UNION ALL
 SELECT p.account_id,
    p.date,
    ((('سند صرف لمورد '::text || p.code) || ' - '::text) || s.name) AS description,
    0 AS amount_in,
    p.amount AS amount_out,
    'supplier_payment'::text AS source,
    p.id AS source_id,
    p.created_at
   FROM (public.supplier_payments p
     JOIN public.suppliers s ON ((s.id = p.supplier_id)))
UNION ALL
 SELECT t.from_account_id AS account_id,
    t.date,
    ('تحويل صادر '::text || t.code) AS description,
    0 AS amount_in,
    t.amount AS amount_out,
    'transfer_out'::text AS source,
    t.id AS source_id,
    t.created_at
   FROM public.transfers t
UNION ALL
 SELECT t.to_account_id AS account_id,
    t.date,
    ('تحويل وارد '::text || t.code) AS description,
    t.amount AS amount_in,
    0 AS amount_out,
    'transfer_in'::text AS source,
    t.id AS source_id,
    t.created_at
   FROM public.transfers t
UNION ALL
 SELECT e.account_id,
    e.date,
    ((('مصروف '::text || e.code) || ' - '::text) || et.name) AS description,
    0 AS amount_in,
    e.amount AS amount_out,
    'expense'::text AS source,
    e.id AS source_id,
    e.created_at
   FROM (public.expenses e
     JOIN public.expense_types et ON ((et.id = e.expense_type_id)))
UNION ALL
 SELECT d.account_id,
    d.date,
    ((('سحب عامل '::text || d.code) || ' - '::text) || w.name) AS description,
    0 AS amount_in,
    d.amount AS amount_out,
    'worker_drawing'::text AS source,
    d.id AS source_id,
    d.created_at
   FROM (public.worker_drawings d
     JOIN public.workers w ON ((w.id = d.worker_id)))
UNION ALL
 SELECT p.account_id,
    p.date,
    ((('سداد أجور '::text || p.code) || ' - '::text) || w.name) AS description,
    0 AS amount_in,
    p.amount AS amount_out,
    'worker_payment'::text AS source,
    p.id AS source_id,
    p.created_at
   FROM (public.worker_payments p
     JOIN public.workers w ON ((w.id = p.worker_id)))
UNION ALL
 SELECT wk.account_id,
    wk.week_end AS date,
    ('سحبيات الأسبوع '::text || wk.code) AS description,
    0 AS amount_in,
    s.total AS amount_out,
    'worker_week'::text AS source,
    wk.id AS source_id,
    wk.created_at
   FROM (public.worker_weeks wk
     JOIN ( SELECT worker_week_lines.week_id,
            sum(worker_week_lines.drawing) AS total
           FROM public.worker_week_lines
          GROUP BY worker_week_lines.week_id) s ON ((s.week_id = wk.id)))
  WHERE ((s.total > (0)::numeric) AND (wk.account_id IS NOT NULL));


--
-- Name: account_movement_rows(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.account_movement_rows() RETURNS SETOF public.account_movements_base
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select * from public.account_movements_base where public.can_read('finance')
$$;


--
-- Name: assert_account_balance(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.assert_account_balance(_account uuid) RETURNS void
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare b numeric; n text;
begin
  if _account is null then return; end if;
  select a.name, a.opening_balance + coalesce((select sum(mv.amount_in - mv.amount_out) from public.account_movements_base mv where mv.account_id = a.id), 0)
    into n, b from public.accounts a where a.id = _account;
  if b is not null and b < -0.005 then
    raise exception 'رصيد الحساب «%» غير كافٍ لإتمام العملية (الرصيد بعد العملية: %)', n, round(b, 2);
  end if;
end $$;


--
-- Name: assert_material_stock(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.assert_material_stock(_material uuid) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare s numeric; n text;
begin
  if _material is null then return; end if;
  select stock, name into s, n from public.v_material_stock where id = _material;
  if s is not null and s < -0.0005 then
    raise exception 'مخزون المادة «%» غير كافٍ (الرصيد بعد العملية: %)', n, round(s, 3);
  end if;
end $$;


--
-- Name: assert_product_bucket(uuid, uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.assert_product_bucket(_product uuid, _branch uuid) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare s numeric; n text; bn text;
begin
  if _product is null then return; end if;
  select coalesce(sum(stock), 0) into s from public.v_product_branch_stock where product_id = _product and branch_id is not distinct from _branch;
  if s < -0.0005 then
    select name into n from public.products where id = _product;
    select name into bn from public.branches where id = _branch;
    raise exception 'المخزون الجاهز من «%» في «%» غير كافٍ (المتاح بعد العملية: %). حوّل كمية من فرع آخر أو سجّل إنتاجاً لهذا الفرع.',
      n, coalesce(bn, 'المخزن العام'), round(s, 3);
  end if;
end $$;


--
-- Name: assert_product_stock(uuid); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.assert_product_stock(_product uuid) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare s numeric; n text;
begin
  if _product is null then return; end if;
  select stock, name into s, n from public.v_product_stock where id = _product;
  if s is not null and s < -0.0005 then
    raise exception 'المخزون الجاهز من المنتج «%» غير كافٍ (الرصيد بعد العملية: %). سجّل أمر إنتاج مكتمل أو رصيداً افتتاحياً أولاً، أو اختر نوع البيع «عربون طلب».', n, round(s, 3);
  end if;
end $$;


--
-- Name: assign_code(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.assign_code() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare v integer; p text := TG_ARGV[0];
begin
  if new.code is null or btrim(new.code) = '' then
    insert into public.code_counters (prefix, last_value) values (p, 1)
    on conflict (prefix) do update set last_value = public.code_counters.last_value + 1
    returning last_value into v;
    new.code := p || '-' || lpad(v::text, 4, '0');
  end if;
  return new;
end $$;


--
-- Name: audit_row(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.audit_row() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $_$
declare r jsonb; rid uuid;
begin
  if TG_OP = 'DELETE' then r := to_jsonb(old); else r := to_jsonb(new); end if;
  if (r->>'id') ~* '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' then rid := (r->>'id')::uuid; end if;
  insert into public.audit_log (user_id, user_email, table_name, action, record_id, record_code)
  values (auth.uid(), (select email from public.profiles where id = auth.uid()), TG_TABLE_NAME, TG_OP, rid, r->>'code');
  return null;
end $_$;


--
-- Name: can_delete(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.can_delete() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select exists (select 1 from public.user_roles where user_id = auth.uid() and role in ('admin','manager'))
$$;


--
-- Name: can_read(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.can_read(_module text) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select exists (
    select 1 from public.user_roles where user_id = auth.uid() and (
      role::text in ('admin','manager','accountant','viewer')
      or _module = 'common'
      or (role::text = 'clerk' and _module in ('sales','purchases','finance','workers','production'))
      or (role::text = 'sales' and _module = 'sales')
      or (role::text = 'purchases' and _module = 'purchases')
      or (role::text = 'storekeeper' and _module in ('production','purchases'))
    )
  )
$$;


--
-- Name: can_write(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.can_write(_module text) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select exists (
    select 1 from public.user_roles where user_id = auth.uid() and (
      role::text in ('admin','manager')
      or (role::text in ('accountant','clerk') and _module in ('sales','purchases','finance','workers'))
      or (role::text = 'sales' and _module = 'sales')
      or (role::text = 'purchases' and _module = 'purchases')
      or (role::text = 'storekeeper' and _module in ('production','purchases'))
    )
  )
$$;


--
-- Name: check_account_trigger(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_account_trigger() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare col text; o jsonb; nw jsonb;
begin
  foreach col in array TG_ARGV loop
    if TG_OP in ('UPDATE','DELETE') then o := to_jsonb(old); perform public.assert_account_balance(nullif(o->>col,'')::uuid); end if;
    if TG_OP in ('INSERT','UPDATE') then nw := to_jsonb(new); perform public.assert_account_balance(nullif(nw->>col,'')::uuid); end if;
  end loop;
  return null;
end $$;


--
-- Name: check_assembly_stock(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_assembly_stock() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
IF TG_OP IN ('UPDATE','DELETE') THEN PERFORM public.assert_product_stock(old.component_id); PERFORM public.assert_product_bucket(old.component_id,old.branch_id); END IF;
IF TG_OP IN ('INSERT','UPDATE') THEN PERFORM public.assert_product_stock(new.component_id); PERFORM public.assert_product_bucket(new.component_id,new.branch_id); END IF;
RETURN null;
END $$;


--
-- Name: check_branch_source_trigger(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_branch_source_trigger() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare b uuid;
begin
  if TG_TABLE_NAME = 'production_orders' then
    perform public.assert_product_stock(old.product_id);
    if old.branch_id is not null then perform public.assert_product_bucket(old.product_id, old.branch_id); end if;
  elsif TG_TABLE_NAME = 'sales_returns' then
    perform public.assert_product_stock(old.product_id);
    select branch_id into b from public.sales_invoices where id = old.invoice_id;
    if b is not null then perform public.assert_product_bucket(old.product_id, b); end if;
  elsif TG_TABLE_NAME = 'products' then
    if old.branch_id is not null then perform public.assert_product_bucket(old.id, old.branch_id); end if;
    perform public.assert_product_stock(old.id);
  end if;
  return null;
end $$;


--
-- Name: check_invoice_products_trigger(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_invoice_products_trigger() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare pid uuid;
begin
  for pid in select distinct product_id from public.sales_invoice_lines where invoice_id = new.id loop
    perform public.assert_product_stock(pid);
    if new.branch_id is not null then perform public.assert_product_bucket(pid, new.branch_id); end if;
    if old.branch_id is not null and old.branch_id is distinct from new.branch_id then perform public.assert_product_bucket(pid, old.branch_id); end if;
  end loop;
  return null;
end $$;


--
-- Name: check_material_trigger(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_material_trigger() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if TG_OP in ('UPDATE','DELETE') then perform public.assert_material_stock(old.material_id); end if;
  if TG_OP in ('INSERT','UPDATE') then perform public.assert_material_stock(new.material_id); end if;
  return null;
end $$;


--
-- Name: check_product_line_trigger(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_product_line_trigger() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare b uuid;
begin
  if TG_OP in ('UPDATE','DELETE') then
    perform public.assert_product_stock(old.product_id);
    select branch_id into b from public.sales_invoices where id = old.invoice_id;
    if b is not null then perform public.assert_product_bucket(old.product_id, b); end if;
  end if;
  if TG_OP in ('INSERT','UPDATE') then
    perform public.assert_product_stock(new.product_id);
    select branch_id into b from public.sales_invoices where id = new.invoice_id;
    if b is not null then perform public.assert_product_bucket(new.product_id, b); end if;
  end if;
  return null;
end $$;


--
-- Name: check_product_opening_trigger(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_product_opening_trigger() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  perform public.assert_product_bucket(old.product_id, old.branch_id);
  perform public.assert_product_stock(old.product_id);
  return null;
end $$;


--
-- Name: check_product_transfer_trigger(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_product_transfer_trigger() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if TG_OP in ('INSERT','UPDATE') then perform public.assert_product_bucket(new.product_id, new.from_branch_id); end if;
  if TG_OP in ('UPDATE','DELETE') then perform public.assert_product_bucket(old.product_id, old.to_branch_id); end if;
  return null;
end $$;


--
-- Name: check_week_line_account(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.check_week_line_account() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare wid uuid; acc uuid;
begin
  wid := case when TG_OP = 'DELETE' then old.week_id else new.week_id end;
  select account_id into acc from public.worker_weeks where id = wid;
  perform public.assert_account_balance(acc);
  return null;
end $$;


--
-- Name: download_business_backup(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.download_business_backup() RETURNS jsonb
    LANGUAGE plpgsql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE t text; rows jsonb; tables jsonb:='{}'::jsonb;
BEGIN
IF NOT public.can_delete() THEN RAISE EXCEPTION 'النسخ الاحتياطية متاحة لمدير النظام والمدير العام فقط' USING ERRCODE='42501'; END IF;
FOREACH t IN ARRAY ARRAY['customer_appointments','accounts','audit_log','bom_lines','assembly_lines','assembly_consumption','branches','code_counters','customer_receipts','customers','expense_types','expenses','material_categories','materials','product_categories','product_opening_stock','product_transfers','production_consumption','production_orders','products','profiles','purchase_invoice_lines','purchase_invoices','purchase_returns','sales_invoice_lines','sales_invoices','sales_returns','settings','supplier_payments','suppliers','transfers','units','user_roles','worker_drawings','worker_payments','worker_week_lines','worker_weeks','workers'] LOOP
EXECUTE format('SELECT coalesce(jsonb_agg(to_jsonb(x)),''[]''::jsonb) FROM public.%I x',t) INTO rows;
tables:=tables || jsonb_build_object(t,rows);
END LOOP;
RETURN jsonb_build_object('format','erp-business-backup','version',1,'created_at',now(),'tables',tables,'includes_auth_credentials',false,'includes_image_files',false);
END $$;


--
-- Name: handle_new_user(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.handle_new_user() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  insert into public.profiles (id, full_name, email)
  values (new.id, coalesce(nullif(new.raw_user_meta_data->>'full_name',''), split_part(new.email,'@',1)), new.email)
  on conflict (id) do nothing;
  perform pg_advisory_xact_lock(hashtext('first_admin'));
  if not exists (select 1 from public.user_roles where role = 'admin') then
    insert into public.user_roles (user_id, role) values (new.id, 'admin') on conflict do nothing;
  end if;
  return new;
end $$;


--
-- Name: has_role(uuid, public.app_role); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.has_role(_user_id uuid, _role public.app_role) RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select exists (select 1 from public.user_roles where user_id = _user_id and role = _role)
$$;


--
-- Name: is_member(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.is_member() RETURNS boolean
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select exists (select 1 from public.user_roles where user_id = auth.uid())
$$;


--
-- Name: manager_activity(timestamp with time zone); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.manager_activity(_since timestamp with time zone) RETURNS TABLE(id bigint, created_at timestamp with time zone, user_email text, table_name text, record_code text, action text)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$ SELECT a.id,a.created_at,a.user_email,a.table_name,a.record_code,a.action FROM public.audit_log a WHERE public.can_delete() AND a.created_at>_since AND a.table_name<>'code_counters' ORDER BY a.id DESC LIMIT 500 $$;


--
-- Name: material_stock_rows(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.material_stock_rows() RETURNS TABLE(id uuid, code text, name text, category_id uuid, purchase_unit_id uuid, usage_unit_id uuid, conversion_factor numeric, unit_cost numeric, opening_qty numeric, min_qty numeric, stage text, location text, active boolean, purchased_qty numeric, returned_qty numeric, consumed_usage_qty numeric, stock numeric, stock_value numeric)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  select m.id, m.code, m.name, m.category_id, m.purchase_unit_id, m.usage_unit_id, m.conversion_factor, m.unit_cost,
    m.opening_qty, m.min_qty, m.stage, m.location, m.active,
    coalesce(p.qty, 0), coalesce(r.qty, 0), coalesce(c.qty, 0),
    m.opening_qty + coalesce(p.qty, 0) - coalesce(r.qty, 0) - coalesce(c.qty, 0) / m.conversion_factor,
    (m.opening_qty + coalesce(p.qty, 0) - coalesce(r.qty, 0) - coalesce(c.qty, 0) / m.conversion_factor) * m.unit_cost
  from public.materials m
  left join (select l.material_id, sum(l.qty) as qty from public.purchase_invoice_lines l group by l.material_id) p on p.material_id = m.id
  left join (select x.material_id, sum(x.qty) as qty from public.purchase_returns x group by x.material_id) r on r.material_id = m.id
  left join (select x.material_id, sum(x.qty) as qty from public.production_consumption x group by x.material_id) c on c.material_id = m.id
  where public.can_read('purchases') or public.can_read('production')
$$;


--
-- Name: product_branch_stock_rows(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.product_branch_stock_rows() RETURNS TABLE(product_id uuid, code text, name text, category_id uuid, sale_price numeric, unit text, active boolean, branch_id uuid, branch_name text, stock numeric)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
with mv as (
select o.product_id,o.branch_id,o.qty from public.product_opening_stock o
union all select o.product_id,o.branch_id,o.qty from public.production_orders o where o.status='completed'
union all select l.product_id,s.branch_id,-l.qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.status<>'cancelled' and (s.sale_type<>'order_deposit' or s.status='delivered')
union all select r.product_id,s.branch_id,r.qty from public.sales_returns r join public.sales_invoices s on s.id=r.invoice_id
union all select t.product_id,t.to_branch_id,t.qty from public.product_transfers t
union all select t.product_id,t.from_branch_id,-t.qty from public.product_transfers t
union all select c.component_id,c.branch_id,-c.qty from public.assembly_consumption c)
select p.id,p.code,p.name,p.category_id,p.sale_price,p.unit,p.active,mv.branch_id,b.name,sum(mv.qty) from mv join public.products p on p.id=mv.product_id left join public.branches b on b.id=mv.branch_id where public.is_member() group by p.id,p.code,p.name,p.category_id,p.sale_price,p.unit,p.active,mv.branch_id,b.name
$$;


--
-- Name: product_opening_total(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.product_opening_total() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
begin
  new.opening_qty := coalesce((select sum(qty) from public.product_opening_stock where product_id = new.id), 0);
  return new;
end $$;


--
-- Name: product_stock_rows(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.product_stock_rows() RETURNS TABLE(id uuid, code text, name text, kind text, category_id uuid, branch_id uuid, size text, unit text, sale_price numeric, opening_qty numeric, active boolean, produced_qty numeric, sold_qty numeric, returned_qty numeric, reserved_qty numeric, stock numeric)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
select pr.id,pr.code,pr.name,pr.kind,pr.category_id,pr.branch_id,pr.size,pr.unit,pr.sale_price,pr.opening_qty,pr.active,coalesce(po.qty,0),coalesce(sl.qty,0),coalesce(rt.qty,0),coalesce(rs.qty,0),pr.opening_qty+coalesce(po.qty,0)-coalesce(sl.qty,0)+coalesce(rt.qty,0)-coalesce(ac.qty,0)
from public.products pr
left join (select product_id,sum(qty) qty from public.production_orders where status='completed' group by product_id) po on po.product_id=pr.id
left join (select l.product_id,sum(l.qty) qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.status<>'cancelled' and (s.sale_type<>'order_deposit' or s.status='delivered') group by l.product_id) sl on sl.product_id=pr.id
left join (select l.product_id,sum(l.qty) qty from public.sales_invoice_lines l join public.sales_invoices s on s.id=l.invoice_id where s.sale_type='order_deposit' and s.status in ('pending','ready') group by l.product_id) rs on rs.product_id=pr.id
left join (select product_id,sum(qty) qty from public.sales_returns group by product_id) rt on rt.product_id=pr.id
left join (select component_id,sum(qty) qty from public.assembly_consumption group by component_id) ac on ac.component_id=pr.id where public.is_member()
$$;


--
-- Name: production_auto_consume(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.production_auto_consume() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE l record; changed boolean;
BEGIN
changed:=TG_OP='INSERT';
IF TG_OP='UPDATE' THEN changed:=old.status IS DISTINCT FROM new.status OR old.qty<>new.qty OR old.product_id<>new.product_id OR old.production_path<>new.production_path OR old.source_branch_id IS DISTINCT FROM new.source_branch_id; END IF;
IF NOT changed THEN RETURN null; END IF;
FOR l IN SELECT component_id FROM public.assembly_consumption WHERE order_id=new.id UNION SELECT component_id FROM public.assembly_lines WHERE product_id=new.product_id ORDER BY component_id LOOP
PERFORM 1 FROM public.products WHERE id=l.component_id FOR UPDATE;
END LOOP;
IF new.status='completed' THEN
IF new.production_path='assembly' THEN
IF TG_OP='INSERT' OR old.status<>'completed' OR old.production_path<>'assembly' OR old.product_id<>new.product_id THEN
DELETE FROM public.assembly_consumption WHERE order_id=new.id;
INSERT INTO public.assembly_consumption(order_id,component_id,branch_id,qty) SELECT new.id,component_id,new.source_branch_id,qty*new.qty FROM public.assembly_lines WHERE product_id=new.product_id;
ELSE
UPDATE public.assembly_consumption SET qty=qty/old.qty*new.qty,branch_id=new.source_branch_id WHERE order_id=new.id;
END IF;
DELETE FROM public.production_consumption WHERE order_id=new.id AND notes='صرف تلقائي حسب مكونات المنتج';
ELSE
DELETE FROM public.assembly_consumption WHERE order_id=new.id;
DELETE FROM public.production_consumption WHERE order_id=new.id AND notes='صرف تلقائي حسب مكونات المنتج';
INSERT INTO public.production_consumption(date,order_id,material_id,qty,stage,notes)
SELECT coalesce(new.completed_at,current_date),new.id,b.material_id,b.qty*new.qty-coalesce((SELECT sum(c.qty) FROM public.production_consumption c WHERE c.order_id=new.id AND c.material_id=b.material_id),0),b.stage,'صرف تلقائي حسب مكونات المنتج'
FROM (SELECT material_id,sum(qty) qty,min(stage) stage FROM public.bom_lines WHERE product_id=new.product_id GROUP BY material_id) b
WHERE b.qty*new.qty-coalesce((SELECT sum(c.qty) FROM public.production_consumption c WHERE c.order_id=new.id AND c.material_id=b.material_id),0)>0;
END IF;
ELSE
DELETE FROM public.assembly_consumption WHERE order_id=new.id;
DELETE FROM public.production_consumption WHERE order_id=new.id AND notes='صرف تلقائي حسب مكونات المنتج';
END IF;
RETURN null;
END $$;


--
-- Name: production_order_status(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.production_order_status() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
begin
  if new.status = 'completed' and new.completed_at is null then new.completed_at := current_date; end if;
  if new.status <> 'completed' then new.completed_at := null; end if;
  return new;
end $$;


--
-- Name: protect_last_admin(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.protect_last_admin() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
begin
  if old.role = 'admin' and (select count(*) from public.user_roles where role = 'admin') <= 1 then
    raise exception 'لا يمكن إزالة آخر مدير للنظام';
  end if;
  return old;
end $$;


--
-- Name: recent_activity(timestamp with time zone); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.recent_activity(_since timestamp with time zone) RETURNS TABLE(id bigint, created_at timestamp with time zone, user_email text, table_name text, record_code text)
    LANGUAGE sql STABLE SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
  SELECT a.id, a.created_at, a.user_email, a.table_name, a.record_code
  FROM public.audit_log a
  WHERE a.action = 'INSERT'
    AND a.created_at > _since
    AND a.created_at > now() - interval '7 days'
    AND a.user_id IS DISTINCT FROM auth.uid()
    AND (
      (a.table_name IN ('sales_invoices','customer_receipts','sales_returns','product_transfers') AND public.can_read('sales'))
      OR (a.table_name IN ('purchase_invoices','supplier_payments','purchase_returns') AND public.can_read('purchases'))
      OR (a.table_name IN ('expenses','transfers') AND public.can_read('finance'))
      OR (a.table_name IN ('production_orders') AND public.can_read('production'))
      OR (a.table_name IN ('worker_weeks','worker_drawings','worker_payments') AND public.can_read('workers'))
    )
  ORDER BY a.created_at DESC
  LIMIT 50
$$;


--
-- Name: reset_all_data(text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.reset_all_data(_confirm text) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
IF auth.uid() IS NULL OR NOT public.has_role(auth.uid(),'admin') THEN RAISE EXCEPTION 'تصفير البيانات متاح لمدير النظام فقط' USING ERRCODE='42501'; END IF;
IF coalesce(btrim(_confirm),'')<>'تصفير' THEN RAISE EXCEPTION 'اكتب كلمة التأكيد «تصفير» بشكل صحيح'; END IF;
TRUNCATE TABLE public.customer_appointments,public.sales_invoice_lines,public.sales_returns,public.customer_receipts,public.sales_invoices,public.purchase_invoice_lines,public.purchase_returns,public.supplier_payments,public.purchase_invoices,public.production_consumption,public.production_orders,public.product_transfers,public.product_opening_stock,public.assembly_consumption,public.assembly_lines,public.bom_lines,public.products,public.product_categories,public.materials,public.material_categories,public.units,public.worker_week_lines,public.worker_weeks,public.worker_drawings,public.worker_payments,public.workers,public.expenses,public.expense_types,public.transfers,public.accounts,public.customers,public.suppliers;
UPDATE public.code_counters SET last_value=0 WHERE prefix<>'BR';
INSERT INTO public.audit_log(user_id,user_email,table_name,action) VALUES(auth.uid(),(SELECT email FROM public.profiles WHERE id=auth.uid()),'ALL','RESET');
END $$;


--
-- Name: save_product_bom(uuid, jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_product_bom(_product uuid, _lines jsonb) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare l jsonb;
begin
  delete from public.bom_lines where product_id = _product;
  for l in select * from jsonb_array_elements(coalesce(_lines, '[]'::jsonb)) loop
    if nullif(l->>'material_id','') is null or coalesce((l->>'qty')::numeric, 0) <= 0 then
      raise exception 'كل مكوّن يحتاج مادة وكمية أكبر من صفر';
    end if;
    insert into public.bom_lines (product_id, material_id, qty, stage)
    values (_product, (l->>'material_id')::uuid, (l->>'qty')::numeric, nullif(l->>'stage',''));
  end loop;
end $$;


--
-- Name: save_product_color(uuid, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_product_color(_pid uuid, _color text) RETURNS void
    LANGUAGE sql
    SET search_path TO 'public'
    AS $$ update public.products set color = nullif(btrim(_color),'') where id = _pid $$;


--
-- Name: save_product_costing(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_product_costing(p jsonb) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare pid uuid := (p->>'product_id')::uuid;
begin
  if pid is null then raise exception 'اختر المنتج'; end if;
  update public.products set
    labor_cost = coalesce(nullif(p->>'labor_cost','')::numeric, 0),
    overhead_cost = coalesce(nullif(p->>'overhead_cost','')::numeric, 0),
    other_cost = coalesce(nullif(p->>'other_cost','')::numeric, 0),
    sale_price = coalesce(nullif(p->>'sale_price','')::numeric, 0)
  where id = pid;
  if not found then raise exception 'لا تملك صلاحية تعديل هذا المنتج'; end if;
  perform public.save_product_bom(pid, coalesce(p->'lines', '[]'::jsonb));
end $$;


--
-- Name: save_product_full(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_product_full(p jsonb) RETURNS uuid
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare pid uuid:=nullif(p->>'id','')::uuid; l jsonb; n int;
begin
if coalesce(btrim(p->>'name'),'')='' then raise exception 'اكتب اسم المنتج'; end if;
if coalesce(p->>'unit','')='' then raise exception 'اختر وحدة الإنتاج'; end if;
if coalesce(nullif(p->>'sale_price','')::numeric,0)<0 or coalesce(nullif(p->>'labor_cost','')::numeric,0)<0 or coalesce(nullif(p->>'overhead_cost','')::numeric,0)<0 or coalesce(nullif(p->>'other_cost','')::numeric,0)<0 then raise exception 'الأسعار والتكاليف لا يمكن أن تكون سالبة'; end if;
select count(*)-count(distinct (x->>'material_id')||'|'||coalesce(x->>'stage','')) into n from jsonb_array_elements(coalesce(p->'lines','[]'::jsonb)) x;
if n>0 then raise exception 'توجد مادة مكررة في نفس المرحلة'; end if;
for l in select * from jsonb_array_elements(coalesce(p->'lines','[]'::jsonb)) loop
if not exists(select 1 from public.materials m where m.id=nullif(l->>'material_id','')::uuid) then raise exception 'مادة غير موجودة في قائمة المكونات'; end if;
end loop;
if pid is null then
insert into public.products(name,kind,category_id,size,unit,branch_id,sale_price,labor_cost,overhead_cost,other_cost,notes,active,image_url)
values(btrim(p->>'name'),coalesce(nullif(p->>'kind',''),'finished'),nullif(p->>'category_id','')::uuid,nullif(p->>'size',''),p->>'unit',nullif(p->>'branch_id','')::uuid,coalesce(nullif(p->>'sale_price','')::numeric,0),coalesce(nullif(p->>'labor_cost','')::numeric,0),coalesce(nullif(p->>'overhead_cost','')::numeric,0),coalesce(nullif(p->>'other_cost','')::numeric,0),nullif(p->>'notes',''),coalesce((p->>'active')::boolean,true),nullif(p->>'image_url','')) returning id into pid;
else
update public.products set name=btrim(p->>'name'),kind=coalesce(nullif(p->>'kind',''),'finished'),category_id=nullif(p->>'category_id','')::uuid,size=nullif(p->>'size',''),unit=p->>'unit',branch_id=nullif(p->>'branch_id','')::uuid,sale_price=coalesce(nullif(p->>'sale_price','')::numeric,0),labor_cost=coalesce(nullif(p->>'labor_cost','')::numeric,0),overhead_cost=coalesce(nullif(p->>'overhead_cost','')::numeric,0),other_cost=coalesce(nullif(p->>'other_cost','')::numeric,0),notes=nullif(p->>'notes',''),active=coalesce((p->>'active')::boolean,true),image_url=case when p ? 'image_url' then nullif(p->>'image_url','') else image_url end where id=pid;
if not found then raise exception 'لا تملك صلاحية تعديل هذا المنتج'; end if;
end if;
if p ? 'color' then perform public.save_product_color(pid, p->>'color'); end if;
perform public.save_product_bom(pid,coalesce(p->'lines','[]'::jsonb));
if p ? 'assembly_lines' then
 delete from public.assembly_lines where product_id=pid;
 for l in select * from jsonb_array_elements(p->'assembly_lines') loop
 insert into public.assembly_lines(product_id,component_id,qty) values(pid,nullif(l->>'component_id','')::uuid,(l->>'qty')::numeric);
 end loop;
end if;
return pid;
end $$;


--
-- Name: save_product_opening(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_product_opening(p jsonb) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare l jsonb; pid uuid := (p->>'product_id')::uuid; bid uuid; q numeric;
begin
  if pid is null then raise exception 'اختر المنتج'; end if;
  for l in select * from jsonb_array_elements(coalesce(p->'lines', '[]'::jsonb)) loop
    bid := nullif(l->>'branch_id','')::uuid;
    q := coalesce(nullif(l->>'qty','')::numeric, 0);
    if q < 0 then raise exception 'الرصيد الافتتاحي لا يمكن أن يكون سالباً'; end if;
    if q = 0 then
      delete from public.product_opening_stock where product_id = pid and branch_id is not distinct from bid;
    elsif exists (select 1 from public.product_opening_stock where product_id = pid and branch_id is not distinct from bid) then
      update public.product_opening_stock set qty = q where product_id = pid and branch_id is not distinct from bid and qty <> q;
    else
      insert into public.product_opening_stock (product_id, branch_id, qty) values (pid, bid, q);
    end if;
  end loop;
end $$;


--
-- Name: save_program_settings(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_program_settings(p jsonb) RETURNS void
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$ BEGIN INSERT INTO public.settings(id,company_name,currency,phone,address,invoice_note,logo_data) VALUES(1,btrim(p->>'company_name'),coalesce(nullif(p->>'currency',''),'ريال يمني'),nullif(p->>'phone',''),nullif(p->>'address',''),nullif(p->>'invoice_note',''),nullif(p->>'logo_data','')) ON CONFLICT(id) DO UPDATE SET company_name=excluded.company_name,currency=excluded.currency,phone=excluded.phone,address=excluded.address,invoice_note=excluded.invoice_note,logo_data=excluded.logo_data; IF coalesce(btrim(p->>'company_name'),'')='' THEN RAISE EXCEPTION 'اكتب اسم البرنامج'; END IF; END $$;


--
-- Name: save_purchase_invoice(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_purchase_invoice(p jsonb) RETURNS uuid
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare v_id uuid; l jsonb; v_sub numeric := 0; v_disc numeric; v_paid numeric; v_acc uuid; v_type text;
begin
  if jsonb_typeof(p->'lines') <> 'array' or jsonb_array_length(p->'lines') = 0 then raise exception 'أضف مادة واحدة على الأقل إلى الفاتورة'; end if;
  if nullif(p->>'supplier_id','') is null then raise exception 'اختر المورد'; end if;
  for l in select * from jsonb_array_elements(p->'lines') loop
    if nullif(l->>'material_id','') is null then raise exception 'اختر المادة في كل سطر'; end if;
    if coalesce((l->>'qty')::numeric, 0) <= 0 then raise exception 'الكمية يجب أن تكون أكبر من صفر'; end if;
    if coalesce((l->>'price')::numeric, 0) < 0 then raise exception 'السعر لا يمكن أن يكون سالباً'; end if;
    v_sub := v_sub + (l->>'qty')::numeric * coalesce((l->>'price')::numeric, 0);
  end loop;
  v_disc := coalesce(nullif(p->>'discount','')::numeric, 0);
  v_type := coalesce(nullif(p->>'payment_type',''), 'cash');
  v_paid := case when v_type = 'cash' then v_sub - v_disc when v_type = 'credit' then 0 else coalesce(nullif(p->>'paid','')::numeric, 0) end;
  v_acc := nullif(p->>'account_id','')::uuid;
  if v_disc < 0 or v_disc > v_sub then raise exception 'الخصم يجب أن يكون بين صفر وإجمالي الفاتورة'; end if;
  if v_paid < 0 or v_paid > v_sub - v_disc then raise exception 'المبلغ المدفوع يجب أن يكون بين صفر وصافي الفاتورة'; end if;
  if v_paid > 0 and v_acc is null then raise exception 'اختر الصندوق أو الحافظة التي سيُدفع منها المبلغ'; end if;
  if v_paid = 0 then v_acc := null; end if;

  if nullif(p->>'id','') is null then
    insert into public.purchase_invoices (supplier_ref, date, branch_id, supplier_id, payment_type, account_id, subtotal, discount, paid, notes)
    values (nullif(p->>'supplier_ref',''), coalesce(nullif(p->>'date','')::date, current_date), nullif(p->>'branch_id','')::uuid,
      (p->>'supplier_id')::uuid, v_type, v_acc, v_sub, v_disc, v_paid, nullif(p->>'notes',''))
    returning id into v_id;
  else
    v_id := (p->>'id')::uuid;
    delete from public.purchase_invoice_lines where invoice_id = v_id;
    update public.purchase_invoices set
      supplier_ref = nullif(p->>'supplier_ref',''), date = coalesce(nullif(p->>'date','')::date, date), branch_id = nullif(p->>'branch_id','')::uuid,
      supplier_id = (p->>'supplier_id')::uuid, payment_type = v_type, account_id = v_acc, subtotal = v_sub, discount = v_disc, paid = v_paid,
      notes = nullif(p->>'notes','')
    where id = v_id;
    if not found then raise exception 'الفاتورة غير موجودة أو لا تملك صلاحية تعديلها'; end if;
  end if;

  for l in select * from jsonb_array_elements(p->'lines') loop
    insert into public.purchase_invoice_lines (invoice_id, material_id, qty, price)
    values (v_id, (l->>'material_id')::uuid, (l->>'qty')::numeric, coalesce((l->>'price')::numeric, 0));
    if coalesce((p->>'update_costs')::boolean, true) and coalesce((l->>'price')::numeric, 0) > 0 then
      update public.materials set unit_cost = (l->>'price')::numeric where id = (l->>'material_id')::uuid;
    end if;
  end loop;
  return v_id;
end $$;


--
-- Name: save_sales_invoice(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_sales_invoice(p jsonb) RETURNS uuid
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare v_id uuid; l jsonb; v_sub numeric := 0; v_disc numeric; v_paid numeric; v_acc uuid;
begin
  if jsonb_typeof(p->'lines') <> 'array' or jsonb_array_length(p->'lines') = 0 then raise exception 'أضف منتجاً واحداً على الأقل إلى الفاتورة'; end if;
  if nullif(p->>'customer_id','') is null then raise exception 'اختر العميل'; end if;
  for l in select * from jsonb_array_elements(p->'lines') loop
    if nullif(l->>'product_id','') is null then raise exception 'اختر المنتج في كل سطر'; end if;
    if coalesce((l->>'qty')::numeric, 0) <= 0 then raise exception 'الكمية يجب أن تكون أكبر من صفر'; end if;
    if coalesce((l->>'price')::numeric, 0) < 0 then raise exception 'السعر لا يمكن أن يكون سالباً'; end if;
    v_sub := v_sub + (l->>'qty')::numeric * coalesce((l->>'price')::numeric, 0);
  end loop;
  v_disc := coalesce(nullif(p->>'discount','')::numeric, 0);
  v_paid := coalesce(nullif(p->>'paid','')::numeric, 0);
  v_acc := nullif(p->>'account_id','')::uuid;
  if v_disc < 0 or v_disc > v_sub then raise exception 'الخصم يجب أن يكون بين صفر وإجمالي الفاتورة'; end if;
  if v_paid < 0 then raise exception 'المبلغ الواصل لا يمكن أن يكون سالباً'; end if;
  if v_paid > v_sub - v_disc then raise exception 'المبلغ الواصل أكبر من صافي الفاتورة'; end if;
  if v_paid > 0 and v_acc is null then raise exception 'اختر الصندوق أو الحافظة لاستلام المبلغ الواصل'; end if;

  if nullif(p->>'id','') is null then
    insert into public.sales_invoices (date, branch_id, customer_id, sale_type, delivery_date, account_id, subtotal, discount, paid, status, notes)
    values (coalesce(nullif(p->>'date','')::date, current_date), nullif(p->>'branch_id','')::uuid, (p->>'customer_id')::uuid,
      coalesce(nullif(p->>'sale_type',''), 'ready'), nullif(p->>'delivery_date','')::date, v_acc, v_sub, v_disc, v_paid,
      coalesce(nullif(p->>'status',''), case when coalesce(nullif(p->>'sale_type',''), 'ready') = 'order_deposit' then 'pending' else 'delivered' end),
      nullif(p->>'notes',''))
    returning id into v_id;
  else
    v_id := (p->>'id')::uuid;
    delete from public.sales_invoice_lines where invoice_id = v_id;
    update public.sales_invoices set
      date = coalesce(nullif(p->>'date','')::date, date), branch_id = nullif(p->>'branch_id','')::uuid, customer_id = (p->>'customer_id')::uuid,
      sale_type = coalesce(nullif(p->>'sale_type',''), sale_type), delivery_date = nullif(p->>'delivery_date','')::date,
      account_id = v_acc, subtotal = v_sub, discount = v_disc, paid = v_paid,
      status = coalesce(nullif(p->>'status',''), status), notes = nullif(p->>'notes','')
    where id = v_id;
    if not found then raise exception 'الفاتورة غير موجودة أو لا تملك صلاحية تعديلها'; end if;
  end if;

  for l in select * from jsonb_array_elements(p->'lines') loop
    insert into public.sales_invoice_lines (invoice_id, product_id, description, qty, price)
    values (v_id, (l->>'product_id')::uuid, nullif(l->>'description',''), (l->>'qty')::numeric, coalesce((l->>'price')::numeric, 0));
  end loop;
  return v_id;
end $$;


--
-- Name: save_worker_week(jsonb); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.save_worker_week(p jsonb) RETURNS uuid
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
declare v_id uuid; l jsonb; v_draw numeric := 0; v_acc uuid;
begin
  if jsonb_typeof(p->'lines') <> 'array' or jsonb_array_length(p->'lines') = 0 then raise exception 'أضف عاملاً واحداً على الأقل'; end if;
  for l in select * from jsonb_array_elements(p->'lines') loop
    if nullif(l->>'worker_id','') is null then raise exception 'اختر العامل في كل سطر'; end if;
    if coalesce((l->>'days')::numeric, 0) < 0 or coalesce((l->>'days')::numeric, 0) > 7 then raise exception 'عدد الأيام يجب أن يكون بين 0 و 7'; end if;
    v_draw := v_draw + coalesce((l->>'drawing')::numeric, 0);
  end loop;
  v_acc := nullif(p->>'account_id','')::uuid;
  if v_draw > 0 and v_acc is null then raise exception 'اختر الصندوق الذي صُرفت منه سحبيات الأسبوع'; end if;

  if nullif(p->>'id','') is null then
    insert into public.worker_weeks (week_start, week_end, account_id, notes)
    values (coalesce(nullif(p->>'week_start','')::date, current_date), coalesce(nullif(p->>'week_end','')::date, current_date), v_acc, nullif(p->>'notes',''))
    returning id into v_id;
  else
    v_id := (p->>'id')::uuid;
    delete from public.worker_week_lines where week_id = v_id;
    update public.worker_weeks set week_start = coalesce(nullif(p->>'week_start','')::date, week_start),
      week_end = coalesce(nullif(p->>'week_end','')::date, week_end), account_id = v_acc, notes = nullif(p->>'notes','')
    where id = v_id;
    if not found then raise exception 'العملية غير موجودة أو لا تملك صلاحية تعديلها'; end if;
  end if;

  for l in select * from jsonb_array_elements(p->'lines') loop
    insert into public.worker_week_lines (week_id, worker_id, days, daily_wage, bonus, deduction, drawing)
    values (v_id, (l->>'worker_id')::uuid, coalesce((l->>'days')::numeric, 0), coalesce((l->>'daily_wage')::numeric, 0),
      coalesce((l->>'bonus')::numeric, 0), coalesce((l->>'deduction')::numeric, 0), coalesce((l->>'drawing')::numeric, 0));
  end loop;
  return v_id;
end $$;


--
-- Name: sync_product_opening(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_product_opening() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
begin
  if TG_OP in ('UPDATE','DELETE') then
    update public.products set opening_qty = 0 where id = old.product_id;
  end if;
  if TG_OP in ('INSERT','UPDATE') and (TG_OP = 'INSERT' or new.product_id is distinct from old.product_id) then
    update public.products set opening_qty = 0 where id = new.product_id;
  end if;
  return null;
end $$;


--
-- Name: touch_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.touch_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $$
begin new.updated_at := now(); return new; end $$;


--
-- Name: validate_assembly_line(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_assembly_line() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
IF NOT EXISTS(SELECT 1 FROM public.products WHERE id=new.product_id AND kind='finished') THEN RAISE EXCEPTION 'التجميع متاح للمنتجات تامة الصنع فقط'; END IF;
IF NOT EXISTS(SELECT 1 FROM public.products WHERE id=new.component_id AND kind='semi' AND active) THEN RAISE EXCEPTION 'اختر قطعة نصف مصنعة نشطة'; END IF;
RETURN new;
END $$;


--
-- Name: validate_consumption(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_consumption() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE o record;
BEGIN
SELECT status,production_path INTO o FROM public.production_orders WHERE id=new.order_id;
IF o.status='cancelled' THEN RAISE EXCEPTION 'لا يمكن تسجيل استهلاك على أمر إنتاج ملغى'; END IF;
IF o.production_path='assembly' THEN RAISE EXCEPTION 'أمر التجميع يستهلك قطعاً نصف مصنعة وليس مواد أولية'; END IF;
RETURN new;
END $$;


--
-- Name: validate_customer_appointment(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_customer_appointment() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$ BEGIN
 IF NEW.invoice_id IS NOT NULL AND NOT EXISTS (SELECT 1 FROM public.sales_invoices WHERE id=NEW.invoice_id AND customer_id=NEW.customer_id) THEN RAISE EXCEPTION 'الفاتورة لا تخص هذا العميل' USING ERRCODE='23514'; END IF;
 RETURN NEW;
END $$;


--
-- Name: validate_finished_sale(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_finished_sale() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
IF NOT EXISTS(SELECT 1 FROM public.products WHERE id=new.product_id AND kind='finished') THEN RAISE EXCEPTION 'القطع النصف مصنعة لا تباع في فواتير المنتجات الجاهزة'; END IF;
RETURN new;
END $$;


--
-- Name: validate_product_kind_usage(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_product_kind_usage() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
IF new.kind IS DISTINCT FROM old.kind AND (EXISTS(SELECT 1 FROM public.assembly_lines WHERE product_id=new.id OR component_id=new.id) OR EXISTS(SELECT 1 FROM public.assembly_consumption WHERE component_id=new.id) OR EXISTS(SELECT 1 FROM public.sales_invoice_lines WHERE product_id=new.id) OR EXISTS(SELECT 1 FROM public.production_orders WHERE product_id=new.id AND production_path='assembly')) THEN RAISE EXCEPTION 'لا يمكن تغيير نوع منتج مرتبط بمبيعات أو تجميع'; END IF;
RETURN new;
END $$;


--
-- Name: validate_production_path(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_production_path() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
BEGIN
IF new.production_path='assembly' THEN
IF NOT EXISTS(SELECT 1 FROM public.products WHERE id=new.product_id AND kind='finished' AND active) THEN RAISE EXCEPTION 'أمر التجميع يحتاج منتجاً تام الصنع نشطاً'; END IF;
IF NOT EXISTS(SELECT 1 FROM public.assembly_lines WHERE product_id=new.product_id) THEN RAISE EXCEPTION 'عرّف القطع النصف مصنعة في مكونات المنتج أولاً'; END IF;
IF EXISTS(SELECT 1 FROM public.production_consumption WHERE order_id=new.id AND notes IS DISTINCT FROM 'صرف تلقائي حسب مكونات المنتج') THEN RAISE EXCEPTION 'أمر التجميع لا يقبل استهلاك مواد أولية يدوياً'; END IF;
END IF;
RETURN new;
END $$;


--
-- Name: validate_purchase_return(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_purchase_return() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare inv record; bought numeric; returned numeric;
begin
  select * into inv from public.purchase_invoices where id = new.invoice_id;
  if not found then raise exception 'فاتورة الشراء غير موجودة'; end if;
  new.supplier_id := inv.supplier_id;
  select coalesce(sum(qty), 0) into bought from public.purchase_invoice_lines where invoice_id = new.invoice_id and material_id = new.material_id;
  if bought = 0 then raise exception 'هذه المادة غير موجودة في فاتورة الشراء المختارة'; end if;
  select coalesce(sum(qty), 0) into returned from public.purchase_returns where invoice_id = new.invoice_id and material_id = new.material_id and id <> new.id;
  if new.qty > bought - returned then
    raise exception 'الكمية المرتجعة (%) أكبر من الكمية المتاحة للإرجاع (%)', new.qty, bought - returned;
  end if;
  if new.refund_amount > new.qty * new.price then raise exception 'مبلغ الاسترداد أكبر من قيمة المرتجع'; end if;
  if new.refund_amount > 0 and new.refund_account_id is null then raise exception 'اختر الحساب الذي سيُستلم فيه الاسترداد'; end if;
  return new;
end $$;


--
-- Name: validate_receipt_invoice(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_receipt_invoice() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare inv record;
begin
  if new.invoice_id is not null then
    select customer_id, status into inv from public.sales_invoices where id = new.invoice_id;
    if not found then raise exception 'الفاتورة غير موجودة'; end if;
    if inv.customer_id <> new.customer_id then raise exception 'الفاتورة المختارة لا تخص هذا العميل'; end if;
    if inv.status = 'cancelled' then raise exception 'لا يمكن التحصيل على فاتورة ملغاة'; end if;
  end if;
  return new;
end $$;


--
-- Name: validate_sales_return(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_sales_return() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare inv record; sold numeric; returned numeric;
begin
  select * into inv from public.sales_invoices where id = new.invoice_id;
  if not found then raise exception 'الفاتورة غير موجودة'; end if;
  if inv.status = 'cancelled' then raise exception 'لا يمكن الإرجاع من فاتورة ملغاة'; end if;
  new.customer_id := inv.customer_id;
  select coalesce(sum(qty), 0) into sold from public.sales_invoice_lines where invoice_id = new.invoice_id and product_id = new.product_id;
  if sold = 0 then raise exception 'هذا المنتج غير موجود في الفاتورة المختارة'; end if;
  select coalesce(sum(qty), 0) into returned from public.sales_returns where invoice_id = new.invoice_id and product_id = new.product_id and id <> new.id;
  if new.qty > sold - returned then
    raise exception 'الكمية المرتجعة (%) أكبر من الكمية المتاحة للإرجاع (%)', new.qty, sold - returned;
  end if;
  if new.refund_amount > new.qty * new.price then raise exception 'مبلغ الاسترداد أكبر من قيمة المرتجع'; end if;
  if new.refund_amount > 0 and new.refund_account_id is null then raise exception 'اختر الحساب الذي سيُصرف منه الاسترداد'; end if;
  return new;
end $$;


--
-- Name: validate_settings_logo(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_settings_logo() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'public'
    AS $_$ BEGIN IF new.logo_data IS NOT NULL AND (length(new.logo_data)>750000 OR new.logo_data !~ '^data:image/png;base64,[A-Za-z0-9+/=]+$') THEN RAISE EXCEPTION 'الشعار يجب أن يكون صورة PNG صغيرة'; END IF; RETURN new; END $_$;


--
-- Name: validate_supplier_payment_invoice(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.validate_supplier_payment_invoice() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
declare sid uuid;
begin
  if new.invoice_id is not null then
    select supplier_id into sid from public.purchase_invoices where id = new.invoice_id;
    if not found then raise exception 'فاتورة الشراء غير موجودة'; end if;
    if sid <> new.supplier_id then raise exception 'الفاتورة المختارة لا تخص هذا المورد'; end if;
  end if;
  return new;
end $$;


--
-- Name: apply_rls(jsonb, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.apply_rls(wal jsonb, max_record_bytes integer DEFAULT (1024 * 1024)) RETURNS SETOF realtime.wal_rls
    LANGUAGE plpgsql
    AS $$
declare
    -- Regclass of the table e.g. public.notes
    entity_ regclass = (quote_ident(wal ->> 'schema') || '.' || quote_ident(wal ->> 'table'))::regclass;

    -- I, U, D, T: insert, update ...
    action realtime.action = (
        case wal ->> 'action'
            when 'I' then 'INSERT'
            when 'U' then 'UPDATE'
            when 'D' then 'DELETE'
            else 'ERROR'
        end
    );

    -- Is row level security enabled for the table
    is_rls_enabled bool = relrowsecurity from pg_class where oid = entity_;

    subscriptions realtime.subscription[] = array_agg(subs)
        from
            realtime.subscription subs
        where
            subs.entity = entity_
            -- Filter by action early - only get subscriptions interested in this action
            -- action_filter column can be: '*' (all), 'INSERT', 'UPDATE', or 'DELETE'
            and (subs.action_filter = '*' or subs.action_filter = action::text);

    -- Subscription vars
    working_role regrole;
    working_selected_columns text[];
    claimed_role regrole;
    claims jsonb;

    subscription_id uuid;
    subscription_has_access bool;
    visible_to_subscription_ids uuid[] = '{}';

    -- structured info for wal's columns
    columns realtime.wal_column[];
    -- previous identity values for update/delete
    old_columns realtime.wal_column[];

    -- the same values as wal2json sent them, which is what filters compare against
    raw_columns realtime.wal_column[] =
        array_agg((x->>'name', x->>'type', x->>'typeoid', x->'value', null, null)::realtime.wal_column)
        from jsonb_array_elements(wal -> 'columns') x;
    raw_old_columns realtime.wal_column[] =
        array_agg((x->>'name', x->>'type', x->>'typeoid', x->'value', null, null)::realtime.wal_column)
        from jsonb_array_elements(wal -> 'identity') x;

    error_record_exceeds_max_size boolean = octet_length(wal::text) > max_record_bytes;

    -- Primary jsonb output for record
    output jsonb;

    -- Loop record for iterating unique roles (outer loop)
    role_record record;
    -- Loop record for iterating unique selected_columns within a role (inner loop)
    cols_record record;
    -- Subscription ids visible at the role level (before fanning out by selected_columns)
    visible_role_sub_ids uuid[] = '{}';

begin
    perform set_config('role', null, true);

    columns =
        array_agg(
            (
                x->>'name',
                x->>'type',
                x->>'typeoid',
                realtime.cast(
                    (x->'value') #>> '{}',
                    coalesce(
                        (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                        (x->>'type')::regtype
                    )
                ),
                (pks ->> 'name') is not null,
                true
            )::realtime.wal_column
        )
        from
            jsonb_array_elements(wal -> 'columns') x
            left join jsonb_array_elements(wal -> 'pk') pks
                on (x ->> 'name') = (pks ->> 'name');

    old_columns =
        array_agg(
            (
                x->>'name',
                x->>'type',
                x->>'typeoid',
                realtime.cast(
                    (x->'value') #>> '{}',
                    coalesce(
                        (x->>'typeoid')::regtype, -- null when wal2json version <= 2.4
                        (x->>'type')::regtype
                    )
                ),
                (pks ->> 'name') is not null,
                true
            )::realtime.wal_column
        )
        from
            jsonb_array_elements(wal -> 'identity') x
            left join jsonb_array_elements(wal -> 'pk') pks
                on (x ->> 'name') = (pks ->> 'name');

    for role_record in
        select claims_role
        from (select distinct claims_role from unnest(subscriptions)) t
        order by claims_role::text
    loop
        working_role := role_record.claims_role;

        -- Update `is_selectable` for columns and old_columns (once per role)
        columns =
            array_agg(
                (
                    c.name,
                    c.type_name,
                    c.type_oid,
                    c.value,
                    c.is_pkey,
                    pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                )::realtime.wal_column
            )
            from
                unnest(columns) c;

        old_columns =
                array_agg(
                    (
                        c.name,
                        c.type_name,
                        c.type_oid,
                        c.value,
                        c.is_pkey,
                        pg_catalog.has_column_privilege(working_role, entity_, c.name, 'SELECT')
                    )::realtime.wal_column
                )
                from
                    unnest(old_columns) c;

        if action <> 'DELETE' and count(1) = 0 from unnest(columns) c where c.is_pkey then
            -- Fan out 400 error per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;
                return next (
                    jsonb_build_object(
                        'schema', wal ->> 'schema',
                        'table', wal ->> 'table',
                        'type', action
                    ),
                    is_rls_enabled,
                    (select array_agg(s.subscription_id) from unnest(subscriptions) as s where s.claims_role = working_role and (s.selected_columns is not distinct from working_selected_columns)),
                    array['Error 400: Bad Request, no primary key']
                )::realtime.wal_rls;
            end loop;

        -- The claims role does not have SELECT permission to the primary key of entity
        elsif action <> 'DELETE' and sum(c.is_selectable::int) <> count(1) from unnest(columns) c where c.is_pkey then
            -- Fan out 401 error per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;
                return next (
                    jsonb_build_object(
                        'schema', wal ->> 'schema',
                        'table', wal ->> 'table',
                        'type', action
                    ),
                    is_rls_enabled,
                    (select array_agg(s.subscription_id) from unnest(subscriptions) as s where s.claims_role = working_role and (s.selected_columns is not distinct from working_selected_columns)),
                    array['Error 401: Unauthorized']
                )::realtime.wal_rls;
            end loop;

        else
            -- Create the prepared statement (once per role)
            if is_rls_enabled and action <> 'DELETE' then
                if (select 1 from pg_prepared_statements where name = 'walrus_rls_stmt' limit 1) > 0 then
                    deallocate walrus_rls_stmt;
                end if;
                execute realtime.build_prepared_statement_sql('walrus_rls_stmt', entity_, columns);
            end if;

            -- Collect all visible subscription IDs for this role (filter check + RLS check)
            visible_role_sub_ids = '{}';

            for subscription_id, claims in (
                    select
                        subs.subscription_id,
                        subs.claims
                    from
                        unnest(subscriptions) subs
                    where
                        subs.entity = entity_
                        and subs.claims_role = working_role
                        and (
                            realtime.is_visible_through_filters(raw_columns, subs.filters)
                            or (
                              action = 'DELETE'
                              and realtime.is_visible_through_filters(raw_old_columns, subs.filters)
                            )
                        )
            ) loop

                if not is_rls_enabled or action = 'DELETE' then
                    visible_role_sub_ids = visible_role_sub_ids || subscription_id;
                else
                    -- Check if RLS allows the role to see the record
                    perform
                        -- Trim leading and trailing quotes from working_role because set_config
                        -- doesn't recognize the role as valid if they are included
                        set_config('role', trim(both '"' from working_role::text), true),
                        set_config('request.jwt.claims', claims::text, true);

                    execute 'execute walrus_rls_stmt' into subscription_has_access;

                    -- Reset the role on every FOR..LOOP batch execution.
                    -- The first batch of 10 rows is pre-fetched using the current connection role (PG internal behaviour)
                    -- then we have to reset it again otherwise it would use the role defined in the `set_config` above
                    -- to fetch the remaining rows when rows>10, which could be a user-defined role that lacks execution grants.
                    -- The flow is:
                    --   1. run batch with conn role
                    --   2. set_config working_role
                    --   3. execute walrus
                    --   4. reset role (revert)
                    --   5. repeat
                    perform set_config('role', null, true);

                    if subscription_has_access then
                        visible_role_sub_ids = visible_role_sub_ids || subscription_id;
                    end if;
                end if;
            end loop;

            perform set_config('role', null, true);

            -- Inner loop: per distinct selected_columns for this role
            for cols_record in
                select selected_columns
                from (select distinct selected_columns from unnest(subscriptions) s where s.claims_role = working_role) t
                order by coalesce(array_to_string(selected_columns, ','), '')
            loop
                working_selected_columns := cols_record.selected_columns;

                output = jsonb_build_object(
                    'schema', wal ->> 'schema',
                    'table', wal ->> 'table',
                    'type', action,
                    'commit_timestamp', to_char(
                        ((wal ->> 'timestamp')::timestamptz at time zone 'utc'),
                        'YYYY-MM-DD"T"HH24:MI:SS.MS"Z"'
                    ),
                    'columns', (
                        select
                            jsonb_agg(
                                jsonb_build_object(
                                    'name', pa.attname,
                                    'type', pt.typname
                                )
                                order by pa.attnum asc
                            )
                        from
                            pg_attribute pa
                            join pg_type pt
                                on pa.atttypid = pt.oid
                            left join (
                                select unnest(conkey) as pkey_attnum
                                from pg_constraint
                                where conrelid = entity_ and contype = 'p'
                            ) pk on pk.pkey_attnum = pa.attnum
                        where
                            attrelid = entity_
                            and attnum > 0
                            and pg_catalog.has_column_privilege(working_role, entity_, pa.attname, 'SELECT')
                            and (working_selected_columns is null or pa.attname = any(working_selected_columns) or pk.pkey_attnum is not null)
                    )
                )
                -- Add "record" key for insert and update
                || case
                    when action in ('INSERT', 'UPDATE') then
                        jsonb_build_object(
                            'record',
                            (
                                select
                                    jsonb_object_agg(
                                        -- if unchanged toast, get column name and value from old record
                                        coalesce((c).name, (oc).name),
                                        case
                                            when (c).name is null then (oc).value
                                            else (c).value
                                        end
                                    )
                                from
                                    unnest(columns) c
                                    full outer join unnest(old_columns) oc
                                        on (c).name = (oc).name
                                where
                                    coalesce((c).is_selectable, (oc).is_selectable)
                                    and (working_selected_columns is null or coalesce((c).name, (oc).name) = any(working_selected_columns) or coalesce((c).is_pkey, (oc).is_pkey))
                                    and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                            )
                        )
                    else '{}'::jsonb
                end
                -- Add "old_record" key for update and delete
                || case
                    when action = 'UPDATE' then
                        jsonb_build_object(
                                'old_record',
                                (
                                    select jsonb_object_agg((c).name, (c).value)
                                    from unnest(old_columns) c
                                    where
                                        (c).is_selectable
                                        and (working_selected_columns is null or (c).name = any(working_selected_columns) or (c).is_pkey)
                                        and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                                )
                            )
                    when action = 'DELETE' then
                        jsonb_build_object(
                            'old_record',
                            (
                                select jsonb_object_agg((c).name, (c).value)
                                from unnest(old_columns) c
                                where
                                    (c).is_selectable
                                    and (working_selected_columns is null or (c).name = any(working_selected_columns) or (c).is_pkey)
                                    and ( not error_record_exceeds_max_size or (octet_length((c).value::text) <= 64))
                                    and ( not is_rls_enabled or (c).is_pkey ) -- if RLS enabled, we can't secure deletes so filter to pkey
                            )
                        )
                    else '{}'::jsonb
                end;

                -- Filter visible_role_sub_ids to those matching the current selected_columns group
                visible_to_subscription_ids = coalesce(
                    (
                        select array_agg(s.subscription_id)
                        from unnest(subscriptions) s
                        where s.claims_role = working_role
                          and (s.selected_columns is not distinct from working_selected_columns)
                          and s.subscription_id = any(visible_role_sub_ids)
                    ),
                    '{}'::uuid[]
                );

                return next (
                    output,
                    is_rls_enabled,
                    visible_to_subscription_ids,
                    case
                        when error_record_exceeds_max_size then array['Error 413: Payload Too Large']
                        else '{}'
                    end
                )::realtime.wal_rls;
            end loop;

        end if;
    end loop;

    perform set_config('role', null, true);
end;
$$;


--
-- Name: authorize(text, text, text, text, text, text[], text[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.authorize(role_name text, topic_name text, claims text, sub text, headers text, read_extensions text[], write_extensions text[], OUT read_allowed boolean[], OUT write_allowed boolean[]) RETURNS record
    LANGUAGE plpgsql
    AS $$
declare
  probe_ids uuid[];
  probe_inserted_at timestamp := now() at time zone 'utc';
  visible_ids uuid[];
  ext text;
  allowed boolean;
begin
  -- The probe inserts are rolled back, but they still give the transaction an xid, so it ends
  -- in a commit. Nothing durable was written, so skip waiting on the WAL flush and sync standbys.
  -- Set outside the block below, whose rollback would undo it.
  perform set_config('synchronous_commit', 'off', true);

  -- The RAISE at the end of this block rolls back everything in it.
  begin
    probe_ids := array(select gen_random_uuid() from unnest(read_extensions));

    insert into realtime.messages (id, topic, extension, inserted_at, updated_at)
    select p.id, topic_name, p.extension, probe_inserted_at, probe_inserted_at
    from unnest(probe_ids, read_extensions) as p(id, extension);

    perform set_config('role', role_name, true),
            set_config('realtime.topic', topic_name, true),
            set_config('request.jwt.claims', claims, true),
            set_config('request.jwt.claim.sub', sub, true),
            set_config('request.jwt.claim.role', role_name, true),
            set_config('request.headers', headers, true);

    -- One lookup for every probe, by the full primary key.
    visible_ids := array(
      select m.id
      from realtime.messages m
      where m.inserted_at = probe_inserted_at
        and m.id = any(probe_ids));

    read_allowed := array(
      select p.id = any(visible_ids)
      from unnest(probe_ids) with ordinality as p(id, n)
      order by p.n);

    write_allowed := '{}';

    foreach ext in array write_extensions loop
      begin
        insert into realtime.messages (topic, extension, inserted_at, updated_at)
        values (topic_name, ext, now() at time zone 'utc', now() at time zone 'utc');

        allowed := true;
      exception when insufficient_privilege then
        allowed := false;
      end;

      write_allowed := write_allowed || allowed;
    end loop;

    raise sqlstate 'RTA01';
  exception when sqlstate 'RTA01' then
    null;
  end;
end;
$$;


--
-- Name: broadcast_changes(text, text, text, text, text, record, record, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.broadcast_changes(topic_name text, event_name text, operation text, table_name text, table_schema text, new record, old record, level text DEFAULT 'ROW'::text) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    -- Declare a variable to hold the JSONB representation of the row
    row_data jsonb := '{}'::jsonb;
BEGIN
    IF level = 'STATEMENT' THEN
        RAISE EXCEPTION 'function can only be triggered for each row, not for each statement';
    END IF;
    -- Check the operation type and handle accordingly
    IF operation = 'INSERT' OR operation = 'UPDATE' OR operation = 'DELETE' THEN
        row_data := jsonb_build_object('old_record', OLD, 'record', NEW, 'operation', operation, 'table', table_name, 'schema', table_schema);
        PERFORM realtime.send (row_data, event_name, topic_name);
    ELSE
        RAISE EXCEPTION 'Unexpected operation type: %', operation;
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Failed to process the row: %', SQLERRM;
END;

$$;


--
-- Name: build_prepared_statement_sql(text, regclass, realtime.wal_column[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.build_prepared_statement_sql(prepared_statement_name text, entity regclass, columns realtime.wal_column[]) RETURNS text
    LANGUAGE sql
    AS $$
      /*
      Builds a sql string that, if executed, creates a prepared statement to
      tests retrive a row from *entity* by its primary key columns.
      Example
          select realtime.build_prepared_statement_sql('public.notes', '{"id"}'::text[], '{"bigint"}'::text[])
      */
          select
      'prepare ' || prepared_statement_name || ' as
          select
              exists(
                  select
                      1
                  from
                      ' || entity || '
                  where
                      ' || string_agg(quote_ident(pkc.name) || '=' || quote_nullable(pkc.value #>> '{}') , ' and ') || '
              )'
          from
              unnest(columns) pkc
          where
              pkc.is_pkey
          group by
              entity
      $$;


--
-- Name: cast(text, regtype); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime."cast"(val text, type_ regtype) RETURNS jsonb
    LANGUAGE plpgsql IMMUTABLE
    AS $$
declare
  res jsonb;
begin
  if type_::text = 'bytea' then
    return to_jsonb(val);
  end if;
  execute format('select to_jsonb(%L::'|| type_::text || ')', val) into res;
  return res;
end
$$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text) RETURNS boolean
    LANGUAGE plpgsql IMMUTABLE
    AS $$
/*
Casts *val_1* and *val_2* as type *type_* and check the *op* condition for truthiness
*/
declare
    op_symbol text = (
        case
            when op = 'eq' then '='
            when op = 'neq' then '!='
            when op = 'lt' then '<'
            when op = 'lte' then '<='
            when op = 'gt' then '>'
            when op = 'gte' then '>='
            when op = 'in' then '= any'
            else 'UNKNOWN OP'
        end
    );
    res boolean;
begin
    execute format(
        'select %L::'|| type_::text || ' ' || op_symbol
        || ' ( %L::'
        || (
            case
                when op = 'in' then type_::text || '[]'
                else type_::text end
        )
        || ')', val_1, val_2) into res;
    return res;
end;
$$;


--
-- Name: check_equality_op(realtime.equality_op, regtype, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.check_equality_op(op realtime.equality_op, type_ regtype, val_1 text, val_2 text, negate boolean) RETURNS boolean
    LANGUAGE plpgsql STABLE
    AS $$
declare
    op_symbol text;
    res boolean;
begin
    -- IS DISTINCT FROM / IS NOT DISTINCT FROM: infix, both sides typed literals
    if op = 'isdistinct' then
        execute format(
            'select %L::%s %s %L::%s',
            val_1,
            type_::text,
            case when negate then 'IS NOT DISTINCT FROM' else 'IS DISTINCT FROM' end,
            val_2,
            type_::text
        ) into res;
        return res;
    end if;

    -- IS requires a keyword RHS (NULL, TRUE, FALSE, UNKNOWN), not a typed literal
    if op = 'is' then
        if val_2 not in ('null', 'true', 'false', 'unknown') then
            raise exception 'invalid value for is filter: must be null, true, false, or unknown';
        end if;
        execute format(
            'select %L::%s %s %s',
            val_1,
            type_::text,
            case when negate then 'IS NOT' else 'IS' end,
            upper(val_2)
        ) into res;
        return res;
    end if;

    op_symbol = case
        when op = 'eq'    then '='
        when op = 'neq'   then '!='
        when op = 'lt'    then '<'
        when op = 'lte'   then '<='
        when op = 'gt'    then '>'
        when op = 'gte'   then '>='
        when op = 'in'    then '= any'
        when op = 'like'   then 'LIKE'
        when op = 'ilike'  then 'ILIKE'
        when op = 'match'  then '~'
        when op = 'imatch' then '~*'
        else null
    end;

    if op_symbol is null then
        raise exception 'unsupported equality operator: %', op::text;
    end if;

    execute format(
        'select %L::%s %s (%L::%s)',
        val_1,
        type_::text,
        op_symbol,
        val_2,
        case when op = 'in' then type_::text || '[]' else type_::text end
    ) into res;

    return case when negate then not res else res end;
end;
$$;


--
-- Name: filters_hash(realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.filters_hash(filters realtime.user_defined_filter[]) RETURNS bytea
    LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
    AS $$
  select pg_catalog.int8send(pg_catalog.hash_array_extended(filters, 0))
      || pg_catalog.int8send(pg_catalog.hash_array_extended(filters, 1))
$$;


--
-- Name: is_visible_through_filters(realtime.wal_column[], realtime.user_defined_filter[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.is_visible_through_filters(columns realtime.wal_column[], filters realtime.user_defined_filter[]) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
    select
        filters is null
        or array_length(filters, 1) is null
        or coalesce(
            count(col.name) = count(1)
            and sum(
                realtime.check_equality_op(
                    op:=f.op,
                    type_:=coalesce(col.type_oid::regtype, col.type_name::regtype),
                    val_1:=col.value #>> '{}',
                    val_2:=f.value,
                    negate:=coalesce(f.negate, false)
                )::int
            ) filter (where col.name is not null) = count(col.name),
            false
        )
    from
        unnest(filters) f
        left join unnest(columns) col
            on f.column_name = col.name;
$$;


--
-- Name: list_changes(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS TABLE(wal jsonb, is_rls_enabled boolean, subscription_ids uuid[], errors text[], slot_changes_count bigint)
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
  WITH pub AS (
    SELECT
      concat_ws(
        ',',
        CASE WHEN bool_or(pubinsert) THEN 'insert' ELSE NULL END,
        CASE WHEN bool_or(pubupdate) THEN 'update' ELSE NULL END,
        CASE WHEN bool_or(pubdelete) THEN 'delete' ELSE NULL END
      ) AS w2j_actions,
      coalesce(
        string_agg(
          realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
          ','
        ) filter (WHERE ppt.tablename IS NOT NULL),
        ''
      ) AS w2j_add_tables
    FROM pg_publication pp
    LEFT JOIN pg_publication_tables ppt ON pp.pubname = ppt.pubname
    WHERE pp.pubname = publication
    GROUP BY pp.pubname
    LIMIT 1
  ),
  -- MATERIALIZED ensures pg_logical_slot_get_changes is called exactly once
  w2j AS MATERIALIZED (
    SELECT x.*, pub.w2j_add_tables
    FROM pub,
         pg_logical_slot_get_changes(
           slot_name, null, max_changes,
           'include-pk', 'true',
           'include-transaction', 'false',
           'include-timestamp', 'true',
           'include-type-oids', 'true',
           'format-version', '2',
           'actions', pub.w2j_actions,
           'add-tables', pub.w2j_add_tables
         ) x
  ),
  slot_count AS (
    SELECT count(*)::bigint AS cnt
    FROM w2j
    WHERE w2j.w2j_add_tables <> ''
  ),
  rls_filtered AS (
    SELECT xyz.wal, xyz.is_rls_enabled, xyz.subscription_ids, xyz.errors
    FROM w2j,
         realtime.apply_rls(
           wal := w2j.data::jsonb,
           max_record_bytes := max_record_bytes
         ) xyz(wal, is_rls_enabled, subscription_ids, errors)
    WHERE w2j.w2j_add_tables <> ''
      AND xyz.subscription_ids[1] IS NOT NULL
  )
  SELECT rf.wal, rf.is_rls_enabled, rf.subscription_ids, rf.errors, sc.cnt
  FROM rls_filtered rf, slot_count sc

  UNION ALL

  SELECT null, null, null, null, sc.cnt
  FROM slot_count sc
  WHERE NOT EXISTS (SELECT 1 FROM rls_filtered)
$$;


--
-- Name: list_changes_sync(name, name, integer, integer); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.list_changes_sync(publication name, slot_name name, max_changes integer, max_record_bytes integer) RETURNS TABLE(wal jsonb, is_rls_enabled boolean, subscription_ids uuid[], errors text[], slot_changes_count bigint)
    LANGUAGE sql
    SET log_min_messages TO 'fatal'
    AS $$
  WITH pub AS (
    SELECT
      concat_ws(
        ',',
        CASE WHEN bool_or(pubinsert) THEN 'insert' ELSE NULL END,
        CASE WHEN bool_or(pubupdate) THEN 'update' ELSE NULL END,
        CASE WHEN bool_or(pubdelete) THEN 'delete' ELSE NULL END
      ) AS w2j_actions,
      coalesce(
        string_agg(
          realtime.quote_wal2json(format('%I.%I', schemaname, tablename)::regclass),
          ','
        ) filter (WHERE ppt.tablename IS NOT NULL),
        ''
      ) AS w2j_add_tables
    FROM pg_publication pp
    LEFT JOIN pg_publication_tables ppt ON pp.pubname = ppt.pubname
    WHERE pp.pubname = publication
    GROUP BY pp.pubname
    LIMIT 1
  ),
  -- MATERIALIZED ensures the slot is read exactly once.
  consumed AS MATERIALIZED (
    SELECT x.*, pub.w2j_add_tables
    FROM pub,
         realtime.settled_changes(
           slot_name, max_changes,
           'include-pk', 'true',
           'include-transaction', 'false',
           'include-timestamp', 'true',
           'include-type-oids', 'true',
           'format-version', '2',
           'actions', pub.w2j_actions,
           'add-tables', pub.w2j_add_tables
         ) x
  ),
  slot_count AS (
    SELECT count(*)::bigint AS cnt
    FROM consumed
    WHERE consumed.w2j_add_tables <> ''
  ),
  rls_filtered AS (
    SELECT xyz.wal, xyz.is_rls_enabled, xyz.subscription_ids, xyz.errors
    FROM consumed,
         realtime.apply_rls(
           wal := consumed.data::jsonb,
           max_record_bytes := max_record_bytes
         ) xyz(wal, is_rls_enabled, subscription_ids, errors)
    WHERE consumed.w2j_add_tables <> ''
      AND xyz.subscription_ids[1] IS NOT NULL
  )
  SELECT rf.wal, rf.is_rls_enabled, rf.subscription_ids, rf.errors, sc.cnt
  FROM rls_filtered rf, slot_count sc

  UNION ALL

  SELECT null, null, null, null, sc.cnt
  FROM slot_count sc
  WHERE NOT EXISTS (SELECT 1 FROM rls_filtered)
$$;


--
-- Name: quote_wal2json(regclass); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.quote_wal2json(entity regclass) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
  SELECT
    realtime.wal2json_escape_identifier(nsp.nspname::text)
    || '.'
    || realtime.wal2json_escape_identifier(pc.relname::text)
  FROM pg_class pc
  JOIN pg_namespace nsp ON pc.relnamespace = nsp.oid
  WHERE pc.oid = entity
$$;


--
-- Name: send(jsonb, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send(payload jsonb, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
  final_payload jsonb;
BEGIN
  BEGIN
    generated_id := gen_random_uuid();

    -- Check if payload has an 'id' key, if not, add the generated UUID
    IF payload ? 'id' THEN
      final_payload := payload;
    ELSE
      final_payload := jsonb_set(payload, '{id}', to_jsonb(generated_id));
    END IF;

    -- Set the topic configuration
    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    INSERT INTO realtime.messages (id, payload, event, topic, private, extension)
    VALUES (generated_id, final_payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE WARNING 'WarnSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: send_binary(bytea, text, text, boolean); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.send_binary(payload bytea, event text, topic text, private boolean DEFAULT true) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
  generated_id uuid;
BEGIN
  BEGIN
    generated_id := gen_random_uuid();

    EXECUTE format('SET LOCAL realtime.topic TO %L', topic);

    INSERT INTO realtime.messages (id, binary_payload, event, topic, private, extension)
    VALUES (generated_id, payload, event, topic, private, 'broadcast');
  EXCEPTION
    WHEN OTHERS THEN
      RAISE WARNING 'WarnSendingBroadcastMessage: %', SQLERRM;
  END;
END;
$$;


--
-- Name: settled_changes(name, integer, text[]); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.settled_changes(slot_name name, max_changes integer, VARIADIC opts text[]) RETURNS TABLE(lsn pg_lsn, xid xid, data text)
    LANGUAGE plpgsql
    AS $$
declare
  upto pg_lsn;
  total bigint;
  xids xid[];
  starts bigint[];
  snapshot pg_snapshot;
  running_xids xid[];
  xmax_age int;
  cut bigint;
begin
  -- Each statement in a volatile function takes its own snapshot, which is what lets the
  -- check below see a writer that was still in flight when the peek ran. Under REPEATABLE
  -- READ the snapshot never advances, so a deferred change would never be released.
  if current_setting('transaction_isolation') <> 'read committed' then
    raise exception 'realtime.settled_changes requires READ COMMITTED';
  end if;

  -- The peek and the read below cover the same WAL, so the read cannot reach a commit the
  -- check never saw.
  upto := pg_current_wal_flush_lsn();

  -- One entry per transaction, in commit order: its xid and the position of its first
  -- change. The peek uses the caller's own options, so max_changes counts exactly what the
  -- read counts. A non-transactional logical message is emitted as soon as it is decoded,
  -- tagged with the xid of whatever transaction wrote it, so it does not mark where that
  -- transaction starts.
  select coalesce(sum(g.n), 0),
         array_agg(g.x order by g.first) filter (where g.first is not null),
         array_agg(g.first order by g.first) filter (where g.first is not null)
    into total, xids, starts
    from (
      select p.xid as x, count(*) as n,
             min(p.ord) filter (where not case
               when starts_with(p.data, '{"action":"M"') then (p.data::jsonb->>'transactional')::boolean is false
               else false
             end) as first
      from pg_logical_slot_peek_changes(slot_name, upto, max_changes, variadic opts)
           with ordinality as p(lsn, xid, data, ord)
      group by p.xid
    ) g;

  -- Nothing for the caller, but the slot still has to move past what the peek covered.
  if total = 0 then
    perform pg_replication_slot_advance(slot_name, upto);
    return;
  end if;

  if xids is not null then
    -- Taken after the peek is materialized, so a writer that was still in flight during
    -- decoding is guaranteed to show up here.
    snapshot := pg_current_snapshot();

    -- A commit record reaches the WAL before the writer leaves the proc array, so a change
    -- can be decoded while its row is invisible. apply_rls would resolve a policy against a
    -- row it cannot see and authorize it for nobody, while the read consumed it regardless.
    --
    -- xip lists transactions running when the snapshot was taken. It does not cover a writer
    -- whose xid sits at or beyond xmax, which never appears there, so the horizon is checked
    -- too. age() counts backwards from the current xid and so compares correctly across
    -- wraparound.
    select coalesce(array_agg(running.x::xid), array[]::xid[])
      into running_xids
      from pg_snapshot_xip(snapshot) running(x);
    xmax_age := age(pg_snapshot_xmax(snapshot)::xid);

    select min(u.s) into cut
      from unnest(xids, starts) as u(x, s)
      where u.x = any(running_xids) or age(u.x) <= xmax_age;
  end if;

  -- The read stops right after the commit that brings its count to upto_nchanges, so the
  -- count of changes in front of the first unsettled transaction stops it just before that
  -- transaction.
  if cut is null then
    return query
      select p.* from pg_logical_slot_get_changes(slot_name, upto, max_changes, variadic opts) p;
  elsif cut > 1 then
    return query
      select p.* from pg_logical_slot_get_changes(slot_name, upto, (cut - 1)::int, variadic opts) p;
  end if;
end;
$$;


--
-- Name: subscription_check_filters(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.subscription_check_filters() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
declare
    col_names text[] = coalesce(
            array_agg(a.attname order by a.attnum),
            '{}'::text[]
        )
        from
            pg_catalog.pg_attribute a
        where
            a.attrelid = new.entity
            and a.attnum > 0
            and not a.attisdropped
            and pg_catalog.has_column_privilege(
                (new.claims ->> 'role'),
                a.attrelid,
                a.attnum,
                'SELECT'
            );
    filter realtime.user_defined_filter;
    col_type regtype;
    in_val jsonb;
    selected_col text;
begin
    for filter in select * from unnest(new.filters) loop
        if not filter.column_name = any(col_names) then
            raise exception 'invalid column for filter %', filter.column_name;
        end if;

        col_type = (
            select atttypid::regtype
            from pg_catalog.pg_attribute
            where attrelid = new.entity
                  and attname = filter.column_name
        );
        if col_type is null then
            raise exception 'failed to lookup type for column %', filter.column_name;
        end if;

        if filter.op = 'in'::realtime.equality_op then
            in_val = realtime.cast(filter.value, (col_type::text || '[]')::regtype);
            if coalesce(jsonb_array_length(in_val), 0) > 100 then
                raise exception 'too many values for `in` filter. Maximum 100';
            end if;
        elsif filter.op = 'is'::realtime.equality_op then
            -- `is` requires a keyword RHS rather than a typed literal
            if filter.value not in ('null', 'true', 'false', 'unknown') then
                raise exception 'invalid value for is filter: must be null, true, false, or unknown';
            end if;
            -- IS NULL works for any type, but IS TRUE/FALSE/UNKNOWN require a boolean
            -- operand. Reject the non-null keywords on non-boolean columns here so they
            -- don't abort apply_rls at WAL time.
            if filter.value <> 'null' and col_type <> 'boolean'::regtype then
                raise exception 'is % filter requires a boolean column, got %', filter.value, col_type::text;
            end if;
        elsif filter.op in ('like'::realtime.equality_op, 'ilike'::realtime.equality_op) then
            -- like/ilike apply the text pattern operator (~~); reject column types that
            -- have no such operator instead of failing at WAL time
            if not exists (
                select 1 from pg_catalog.pg_operator
                where oprname = '~~' and oprleft = col_type
            ) then
                raise exception 'operator % requires a text-compatible column type, got %', filter.op::text, col_type::text;
            end if;
        elsif filter.op in ('match'::realtime.equality_op, 'imatch'::realtime.equality_op) then
            -- match/imatch apply the regex operators ~ / ~*; reject column types that have
            -- no such operator (e.g. integer) instead of failing at WAL time, mirroring the
            -- like/ilike guard above.
            if not exists (
                select 1 from pg_catalog.pg_operator
                where oprname = case when filter.op = 'imatch'::realtime.equality_op then '~*' else '~' end
                  and oprleft = col_type
                  and oprright = col_type
                  and oprresult = 'boolean'::regtype
            ) then
                raise exception 'operator % requires a text-compatible column type, got %', filter.op::text, col_type::text;
            end if;
            -- validate the regex eagerly so a bad pattern is rejected here, not inside
            -- apply_rls where it would abort the WAL stream for the entity
            begin
                perform '' ~ filter.value;
            exception when others then
                raise exception 'invalid regular expression for % filter: %', filter.op::text, sqlerrm;
            end;
        else
            -- eq/neq/lt/lte/gt/gte: value must be coercable to the type
            perform realtime.cast(filter.value, col_type);
        end if;
    end loop;

    if new.selected_columns is not null then
        for selected_col in select * from unnest(new.selected_columns) loop
            if not selected_col = any(col_names) then
                raise exception 'invalid column for select %', selected_col;
            end if;
        end loop;
    end if;

    -- Apply consistent order to filters so the unique constraint can't be tricked by a
    -- different filter order. negate is part of the sort key.
    new.filters = coalesce(
        array_agg(f order by f.column_name, f.op, f.value, f.negate),
        '{}'
    ) from unnest(new.filters) f;

    -- Normalize selected_columns order so ARRAY['a','b'] and ARRAY['b','a'] are treated
    -- as the same subscription group in apply_rls. Preserve an empty array as '{}'
    -- ("primary keys only") so it stays distinct from NULL ("all columns"); array_agg
    -- over an empty set would otherwise collapse '{}' back to NULL.
    if new.selected_columns is not null then
        new.selected_columns = coalesce(
            (
                select array_agg(c order by c)
                from unnest(new.selected_columns) c
            ),
            '{}'::text[]
        );
    end if;

    return new;
end;
$$;


--
-- Name: to_regrole(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.to_regrole(role_name text) RETURNS regrole
    LANGUAGE sql IMMUTABLE
    AS $$ select role_name::regrole $$;


--
-- Name: topic(); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.topic() RETURNS text
    LANGUAGE sql STABLE
    AS $$
select nullif(current_setting('realtime.topic', true), '')::text;
$$;


--
-- Name: wal2json_escape_identifier(text); Type: FUNCTION; Schema: realtime; Owner: -
--

CREATE FUNCTION realtime.wal2json_escape_identifier(name text) RETURNS text
    LANGUAGE sql IMMUTABLE STRICT
    AS $$
  -- Prefix `\`, `,`, `.`, and any whitespace with `\`
  SELECT regexp_replace(name, '([\\,.[:space:]])', '\\\1', 'g')
$$;


--
-- Name: allow_any_operation(text[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.allow_any_operation(expected_operations text[]) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT CASE
      WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
      ELSE raw_operation
    END AS current_operation
    FROM current_operation
  )
  SELECT EXISTS (
    SELECT 1
    FROM normalized n
    CROSS JOIN LATERAL unnest(expected_operations) AS expected_operation
    WHERE expected_operation IS NOT NULL
      AND expected_operation <> ''
      AND n.current_operation = CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END
  );
$$;


--
-- Name: allow_only_operation(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.allow_only_operation(expected_operation text) RETURNS boolean
    LANGUAGE sql STABLE
    AS $$
  WITH current_operation AS (
    SELECT storage.operation() AS raw_operation
  ),
  normalized AS (
    SELECT
      CASE
        WHEN raw_operation LIKE 'storage.%' THEN substr(raw_operation, 9)
        ELSE raw_operation
      END AS current_operation,
      CASE
        WHEN expected_operation LIKE 'storage.%' THEN substr(expected_operation, 9)
        ELSE expected_operation
      END AS requested_operation
    FROM current_operation
  )
  SELECT CASE
    WHEN requested_operation IS NULL OR requested_operation = '' THEN FALSE
    ELSE COALESCE(current_operation = requested_operation, FALSE)
  END
  FROM normalized;
$$;


--
-- Name: can_insert_object(text, text, uuid, jsonb); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.can_insert_object(bucketid text, name text, owner uuid, metadata jsonb) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
  INSERT INTO "storage"."objects" ("bucket_id", "name", "owner", "metadata") VALUES (bucketid, name, owner, metadata);
  -- hack to rollback the successful insert
  RAISE sqlstate 'PT200' using
  message = 'ROLLBACK',
  detail = 'rollback successful insert';
END
$$;


--
-- Name: delete_lifecycle_objects(uuid[]); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.delete_lifecycle_objects(object_ids uuid[]) RETURNS TABLE(id uuid, is_delete_marker boolean, metadata jsonb)
    LANGUAGE plpgsql
    AS $$
DECLARE
    object_id uuid;
    deleted_row storage.objects%ROWTYPE;
    deleted_ids uuid[];
    deleted_markers boolean[];
    deleted_metadata jsonb[];
    bulk_deleted boolean := false;
BEGIN
    -- Surface pre-existing deferred violations instead of treating them as blocked rows.
    SET CONSTRAINTS ALL IMMEDIATE;
    PERFORM set_config('storage.allow_delete_query', 'true', true);

    -- One subxact keeps the subxid cache from overflowing; rows return only once it commits.
    BEGIN
        WITH deleted AS (
            DELETE FROM storage.objects AS object_row
              WHERE object_row.id = ANY(object_ids) AND object_row.archived_at IS NOT NULL
              RETURNING object_row.id, object_row.is_delete_marker, object_row.metadata
        )
        SELECT array_agg(deleted.id), array_agg(deleted.is_delete_marker), array_agg(deleted.metadata)
          INTO deleted_ids, deleted_markers, deleted_metadata
          FROM deleted;
        bulk_deleted := true;
    EXCEPTION
        WHEN OTHERS THEN
            -- User triggers may use insufficient_privilege to block a row.
            IF SQLSTATE <> '42501' AND left(SQLSTATE, 2) IN ('08', '40', '42', '53', '55', '57', '58', 'XX') THEN
                RAISE;
            END IF;
    END;
    IF bulk_deleted THEN
        RETURN QUERY SELECT * FROM unnest(deleted_ids, deleted_markers, deleted_metadata);
        RETURN;
    END IF;

    FOREACH object_id IN ARRAY object_ids LOOP
        BEGIN
            DELETE FROM storage.objects AS object_row
              WHERE object_row.id = object_id AND object_row.archived_at IS NOT NULL
              RETURNING object_row.* INTO deleted_row;
            IF FOUND THEN
                id := deleted_row.id;
                is_delete_marker := deleted_row.is_delete_marker;
                metadata := deleted_row.metadata;
                RETURN NEXT;
            END IF;
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLSTATE <> '42501' AND left(SQLSTATE, 2) IN ('08', '40', '42', '53', '55', '57', '58', 'XX') THEN
                    RAISE;
                END IF;
        END;
    END LOOP;
END;
$$;


--
-- Name: enforce_bucket_lifecycle_service_role(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_lifecycle_service_role() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
  IF current_user::text IS DISTINCT FROM TG_ARGV[0] THEN
    -- Keep this check AFTER caller RLS accepts the proposed row. The API
    -- recognizes this exact signal after rolling back its permission probe.
    RAISE EXCEPTION 'bucket control columns may only be changed by the configured storage service role'
      USING ERRCODE = 'PST01',
            SCHEMA = TG_TABLE_SCHEMA,
            TABLE = TG_TABLE_NAME,
            CONSTRAINT = TG_NAME;
  END IF;

  RETURN NULL;
END;
$$;


--
-- Name: enforce_bucket_name_length(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_bucket_name_length() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
begin
    if length(new.name) > 100 then
        raise exception 'bucket name "%" is too long (% characters). Max is 100.', new.name, length(new.name);
    end if;
    return new;
end;
$$;


--
-- Name: enforce_versioning_status_transition(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.enforce_versioning_status_transition() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NEW.versioning_status = OLD.versioning_status THEN
        RETURN NEW;
    END IF;

    IF NEW.versioning_status = 'DISABLED' OR
       (OLD.versioning_status = 'DISABLED' AND NEW.versioning_status = 'SUSPENDED') THEN
        RAISE EXCEPTION 'Cannot transition bucket versioning status from % to %',
            OLD.versioning_status, NEW.versioning_status;
    END IF;

    RETURN NEW;
END;
$$;


--
-- Name: extension(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.extension(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
    _filename text;
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Get the last path segment (the actual filename)
    SELECT _parts[array_length(_parts, 1)] INTO _filename;
    -- Extract extension: reverse, split on '.', then reverse again
    RETURN reverse(split_part(reverse(_filename), '.', 1));
END
$$;


--
-- Name: filename(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.filename(name text) RETURNS text
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    SELECT string_to_array(name, '/') INTO _parts;
    RETURN _parts[array_length(_parts, 1)];
END
$$;


--
-- Name: foldername(text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.foldername(name text) RETURNS text[]
    LANGUAGE plpgsql IMMUTABLE
    AS $$
DECLARE
    _parts text[];
BEGIN
    -- Split on "/" to get path segments
    SELECT string_to_array(name, '/') INTO _parts;
    -- Return everything except the last segment
    RETURN _parts[1 : array_length(_parts,1) - 1];
END
$$;


--
-- Name: get_common_prefix(text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_common_prefix(p_key text, p_prefix text, p_delimiter text) RETURNS text
    LANGUAGE sql IMMUTABLE
    AS $$
SELECT CASE
    WHEN p_delimiter <> ''
         AND position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1)) > 0
    THEN left(
        p_key,
        length(p_prefix)
            + position(p_delimiter IN substring(p_key FROM length(p_prefix) + 1))
            + length(p_delimiter) - 1
    )
    ELSE NULL
END;
$$;


--
-- Name: get_size_by_bucket(text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.get_size_by_bucket(noncurrent_versions text DEFAULT 'include'::text, delete_markers text DEFAULT 'include'::text) RETURNS TABLE(size bigint, bucket_id text)
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'include');
    delete_markers := COALESCE(delete_markers, 'include');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'include';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'include';
    END IF;

    return query
        select sum((metadata->>'size')::bigint)::bigint as size, obj.bucket_id
        from "storage".objects as obj
        where (noncurrent_versions != 'exclude' OR obj.archived_at IS NULL)
          and (noncurrent_versions != 'only' OR obj.archived_at IS NOT NULL)
          and (delete_markers != 'exclude' OR NOT obj.is_delete_marker)
          and (delete_markers != 'only' OR obj.is_delete_marker)
        group by obj.bucket_id;
END
$$;


--
-- Name: list_multipart_uploads_with_delimiter(text, text, text, integer, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_multipart_uploads_with_delimiter(bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, next_key_token text DEFAULT ''::text, next_upload_token text DEFAULT ''::text, raw_prefix_param text DEFAULT NULL::text) RETURNS TABLE(key text, id text, created_at timestamp with time zone)
    LANGUAGE sql STABLE
    AS $_$
WITH candidates AS (
    SELECT
        upload.key AS object_key,
        CASE
            WHEN position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0
            THEN left(
                upload.key,
                length(coalesce($7, $2))
                    + position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1))
                    + length($3) - 1
            )
            ELSE upload.key
        END AS result_key,
        upload.id,
        upload.created_at,
        position($3 IN substring(upload.key FROM length(coalesce($7, $2)) + 1)) > 0 AS is_common_prefix
    FROM storage.s3_multipart_uploads AS upload
    WHERE upload.bucket_id = $1
      AND upload.key COLLATE "C" LIKE $2 || '%'
), filtered AS (
    SELECT candidate.*
    FROM candidates AS candidate
    WHERE $5 = ''
       OR candidate.result_key COLLATE "C" > $5
       OR (
           candidate.result_key COLLATE "C" = $5
           AND NOT candidate.is_common_prefix
           AND $6 <> ''
           -- A completed or aborted marker repeats the remaining same-key uploads.
           AND COALESCE(
               (candidate.created_at, candidate.id COLLATE "C") > (
                   SELECT marker.created_at, marker.id COLLATE "C"
                   FROM storage.s3_multipart_uploads AS marker
                   WHERE marker.bucket_id = $1
                     AND marker.key COLLATE "C" = $5
                     AND marker.id = $6
               ),
               TRUE
           )
       )
), ranked AS (
    SELECT
        filtered.*,
        row_number() OVER (
            PARTITION BY filtered.result_key COLLATE "C"
            ORDER BY filtered.created_at, filtered.id COLLATE "C"
        ) AS prefix_rank
    FROM filtered
)
SELECT ranked.result_key, ranked.id, ranked.created_at
FROM ranked
WHERE NOT ranked.is_common_prefix OR ranked.prefix_rank = 1
ORDER BY ranked.result_key COLLATE "C", ranked.created_at, ranked.id COLLATE "C"
LIMIT $4;
$_$;


--
-- Name: list_objects_with_delimiter(text, text, text, integer, text, text, text, text, text, timestamp with time zone, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.list_objects_with_delimiter(_bucket_id text, prefix_param text, delimiter_param text, max_keys integer DEFAULT 100, start_after text DEFAULT ''::text, next_token text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, next_token_archived_at timestamp with time zone DEFAULT NULL::timestamp with time zone, next_token_version text DEFAULT ''::text) RETURNS TABLE(name text, id uuid, metadata jsonb, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;

    -- Configuration
    v_is_asc BOOLEAN;
    v_prefix TEXT;
    v_start TEXT;
    v_start_relative TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;

    -- true when noncurrent_versions can return >1 row per name; keeps them
    -- ordered most-recent-first and lets pagination resume mid-key
    v_multi_row BOOLEAN;
    v_name_order TEXT;
    v_exact_range_predicate TEXT;
    v_strict_range_predicate TEXT;
    v_inclusive_range_predicate TEXT;

    -- Seek state for the current name. archived_at is normalized to JavaScript's
    -- millisecond precision and version breaks ties within the same millisecond.
    -- Current rows use 'infinity'; NULL means no tiebreak has been established.
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_cursor_is_folder BOOLEAN;
    v_count INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_batch_query_strict TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_is_asc := lower(coalesce(sort_order, 'asc')) = 'asc';
    v_prefix := coalesce(prefix_param, '');
    v_start := CASE WHEN coalesce(next_token, '') <> '' THEN next_token ELSE coalesce(start_after, '') END;
    v_file_batch_size := LEAST(GREATEST(max_keys * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');
    v_name_order := CASE WHEN v_is_asc THEN 'ASC' ELSE 'DESC' END;

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Calculate upper bound for prefix filtering (bytewise, using COLLATE "C")
    IF v_prefix = '' THEN
        v_upper_bound := NULL;
    ELSE
        v_upper_bound := left(v_prefix, -1) || chr(ascii(right(v_prefix, 1)) + 1);
    END IF;

    -- Keep caller-provided cursors inside the requested prefix range.
    IF v_start <> '' AND v_upper_bound IS NOT NULL THEN
        IF v_is_asc THEN
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                v_start := '';
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                RETURN;
            END IF;
        ELSE
            IF v_start COLLATE "C" < v_prefix COLLATE "C" THEN
                RETURN;
            ELSIF v_start COLLATE "C" >= v_upper_bound COLLATE "C" THEN
                v_start := '';
            END IF;
        END IF;
    END IF;

    v_start_relative := substring(v_start FROM length(v_prefix) + 1);

    -- Direction affects only the indexed name range and its ordering. Cursor
    -- state transitions and within-key version ordering stay shared.
    IF v_is_asc THEN
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" > $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" >= $2';
        IF v_upper_bound IS NOT NULL THEN
            v_exact_range_predicate := 'o.name COLLATE "C" < $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" < $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" < $3';
        END IF;
    ELSE
        v_exact_range_predicate := 'TRUE';
        v_strict_range_predicate := 'o.name COLLATE "C" < $2';
        v_inclusive_range_predicate := 'o.name COLLATE "C" < $2';
        IF v_prefix <> '' THEN
            v_exact_range_predicate := 'o.name COLLATE "C" >= $3';
            v_strict_range_predicate := v_strict_range_predicate || ' AND o.name COLLATE "C" >= $3';
            v_inclusive_range_predicate := v_inclusive_range_predicate || ' AND o.name COLLATE "C" >= $3';
        END IF;
    END IF;

    -- Build batch query (dynamic SQL - called infrequently, amortized over many rows)
    -- The multi-row order matches the externally serialized cursor exactly:
    -- archived_at at millisecond precision, then version as the final tiebreak.
    --
    -- When v_multi_row, the seek is a keyset tuple comparison ("name > $2 OR
    -- (name = $2 AND tiebreak)") - Postgres won't split that OR into indexable
    -- form (confirmed even with fully literal values), so as one WHERE clause
    -- it forces a full bucket scan filtered row-by-row. Splitting it into two
    -- independently-indexable branches (exact name match with the tiebreak
    -- filter, vs. strictly-past names) combined with UNION ALL lets each
    -- branch keep name as a real index condition; the outer ORDER BY/LIMIT
    -- re-merges them into the same page the single query used to produce.
    IF v_multi_row THEN
        v_batch_query := format(
            $sql$
            SELECT *
            FROM (
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND o.name COLLATE "C" = $2
                      AND %s
                      AND NOT $7::boolean
                      AND (
                          $5::timestamptz IS NULL
                          OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < $5
                          OR (
                              COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = $5
                              AND COALESCE(o.version, '') > $6
                          )
                      )
                      %s
                    ORDER BY
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
                UNION ALL
                (
                    SELECT o.name, o.id, o.updated_at, o.created_at,
                           o.last_accessed_at, o.metadata, o.version,
                           o.archived_at, o.is_delete_marker, o.is_versioned
                    FROM storage.objects o
                    WHERE o.bucket_id = $1
                      AND %s
                      %s
                    ORDER BY
                        o.name COLLATE "C" %s,
                        COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC,
                        COALESCE(o.version, '') ASC
                    LIMIT $4
                )
            ) sub
            ORDER BY
                sub.name COLLATE "C" %s,
                COALESCE(date_trunc('milliseconds', sub.archived_at), 'infinity'::timestamptz) DESC,
                COALESCE(sub.version, '') ASC
            LIMIT $4
            $sql$,
            v_exact_range_predicate,
            v_version_filter,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order,
            v_name_order
        );
    ELSE
        v_batch_query := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_inclusive_range_predicate,
            v_version_filter,
            v_name_order
        );

        -- Strict counterpart of the query above: used once the single-row
        -- ASC batch advance (below) has left v_next_seek pointing at the
        -- last row already emitted, so an inclusive predicate would
        -- re-match it forever. Only single-row mode ever sets strict mode,
        -- so this variant is never needed when v_multi_row.
        v_batch_query_strict := format(
            $sql$
            SELECT o.name, o.id, o.updated_at, o.created_at,
                   o.last_accessed_at, o.metadata, o.version,
                   o.archived_at, o.is_delete_marker, o.is_versioned
            FROM storage.objects o
            WHERE o.bucket_id = $1
              AND %s
              %s
            ORDER BY o.name COLLATE "C" %s, o.archived_at DESC
            LIMIT $4
            $sql$,
            v_strict_range_predicate,
            v_version_filter,
            v_name_order
        );
    END IF;

    -- The static peek predicates cannot use the partial delete-marker index
    -- once PL/pgSQL switches to a generic plan because whether
    -- is_delete_marker is required remains parameter-dependent. Reuse the
    -- already-specialized batch query with a one-row limit for this sparse
    -- filter so the plan sees a literal `o.is_delete_marker` predicate.
    IF delete_markers = 'only' THEN
        v_delete_marker_peek_query :=
            'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        IF NOT v_multi_row THEN
            v_delete_marker_peek_query_strict :=
                'SELECT marker_page.name FROM (' || v_batch_query_strict || ') marker_page LIMIT 1';
        END IF;
    END IF;

    -- ========================================================================
    -- SEEK INITIALIZATION: Determine starting position
    -- ========================================================================
    IF v_start = '' THEN
        IF v_is_asc THEN
            v_next_seek := v_prefix;
        ELSE
            -- DESC without cursor performs one specialized initial seek so
            -- partial current-version and delete-marker indexes remain available.
            EXECUTE format(
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY o.name COLLATE "C" DESC LIMIT 1',
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND o.name COLLATE "C" >= $2 AND o.name COLLATE "C" < $3'
                    ELSE ''
                END,
                v_version_filter
            )
            INTO v_next_seek
            USING _bucket_id, v_prefix, v_upper_bound;

            IF v_next_seek IS NOT NULL THEN
                v_next_seek := v_next_seek || delimiter_param;
            ELSE
                RETURN;
            END IF;
        END IF;
    ELSE
        -- Folder continuation tokens retain their trailing delimiter. A
        -- delimiter-less startAfter is always a literal key boundary.
        v_cursor_is_folder := delimiter_param <> ''
            AND v_start_relative <> ''
            AND right(v_start_relative, length(delimiter_param)) = delimiter_param;

        IF v_cursor_is_folder THEN
            v_next_seek := CASE
                WHEN right(v_start, length(delimiter_param)) = delimiter_param
                    THEN v_start
                ELSE v_start || delimiter_param
            END;
            IF v_is_asc THEN
                v_next_seek := left(v_next_seek, -1)
                    || chr(ascii(right(v_next_seek, 1)) + 1);
            END IF;
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- leaf object: when v_multi_row, stay on v_start with the
            -- caller-supplied tiebreak so a page boundary mid-key resumes
            -- that key's remaining rows instead of skipping them. Truncate
            -- to milliseconds like every other v_next_seek_at assignment -
            -- harmless today since object.ts's cursor always round-trips
            -- through JS Date first, but this shouldn't rely on that.
            IF v_multi_row THEN
                v_next_seek := v_start;
                v_next_seek_at := date_trunc('milliseconds', next_token_archived_at);
                v_next_seek_version := coalesce(next_token_version, '');
                v_next_seek_strict := coalesce(next_token, '') = '';
            ELSIF v_is_asc THEN
                v_next_seek := v_start;
                v_next_seek_strict := true;
            ELSE
                v_next_seek := v_start;
            END IF;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= max_keys;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;

        -- STEP 1: PEEK using STATIC SQL (plan cached, very fast)
        -- v_multi_row is branched here (rather than folded into the WHERE
        -- clause as a bound parameter) so each concrete query keeps an
        -- unconditional seek predicate - once PL/pgSQL switches to its
        -- cached generic plan (after 5 calls), a parameter-gated
        -- "(NOT v_multi_row AND name >= $x) OR (v_multi_row AND ...)"
        -- predicate stops the planner from using name as an index
        -- condition at all, degrading every subsequent peek to a full
        -- index scan filtered row-by-row instead of a bounded range scan.
        -- v_multi_row's seek predicate is a keyset tuple comparison
        -- ("name > x OR (name = x AND tiebreak)") - Postgres does not
        -- split this OR into indexable form even with fully literal
        -- values, so it falls back to a full scan filtered row-by-row.
        -- Splitting it into two independently-indexable branches (exact
        -- name match with the tiebreak filter, vs. strictly-past name)
        -- combined with UNION ALL lets each branch keep name as a real
        -- index condition; the outer ORDER BY/LIMIT picks whichever of
        -- the (at most 2) rows sorts first.
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING _bucket_id, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END,
                    1, v_next_seek_at, v_next_seek_version, v_next_seek_strict;
        ELSIF v_multi_row THEN
            IF v_is_asc THEN
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" < v_upper_bound
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek AND o.name COLLATE "C" < v_upper_bound
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" > v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" ASC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND o.name COLLATE "C" >= v_prefix
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek AND o.name COLLATE "C" >= v_prefix
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT sub.name INTO v_peek_name FROM (
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" = v_next_seek
                           AND NOT v_next_seek_strict
                           AND (v_next_seek_at IS NULL
                                OR COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) < v_next_seek_at
                                OR (COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) = v_next_seek_at
                                    AND COALESCE(o.version, '') > v_next_seek_version))
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY COALESCE(date_trunc('milliseconds', o.archived_at), 'infinity'::timestamptz) DESC, COALESCE(o.version, '') ASC LIMIT 1)
                        UNION ALL
                        (SELECT o.name FROM storage.objects o
                         WHERE o.bucket_id = _bucket_id AND o.name COLLATE "C" < v_next_seek
                           AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                           AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                           AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                           AND (delete_markers != 'only' OR o.is_delete_marker)
                         ORDER BY o.name COLLATE "C" DESC LIMIT 1)
                    ) sub ORDER BY sub.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        ELSE
            -- Single-row mode is always noncurrent_versions='exclude'. Keep
            -- this predicate literal so generic plans use the current index.
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.name COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSE
                IF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.name COLLATE "C" >= v_prefix
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = _bucket_id
                      AND o.name COLLATE "C" < v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                      AND (delete_markers != 'only' OR o.is_delete_marker)
                    ORDER BY o.name COLLATE "C" DESC LIMIT 1;
                END IF;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(v_peek_name, v_prefix, delimiter_param);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Emit and skip to next folder (no heap access needed)
            name := v_common_prefix;
            id := NULL;
            updated_at := NULL;
            created_at := NULL;
            last_accessed_at := NULL;
            metadata := NULL;
            version := NULL;
            archived_at := NULL;
            is_delete_marker := NULL;
            is_versioned := NULL;
            RETURN NEXT;
            v_count := v_count + 1;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := left(v_common_prefix, -1)
                    || chr(ascii(right(v_common_prefix, 1)) + 1);
            ELSE
                v_next_seek := v_common_prefix;
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
            v_next_seek_strict := NOT v_is_asc;
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE CASE WHEN v_next_seek_strict AND NOT v_multi_row THEN v_batch_query_strict ELSE v_batch_query END
                USING _bucket_id, v_next_seek,
                CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix) ELSE v_prefix END, v_file_batch_size, v_next_seek_at, v_next_seek_version,
                v_next_seek_strict
            LOOP
                v_common_prefix := storage.get_common_prefix(v_current.name, v_prefix, delimiter_param);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN v_current.name
                        ELSE v_current.name || delimiter_param
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Emit file
                name := v_current.name;
                id := v_current.id;
                updated_at := v_current.updated_at;
                created_at := v_current.created_at;
                last_accessed_at := v_current.last_accessed_at;
                metadata := v_current.metadata;
                version := v_current.version;
                archived_at := v_current.archived_at;
                is_delete_marker := v_current.is_delete_marker;
                is_versioned := v_current.is_versioned;
                RETURN NEXT;
                v_count := v_count + 1;

                -- when v_multi_row, stay on this name and record its
                -- archived_at as the new tiebreak so remaining rows for the
                -- same key are picked up before moving to the next name
                IF v_multi_row THEN
                    v_next_seek := v_current.name;
                    v_next_seek_at := COALESCE(date_trunc('milliseconds', v_current.archived_at), 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                    v_next_seek_strict := false;
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor
                    -- would skip a real key like `name || '!'` (or any
                    -- character sorting below the delimiter), which sorts
                    -- between `name` and `name || delimiter`. Track the real
                    -- name and mark the next comparison strict instead.
                    v_next_seek := v_current.name;
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := v_current.name;
                END IF;

                EXIT WHEN v_count >= max_keys;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.list_objects_with_delimiter made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


--
-- Name: operation(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.operation() RETURNS text
    LANGUAGE plpgsql STABLE
    AS $$
BEGIN
    RETURN current_setting('storage.operation', true);
END;
$$;


--
-- Name: protect_active_lifecycle_states(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_active_lifecycle_states() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM storage.bucket_lifecycle_states
        WHERE bucket_id = OLD.id
          AND NOT (
              continuation IS NULL
              OR (continuation @> '{"continuationVersion": 1}' AND continuation #> '{batch,inFlight}' IS NULL)
          )
    ) THEN
        RAISE EXCEPTION 'update or delete on table "buckets" violates foreign key constraint "bucket_lifecycle_states_bucket_id_fkey" on table "bucket_lifecycle_states"'
            USING ERRCODE = 'foreign_key_violation',
                  DETAIL = format('Key (id)=(%s) is still referenced from table "bucket_lifecycle_states".', OLD.id),
                  SCHEMA = 'storage',
                  TABLE = 'bucket_lifecycle_states',
                  CONSTRAINT = 'bucket_lifecycle_states_bucket_id_fkey';
    END IF;
    RETURN OLD;
END;
$$;


--
-- Name: protect_bucket_control_columns(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_bucket_control_columns() RETURNS trigger
    LANGUAGE plpgsql
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
  configuration_changed boolean;
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.lifecycle_configuration IS NOT NULL
       OR NEW.lifecycle_configuration_generation IS NOT NULL THEN
      IF NOT pg_has_role(current_user, TG_ARGV[0], 'MEMBER') THEN
        RAISE EXCEPTION 'only members of the configured storage service role may insert lifecycle policy state'
          USING ERRCODE = '42501',
                HINT = format(
                  'Insert with both lifecycle columns NULL and configure lifecycle through the Storage API afterward, or insert as a member of %I.',
                  TG_ARGV[0]
                );
      END IF;
    END IF;

    RETURN NEW;
  END IF;

  configuration_changed =
    OLD.lifecycle_configuration IS DISTINCT FROM NEW.lifecycle_configuration
    OR OLD.lifecycle_configuration_generation IS DISTINCT FROM NEW.lifecycle_configuration_generation;

  IF NOT configuration_changed THEN
    RETURN NEW;
  END IF;

  IF NEW.type IS DISTINCT FROM 'STANDARD' THEN
    RAISE EXCEPTION 'bucket versioning and lifecycle controls require a Standard bucket'
      USING ERRCODE = '0A000';
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     AND NEW.lifecycle_configuration_generation IS NULL THEN
    RETURN NEW;
  END IF;

  IF NEW.lifecycle_configuration IS NULL
     OR NEW.lifecycle_configuration_generation IS NULL
     OR OLD.lifecycle_configuration IS NOT DISTINCT FROM NEW.lifecycle_configuration
     OR OLD.lifecycle_configuration_generation IS NOT DISTINCT FROM NEW.lifecycle_configuration_generation THEN
    RAISE EXCEPTION 'a changed lifecycle policy requires a new non-null generation'
      USING ERRCODE = '22023';
  END IF;

  RETURN NEW;
END;
$$;


--
-- Name: protect_delete(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.protect_delete() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    -- Check if storage.allow_delete_query is set to 'true'
    IF COALESCE(current_setting('storage.allow_delete_query', true), 'false') != 'true' THEN
        RAISE EXCEPTION 'Direct deletion from storage tables is not allowed. Use the Storage API instead.'
            USING HINT = 'This prevents accidental data loss from orphaned objects.',
                  ERRCODE = '42501';
    END IF;
    RETURN NULL;
END;
$$;


--
-- Name: reconcile_lifecycle_state(text, boolean); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.reconcile_lifecycle_state(target_bucket_id text, policy_changed boolean) RETURNS void
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
DECLARE
    bucket storage.buckets%ROWTYPE;
    active boolean;
    idle boolean;
    state_generation uuid;
BEGIN
    SELECT * INTO bucket FROM storage.buckets WHERE id = target_bucket_id FOR NO KEY UPDATE;
    IF NOT FOUND THEN
        RETURN;
    END IF;

    SELECT continuation IS NULL OR (
               continuation @> '{"continuationVersion": 1}'
               AND continuation #> '{batch,inFlight}' IS NULL
           ), generation
    INTO idle, state_generation
    FROM storage.bucket_lifecycle_states
    WHERE bucket_id = target_bucket_id
    FOR UPDATE;

    IF bucket.lifecycle_configuration IS NULL THEN
        DELETE FROM storage.bucket_lifecycle_states
        WHERE bucket_id = target_bucket_id
          AND idle IS TRUE;

        UPDATE storage.bucket_lifecycle_states
        SET next_run_at = clock_timestamp(), updated_at = clock_timestamp()
        WHERE bucket_id = target_bucket_id
          AND idle IS NOT TRUE;
        RETURN;
    END IF;

    active := bucket.versioning_status <> 'DISABLED'
        AND bucket.lifecycle_configuration @> '{"rules":[{"status":"Enabled"}]}'::jsonb;

    -- The state row records the generation it was reconciled with so callers need not detect
    -- policy changes. Rows without a recorded generation keep their work.
    policy_changed := policy_changed OR (
        state_generation IS NOT NULL AND state_generation <> bucket.lifecycle_configuration_generation
    );

    INSERT INTO storage.bucket_lifecycle_states AS state (bucket_id, generation, next_run_at)
    VALUES (bucket.id, bucket.lifecycle_configuration_generation, CASE WHEN active THEN clock_timestamp() END)
    ON CONFLICT (bucket_id) DO UPDATE
    SET next_run_at = CASE
            WHEN policy_changed THEN
                CASE WHEN active OR idle IS NOT TRUE THEN clock_timestamp() END
            ELSE EXCLUDED.next_run_at
        END,
        generation = EXCLUDED.generation,
        claim_id = CASE WHEN policy_changed AND idle IS TRUE
                        THEN NULL ELSE state.claim_id END,
        claim_until = CASE WHEN policy_changed AND idle IS TRUE
                           THEN NULL ELSE state.claim_until END,
        continuation = CASE WHEN policy_changed AND idle IS TRUE
                            THEN NULL ELSE state.continuation END,
        failure_count = CASE WHEN policy_changed AND idle IS TRUE
                             THEN 0 ELSE state.failure_count END,
        last_error = CASE WHEN policy_changed AND idle IS TRUE
                          THEN NULL ELSE state.last_error END,
        updated_at = clock_timestamp()
    WHERE policy_changed OR (state.next_run_at IS NULL AND EXCLUDED.next_run_at IS NOT NULL);
END;
$$;


--
-- Name: search(text, text, integer, integer, integer, text, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search(prefix text, bucketname text, limits integer DEFAULT 100, levels integer DEFAULT 1, offsets integer DEFAULT 0, search text DEFAULT ''::text, sortcolumn text DEFAULT 'name'::text, sortorder text DEFAULT 'asc'::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text) RETURNS TABLE(name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_peek_name TEXT;
    v_current RECORD;
    v_common_prefix TEXT;
    v_delimiter CONSTANT TEXT := '/';

    -- Configuration
    v_limit INT;
    v_prefix TEXT;
    v_prefix_lower TEXT;
    v_prefix_len INT;
    v_prefix_start INT;
    v_combined_levels INT;
    v_is_asc BOOLEAN;
    v_order_by TEXT;
    v_sort_order TEXT;
    v_upper_bound TEXT;
    v_file_batch_size INT;
    v_version_filter TEXT;
    v_multi_row BOOLEAN;

    -- Dynamic SQL for batch query only
    v_batch_query TEXT;
    v_delete_marker_peek_query TEXT;
    v_delete_marker_peek_query_strict TEXT;

    -- Seek state
    v_next_seek TEXT;
    v_next_seek_at TIMESTAMPTZ;
    v_next_seek_version TEXT;
    v_next_seek_strict BOOLEAN := false;
    v_count INT := 0;
    v_skipped INT := 0;
    v_previous_seek TEXT;
    v_previous_seek_at TIMESTAMPTZ;
    v_previous_seek_version TEXT;
    v_previous_count INT;
    v_previous_skipped INT;
BEGIN
    -- ========================================================================
    -- INITIALIZATION
    -- ========================================================================
    v_limit := LEAST(coalesce(limits, 100), 1500);
    v_prefix := coalesce(prefix, '') || coalesce(search, '');
    v_prefix_lower := lower(v_prefix);
    v_prefix_len := length(coalesce(prefix, ''));
    v_prefix_start := coalesce(array_length(string_to_array(coalesce(prefix, ''), v_delimiter), 1), 1);
    v_combined_levels := coalesce(array_length(string_to_array(v_prefix, v_delimiter), 1), 1);
    v_is_asc := lower(coalesce(sortorder, 'asc')) = 'asc';
    v_file_batch_size := LEAST(GREATEST(v_limit * 2, 100), 1000);
    v_next_seek_at := NULL;
    v_next_seek_version := '';

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    v_multi_row := noncurrent_versions IN ('only', 'include');

    v_version_filter := '';
    IF noncurrent_versions = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NULL';
    ELSIF noncurrent_versions = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.archived_at IS NOT NULL';
    END IF;
    IF delete_markers = 'exclude' THEN
        v_version_filter := v_version_filter || ' AND NOT o.is_delete_marker';
    ELSIF delete_markers = 'only' THEN
        v_version_filter := v_version_filter || ' AND o.is_delete_marker';
    END IF;

    -- Validate sort column
    CASE lower(coalesce(sortcolumn, 'name'))
        WHEN 'name' THEN v_order_by := 'name';
        WHEN 'updated_at' THEN v_order_by := 'updated_at';
        WHEN 'created_at' THEN v_order_by := 'created_at';
        WHEN 'last_accessed_at' THEN v_order_by := 'last_accessed_at';
        ELSE v_order_by := 'name';
    END CASE;

    v_sort_order := CASE WHEN v_is_asc THEN 'asc' ELSE 'desc' END;

    -- ========================================================================
    -- NON-NAME SORTING: Use path_tokens approach
    -- ========================================================================
    IF v_order_by != 'name' THEN
        RETURN QUERY EXECUTE format(
            $sql$
            WITH folders AS (
                SELECT array_to_string(path_tokens[$1:$2], '/') AS folder
                FROM storage.objects
                WHERE objects.name ILIKE $3 || '%%'
                  AND bucket_id = $4
                  AND array_length(objects.path_tokens, 1) <> $2
                  AND ($7 != 'exclude' OR objects.archived_at IS NULL)
                  AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
                  AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
                  AND ($8 != 'only' OR objects.is_delete_marker)
                GROUP BY folder
                ORDER BY folder %s
            )
            (SELECT folder AS "name",
                   NULL::uuid AS id,
                   NULL::timestamptz AS updated_at,
                   NULL::timestamptz AS created_at,
                   NULL::timestamptz AS last_accessed_at,
                   NULL::jsonb AS metadata,
                   NULL::text AS version,
                   NULL::timestamptz AS archived_at,
                   NULL::boolean AS is_delete_marker,
                   NULL::boolean AS is_versioned FROM folders)
            UNION ALL
            (SELECT array_to_string(path_tokens[$1:$2], '/') AS "name",
                   id, updated_at, created_at, last_accessed_at, metadata,
                   version, archived_at, is_delete_marker, is_versioned
             FROM storage.objects
             WHERE objects.name ILIKE $3 || '%%'
               AND bucket_id = $4
               AND array_length(objects.path_tokens, 1) = $2
               AND ($7 != 'exclude' OR objects.archived_at IS NULL)
               AND ($7 != 'only' OR objects.archived_at IS NOT NULL)
               AND ($8 != 'exclude' OR NOT objects.is_delete_marker)
               AND ($8 != 'only' OR objects.is_delete_marker)
             -- name, then version, as tiebreaks so two versions of the same
             -- key tying on the sort column still sort deterministically
             ORDER BY %I %s, name COLLATE "C" %s, COALESCE(version, '') %s)
            LIMIT $5 OFFSET $6
            $sql$, v_sort_order, v_order_by, v_sort_order, v_sort_order, v_sort_order
        ) USING v_prefix_start, v_combined_levels, v_prefix, bucketname, v_limit, offsets, noncurrent_versions, delete_markers;
        RETURN;
    END IF;

    -- ========================================================================
    -- NAME SORTING: Hybrid skip-scan with batch optimization
    -- ========================================================================

    -- Calculate upper bound for prefix filtering
    IF v_prefix_lower = '' THEN
        v_upper_bound := NULL;
    ELSIF right(v_prefix_lower, 1) = v_delimiter THEN
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(v_delimiter) + 1);
    ELSE
        v_upper_bound := left(v_prefix_lower, -1) || chr(ascii(right(v_prefix_lower, 1)) + 1);
    END IF;

    -- Build a resume-safe batch query. The exact-name branch returns remaining
    -- versions after the current (archived_at, version) boundary; the strict
    -- name branch returns subsequent keys. UNION ALL keeps both predicates
    -- independently indexable.
    IF v_is_asc THEN
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2 AND lower(o.name) COLLATE "C" < $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" > $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" ASC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    ELSE
        IF v_upper_bound IS NOT NULL THEN
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2 AND lower(o.name) COLLATE "C" >= $3' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        ELSE
            v_batch_query := 'SELECT * FROM (' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" = $2 AND ($5::timestamptz IS NULL OR COALESCE(o.archived_at, ''infinity''::timestamptz) < $5 OR (COALESCE(o.archived_at, ''infinity''::timestamptz) = $5 AND COALESCE(o.version, '''') > $6))' ||
                v_version_filter || ' ORDER BY COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4) UNION ALL ' ||
                '(SELECT o.name, o.id, o.updated_at, o.created_at, o.last_accessed_at, o.metadata, o.version, o.archived_at, o.is_delete_marker, o.is_versioned FROM storage.objects o ' ||
                'WHERE o.bucket_id = $1 AND lower(o.name) COLLATE "C" < $2' || v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC, COALESCE(o.archived_at, ''infinity''::timestamptz) DESC, COALESCE(o.version, '''') ASC LIMIT $4)' ||
                ') sub ORDER BY lower(sub.name) COLLATE "C" DESC, COALESCE(sub.archived_at, ''infinity''::timestamptz) DESC, COALESCE(sub.version, '''') ASC LIMIT $4';
        END IF;
    END IF;

    -- Keep the delete-marker predicate literal so the cached generic
    -- plan can use idx_objects_delete_markers during the main-loop peek.
    IF delete_markers = 'only' THEN
        IF v_multi_row THEN
            v_delete_marker_peek_query :=
                'SELECT marker_page.name FROM (' || v_batch_query || ') marker_page LIMIT 1';
        ELSIF v_is_asc THEN
            -- Two separate literal query strings, not one gated by a bound
            -- boolean: folding "$n AND op1 OR NOT $n AND op2" into a single
            -- query defeats the generic plan's ability to push either
            -- comparison into the index. Branching in PL/pgSQL control flow
            -- instead keeps each query's index condition intact.
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" >= $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
            -- Strict variant: used once the single-row ASC batch advance
            -- (below) has left v_next_seek pointing at the last row already
            -- emitted, so a plain >= would re-match it forever.
            v_delete_marker_peek_query_strict :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" > $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" < $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1';
        ELSE
            v_delete_marker_peek_query :=
                'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1 ' ||
                'AND lower(o.name) COLLATE "C" < $2' ||
                CASE WHEN v_upper_bound IS NOT NULL
                    THEN ' AND lower(o.name) COLLATE "C" >= $3'
                    ELSE ''
                END ||
                v_version_filter ||
                ' ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1';
        END IF;
    END IF;

    -- Initialize seek position
    IF v_is_asc THEN
        v_next_seek := v_prefix_lower;
    ELSE
        -- DESC performs one specialized initial seek so partial current-version
        -- and delete-marker indexes remain available.
        EXECUTE format(
            'SELECT o.name FROM storage.objects o WHERE o.bucket_id = $1%s%s ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1',
            CASE WHEN v_upper_bound IS NOT NULL
                THEN ' AND lower(o.name) COLLATE "C" >= $2 AND lower(o.name) COLLATE "C" < $3'
                ELSE ''
            END,
            v_version_filter
        )
        INTO v_peek_name
        USING bucketname, v_prefix_lower, v_upper_bound;

        IF v_peek_name IS NOT NULL THEN
            v_next_seek := lower(v_peek_name) || v_delimiter;
        ELSE
            RETURN;
        END IF;
    END IF;

    -- ========================================================================
    -- MAIN LOOP: Hybrid peek-then-batch algorithm
    -- Uses STATIC SQL for peek (hot path) and DYNAMIC SQL for batch and
    -- the delete-marker-only path
    -- ========================================================================
    LOOP
        EXIT WHEN v_count >= v_limit;

        v_previous_seek := v_next_seek;
        v_previous_seek_at := v_next_seek_at;
        v_previous_seek_version := v_next_seek_version;
        v_previous_count := v_count;
        v_previous_skipped := v_skipped;

        -- STEP 1: PEEK
        v_peek_name := NULL;
        IF delete_markers = 'only' THEN
            EXECUTE CASE WHEN v_next_seek_strict
                THEN v_delete_marker_peek_query_strict
                ELSE v_delete_marker_peek_query
            END
                INTO v_peek_name
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END,
                    1, v_next_seek_at, v_next_seek_version;
        ELSIF v_multi_row AND v_next_seek_at IS NOT NULL THEN
            SELECT o.name INTO v_peek_name
            FROM storage.objects o
            WHERE o.bucket_id = bucketname
              AND lower(o.name) COLLATE "C" = v_next_seek
              AND (COALESCE(o.archived_at, 'infinity'::timestamptz) < v_next_seek_at
                   OR (COALESCE(o.archived_at, 'infinity'::timestamptz) = v_next_seek_at
                       AND COALESCE(o.version, '') > v_next_seek_version))
              AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
              AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
              AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
              AND (delete_markers != 'only' OR o.is_delete_marker)
            ORDER BY COALESCE(o.archived_at, 'infinity'::timestamptz) DESC,
                     COALESCE(o.version, '') ASC
            LIMIT 1;

            -- The current key is exhausted. Clear its version boundary and
            -- make the following ASC name peek strict. Appending '/' is not a
            -- valid lexical successor because keys ending in characters such
            -- as '!' sort between the exhausted name and name || '/'.
            IF v_peek_name IS NULL THEN
                IF v_is_asc THEN
                    v_next_seek_strict := true;
                END IF;
                v_next_seek_at := NULL;
                v_next_seek_version := '';
            END IF;
        END IF;

        -- Single-row mode is always noncurrent_versions='exclude'. Keep the
        -- current-row predicate literal so generic plans use the current index.
        IF delete_markers != 'only' AND v_peek_name IS NULL AND NOT v_multi_row THEN
            IF v_is_asc THEN
                IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_next_seek_strict THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSIF v_upper_bound IS NOT NULL THEN
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                ELSE
                    SELECT o.name INTO v_peek_name FROM storage.objects o
                    WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                      AND o.archived_at IS NULL
                      AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                    ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
                END IF;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND o.archived_at IS NULL
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL AND v_is_asc THEN
            IF v_next_seek_strict AND v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_next_seek_strict THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" > v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSIF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek AND lower(o.name) COLLATE "C" < v_upper_bound
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" >= v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" ASC LIMIT 1;
            END IF;
        ELSIF delete_markers != 'only' AND v_peek_name IS NULL THEN
            IF v_upper_bound IS NOT NULL THEN
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek AND lower(o.name) COLLATE "C" >= v_prefix_lower
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            ELSE
                SELECT o.name INTO v_peek_name FROM storage.objects o
                WHERE o.bucket_id = bucketname AND lower(o.name) COLLATE "C" < v_next_seek
                  AND (noncurrent_versions != 'exclude' OR o.archived_at IS NULL)
                  AND (noncurrent_versions != 'only' OR o.archived_at IS NOT NULL)
                  AND (delete_markers != 'exclude' OR NOT o.is_delete_marker)
                  AND (delete_markers != 'only' OR o.is_delete_marker)
                ORDER BY lower(o.name) COLLATE "C" DESC LIMIT 1;
            END IF;
        END IF;

        EXIT WHEN v_peek_name IS NULL;

        -- If the peek landed on a different key than we were tracking, any
        -- version boundary belongs to the OLD key and must not leak into the
        -- new one - e.g. the deleteMarkers='only' peek doesn't know or care
        -- whether it's continuing the same key or jumping to a new one, so
        -- it never clears these itself.
        IF lower(v_peek_name) IS DISTINCT FROM v_next_seek THEN
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        END IF;

        -- The peek is authoritative for the next key to process. This is
        -- especially important after exhausting a multi-version key: the
        -- version boundary has been cleared, so executing the batch against
        -- a stale v_next_seek would replay every version of that old key.
        v_next_seek := lower(v_peek_name);
        v_next_seek_strict := false;

        -- STEP 2: Check if this is a FOLDER or FILE
        v_common_prefix := storage.get_common_prefix(lower(v_peek_name), v_prefix_lower, v_delimiter);

        IF v_common_prefix IS NOT NULL THEN
            -- FOLDER: Handle offset, emit if needed, skip to next folder
            IF v_skipped < offsets THEN
                v_skipped := v_skipped + 1;
            ELSE
                name := substring(rtrim(storage.get_common_prefix(v_peek_name, v_prefix, v_delimiter), v_delimiter) from v_prefix_len + 1);
                id := NULL;
                updated_at := NULL;
                created_at := NULL;
                last_accessed_at := NULL;
                metadata := NULL;
                version := NULL;
                archived_at := NULL;
                is_delete_marker := NULL;
                is_versioned := NULL;
                RETURN NEXT;
                v_count := v_count + 1;
            END IF;

            -- Advance seek past the folder range
            IF v_is_asc THEN
                v_next_seek := lower(left(v_common_prefix, -1)) || chr(ascii(v_delimiter) + 1);
            ELSE
                v_next_seek := lower(v_common_prefix);
            END IF;
            v_next_seek_at := NULL;
            v_next_seek_version := '';
        ELSE
            -- FILE: Batch fetch using DYNAMIC SQL (overhead amortized over many rows)
            -- For ASC: upper_bound is the exclusive upper limit (< condition)
            -- For DESC: prefix_lower is the inclusive lower limit (>= condition)
            FOR v_current IN EXECUTE v_batch_query
                USING bucketname, v_next_seek,
                    CASE WHEN v_is_asc THEN COALESCE(v_upper_bound, v_prefix_lower) ELSE v_prefix_lower END, v_file_batch_size,
                    v_next_seek_at, v_next_seek_version
            LOOP
                v_common_prefix := storage.get_common_prefix(lower(v_current.name), v_prefix_lower, v_delimiter);

                IF v_common_prefix IS NOT NULL THEN
                    -- Hit a folder: exit batch, let peek handle it. Reset
                    -- strict mode too - it may have been set by an earlier
                    -- row in this same batch (see the single-row ASC advance
                    -- below), and v_next_seek here is the folder-triggering
                    -- row's own name, which the next peek must find inclusively.
                    v_next_seek := CASE
                        WHEN v_is_asc THEN lower(v_current.name)
                        ELSE lower(v_current.name) || v_delimiter
                    END;
                    v_next_seek_at := NULL;
                    v_next_seek_version := '';
                    v_next_seek_strict := false;
                    EXIT;
                END IF;

                -- Handle offset skipping
                IF v_skipped < offsets THEN
                    v_skipped := v_skipped + 1;
                ELSE
                    -- Emit file
                    name := substring(v_current.name from v_prefix_len + 1);
                    id := v_current.id;
                    updated_at := v_current.updated_at;
                    created_at := v_current.created_at;
                    last_accessed_at := v_current.last_accessed_at;
                    metadata := v_current.metadata;
                    version := v_current.version;
                    archived_at := v_current.archived_at;
                    is_delete_marker := v_current.is_delete_marker;
                    is_versioned := v_current.is_versioned;
                    RETURN NEXT;
                    v_count := v_count + 1;
                END IF;

                -- Multi-row mode must remain on this key until all of its
                -- versions have crossed the internal batch boundary.
                IF v_multi_row THEN
                    v_next_seek := lower(v_current.name);
                    v_next_seek_at := COALESCE(v_current.archived_at, 'infinity'::timestamptz);
                    v_next_seek_version := COALESCE(v_current.version, '');
                ELSIF v_is_asc THEN
                    -- Appending the delimiter as a fake lexical successor would
                    -- skip a real key like `name || '!'` (or any character
                    -- sorting below the delimiter), which sorts between `name`
                    -- and `name || delimiter`. Track the real name and mark the
                    -- next comparison strict instead - same fix as the
                    -- exhausted-key case above.
                    v_next_seek := lower(v_current.name);
                    v_next_seek_strict := true;
                ELSE
                    v_next_seek := lower(v_current.name);
                END IF;

                EXIT WHEN v_count >= v_limit;
            END LOOP;
        END IF;

        IF v_count = v_previous_count
           AND v_skipped = v_previous_skipped
           AND v_next_seek IS NOT DISTINCT FROM v_previous_seek
           AND v_next_seek_at IS NOT DISTINCT FROM v_previous_seek_at
           AND v_next_seek_version IS NOT DISTINCT FROM v_previous_seek_version THEN
            RAISE EXCEPTION 'storage.search made no progress at seek (%, %, %)',
                v_next_seek, v_next_seek_at, v_next_seek_version;
        END IF;
    END LOOP;
END;
$_$;


--
-- Name: search_by_timestamp(text, text, integer, integer, text, text, text, text, text, text, text); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_by_timestamp(p_prefix text, p_bucket_id text, p_limit integer, p_level integer, p_start_after text, p_sort_order text, p_sort_column text, p_sort_column_after text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, p_start_after_version text DEFAULT ''::text) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $_$
DECLARE
    v_cursor_op text;
    v_query text;
    v_prefix text;
    v_prefix_pattern text;
    v_sort_order text;
    v_sort_column text;
    v_version_tiebreak text;
BEGIN
    v_prefix := coalesce(p_prefix, '');
    -- Keep the raw prefix for common-prefix calculations and escape only LIKE metacharacters.
    v_prefix_pattern := replace(v_prefix, chr(92), chr(92) || chr(92));
    v_prefix_pattern := replace(v_prefix_pattern, '%', chr(92) || '%');
    v_prefix_pattern := replace(v_prefix_pattern, '_', chr(92) || '_');

    -- COALESCE first: NULL NOT IN (...) evaluates to NULL (not TRUE), so a
    -- bare NOT IN check silently leaves an explicit NULL argument unreset.
    noncurrent_versions := COALESCE(noncurrent_versions, 'exclude');
    delete_markers := COALESCE(delete_markers, 'exclude');
    IF noncurrent_versions NOT IN ('exclude', 'only', 'include') THEN
        noncurrent_versions := 'exclude';
    END IF;
    IF delete_markers NOT IN ('exclude', 'only', 'include') THEN
        delete_markers := 'exclude';
    END IF;

    -- $9 is only populated in multi-row mode; it's always '' otherwise, so
    -- only use each row's real version as a tiebreak in multi-row mode.
    v_version_tiebreak := CASE WHEN noncurrent_versions IN ('only', 'include') THEN 'COALESCE(version, '''')' ELSE '''''' END;

    -- Defense-in-depth: this function is independently reachable and must
    -- not trust p_sort_order/p_sort_column to already be validated by a
    -- caller. Normalize to the same strict allow-list storage.search_v2
    -- uses before interpolating anything into dynamic SQL below.
    v_sort_order := lower(coalesce(p_sort_order, 'asc'));
    IF v_sort_order NOT IN ('asc', 'desc') THEN
        v_sort_order := 'asc';
    END IF;

    v_sort_column := lower(coalesce(p_sort_column, 'updated_at'));
    IF v_sort_column NOT IN ('updated_at', 'created_at') THEN
        v_sort_column := 'updated_at';
    END IF;

    IF v_sort_order = 'asc' THEN
        v_cursor_op := '>';
    ELSE
        v_cursor_op := '<';
    END IF;

    v_query := format($sql$
        WITH raw_objects AS (
            SELECT
                o.name AS obj_name,
                o.id AS obj_id,
                o.updated_at AS obj_updated_at,
                o.created_at AS obj_created_at,
                o.last_accessed_at AS obj_last_accessed_at,
                o.metadata AS obj_metadata,
                o.version AS obj_version,
                o.archived_at AS obj_archived_at,
                o.is_delete_marker AS obj_is_delete_marker,
                o.is_versioned AS obj_is_versioned,
                storage.get_common_prefix(o.name, $1, '/') AS common_prefix
            FROM storage.objects o
            WHERE o.bucket_id = $2
              AND o.name COLLATE "C" LIKE $10 || '%%'
              AND ($7 != 'exclude' OR o.archived_at IS NULL)
              AND ($7 != 'only' OR o.archived_at IS NOT NULL)
              AND ($8 != 'exclude' OR NOT o.is_delete_marker)
              AND ($8 != 'only' OR o.is_delete_marker)
        ),
        -- Aggregate common prefixes (folders)
        -- Both created_at and updated_at use MIN(obj_created_at) to match the old prefixes table behavior
        aggregated_prefixes AS (
            SELECT
                common_prefix AS name,
                NULL::uuid AS id,
                MIN(obj_created_at) AS updated_at,
                MIN(obj_created_at) AS created_at,
                NULL::timestamptz AS last_accessed_at,
                NULL::jsonb AS metadata,
                NULL::text AS version,
                NULL::timestamptz AS archived_at,
                NULL::boolean AS is_delete_marker,
                NULL::boolean AS is_versioned,
                TRUE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NOT NULL
            GROUP BY common_prefix
        ),
        leaf_objects AS (
            SELECT
                obj_name AS name,
                obj_id AS id,
                obj_updated_at AS updated_at,
                obj_created_at AS created_at,
                obj_last_accessed_at AS last_accessed_at,
                obj_metadata AS metadata,
                obj_version AS version,
                obj_archived_at AS archived_at,
                obj_is_delete_marker AS is_delete_marker,
                obj_is_versioned AS is_versioned,
                FALSE AS is_prefix
            FROM raw_objects
            WHERE common_prefix IS NULL
        ),
        combined AS (
            SELECT * FROM aggregated_prefixes
            UNION ALL
            SELECT * FROM leaf_objects
        ),
        filtered AS (
            SELECT *
            FROM combined
            WHERE (
                $5 = ''
                OR ROW(
                    COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz),
                    name COLLATE "C",
                    %s
                ) %s ROW(
                    -- truncated the same way as the stored value above
                    date_trunc('milliseconds', COALESCE(NULLIF($6, '')::timestamptz, 'epoch'::timestamptz)),
                    $5,
                    $9
                )
            )
        )
        SELECT
            split_part(name, '/', $3) AS key,
            name,
            id,
            updated_at,
            created_at,
            last_accessed_at,
            metadata,
            version,
            archived_at,
            is_delete_marker,
            is_versioned
        FROM filtered
        ORDER BY
            COALESCE(date_trunc('milliseconds', %I), 'epoch'::timestamptz) %s,
            name COLLATE "C" %s,
            COALESCE(version, '') %s
        LIMIT $4
    $sql$,
        v_sort_column,
        v_version_tiebreak,
        v_cursor_op,
        v_sort_column,
        v_sort_order,
        v_sort_order,
        v_sort_order
    );

    -- version is the third tiebreak component for two versions of the same
    -- key tying on both timestamp and name (see filtered CTE / ORDER BY above)
    RETURN QUERY EXECUTE v_query
    USING v_prefix, p_bucket_id, p_level, p_limit, p_start_after, p_sort_column_after, noncurrent_versions, delete_markers, coalesce(p_start_after_version, ''), v_prefix_pattern;
END;
$_$;


--
-- Name: search_v2(text, text, integer, integer, text, text, text, text, text, text, timestamp with time zone, text, boolean); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.search_v2(prefix text, bucket_name text, limits integer DEFAULT 100, levels integer DEFAULT 1, start_after text DEFAULT ''::text, sort_order text DEFAULT 'asc'::text, sort_column text DEFAULT 'name'::text, sort_column_after text DEFAULT ''::text, noncurrent_versions text DEFAULT 'exclude'::text, delete_markers text DEFAULT 'exclude'::text, start_after_archived_at timestamp with time zone DEFAULT NULL::timestamp with time zone, start_after_version text DEFAULT ''::text, start_after_is_continuation boolean DEFAULT false) RETURNS TABLE(key text, name text, id uuid, updated_at timestamp with time zone, created_at timestamp with time zone, last_accessed_at timestamp with time zone, metadata jsonb, version text, archived_at timestamp with time zone, is_delete_marker boolean, is_versioned boolean)
    LANGUAGE plpgsql STABLE
    AS $$
DECLARE
    v_sort_col text;
    v_sort_ord text;
    v_limit int;
BEGIN
    -- Cap limit to maximum of 1500 records
    v_limit := LEAST(coalesce(limits, 100), 1500);

    -- Validate and normalize sort_order
    v_sort_ord := lower(coalesce(sort_order, 'asc'));
    IF v_sort_ord NOT IN ('asc', 'desc') THEN
        v_sort_ord := 'asc';
    END IF;

    -- Validate and normalize sort_column
    v_sort_col := lower(coalesce(sort_column, 'name'));
    IF v_sort_col NOT IN ('name', 'updated_at', 'created_at') THEN
        v_sort_col := 'name';
    END IF;

    -- Route to appropriate implementation
    IF v_sort_col = 'name' THEN
        -- Use list_objects_with_delimiter for name sorting (most efficient: O(k * log n))
        RETURN QUERY
        SELECT
            split_part(l.name, '/', levels) AS key,
            l.name AS name,
            l.id,
            l.updated_at,
            l.created_at,
            l.last_accessed_at,
            l.metadata,
            l.version,
            l.archived_at,
            l.is_delete_marker,
            l.is_versioned
        FROM storage.list_objects_with_delimiter(
            bucket_name,
            coalesce(prefix, ''),
            '/',
            v_limit,
            CASE WHEN start_after_is_continuation THEN '' ELSE start_after END,
            CASE WHEN start_after_is_continuation THEN start_after ELSE '' END,
            v_sort_ord,
            noncurrent_versions,
            delete_markers,
            start_after_archived_at,
            start_after_version
        ) l;
    ELSE
        -- Use aggregation approach for timestamp sorting
        -- Not efficient for large datasets but supports correct pagination
        RETURN QUERY SELECT * FROM storage.search_by_timestamp(
            prefix, bucket_name, v_limit, levels, start_after,
            v_sort_ord, v_sort_col, sort_column_after,
            noncurrent_versions, delete_markers, start_after_version
        );
    END IF;
END;
$$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW; 
END;
$$;


--
-- Name: wake_lifecycle_state(); Type: FUNCTION; Schema: storage; Owner: -
--

CREATE FUNCTION storage.wake_lifecycle_state() RETURNS trigger
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'pg_catalog'
    AS $$
BEGIN
    IF TG_OP = 'INSERT' AND NEW.lifecycle_configuration IS NULL THEN
        RETURN NEW;
    END IF;

    PERFORM storage.reconcile_lifecycle_state(NEW.id, false);
    RETURN NEW;
END;
$$;


--
-- Name: audit_log_entries; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.audit_log_entries (
    instance_id uuid,
    id uuid NOT NULL,
    payload json,
    created_at timestamp with time zone,
    ip_address character varying(64) DEFAULT ''::character varying NOT NULL
);


--
-- Name: TABLE audit_log_entries; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.audit_log_entries IS 'Auth: Audit trail for user actions.';


--
-- Name: custom_oauth_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.custom_oauth_providers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    provider_type text NOT NULL,
    identifier text NOT NULL,
    name text NOT NULL,
    client_id text NOT NULL,
    client_secret text NOT NULL,
    acceptable_client_ids text[] DEFAULT '{}'::text[] NOT NULL,
    scopes text[] DEFAULT '{}'::text[] NOT NULL,
    pkce_enabled boolean DEFAULT true NOT NULL,
    attribute_mapping jsonb DEFAULT '{}'::jsonb NOT NULL,
    authorization_params jsonb DEFAULT '{}'::jsonb NOT NULL,
    enabled boolean DEFAULT true NOT NULL,
    email_optional boolean DEFAULT false NOT NULL,
    issuer text,
    discovery_url text,
    skip_nonce_check boolean DEFAULT false NOT NULL,
    cached_discovery jsonb,
    discovery_cached_at timestamp with time zone,
    authorization_url text,
    token_url text,
    userinfo_url text,
    jwks_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    custom_claims_allowlist text[] DEFAULT '{}'::text[] NOT NULL,
    CONSTRAINT custom_oauth_providers_authorization_url_https CHECK (((authorization_url IS NULL) OR (authorization_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_authorization_url_length CHECK (((authorization_url IS NULL) OR (char_length(authorization_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_client_id_length CHECK (((char_length(client_id) >= 1) AND (char_length(client_id) <= 512))),
    CONSTRAINT custom_oauth_providers_discovery_url_length CHECK (((discovery_url IS NULL) OR (char_length(discovery_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_identifier_format CHECK ((identifier ~ '^[a-z0-9][a-z0-9:-]{0,48}[a-z0-9]$'::text)),
    CONSTRAINT custom_oauth_providers_issuer_length CHECK (((issuer IS NULL) OR ((char_length(issuer) >= 1) AND (char_length(issuer) <= 2048)))),
    CONSTRAINT custom_oauth_providers_jwks_uri_https CHECK (((jwks_uri IS NULL) OR (jwks_uri ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_jwks_uri_length CHECK (((jwks_uri IS NULL) OR (char_length(jwks_uri) <= 2048))),
    CONSTRAINT custom_oauth_providers_name_length CHECK (((char_length(name) >= 1) AND (char_length(name) <= 100))),
    CONSTRAINT custom_oauth_providers_oauth2_requires_endpoints CHECK (((provider_type <> 'oauth2'::text) OR ((authorization_url IS NOT NULL) AND (token_url IS NOT NULL) AND (userinfo_url IS NOT NULL)))),
    CONSTRAINT custom_oauth_providers_oidc_discovery_url_https CHECK (((provider_type <> 'oidc'::text) OR (discovery_url IS NULL) OR (discovery_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_oidc_issuer_https CHECK (((provider_type <> 'oidc'::text) OR (issuer IS NULL) OR (issuer ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_oidc_requires_issuer CHECK (((provider_type <> 'oidc'::text) OR (issuer IS NOT NULL))),
    CONSTRAINT custom_oauth_providers_provider_type_check CHECK ((provider_type = ANY (ARRAY['oauth2'::text, 'oidc'::text]))),
    CONSTRAINT custom_oauth_providers_token_url_https CHECK (((token_url IS NULL) OR (token_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_token_url_length CHECK (((token_url IS NULL) OR (char_length(token_url) <= 2048))),
    CONSTRAINT custom_oauth_providers_userinfo_url_https CHECK (((userinfo_url IS NULL) OR (userinfo_url ~~ 'https://%'::text))),
    CONSTRAINT custom_oauth_providers_userinfo_url_length CHECK (((userinfo_url IS NULL) OR (char_length(userinfo_url) <= 2048)))
);


--
-- Name: flow_state; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.flow_state (
    id uuid NOT NULL,
    user_id uuid,
    auth_code text,
    code_challenge_method auth.code_challenge_method,
    code_challenge text,
    provider_type text NOT NULL,
    provider_access_token text,
    provider_refresh_token text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    authentication_method text NOT NULL,
    auth_code_issued_at timestamp with time zone,
    invite_token text,
    referrer text,
    oauth_client_state_id uuid,
    linking_target_id uuid,
    email_optional boolean DEFAULT false NOT NULL
);


--
-- Name: TABLE flow_state; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.flow_state IS 'Stores metadata for all OAuth/SSO login flows';


--
-- Name: identities; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.identities (
    provider_id text NOT NULL,
    user_id uuid NOT NULL,
    identity_data jsonb NOT NULL,
    provider text NOT NULL,
    last_sign_in_at timestamp with time zone,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    email text GENERATED ALWAYS AS (lower((identity_data ->> 'email'::text))) STORED,
    id uuid DEFAULT gen_random_uuid() NOT NULL
);


--
-- Name: TABLE identities; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.identities IS 'Auth: Stores identities associated to a user.';


--
-- Name: COLUMN identities.email; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.identities.email IS 'Auth: Email is a generated column that references the optional email property in the identity_data';


--
-- Name: instances; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.instances (
    id uuid NOT NULL,
    uuid uuid,
    raw_base_config text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone
);


--
-- Name: TABLE instances; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.instances IS 'Auth: Manages users across multiple sites.';


--
-- Name: mfa_amr_claims; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_amr_claims (
    session_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    authentication_method text NOT NULL,
    id uuid NOT NULL
);


--
-- Name: TABLE mfa_amr_claims; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_amr_claims IS 'auth: stores authenticator method reference claims for multi factor authentication';


--
-- Name: mfa_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_challenges (
    id uuid NOT NULL,
    factor_id uuid NOT NULL,
    created_at timestamp with time zone NOT NULL,
    verified_at timestamp with time zone,
    ip_address inet NOT NULL,
    otp_code text,
    web_authn_session_data jsonb
);


--
-- Name: TABLE mfa_challenges; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_challenges IS 'auth: stores metadata about challenge requests made';


--
-- Name: mfa_factors; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_factors (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    friendly_name text,
    factor_type auth.factor_type NOT NULL,
    status auth.factor_status NOT NULL,
    created_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone NOT NULL,
    secret text,
    phone text,
    last_challenged_at timestamp with time zone,
    web_authn_credential jsonb,
    web_authn_aaguid uuid,
    last_webauthn_challenge_data jsonb
);


--
-- Name: TABLE mfa_factors; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.mfa_factors IS 'auth: stores metadata about factors';


--
-- Name: COLUMN mfa_factors.last_webauthn_challenge_data; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.mfa_factors.last_webauthn_challenge_data IS 'Stores the latest WebAuthn challenge data including attestation/assertion for customer verification';


--
-- Name: mfa_recovery_code_sets; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_recovery_code_sets (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    mfa_factor_id uuid NOT NULL,
    failed_verification_count integer DEFAULT 0 NOT NULL,
    verification_locked_until timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT mfa_recovery_code_sets_failed_verification_count_check CHECK ((failed_verification_count >= 0))
);


--
-- Name: mfa_recovery_codes; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.mfa_recovery_codes (
    id uuid NOT NULL,
    mfa_recovery_code_set_id uuid NOT NULL,
    code_hash text NOT NULL,
    consumed_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: oauth_authorizations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_authorizations (
    id uuid NOT NULL,
    authorization_id text NOT NULL,
    client_id uuid NOT NULL,
    user_id uuid,
    redirect_uri text NOT NULL,
    scope text NOT NULL,
    state text,
    resource text,
    code_challenge text,
    code_challenge_method auth.code_challenge_method,
    response_type auth.oauth_response_type DEFAULT 'code'::auth.oauth_response_type NOT NULL,
    status auth.oauth_authorization_status DEFAULT 'pending'::auth.oauth_authorization_status NOT NULL,
    authorization_code text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone DEFAULT (now() + '00:03:00'::interval) NOT NULL,
    approved_at timestamp with time zone,
    nonce text,
    CONSTRAINT oauth_authorizations_authorization_code_length CHECK ((char_length(authorization_code) <= 255)),
    CONSTRAINT oauth_authorizations_code_challenge_length CHECK ((char_length(code_challenge) <= 128)),
    CONSTRAINT oauth_authorizations_expires_at_future CHECK ((expires_at > created_at)),
    CONSTRAINT oauth_authorizations_nonce_length CHECK ((char_length(nonce) <= 255)),
    CONSTRAINT oauth_authorizations_redirect_uri_length CHECK ((char_length(redirect_uri) <= 2048)),
    CONSTRAINT oauth_authorizations_resource_length CHECK ((char_length(resource) <= 2048)),
    CONSTRAINT oauth_authorizations_scope_length CHECK ((char_length(scope) <= 4096)),
    CONSTRAINT oauth_authorizations_state_length CHECK ((char_length(state) <= 4096))
);


--
-- Name: oauth_client_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_client_states (
    id uuid NOT NULL,
    provider_type text NOT NULL,
    code_verifier text,
    created_at timestamp with time zone NOT NULL
);


--
-- Name: TABLE oauth_client_states; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.oauth_client_states IS 'Stores OAuth states for third-party provider authentication flows where Supabase acts as the OAuth client.';


--
-- Name: oauth_clients; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_clients (
    id uuid NOT NULL,
    client_secret_hash text,
    registration_type auth.oauth_registration_type NOT NULL,
    redirect_uris text NOT NULL,
    grant_types text NOT NULL,
    client_name text,
    client_uri text,
    logo_uri text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone,
    client_type auth.oauth_client_type DEFAULT 'confidential'::auth.oauth_client_type NOT NULL,
    token_endpoint_auth_method text NOT NULL,
    CONSTRAINT oauth_clients_client_name_length CHECK ((char_length(client_name) <= 1024)),
    CONSTRAINT oauth_clients_client_uri_length CHECK ((char_length(client_uri) <= 2048)),
    CONSTRAINT oauth_clients_logo_uri_length CHECK ((char_length(logo_uri) <= 2048)),
    CONSTRAINT oauth_clients_token_endpoint_auth_method_check CHECK ((token_endpoint_auth_method = ANY (ARRAY['client_secret_basic'::text, 'client_secret_post'::text, 'none'::text])))
);


--
-- Name: oauth_consents; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.oauth_consents (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    client_id uuid NOT NULL,
    scopes text NOT NULL,
    granted_at timestamp with time zone DEFAULT now() NOT NULL,
    revoked_at timestamp with time zone,
    CONSTRAINT oauth_consents_revoked_after_granted CHECK (((revoked_at IS NULL) OR (revoked_at >= granted_at))),
    CONSTRAINT oauth_consents_scopes_length CHECK ((char_length(scopes) <= 2048)),
    CONSTRAINT oauth_consents_scopes_not_empty CHECK ((char_length(TRIM(BOTH FROM scopes)) > 0))
);


--
-- Name: one_time_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.one_time_tokens (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    token_type auth.one_time_token_type NOT NULL,
    token_hash text NOT NULL,
    relates_to text NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    updated_at timestamp without time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone,
    CONSTRAINT one_time_tokens_token_hash_check CHECK ((char_length(token_hash) > 0))
);


--
-- Name: refresh_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.refresh_tokens (
    instance_id uuid,
    id bigint NOT NULL,
    token character varying(255),
    user_id character varying(255),
    revoked boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    parent character varying(255),
    session_id uuid
);


--
-- Name: TABLE refresh_tokens; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.refresh_tokens IS 'Auth: Store of tokens used to refresh JWT tokens once they expire.';


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE; Schema: auth; Owner: -
--

CREATE SEQUENCE auth.refresh_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: refresh_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: auth; Owner: -
--

ALTER SEQUENCE auth.refresh_tokens_id_seq OWNED BY auth.refresh_tokens.id;


--
-- Name: saml_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_providers (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    entity_id text NOT NULL,
    metadata_xml text NOT NULL,
    metadata_url text,
    attribute_mapping jsonb,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    name_id_format text,
    CONSTRAINT "entity_id not empty" CHECK ((char_length(entity_id) > 0)),
    CONSTRAINT "metadata_url not empty" CHECK (((metadata_url = NULL::text) OR (char_length(metadata_url) > 0))),
    CONSTRAINT "metadata_xml not empty" CHECK ((char_length(metadata_xml) > 0))
);


--
-- Name: TABLE saml_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_providers IS 'Auth: Manages SAML Identity Provider connections.';


--
-- Name: saml_relay_states; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.saml_relay_states (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    request_id text NOT NULL,
    for_email text,
    redirect_to text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    flow_state_id uuid,
    CONSTRAINT "request_id not empty" CHECK ((char_length(request_id) > 0))
);


--
-- Name: TABLE saml_relay_states; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.saml_relay_states IS 'Auth: Contains SAML Relay State information for each Service Provider initiated login.';


--
-- Name: schema_migrations; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.schema_migrations (
    version character varying(255) NOT NULL
);


--
-- Name: TABLE schema_migrations; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.schema_migrations IS 'Auth: Manages updates to the auth system.';


--
-- Name: scim_tokens; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.scim_tokens (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    token_hash text NOT NULL,
    prefix text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone,
    revoked_at timestamp with time zone,
    last_used_at timestamp with time zone,
    CONSTRAINT scim_tokens_expires_at_future CHECK (((expires_at IS NULL) OR (expires_at > created_at))),
    CONSTRAINT scim_tokens_revoked_after_created CHECK (((revoked_at IS NULL) OR (revoked_at >= created_at))),
    CONSTRAINT scim_tokens_token_hash_check CHECK ((token_hash ~ '^[0-9a-f]{64}$'::text))
);


--
-- Name: scim_users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.scim_users (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    user_id uuid,
    resource jsonb NOT NULL,
    user_name text GENERATED ALWAYS AS (lower((resource ->> 'userName'::text))) STORED NOT NULL,
    external_id text GENERATED ALWAYS AS ((resource ->> 'externalId'::text)) STORED,
    active boolean GENERATED ALWAYS AS (COALESCE(((resource ->> 'active'::text))::boolean, true)) STORED NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: sessions; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sessions (
    id uuid NOT NULL,
    user_id uuid NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    factor_id uuid,
    aal auth.aal_level,
    not_after timestamp with time zone,
    refreshed_at timestamp without time zone,
    user_agent text,
    ip inet,
    tag text,
    oauth_client_id uuid,
    refresh_token_hmac_key text,
    refresh_token_counter bigint,
    scopes text,
    CONSTRAINT sessions_scopes_length CHECK ((char_length(scopes) <= 4096))
);


--
-- Name: TABLE sessions; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sessions IS 'Auth: Stores session data associated to a user.';


--
-- Name: COLUMN sessions.not_after; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.not_after IS 'Auth: Not after is a nullable column that contains a timestamp after which the session should be regarded as expired.';


--
-- Name: COLUMN sessions.refresh_token_hmac_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.refresh_token_hmac_key IS 'Holds a HMAC-SHA256 key used to sign refresh tokens for this session.';


--
-- Name: COLUMN sessions.refresh_token_counter; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sessions.refresh_token_counter IS 'Holds the ID (counter) of the last issued refresh token.';


--
-- Name: sso_domains; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_domains (
    id uuid NOT NULL,
    sso_provider_id uuid NOT NULL,
    domain text NOT NULL,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    CONSTRAINT "domain not empty" CHECK ((char_length(domain) > 0))
);


--
-- Name: TABLE sso_domains; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_domains IS 'Auth: Manages SSO email address domain mapping to an SSO Identity Provider.';


--
-- Name: sso_providers; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.sso_providers (
    id uuid NOT NULL,
    resource_id text,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    disabled boolean,
    CONSTRAINT "resource_id not empty" CHECK (((resource_id = NULL::text) OR (char_length(resource_id) > 0)))
);


--
-- Name: TABLE sso_providers; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.sso_providers IS 'Auth: Manages SSO identity provider information; see saml_providers for SAML.';


--
-- Name: COLUMN sso_providers.resource_id; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.sso_providers.resource_id IS 'Auth: Uniquely identifies a SSO provider according to a user-chosen resource ID (case insensitive), useful in infrastructure as code.';


--
-- Name: users; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.users (
    instance_id uuid,
    id uuid NOT NULL,
    aud character varying(255),
    role character varying(255),
    email character varying(255),
    encrypted_password character varying(255),
    email_confirmed_at timestamp with time zone,
    invited_at timestamp with time zone,
    confirmation_token character varying(255),
    confirmation_sent_at timestamp with time zone,
    recovery_token character varying(255),
    recovery_sent_at timestamp with time zone,
    email_change_token_new character varying(255),
    email_change character varying(255),
    email_change_sent_at timestamp with time zone,
    last_sign_in_at timestamp with time zone,
    raw_app_meta_data jsonb,
    raw_user_meta_data jsonb,
    is_super_admin boolean,
    created_at timestamp with time zone,
    updated_at timestamp with time zone,
    phone text DEFAULT NULL::character varying,
    phone_confirmed_at timestamp with time zone,
    phone_change text DEFAULT ''::character varying,
    phone_change_token character varying(255) DEFAULT ''::character varying,
    phone_change_sent_at timestamp with time zone,
    confirmed_at timestamp with time zone GENERATED ALWAYS AS (LEAST(email_confirmed_at, phone_confirmed_at)) STORED,
    email_change_token_current character varying(255) DEFAULT ''::character varying,
    email_change_confirm_status smallint DEFAULT 0,
    banned_until timestamp with time zone,
    reauthentication_token character varying(255) DEFAULT ''::character varying,
    reauthentication_sent_at timestamp with time zone,
    is_sso_user boolean DEFAULT false NOT NULL,
    deleted_at timestamp with time zone,
    is_anonymous boolean DEFAULT false NOT NULL,
    CONSTRAINT users_email_change_confirm_status_check CHECK (((email_change_confirm_status >= 0) AND (email_change_confirm_status <= 2)))
);


--
-- Name: TABLE users; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON TABLE auth.users IS 'Auth: Stores user login data within a secure schema.';


--
-- Name: COLUMN users.is_sso_user; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON COLUMN auth.users.is_sso_user IS 'Auth: Set this column to true when the account comes from SSO. These accounts can have duplicate emails.';


--
-- Name: webauthn_challenges; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.webauthn_challenges (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid,
    challenge_type text NOT NULL,
    session_data jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    CONSTRAINT webauthn_challenges_challenge_type_check CHECK ((challenge_type = ANY (ARRAY['signup'::text, 'registration'::text, 'authentication'::text])))
);


--
-- Name: webauthn_credentials; Type: TABLE; Schema: auth; Owner: -
--

CREATE TABLE auth.webauthn_credentials (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    credential_id bytea NOT NULL,
    public_key bytea NOT NULL,
    attestation_type text DEFAULT ''::text NOT NULL,
    aaguid uuid,
    sign_count bigint DEFAULT 0 NOT NULL,
    transports jsonb DEFAULT '[]'::jsonb NOT NULL,
    backup_eligible boolean DEFAULT false NOT NULL,
    backed_up boolean DEFAULT false NOT NULL,
    friendly_name text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    last_used_at timestamp with time zone
);


--
-- Name: __drizzle_migrations; Type: TABLE; Schema: drizzle; Owner: -
--

CREATE TABLE drizzle.__drizzle_migrations (
    id integer NOT NULL,
    hash text NOT NULL,
    created_at bigint
);


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE; Schema: drizzle; Owner: -
--

CREATE SEQUENCE drizzle.__drizzle_migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: __drizzle_migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: drizzle; Owner: -
--

ALTER SEQUENCE drizzle.__drizzle_migrations_id_seq OWNED BY drizzle.__drizzle_migrations.id;


--
-- Name: accounts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.accounts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    kind text DEFAULT 'cash'::text NOT NULL,
    holder text,
    branch_id uuid,
    opening_balance numeric(14,2) DEFAULT 0 NOT NULL,
    notes text,
    active boolean DEFAULT true NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT accounts_kind_check CHECK ((kind = ANY (ARRAY['cash'::text, 'wallet'::text])))
);


--
-- Name: assembly_consumption; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assembly_consumption (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    order_id uuid NOT NULL,
    component_id uuid NOT NULL,
    branch_id uuid,
    qty numeric NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT assembly_consumption_qty_check CHECK ((qty > (0)::numeric))
);


--
-- Name: assembly_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assembly_lines (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_id uuid NOT NULL,
    component_id uuid NOT NULL,
    qty numeric NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT assembly_lines_check CHECK ((product_id <> component_id)),
    CONSTRAINT assembly_lines_qty_check CHECK ((qty > (0)::numeric))
);


--
-- Name: audit_log; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_log (
    id bigint NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    user_id uuid,
    user_email text,
    table_name text NOT NULL,
    action text NOT NULL,
    record_id uuid,
    record_code text
);


--
-- Name: audit_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.audit_log_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: audit_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.audit_log_id_seq OWNED BY public.audit_log.id;


--
-- Name: bom_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bom_lines (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_id uuid NOT NULL,
    material_id uuid NOT NULL,
    qty numeric(14,4) NOT NULL,
    stage text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bom_lines_qty_check CHECK ((qty > (0)::numeric))
);


--
-- Name: branches; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.branches (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    manager_name text,
    phone text,
    active boolean DEFAULT true NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: code_counters; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.code_counters (
    prefix text NOT NULL,
    last_value integer DEFAULT 0 NOT NULL
);


--
-- Name: customer_appointments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.customer_appointments (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    customer_id uuid NOT NULL,
    invoice_id uuid,
    kind text DEFAULT 'appointment'::text NOT NULL,
    title text NOT NULL,
    date date NOT NULL,
    "time" time without time zone,
    amount numeric DEFAULT 0 NOT NULL,
    status text DEFAULT 'pending'::text NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT customer_appointments_amount_check CHECK ((amount >= (0)::numeric)),
    CONSTRAINT customer_appointments_kind_check CHECK ((kind = ANY (ARRAY['collection'::text, 'delivery'::text, 'appointment'::text]))),
    CONSTRAINT customer_appointments_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'done'::text, 'cancelled'::text]))),
    CONSTRAINT customer_appointments_title_check CHECK ((length(btrim(title)) > 0))
);


--
-- Name: material_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.material_categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: materials; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.materials (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    category_id uuid,
    purchase_unit_id uuid,
    usage_unit_id uuid,
    conversion_factor numeric(14,4) DEFAULT 1 NOT NULL,
    unit_cost numeric(14,2) DEFAULT 0 NOT NULL,
    opening_qty numeric(14,3) DEFAULT 0 NOT NULL,
    min_qty numeric(14,3) DEFAULT 0 NOT NULL,
    stage text,
    location text,
    notes text,
    active boolean DEFAULT true NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    image_url text,
    CONSTRAINT materials_conversion_factor_check CHECK ((conversion_factor > (0)::numeric)),
    CONSTRAINT materials_min_qty_check CHECK ((min_qty >= (0)::numeric)),
    CONSTRAINT materials_opening_qty_check CHECK ((opening_qty >= (0)::numeric)),
    CONSTRAINT materials_unit_cost_check CHECK ((unit_cost >= (0)::numeric))
);


--
-- Name: product_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_categories (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: product_opening_stock; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_opening_stock (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    product_id uuid NOT NULL,
    branch_id uuid,
    qty numeric(14,3) NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT product_opening_stock_qty_check CHECK ((qty > (0)::numeric))
);


--
-- Name: product_transfers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product_transfers (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    product_id uuid NOT NULL,
    from_branch_id uuid,
    to_branch_id uuid,
    qty numeric(14,3) NOT NULL,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT product_transfers_check CHECK ((from_branch_id IS DISTINCT FROM to_branch_id)),
    CONSTRAINT product_transfers_qty_check CHECK ((qty > (0)::numeric))
);


--
-- Name: production_consumption; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.production_consumption (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    order_id uuid NOT NULL,
    material_id uuid NOT NULL,
    qty numeric(14,3) NOT NULL,
    stage text,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT production_consumption_qty_check CHECK ((qty > (0)::numeric))
);


--
-- Name: production_orders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.production_orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    date date DEFAULT CURRENT_DATE NOT NULL,
    product_id uuid NOT NULL,
    qty numeric(14,3) NOT NULL,
    due_date date,
    branch_id uuid,
    status text DEFAULT 'planned'::text NOT NULL,
    stage text,
    completed_at date,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    production_path text DEFAULT 'direct'::text NOT NULL,
    source_branch_id uuid,
    CONSTRAINT production_orders_qty_check CHECK ((qty > (0)::numeric)),
    CONSTRAINT production_orders_status_check CHECK ((status = ANY (ARRAY['planned'::text, 'in_progress'::text, 'completed'::text, 'cancelled'::text]))),
    CONSTRAINT production_path_valid CHECK ((production_path = ANY (ARRAY['direct'::text, 'assembly'::text])))
);


--
-- Name: products; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.products (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    kind text DEFAULT 'finished'::text NOT NULL,
    category_id uuid,
    size text,
    unit text DEFAULT 'قطعة'::text NOT NULL,
    branch_id uuid,
    sale_price numeric(14,2) DEFAULT 0 NOT NULL,
    opening_qty numeric(14,3) DEFAULT 0 NOT NULL,
    labor_cost numeric(14,2) DEFAULT 0 NOT NULL,
    overhead_cost numeric(14,2) DEFAULT 0 NOT NULL,
    other_cost numeric(14,2) DEFAULT 0 NOT NULL,
    notes text,
    active boolean DEFAULT true NOT NULL,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    image_url text,
    color text,
    CONSTRAINT products_kind_check CHECK ((kind = ANY (ARRAY['finished'::text, 'semi'::text]))),
    CONSTRAINT products_labor_cost_check CHECK ((labor_cost >= (0)::numeric)),
    CONSTRAINT products_opening_qty_check CHECK ((opening_qty >= (0)::numeric)),
    CONSTRAINT products_other_cost_check CHECK ((other_cost >= (0)::numeric)),
    CONSTRAINT products_overhead_cost_check CHECK ((overhead_cost >= (0)::numeric)),
    CONSTRAINT products_sale_price_check CHECK ((sale_price >= (0)::numeric))
);


--
-- Name: profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.profiles (
    id uuid NOT NULL,
    full_name text,
    email text,
    phone text,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: purchase_invoice_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.purchase_invoice_lines (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    invoice_id uuid NOT NULL,
    material_id uuid NOT NULL,
    qty numeric(14,3) NOT NULL,
    price numeric(14,2) DEFAULT 0 NOT NULL,
    line_total numeric(14,2) GENERATED ALWAYS AS ((qty * price)) STORED,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT purchase_invoice_lines_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT purchase_invoice_lines_qty_check CHECK ((qty > (0)::numeric))
);


--
-- Name: sales_invoice_lines; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sales_invoice_lines (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    invoice_id uuid NOT NULL,
    product_id uuid NOT NULL,
    description text,
    qty numeric(14,3) NOT NULL,
    price numeric(14,2) DEFAULT 0 NOT NULL,
    line_total numeric(14,2) GENERATED ALWAYS AS ((qty * price)) STORED,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT sales_invoice_lines_price_check CHECK ((price >= (0)::numeric)),
    CONSTRAINT sales_invoice_lines_qty_check CHECK ((qty > (0)::numeric))
);


--
-- Name: settings; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.settings (
    id integer DEFAULT 1 NOT NULL,
    company_name text DEFAULT 'المحاسب الذكي'::text NOT NULL,
    currency text DEFAULT 'ريال يمني'::text NOT NULL,
    phone text,
    address text,
    invoice_note text,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    logo_data text,
    CONSTRAINT settings_id_check CHECK ((id = 1))
);


--
-- Name: units; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.units (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    code text,
    name text NOT NULL,
    kind text,
    notes text,
    created_by uuid DEFAULT auth.uid(),
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: user_page_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_page_permissions (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    page text NOT NULL,
    level text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT user_page_permissions_level_check CHECK ((level = ANY (ARRAY['none'::text, 'read'::text])))
);


--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_roles (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    user_id uuid NOT NULL,
    role public.app_role NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: v_account_balances; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_account_balances WITH (security_invoker='true') AS
 SELECT id,
    code,
    name,
    kind,
    holder,
    branch_id,
    (opening_balance)::numeric(14,2) AS opening_balance,
    active,
    notes,
    total_in,
    total_out,
    balance
   FROM public.account_balance_rows() r(id, code, name, kind, holder, branch_id, opening_balance, active, notes, total_in, total_out, balance);


--
-- Name: v_account_movements; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_account_movements WITH (security_invoker='true') AS
 SELECT account_id,
    date,
    description,
    amount_in,
    amount_out,
    source,
    source_id,
    created_at
   FROM public.account_movement_rows() account_movement_rows(account_id, date, description, amount_in, amount_out, source, source_id, created_at);


--
-- Name: v_consumption; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_consumption WITH (security_invoker='true') AS
 SELECT c.id,
    c.code,
    c.date,
    c.order_id,
    c.material_id,
    c.qty,
    c.stage,
    c.notes,
    c.created_by,
    c.created_at,
    c.updated_at,
    m.name AS material_name,
    m.unit_cost,
    m.conversion_factor,
    ((c.qty / m.conversion_factor) * m.unit_cost) AS cost,
    o.code AS order_code,
    o.product_id,
    pr.name AS product_name
   FROM (((public.production_consumption c
     JOIN public.materials m ON ((m.id = c.material_id)))
     JOIN public.production_orders o ON ((o.id = c.order_id)))
     JOIN public.products pr ON ((pr.id = o.product_id)));


--
-- Name: v_customer_ledger; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_customer_ledger WITH (security_invoker='true') AS
 SELECT s.customer_id,
    s.date,
    ('فاتورة بيع '::text || s.code) AS description,
    (s.total)::numeric AS charge,
    (0)::numeric AS payment,
    'sales_invoice'::text AS source,
    s.id AS source_id,
    s.created_at
   FROM public.sales_invoices s
  WHERE (s.status <> 'cancelled'::text)
UNION ALL
 SELECT s.customer_id,
    s.date,
    ('واصل فاتورة '::text || s.code) AS description,
    0 AS charge,
    s.paid AS payment,
    'sales_paid'::text AS source,
    s.id AS source_id,
    s.created_at
   FROM public.sales_invoices s
  WHERE ((s.status <> 'cancelled'::text) AND (s.paid > (0)::numeric))
UNION ALL
 SELECT r.customer_id,
    r.date,
    ('سند قبض '::text || r.code) AS description,
    0 AS charge,
    r.amount AS payment,
    'customer_receipt'::text AS source,
    r.id AS source_id,
    r.created_at
   FROM public.customer_receipts r
UNION ALL
 SELECT r.customer_id,
    r.date,
    ('مرتجع مبيعات '::text || r.code) AS description,
    0 AS charge,
    r.amount AS payment,
    'sales_return'::text AS source,
    r.id AS source_id,
    r.created_at
   FROM public.sales_returns r
UNION ALL
 SELECT r.customer_id,
    r.date,
    ('استرداد نقدي '::text || r.code) AS description,
    r.refund_amount AS charge,
    0 AS payment,
    'sales_refund'::text AS source,
    r.id AS source_id,
    r.created_at
   FROM public.sales_returns r
  WHERE (r.refund_amount > (0)::numeric);


--
-- Name: v_customer_balances; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_customer_balances WITH (security_invoker='true') AS
 SELECT c.id,
    c.code,
    c.name,
    c.phone,
    c.branch_id,
    c.opening_balance,
    c.active,
    COALESCE(l.sales, (0)::numeric) AS total_sales,
    COALESCE(l.charges, (0)::numeric) AS total_charges,
    COALESCE(l.payments, (0)::numeric) AS total_payments,
    COALESCE(l.invoices, (0)::bigint) AS invoices_count,
    ((c.opening_balance + COALESCE(l.charges, (0)::numeric)) - COALESCE(l.payments, (0)::numeric)) AS balance
   FROM (public.customers c
     LEFT JOIN ( SELECT v_customer_ledger.customer_id,
            sum(v_customer_ledger.charge) AS charges,
            sum(v_customer_ledger.payment) AS payments,
            sum(
                CASE
                    WHEN (v_customer_ledger.source = 'sales_invoice'::text) THEN v_customer_ledger.charge
                    ELSE (0)::numeric
                END) AS sales,
            count(*) FILTER (WHERE (v_customer_ledger.source = 'sales_invoice'::text)) AS invoices
           FROM public.v_customer_ledger
          GROUP BY v_customer_ledger.customer_id) l ON ((l.customer_id = c.id)));


--
-- Name: v_material_stock; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_material_stock WITH (security_invoker='true') AS
 SELECT id,
    code,
    name,
    category_id,
    purchase_unit_id,
    usage_unit_id,
    (conversion_factor)::numeric(14,4) AS conversion_factor,
    (unit_cost)::numeric(14,2) AS unit_cost,
    (opening_qty)::numeric(14,3) AS opening_qty,
    (min_qty)::numeric(14,3) AS min_qty,
    stage,
    location,
    active,
    purchased_qty,
    returned_qty,
    consumed_usage_qty,
    stock,
    stock_value
   FROM public.material_stock_rows() r(id, code, name, category_id, purchase_unit_id, usage_unit_id, conversion_factor, unit_cost, opening_qty, min_qty, stage, location, active, purchased_qty, returned_qty, consumed_usage_qty, stock, stock_value);


--
-- Name: v_product_costs; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_product_costs WITH (security_invoker='true') AS
 SELECT pr.id,
    pr.code,
    pr.name,
    pr.sale_price,
    pr.labor_cost,
    pr.overhead_cost,
    pr.other_cost,
    COALESCE(b.material_cost, (0)::numeric) AS material_cost,
    (((COALESCE(b.material_cost, (0)::numeric) + pr.labor_cost) + pr.overhead_cost) + pr.other_cost) AS unit_cost,
    (pr.sale_price - (((COALESCE(b.material_cost, (0)::numeric) + pr.labor_cost) + pr.overhead_cost) + pr.other_cost)) AS unit_margin
   FROM (public.products pr
     LEFT JOIN ( SELECT bl.product_id,
            sum(((bl.qty / m.conversion_factor) * m.unit_cost)) AS material_cost
           FROM (public.bom_lines bl
             JOIN public.materials m ON ((m.id = bl.material_id)))
          GROUP BY bl.product_id) b ON ((b.product_id = pr.id)));


--
-- Name: v_product_assembly_costs; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_product_assembly_costs WITH (security_invoker='true') AS
 SELECT p.id,
    p.code,
    p.name,
    COALESCE(sum((a.qty * c.unit_cost)), (0)::numeric) AS component_cost,
    (((COALESCE(sum((a.qty * c.unit_cost)), (0)::numeric) + p.labor_cost) + p.overhead_cost) + p.other_cost) AS unit_cost
   FROM ((public.products p
     LEFT JOIN public.assembly_lines a ON ((a.product_id = p.id)))
     LEFT JOIN public.v_product_costs c ON ((c.id = a.component_id)))
  GROUP BY p.id, p.code, p.name, p.labor_cost, p.overhead_cost, p.other_cost;


--
-- Name: v_product_branch_stock; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_product_branch_stock WITH (security_invoker='true') AS
 SELECT product_id,
    code,
    name,
    category_id,
    (sale_price)::numeric(14,2) AS sale_price,
    unit,
    active,
    branch_id,
    branch_name,
    stock
   FROM public.product_branch_stock_rows() r(product_id, code, name, category_id, sale_price, unit, active, branch_id, branch_name, stock);


--
-- Name: v_product_stock; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_product_stock WITH (security_invoker='true') AS
 SELECT id,
    code,
    name,
    kind,
    category_id,
    branch_id,
    size,
    unit,
    (sale_price)::numeric(14,2) AS sale_price,
    (opening_qty)::numeric(14,3) AS opening_qty,
    active,
    produced_qty,
    sold_qty,
    returned_qty,
    reserved_qty,
    stock
   FROM public.product_stock_rows() r(id, code, name, kind, category_id, branch_id, size, unit, sale_price, opening_qty, active, produced_qty, sold_qty, returned_qty, reserved_qty, stock);


--
-- Name: v_purchase_invoice_lines; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_purchase_invoice_lines WITH (security_invoker='true') AS
 SELECT l.id,
    l.invoice_id,
    l.material_id,
    l.qty,
    l.price,
    l.line_total,
    l.created_at,
    m.name AS material_name,
    m.code AS material_code,
    p.code AS invoice_code,
    p.date,
    p.supplier_id,
    p.branch_id
   FROM ((public.purchase_invoice_lines l
     JOIN public.materials m ON ((m.id = l.material_id)))
     JOIN public.purchase_invoices p ON ((p.id = l.invoice_id)));


--
-- Name: v_purchase_invoices; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_purchase_invoices WITH (security_invoker='true') AS
 SELECT p.id,
    p.code,
    p.supplier_ref,
    p.date,
    p.branch_id,
    p.supplier_id,
    p.payment_type,
    p.account_id,
    p.subtotal,
    p.discount,
    p.total,
    p.paid,
    p.notes,
    p.created_by,
    p.created_at,
    p.updated_at,
    s.name AS supplier_name,
    b.name AS branch_name,
    a.name AS account_name,
    COALESCE(sp.amount, (0)::numeric) AS payments_amount,
    (COALESCE(rt.amount, (0)::numeric) - COALESCE(rt.refund, (0)::numeric)) AS returns_amount,
    GREATEST((((p.total - p.paid) - COALESCE(sp.amount, (0)::numeric)) - (COALESCE(rt.amount, (0)::numeric) - COALESCE(rt.refund, (0)::numeric))), (0)::numeric) AS remaining
   FROM (((((public.purchase_invoices p
     JOIN public.suppliers s ON ((s.id = p.supplier_id)))
     LEFT JOIN public.branches b ON ((b.id = p.branch_id)))
     LEFT JOIN public.accounts a ON ((a.id = p.account_id)))
     LEFT JOIN ( SELECT supplier_payments.invoice_id,
            sum(supplier_payments.amount) AS amount
           FROM public.supplier_payments
          WHERE (supplier_payments.invoice_id IS NOT NULL)
          GROUP BY supplier_payments.invoice_id) sp ON ((sp.invoice_id = p.id)))
     LEFT JOIN ( SELECT purchase_returns.invoice_id,
            sum(purchase_returns.amount) AS amount,
            sum(purchase_returns.refund_amount) AS refund
           FROM public.purchase_returns
          GROUP BY purchase_returns.invoice_id) rt ON ((rt.invoice_id = p.id)));


--
-- Name: v_sales_invoice_lines; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_sales_invoice_lines WITH (security_invoker='true') AS
 SELECT l.id,
    l.invoice_id,
    l.product_id,
    l.description,
    l.qty,
    l.price,
    l.line_total,
    l.created_at,
    p.name AS product_name,
    p.code AS product_code,
    s.code AS invoice_code,
    s.date,
    s.customer_id,
    s.status,
    s.sale_type,
    s.branch_id
   FROM ((public.sales_invoice_lines l
     JOIN public.products p ON ((p.id = l.product_id)))
     JOIN public.sales_invoices s ON ((s.id = l.invoice_id)));


--
-- Name: v_sales_invoices; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_sales_invoices WITH (security_invoker='true') AS
 SELECT s.id,
    s.code,
    s.date,
    s.branch_id,
    s.customer_id,
    s.sale_type,
    s.delivery_date,
    s.account_id,
    s.subtotal,
    s.discount,
    s.total,
    s.paid,
    s.status,
    s.notes,
    s.created_by,
    s.created_at,
    s.updated_at,
    c.name AS customer_name,
    c.phone AS customer_phone,
    b.name AS branch_name,
    a.name AS account_name,
    COALESCE(rc.amount, (0)::numeric) AS receipts_amount,
    (COALESCE(rt.amount, (0)::numeric) - COALESCE(rt.refund, (0)::numeric)) AS returns_amount,
        CASE
            WHEN (s.status = 'cancelled'::text) THEN (0)::numeric
            ELSE GREATEST((((s.total - s.paid) - COALESCE(rc.amount, (0)::numeric)) - (COALESCE(rt.amount, (0)::numeric) - COALESCE(rt.refund, (0)::numeric))), (0)::numeric)
        END AS remaining
   FROM (((((public.sales_invoices s
     JOIN public.customers c ON ((c.id = s.customer_id)))
     LEFT JOIN public.branches b ON ((b.id = s.branch_id)))
     LEFT JOIN public.accounts a ON ((a.id = s.account_id)))
     LEFT JOIN ( SELECT customer_receipts.invoice_id,
            sum(customer_receipts.amount) AS amount
           FROM public.customer_receipts
          WHERE (customer_receipts.invoice_id IS NOT NULL)
          GROUP BY customer_receipts.invoice_id) rc ON ((rc.invoice_id = s.id)))
     LEFT JOIN ( SELECT sales_returns.invoice_id,
            sum(sales_returns.amount) AS amount,
            sum(sales_returns.refund_amount) AS refund
           FROM public.sales_returns
          GROUP BY sales_returns.invoice_id) rt ON ((rt.invoice_id = s.id)));


--
-- Name: v_supplier_ledger; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_supplier_ledger WITH (security_invoker='true') AS
 SELECT p.supplier_id,
    p.date,
    ('فاتورة شراء '::text || p.code) AS description,
    (p.total)::numeric AS charge,
    (0)::numeric AS payment,
    'purchase_invoice'::text AS source,
    p.id AS source_id,
    p.created_at
   FROM public.purchase_invoices p
UNION ALL
 SELECT p.supplier_id,
    p.date,
    ('مدفوع فاتورة '::text || p.code) AS description,
    0 AS charge,
    p.paid AS payment,
    'purchase_paid'::text AS source,
    p.id AS source_id,
    p.created_at
   FROM public.purchase_invoices p
  WHERE (p.paid > (0)::numeric)
UNION ALL
 SELECT s.supplier_id,
    s.date,
    ('سند صرف '::text || s.code) AS description,
    0 AS charge,
    s.amount AS payment,
    'supplier_payment'::text AS source,
    s.id AS source_id,
    s.created_at
   FROM public.supplier_payments s
UNION ALL
 SELECT r.supplier_id,
    r.date,
    ('مرتجع مشتريات '::text || r.code) AS description,
    0 AS charge,
    r.amount AS payment,
    'purchase_return'::text AS source,
    r.id AS source_id,
    r.created_at
   FROM public.purchase_returns r
UNION ALL
 SELECT r.supplier_id,
    r.date,
    ('استرداد من المورد '::text || r.code) AS description,
    r.refund_amount AS charge,
    0 AS payment,
    'purchase_refund'::text AS source,
    r.id AS source_id,
    r.created_at
   FROM public.purchase_returns r
  WHERE (r.refund_amount > (0)::numeric);


--
-- Name: v_supplier_balances; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_supplier_balances WITH (security_invoker='true') AS
 SELECT s.id,
    s.code,
    s.name,
    s.phone,
    s.branch_id,
    s.opening_balance,
    s.active,
    COALESCE(l.purchases, (0)::numeric) AS total_purchases,
    COALESCE(l.charges, (0)::numeric) AS total_charges,
    COALESCE(l.payments, (0)::numeric) AS total_payments,
    COALESCE(l.invoices, (0)::bigint) AS invoices_count,
    ((s.opening_balance + COALESCE(l.charges, (0)::numeric)) - COALESCE(l.payments, (0)::numeric)) AS balance
   FROM (public.suppliers s
     LEFT JOIN ( SELECT v_supplier_ledger.supplier_id,
            sum(v_supplier_ledger.charge) AS charges,
            sum(v_supplier_ledger.payment) AS payments,
            sum(
                CASE
                    WHEN (v_supplier_ledger.source = 'purchase_invoice'::text) THEN v_supplier_ledger.charge
                    ELSE (0)::numeric
                END) AS purchases,
            count(*) FILTER (WHERE (v_supplier_ledger.source = 'purchase_invoice'::text)) AS invoices
           FROM public.v_supplier_ledger
          GROUP BY v_supplier_ledger.supplier_id) l ON ((l.supplier_id = s.id)));


--
-- Name: v_worker_ledger; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_worker_ledger WITH (security_invoker='true') AS
 SELECT l.worker_id,
    wk.week_end AS date,
    (((('أجر الأسبوع '::text || wk.code) || ' ('::text) || l.days) || ' يوم)'::text) AS description,
    (l.wage)::numeric AS charge,
    (0)::numeric AS payment,
    'week_wage'::text AS source,
    wk.id AS source_id,
    wk.created_at
   FROM (public.worker_week_lines l
     JOIN public.worker_weeks wk ON ((wk.id = l.week_id)))
UNION ALL
 SELECT l.worker_id,
    wk.week_end AS date,
    ('سحب الأسبوع '::text || wk.code) AS description,
    0 AS charge,
    l.drawing AS payment,
    'week_drawing'::text AS source,
    wk.id AS source_id,
    wk.created_at
   FROM (public.worker_week_lines l
     JOIN public.worker_weeks wk ON ((wk.id = l.week_id)))
  WHERE (l.drawing > (0)::numeric)
UNION ALL
 SELECT d.worker_id,
    d.date,
    ('سحبية '::text || d.code) AS description,
    0 AS charge,
    d.amount AS payment,
    'worker_drawing'::text AS source,
    d.id AS source_id,
    d.created_at
   FROM public.worker_drawings d
UNION ALL
 SELECT p.worker_id,
    p.date,
    ('سداد '::text || p.code) AS description,
    0 AS charge,
    p.amount AS payment,
    'worker_payment'::text AS source,
    p.id AS source_id,
    p.created_at
   FROM public.worker_payments p;


--
-- Name: v_worker_balances; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_worker_balances WITH (security_invoker='true') AS
 SELECT w.id,
    w.code,
    w.name,
    w.phone,
    w.job,
    w.daily_wage,
    w.branch_id,
    w.opening_balance,
    w.active,
    COALESCE(l.earned, (0)::numeric) AS total_earned,
    COALESCE(l.paid, (0)::numeric) AS total_paid,
    COALESCE(d.days, (0)::numeric) AS total_days,
    ((w.opening_balance + COALESCE(l.earned, (0)::numeric)) - COALESCE(l.paid, (0)::numeric)) AS balance
   FROM ((public.workers w
     LEFT JOIN ( SELECT v_worker_ledger.worker_id,
            sum(v_worker_ledger.charge) AS earned,
            sum(v_worker_ledger.payment) AS paid
           FROM public.v_worker_ledger
          GROUP BY v_worker_ledger.worker_id) l ON ((l.worker_id = w.id)))
     LEFT JOIN ( SELECT worker_week_lines.worker_id,
            sum(worker_week_lines.days) AS days
           FROM public.worker_week_lines
          GROUP BY worker_week_lines.worker_id) d ON ((d.worker_id = w.id)));


--
-- Name: messages; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.messages (
    topic text NOT NULL,
    extension text NOT NULL,
    payload jsonb,
    event text,
    private boolean DEFAULT false,
    updated_at timestamp without time zone DEFAULT timezone('utc'::text, clock_timestamp()) NOT NULL,
    inserted_at timestamp without time zone DEFAULT timezone('utc'::text, clock_timestamp()) NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    binary_payload bytea,
    skip_broadcast boolean DEFAULT false NOT NULL,
    expires_at timestamp without time zone
)
PARTITION BY RANGE (inserted_at);


--
-- Name: schema_migrations; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.schema_migrations (
    version bigint NOT NULL,
    inserted_at timestamp(0) without time zone DEFAULT now()
);


--
-- Name: subscription; Type: TABLE; Schema: realtime; Owner: -
--

CREATE TABLE realtime.subscription (
    id bigint NOT NULL,
    subscription_id uuid NOT NULL,
    entity regclass NOT NULL,
    filters realtime.user_defined_filter[] DEFAULT '{}'::realtime.user_defined_filter[] NOT NULL,
    claims jsonb NOT NULL,
    claims_role regrole GENERATED ALWAYS AS (realtime.to_regrole((claims ->> 'role'::text))) STORED NOT NULL,
    created_at timestamp without time zone DEFAULT timezone('utc'::text, now()) NOT NULL,
    action_filter text DEFAULT '*'::text,
    selected_columns text[],
    CONSTRAINT subscription_action_filter_check CHECK ((action_filter = ANY (ARRAY['*'::text, 'INSERT'::text, 'UPDATE'::text, 'DELETE'::text])))
);


--
-- Name: subscription_id_seq; Type: SEQUENCE; Schema: realtime; Owner: -
--

ALTER TABLE realtime.subscription ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME realtime.subscription_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: bucket_lifecycle_states; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.bucket_lifecycle_states (
    bucket_id text NOT NULL,
    generation uuid,
    next_run_at timestamp with time zone,
    claim_id uuid,
    claim_until timestamp with time zone,
    continuation jsonb,
    last_started_at timestamp with time zone,
    last_completed_at timestamp with time zone,
    last_success_at timestamp with time zone,
    last_result jsonb,
    failure_count integer DEFAULT 0 NOT NULL,
    last_error jsonb,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT bucket_lifecycle_continuation_object_check CHECK (((continuation IS NULL) OR (jsonb_typeof(continuation) = 'object'::text))),
    CONSTRAINT bucket_lifecycle_failure_count_check CHECK ((failure_count >= 0)),
    CONSTRAINT bucket_lifecycle_last_result_object_check CHECK (((last_result IS NULL) OR (jsonb_typeof(last_result) = 'object'::text))),
    CONSTRAINT bucket_lifecycle_recovery_due_check CHECK (((next_run_at IS NOT NULL) OR (NOT jsonb_path_exists(COALESCE(continuation, '{}'::jsonb), '$."batch"."inFlight"'::jsonpath))))
);


--
-- Name: buckets; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets (
    id text NOT NULL,
    name text NOT NULL,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    public boolean DEFAULT false,
    avif_autodetection boolean DEFAULT false,
    file_size_limit bigint,
    allowed_mime_types text[],
    owner_id text,
    type storage.buckettype DEFAULT 'STANDARD'::storage.buckettype NOT NULL,
    versioning_status text DEFAULT 'DISABLED'::text NOT NULL,
    lifecycle_configuration jsonb,
    lifecycle_configuration_generation uuid,
    CONSTRAINT buckets_lifecycle_configuration_pair_check CHECK (((lifecycle_configuration IS NULL) = (lifecycle_configuration_generation IS NULL))),
    CONSTRAINT buckets_lifecycle_configuration_shape_check CHECK (((lifecycle_configuration IS NULL) OR ((jsonb_typeof(lifecycle_configuration) = 'object'::text) AND (lifecycle_configuration ? 'rules'::text) AND
CASE
    WHEN (jsonb_typeof((lifecycle_configuration -> 'rules'::text)) = 'array'::text) THEN ((jsonb_array_length((lifecycle_configuration -> 'rules'::text)) >= 1) AND (jsonb_array_length((lifecycle_configuration -> 'rules'::text)) <= 1000))
    ELSE false
END))),
    CONSTRAINT buckets_lifecycle_configuration_standard_only_check CHECK (((type = 'STANDARD'::storage.buckettype) OR ((lifecycle_configuration IS NULL) AND (lifecycle_configuration_generation IS NULL)))),
    CONSTRAINT buckets_versioning_standard_only_check CHECK (((type = 'STANDARD'::storage.buckettype) OR (versioning_status = 'DISABLED'::text))),
    CONSTRAINT buckets_versioning_status_check CHECK ((versioning_status = ANY (ARRAY['DISABLED'::text, 'ENABLED'::text, 'SUSPENDED'::text])))
);


--
-- Name: COLUMN buckets.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.buckets.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: buckets_analytics; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_analytics (
    name text NOT NULL,
    type storage.buckettype DEFAULT 'ANALYTICS'::storage.buckettype NOT NULL,
    format text DEFAULT 'ICEBERG'::text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    deleted_at timestamp with time zone
);


--
-- Name: buckets_vectors; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.buckets_vectors (
    id text NOT NULL,
    type storage.buckettype DEFAULT 'VECTOR'::storage.buckettype NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: lifecycle_abandoned_artifacts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.lifecycle_abandoned_artifacts (
    bucket_id text NOT NULL,
    key text NOT NULL,
    name text NOT NULL,
    version text,
    attempted_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: migrations; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.migrations (
    id integer NOT NULL,
    name character varying(100) NOT NULL,
    hash character varying(40) NOT NULL,
    executed_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: objects; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.objects (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    bucket_id text,
    name text,
    owner uuid,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now(),
    last_accessed_at timestamp with time zone DEFAULT now(),
    metadata jsonb,
    path_tokens text[] GENERATED ALWAYS AS (string_to_array(name, '/'::text)) STORED,
    version text,
    owner_id text,
    user_metadata jsonb,
    archived_at timestamp with time zone,
    is_delete_marker boolean DEFAULT false NOT NULL,
    is_versioned boolean DEFAULT false NOT NULL
);


--
-- Name: COLUMN objects.owner; Type: COMMENT; Schema: storage; Owner: -
--

COMMENT ON COLUMN storage.objects.owner IS 'Field is deprecated, use owner_id instead';


--
-- Name: s3_multipart_uploads; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads (
    id text NOT NULL,
    in_progress_size bigint DEFAULT 0 NOT NULL,
    upload_signature text NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    version text NOT NULL,
    owner_id text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    user_metadata jsonb,
    metadata jsonb
);


--
-- Name: s3_multipart_uploads_parts; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.s3_multipart_uploads_parts (
    id uuid DEFAULT gen_random_uuid() NOT NULL,
    upload_id text NOT NULL,
    size bigint DEFAULT 0 NOT NULL,
    part_number integer NOT NULL,
    bucket_id text NOT NULL,
    key text NOT NULL COLLATE pg_catalog."C",
    etag text NOT NULL,
    owner_id text,
    version text NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: vector_indexes; Type: TABLE; Schema: storage; Owner: -
--

CREATE TABLE storage.vector_indexes (
    id text DEFAULT gen_random_uuid() NOT NULL,
    name text NOT NULL COLLATE pg_catalog."C",
    bucket_id text NOT NULL,
    data_type text NOT NULL,
    dimension integer NOT NULL,
    distance_metric text NOT NULL,
    metadata_configuration jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: refresh_tokens id; Type: DEFAULT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens ALTER COLUMN id SET DEFAULT nextval('auth.refresh_tokens_id_seq'::regclass);


--
-- Name: __drizzle_migrations id; Type: DEFAULT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations ALTER COLUMN id SET DEFAULT nextval('drizzle.__drizzle_migrations_id_seq'::regclass);


--
-- Name: audit_log id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log ALTER COLUMN id SET DEFAULT nextval('public.audit_log_id_seq'::regclass);


--
-- Name: mfa_amr_claims amr_id_pk; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT amr_id_pk PRIMARY KEY (id);


--
-- Name: audit_log_entries audit_log_entries_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.audit_log_entries
    ADD CONSTRAINT audit_log_entries_pkey PRIMARY KEY (id);


--
-- Name: custom_oauth_providers custom_oauth_providers_identifier_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_identifier_key UNIQUE (identifier);


--
-- Name: custom_oauth_providers custom_oauth_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.custom_oauth_providers
    ADD CONSTRAINT custom_oauth_providers_pkey PRIMARY KEY (id);


--
-- Name: flow_state flow_state_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.flow_state
    ADD CONSTRAINT flow_state_pkey PRIMARY KEY (id);


--
-- Name: identities identities_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_pkey PRIMARY KEY (id);


--
-- Name: identities identities_provider_id_provider_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_provider_id_provider_unique UNIQUE (provider_id, provider);


--
-- Name: instances instances_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.instances
    ADD CONSTRAINT instances_pkey PRIMARY KEY (id);


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_authentication_method_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_authentication_method_pkey UNIQUE (session_id, authentication_method);


--
-- Name: mfa_challenges mfa_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_pkey PRIMARY KEY (id);


--
-- Name: mfa_factors mfa_factors_last_challenged_at_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_last_challenged_at_key UNIQUE (last_challenged_at);


--
-- Name: mfa_factors mfa_factors_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_mfa_factor_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_mfa_factor_id_key UNIQUE (mfa_factor_id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_pkey PRIMARY KEY (id);


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_user_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_user_id_key UNIQUE (user_id);


--
-- Name: mfa_recovery_codes mfa_recovery_codes_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_pkey PRIMARY KEY (id);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_code_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_code_key UNIQUE (authorization_code);


--
-- Name: oauth_authorizations oauth_authorizations_authorization_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_authorization_id_key UNIQUE (authorization_id);


--
-- Name: oauth_authorizations oauth_authorizations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_pkey PRIMARY KEY (id);


--
-- Name: oauth_client_states oauth_client_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_client_states
    ADD CONSTRAINT oauth_client_states_pkey PRIMARY KEY (id);


--
-- Name: oauth_clients oauth_clients_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_clients
    ADD CONSTRAINT oauth_clients_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_pkey PRIMARY KEY (id);


--
-- Name: oauth_consents oauth_consents_user_client_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_client_unique UNIQUE (user_id, client_id);


--
-- Name: one_time_tokens one_time_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_token_unique; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_token_unique UNIQUE (token);


--
-- Name: saml_providers saml_providers_entity_id_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_entity_id_key UNIQUE (entity_id);


--
-- Name: saml_providers saml_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_pkey PRIMARY KEY (id);


--
-- Name: saml_relay_states saml_relay_states_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: scim_tokens scim_tokens_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_tokens
    ADD CONSTRAINT scim_tokens_pkey PRIMARY KEY (id);


--
-- Name: scim_users scim_users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_pkey PRIMARY KEY (id);


--
-- Name: sessions sessions_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_pkey PRIMARY KEY (id);


--
-- Name: sso_domains sso_domains_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_pkey PRIMARY KEY (id);


--
-- Name: sso_providers sso_providers_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_providers
    ADD CONSTRAINT sso_providers_pkey PRIMARY KEY (id);


--
-- Name: users users_phone_key; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_phone_key UNIQUE (phone);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: webauthn_challenges webauthn_challenges_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_challenges
    ADD CONSTRAINT webauthn_challenges_pkey PRIMARY KEY (id);


--
-- Name: webauthn_credentials webauthn_credentials_pkey; Type: CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_pkey PRIMARY KEY (id);


--
-- Name: __drizzle_migrations __drizzle_migrations_pkey; Type: CONSTRAINT; Schema: drizzle; Owner: -
--

ALTER TABLE ONLY drizzle.__drizzle_migrations
    ADD CONSTRAINT __drizzle_migrations_pkey PRIMARY KEY (id);


--
-- Name: accounts accounts_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_code_key UNIQUE (code);


--
-- Name: accounts accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (id);


--
-- Name: assembly_consumption assembly_consumption_order_id_component_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_consumption
    ADD CONSTRAINT assembly_consumption_order_id_component_id_key UNIQUE (order_id, component_id);


--
-- Name: assembly_consumption assembly_consumption_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_consumption
    ADD CONSTRAINT assembly_consumption_pkey PRIMARY KEY (id);


--
-- Name: assembly_lines assembly_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_lines
    ADD CONSTRAINT assembly_lines_pkey PRIMARY KEY (id);


--
-- Name: assembly_lines assembly_lines_product_id_component_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_lines
    ADD CONSTRAINT assembly_lines_product_id_component_id_key UNIQUE (product_id, component_id);


--
-- Name: audit_log audit_log_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_log
    ADD CONSTRAINT audit_log_pkey PRIMARY KEY (id);


--
-- Name: bom_lines bom_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bom_lines
    ADD CONSTRAINT bom_lines_pkey PRIMARY KEY (id);


--
-- Name: bom_lines bom_lines_product_id_material_id_stage_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bom_lines
    ADD CONSTRAINT bom_lines_product_id_material_id_stage_key UNIQUE (product_id, material_id, stage);


--
-- Name: branches branches_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_code_key UNIQUE (code);


--
-- Name: branches branches_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.branches
    ADD CONSTRAINT branches_pkey PRIMARY KEY (id);


--
-- Name: code_counters code_counters_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.code_counters
    ADD CONSTRAINT code_counters_pkey PRIMARY KEY (prefix);


--
-- Name: customer_appointments customer_appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_appointments
    ADD CONSTRAINT customer_appointments_pkey PRIMARY KEY (id);


--
-- Name: customer_receipts customer_receipts_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_receipts
    ADD CONSTRAINT customer_receipts_code_key UNIQUE (code);


--
-- Name: customer_receipts customer_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_receipts
    ADD CONSTRAINT customer_receipts_pkey PRIMARY KEY (id);


--
-- Name: customers customers_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_code_key UNIQUE (code);


--
-- Name: customers customers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_pkey PRIMARY KEY (id);


--
-- Name: expense_types expense_types_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expense_types
    ADD CONSTRAINT expense_types_code_key UNIQUE (code);


--
-- Name: expense_types expense_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expense_types
    ADD CONSTRAINT expense_types_pkey PRIMARY KEY (id);


--
-- Name: expenses expenses_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_code_key UNIQUE (code);


--
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);


--
-- Name: material_categories material_categories_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.material_categories
    ADD CONSTRAINT material_categories_code_key UNIQUE (code);


--
-- Name: material_categories material_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.material_categories
    ADD CONSTRAINT material_categories_pkey PRIMARY KEY (id);


--
-- Name: materials materials_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_code_key UNIQUE (code);


--
-- Name: materials materials_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_pkey PRIMARY KEY (id);


--
-- Name: product_categories product_categories_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_categories
    ADD CONSTRAINT product_categories_code_key UNIQUE (code);


--
-- Name: product_categories product_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_categories
    ADD CONSTRAINT product_categories_pkey PRIMARY KEY (id);


--
-- Name: product_opening_stock product_opening_stock_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_opening_stock
    ADD CONSTRAINT product_opening_stock_pkey PRIMARY KEY (id);


--
-- Name: product_opening_stock product_opening_stock_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_opening_stock
    ADD CONSTRAINT product_opening_stock_unique UNIQUE NULLS NOT DISTINCT (product_id, branch_id);


--
-- Name: product_transfers product_transfers_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_transfers
    ADD CONSTRAINT product_transfers_code_key UNIQUE (code);


--
-- Name: product_transfers product_transfers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_transfers
    ADD CONSTRAINT product_transfers_pkey PRIMARY KEY (id);


--
-- Name: production_consumption production_consumption_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_consumption
    ADD CONSTRAINT production_consumption_code_key UNIQUE (code);


--
-- Name: production_consumption production_consumption_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_consumption
    ADD CONSTRAINT production_consumption_pkey PRIMARY KEY (id);


--
-- Name: production_orders production_orders_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_orders
    ADD CONSTRAINT production_orders_code_key UNIQUE (code);


--
-- Name: production_orders production_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_orders
    ADD CONSTRAINT production_orders_pkey PRIMARY KEY (id);


--
-- Name: products products_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_code_key UNIQUE (code);


--
-- Name: products products_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_pkey PRIMARY KEY (id);


--
-- Name: profiles profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_pkey PRIMARY KEY (id);


--
-- Name: purchase_invoice_lines purchase_invoice_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_invoice_lines
    ADD CONSTRAINT purchase_invoice_lines_pkey PRIMARY KEY (id);


--
-- Name: purchase_invoices purchase_invoices_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_invoices
    ADD CONSTRAINT purchase_invoices_code_key UNIQUE (code);


--
-- Name: purchase_invoices purchase_invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_invoices
    ADD CONSTRAINT purchase_invoices_pkey PRIMARY KEY (id);


--
-- Name: purchase_returns purchase_returns_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_returns
    ADD CONSTRAINT purchase_returns_code_key UNIQUE (code);


--
-- Name: purchase_returns purchase_returns_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_returns
    ADD CONSTRAINT purchase_returns_pkey PRIMARY KEY (id);


--
-- Name: sales_invoice_lines sales_invoice_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_invoice_lines
    ADD CONSTRAINT sales_invoice_lines_pkey PRIMARY KEY (id);


--
-- Name: sales_invoices sales_invoices_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_invoices
    ADD CONSTRAINT sales_invoices_code_key UNIQUE (code);


--
-- Name: sales_invoices sales_invoices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_invoices
    ADD CONSTRAINT sales_invoices_pkey PRIMARY KEY (id);


--
-- Name: sales_returns sales_returns_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_returns
    ADD CONSTRAINT sales_returns_code_key UNIQUE (code);


--
-- Name: sales_returns sales_returns_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_returns
    ADD CONSTRAINT sales_returns_pkey PRIMARY KEY (id);


--
-- Name: settings settings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.settings
    ADD CONSTRAINT settings_pkey PRIMARY KEY (id);


--
-- Name: supplier_payments supplier_payments_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_code_key UNIQUE (code);


--
-- Name: supplier_payments supplier_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_pkey PRIMARY KEY (id);


--
-- Name: suppliers suppliers_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_code_key UNIQUE (code);


--
-- Name: suppliers suppliers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_pkey PRIMARY KEY (id);


--
-- Name: transfers transfers_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transfers
    ADD CONSTRAINT transfers_code_key UNIQUE (code);


--
-- Name: transfers transfers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transfers
    ADD CONSTRAINT transfers_pkey PRIMARY KEY (id);


--
-- Name: units units_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.units
    ADD CONSTRAINT units_code_key UNIQUE (code);


--
-- Name: units units_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.units
    ADD CONSTRAINT units_pkey PRIMARY KEY (id);


--
-- Name: user_page_permissions user_page_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_page_permissions
    ADD CONSTRAINT user_page_permissions_pkey PRIMARY KEY (id);


--
-- Name: user_page_permissions user_page_permissions_user_id_page_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_page_permissions
    ADD CONSTRAINT user_page_permissions_user_id_page_key UNIQUE (user_id, page);


--
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (id);


--
-- Name: user_roles user_roles_user_id_role_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_role_key UNIQUE (user_id, role);


--
-- Name: worker_drawings worker_drawings_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_drawings
    ADD CONSTRAINT worker_drawings_code_key UNIQUE (code);


--
-- Name: worker_drawings worker_drawings_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_drawings
    ADD CONSTRAINT worker_drawings_pkey PRIMARY KEY (id);


--
-- Name: worker_payments worker_payments_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_payments
    ADD CONSTRAINT worker_payments_code_key UNIQUE (code);


--
-- Name: worker_payments worker_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_payments
    ADD CONSTRAINT worker_payments_pkey PRIMARY KEY (id);


--
-- Name: worker_week_lines worker_week_lines_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_week_lines
    ADD CONSTRAINT worker_week_lines_pkey PRIMARY KEY (id);


--
-- Name: worker_week_lines worker_week_lines_week_id_worker_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_week_lines
    ADD CONSTRAINT worker_week_lines_week_id_worker_id_key UNIQUE (week_id, worker_id);


--
-- Name: worker_weeks worker_weeks_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_weeks
    ADD CONSTRAINT worker_weeks_code_key UNIQUE (code);


--
-- Name: worker_weeks worker_weeks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_weeks
    ADD CONSTRAINT worker_weeks_pkey PRIMARY KEY (id);


--
-- Name: workers workers_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_code_key UNIQUE (code);


--
-- Name: workers workers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_pkey PRIMARY KEY (id);


--
-- Name: messages messages_payload_exclusive; Type: CHECK CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages
    ADD CONSTRAINT messages_payload_exclusive CHECK (((payload IS NULL) OR (binary_payload IS NULL))) NOT VALID;


--
-- Name: messages messages_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.messages
    ADD CONSTRAINT messages_pkey PRIMARY KEY (id, inserted_at);


--
-- Name: subscription pk_subscription; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.subscription
    ADD CONSTRAINT pk_subscription PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: realtime; Owner: -
--

ALTER TABLE ONLY realtime.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: bucket_lifecycle_states bucket_lifecycle_states_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.bucket_lifecycle_states
    ADD CONSTRAINT bucket_lifecycle_states_pkey PRIMARY KEY (bucket_id);


--
-- Name: buckets_analytics buckets_analytics_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_analytics
    ADD CONSTRAINT buckets_analytics_pkey PRIMARY KEY (id);


--
-- Name: buckets buckets_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets
    ADD CONSTRAINT buckets_pkey PRIMARY KEY (id);


--
-- Name: buckets_vectors buckets_vectors_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.buckets_vectors
    ADD CONSTRAINT buckets_vectors_pkey PRIMARY KEY (id);


--
-- Name: lifecycle_abandoned_artifacts lifecycle_abandoned_artifacts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.lifecycle_abandoned_artifacts
    ADD CONSTRAINT lifecycle_abandoned_artifacts_pkey PRIMARY KEY (bucket_id, key);


--
-- Name: migrations migrations_name_key; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_name_key UNIQUE (name);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: objects objects_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT objects_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_pkey PRIMARY KEY (id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_pkey PRIMARY KEY (id);


--
-- Name: vector_indexes vector_indexes_pkey; Type: CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_pkey PRIMARY KEY (id);


--
-- Name: audit_logs_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX audit_logs_instance_id_idx ON auth.audit_log_entries USING btree (instance_id);


--
-- Name: confirmation_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX confirmation_token_idx ON auth.users USING btree (confirmation_token) WHERE ((confirmation_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: custom_oauth_providers_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_created_at_idx ON auth.custom_oauth_providers USING btree (created_at);


--
-- Name: custom_oauth_providers_enabled_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_enabled_idx ON auth.custom_oauth_providers USING btree (enabled);


--
-- Name: custom_oauth_providers_identifier_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_identifier_idx ON auth.custom_oauth_providers USING btree (identifier);


--
-- Name: custom_oauth_providers_provider_type_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX custom_oauth_providers_provider_type_idx ON auth.custom_oauth_providers USING btree (provider_type);


--
-- Name: email_change_token_current_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_current_idx ON auth.users USING btree (email_change_token_current) WHERE ((email_change_token_current)::text !~ '^[0-9 ]*$'::text);


--
-- Name: email_change_token_new_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX email_change_token_new_idx ON auth.users USING btree (email_change_token_new) WHERE ((email_change_token_new)::text !~ '^[0-9 ]*$'::text);


--
-- Name: factor_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX factor_id_created_at_idx ON auth.mfa_factors USING btree (user_id, created_at);


--
-- Name: flow_state_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX flow_state_created_at_idx ON auth.flow_state USING btree (created_at DESC);


--
-- Name: identities_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_email_idx ON auth.identities USING btree (email text_pattern_ops);


--
-- Name: INDEX identities_email_idx; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.identities_email_idx IS 'Auth: Ensures indexed queries on the email column';


--
-- Name: identities_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX identities_user_id_idx ON auth.identities USING btree (user_id);


--
-- Name: idx_auth_code; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_auth_code ON auth.flow_state USING btree (auth_code);


--
-- Name: idx_oauth_client_states_created_at; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_oauth_client_states_created_at ON auth.oauth_client_states USING btree (created_at);


--
-- Name: idx_user_id_auth_method; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_user_id_auth_method ON auth.flow_state USING btree (user_id, authentication_method);


--
-- Name: idx_users_created_at_desc; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_created_at_desc ON auth.users USING btree (created_at DESC);


--
-- Name: idx_users_email; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_email ON auth.users USING btree (email);


--
-- Name: idx_users_last_sign_in_at_desc; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_last_sign_in_at_desc ON auth.users USING btree (last_sign_in_at DESC);


--
-- Name: idx_users_name; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX idx_users_name ON auth.users USING btree (((raw_user_meta_data ->> 'name'::text))) WHERE ((raw_user_meta_data ->> 'name'::text) IS NOT NULL);


--
-- Name: mfa_challenge_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_challenge_created_at_idx ON auth.mfa_challenges USING btree (created_at DESC);


--
-- Name: mfa_factors_user_friendly_name_unique; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX mfa_factors_user_friendly_name_unique ON auth.mfa_factors USING btree (friendly_name, user_id) WHERE (TRIM(BOTH FROM friendly_name) <> ''::text);


--
-- Name: mfa_factors_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_factors_user_id_idx ON auth.mfa_factors USING btree (user_id);


--
-- Name: mfa_recovery_codes_set_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX mfa_recovery_codes_set_id_idx ON auth.mfa_recovery_codes USING btree (mfa_recovery_code_set_id);


--
-- Name: oauth_auth_pending_exp_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_auth_pending_exp_idx ON auth.oauth_authorizations USING btree (expires_at) WHERE (status = 'pending'::auth.oauth_authorization_status);


--
-- Name: oauth_clients_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_clients_deleted_at_idx ON auth.oauth_clients USING btree (deleted_at);


--
-- Name: oauth_consents_active_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_client_idx ON auth.oauth_consents USING btree (client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_active_user_client_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_active_user_client_idx ON auth.oauth_consents USING btree (user_id, client_id) WHERE (revoked_at IS NULL);


--
-- Name: oauth_consents_user_order_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX oauth_consents_user_order_idx ON auth.oauth_consents USING btree (user_id, granted_at DESC);


--
-- Name: one_time_tokens_relates_to_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_relates_to_hash_idx ON auth.one_time_tokens USING hash (relates_to);


--
-- Name: one_time_tokens_token_hash_hash_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX one_time_tokens_token_hash_hash_idx ON auth.one_time_tokens USING hash (token_hash);


--
-- Name: one_time_tokens_user_id_token_type_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX one_time_tokens_user_id_token_type_key ON auth.one_time_tokens USING btree (user_id, token_type);


--
-- Name: reauthentication_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX reauthentication_token_idx ON auth.users USING btree (reauthentication_token) WHERE ((reauthentication_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: recovery_token_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX recovery_token_idx ON auth.users USING btree (recovery_token) WHERE ((recovery_token)::text !~ '^[0-9 ]*$'::text);


--
-- Name: refresh_tokens_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_idx ON auth.refresh_tokens USING btree (instance_id);


--
-- Name: refresh_tokens_instance_id_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_instance_id_user_id_idx ON auth.refresh_tokens USING btree (instance_id, user_id);


--
-- Name: refresh_tokens_parent_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_parent_idx ON auth.refresh_tokens USING btree (parent);


--
-- Name: refresh_tokens_session_id_revoked_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_session_id_revoked_idx ON auth.refresh_tokens USING btree (session_id, revoked);


--
-- Name: refresh_tokens_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX refresh_tokens_updated_at_idx ON auth.refresh_tokens USING btree (updated_at DESC);


--
-- Name: saml_providers_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_providers_sso_provider_id_idx ON auth.saml_providers USING btree (sso_provider_id);


--
-- Name: saml_relay_states_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_created_at_idx ON auth.saml_relay_states USING btree (created_at DESC);


--
-- Name: saml_relay_states_for_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_for_email_idx ON auth.saml_relay_states USING btree (for_email);


--
-- Name: saml_relay_states_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX saml_relay_states_sso_provider_id_idx ON auth.saml_relay_states USING btree (sso_provider_id);


--
-- Name: scim_tokens_expires_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_expires_at_idx ON auth.scim_tokens USING btree (expires_at);


--
-- Name: scim_tokens_revoked_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_revoked_at_idx ON auth.scim_tokens USING btree (revoked_at);


--
-- Name: scim_tokens_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_tokens_sso_provider_id_idx ON auth.scim_tokens USING btree (sso_provider_id);


--
-- Name: scim_tokens_token_hash_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_tokens_token_hash_key ON auth.scim_tokens USING btree (token_hash);


--
-- Name: scim_users_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_created_at_idx ON auth.scim_users USING btree (sso_provider_id, created_at, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_deleted_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_deleted_at_idx ON auth.scim_users USING btree (deleted_at);


--
-- Name: scim_users_external_id_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_users_external_id_key ON auth.scim_users USING btree (sso_provider_id, external_id) WHERE ((external_id IS NOT NULL) AND (deleted_at IS NULL));


--
-- Name: scim_users_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_id_idx ON auth.scim_users USING btree (sso_provider_id, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_sso_provider_id_idx ON auth.scim_users USING btree (sso_provider_id);


--
-- Name: scim_users_updated_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_updated_at_idx ON auth.scim_users USING btree (sso_provider_id, updated_at, id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_user_id_idx ON auth.scim_users USING btree (user_id);


--
-- Name: scim_users_user_name_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX scim_users_user_name_idx ON auth.scim_users USING btree (sso_provider_id, user_name COLLATE "C", id) WHERE (deleted_at IS NULL);


--
-- Name: scim_users_user_name_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX scim_users_user_name_key ON auth.scim_users USING btree (sso_provider_id, user_name) WHERE (deleted_at IS NULL);


--
-- Name: sessions_not_after_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_not_after_idx ON auth.sessions USING btree (not_after DESC);


--
-- Name: sessions_oauth_client_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_oauth_client_id_idx ON auth.sessions USING btree (oauth_client_id);


--
-- Name: sessions_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sessions_user_id_idx ON auth.sessions USING btree (user_id);


--
-- Name: sso_domains_domain_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_domains_domain_idx ON auth.sso_domains USING btree (lower(domain));


--
-- Name: sso_domains_sso_provider_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_domains_sso_provider_id_idx ON auth.sso_domains USING btree (sso_provider_id);


--
-- Name: sso_providers_resource_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX sso_providers_resource_id_idx ON auth.sso_providers USING btree (lower(resource_id));


--
-- Name: sso_providers_resource_id_pattern_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX sso_providers_resource_id_pattern_idx ON auth.sso_providers USING btree (resource_id text_pattern_ops);


--
-- Name: unique_phone_factor_per_user; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX unique_phone_factor_per_user ON auth.mfa_factors USING btree (user_id, phone);


--
-- Name: user_id_created_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX user_id_created_at_idx ON auth.sessions USING btree (user_id, created_at);


--
-- Name: users_email_partial_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX users_email_partial_key ON auth.users USING btree (email) WHERE (is_sso_user = false);


--
-- Name: INDEX users_email_partial_key; Type: COMMENT; Schema: auth; Owner: -
--

COMMENT ON INDEX auth.users_email_partial_key IS 'Auth: A partial unique index that applies only when is_sso_user is false';


--
-- Name: users_instance_id_email_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_email_idx ON auth.users USING btree (instance_id, lower((email)::text));


--
-- Name: users_instance_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_instance_id_idx ON auth.users USING btree (instance_id);


--
-- Name: users_is_anonymous_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX users_is_anonymous_idx ON auth.users USING btree (is_anonymous);


--
-- Name: webauthn_challenges_expires_at_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_challenges_expires_at_idx ON auth.webauthn_challenges USING btree (expires_at);


--
-- Name: webauthn_challenges_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_challenges_user_id_idx ON auth.webauthn_challenges USING btree (user_id);


--
-- Name: webauthn_credentials_credential_id_key; Type: INDEX; Schema: auth; Owner: -
--

CREATE UNIQUE INDEX webauthn_credentials_credential_id_key ON auth.webauthn_credentials USING btree (credential_id);


--
-- Name: webauthn_credentials_user_id_idx; Type: INDEX; Schema: auth; Owner: -
--

CREATE INDEX webauthn_credentials_user_id_idx ON auth.webauthn_credentials USING btree (user_id);


--
-- Name: assembly_consumption_component; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX assembly_consumption_component ON public.assembly_consumption USING btree (component_id, branch_id);


--
-- Name: audit_log_created_at_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_log_created_at_idx ON public.audit_log USING btree (created_at DESC);


--
-- Name: customer_appointments_due; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX customer_appointments_due ON public.customer_appointments USING btree (status, date);


--
-- Name: customer_receipts_customer_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX customer_receipts_customer_id_idx ON public.customer_receipts USING btree (customer_id);


--
-- Name: expenses_date_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX expenses_date_idx ON public.expenses USING btree (date);


--
-- Name: production_consumption_material_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX production_consumption_material_id_idx ON public.production_consumption USING btree (material_id);


--
-- Name: production_consumption_order_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX production_consumption_order_id_idx ON public.production_consumption USING btree (order_id);


--
-- Name: purchase_invoice_lines_invoice_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_invoice_lines_invoice_id_idx ON public.purchase_invoice_lines USING btree (invoice_id);


--
-- Name: purchase_invoice_lines_material_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_invoice_lines_material_id_idx ON public.purchase_invoice_lines USING btree (material_id);


--
-- Name: purchase_invoices_date_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_invoices_date_idx ON public.purchase_invoices USING btree (date);


--
-- Name: purchase_invoices_supplier_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX purchase_invoices_supplier_id_idx ON public.purchase_invoices USING btree (supplier_id);


--
-- Name: sales_invoice_lines_invoice_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sales_invoice_lines_invoice_id_idx ON public.sales_invoice_lines USING btree (invoice_id);


--
-- Name: sales_invoice_lines_product_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sales_invoice_lines_product_id_idx ON public.sales_invoice_lines USING btree (product_id);


--
-- Name: sales_invoices_customer_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sales_invoices_customer_id_idx ON public.sales_invoices USING btree (customer_id);


--
-- Name: sales_invoices_date_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX sales_invoices_date_idx ON public.sales_invoices USING btree (date);


--
-- Name: supplier_payments_supplier_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX supplier_payments_supplier_id_idx ON public.supplier_payments USING btree (supplier_id);


--
-- Name: worker_drawings_worker_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX worker_drawings_worker_id_idx ON public.worker_drawings USING btree (worker_id);


--
-- Name: worker_week_lines_worker_id_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX worker_week_lines_worker_id_idx ON public.worker_week_lines USING btree (worker_id);


--
-- Name: ix_realtime_subscription_entity; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX ix_realtime_subscription_entity ON realtime.subscription USING btree (entity);


--
-- Name: messages_replay_index; Type: INDEX; Schema: realtime; Owner: -
--

CREATE INDEX messages_replay_index ON ONLY realtime.messages USING btree (topic, inserted_at DESC, COALESCE(expires_at, 'infinity'::timestamp without time zone)) WHERE ((extension = 'broadcast'::text) AND (private = true));


--
-- Name: subscription_subscription_id_entity_filters_hash_key; Type: INDEX; Schema: realtime; Owner: -
--

CREATE UNIQUE INDEX subscription_subscription_id_entity_filters_hash_key ON realtime.subscription USING btree (subscription_id, entity, realtime.filters_hash(filters), action_filter, COALESCE(selected_columns, '{}'::text[]));


--
-- Name: bname; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX bname ON storage.buckets USING btree (name);


--
-- Name: bucket_lifecycle_states_due_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX bucket_lifecycle_states_due_idx ON storage.bucket_lifecycle_states USING btree (next_run_at, bucket_id) WHERE (next_run_at IS NOT NULL);


--
-- Name: buckets_analytics_unique_name_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX buckets_analytics_unique_name_idx ON storage.buckets_analytics USING btree (name) WHERE (deleted_at IS NULL);


--
-- Name: idx_multipart_uploads_list; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_multipart_uploads_list ON storage.s3_multipart_uploads USING btree (bucket_id, key, created_at);


--
-- Name: idx_objects_bucket_id_name; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name ON storage.objects USING btree (bucket_id, name COLLATE "C");


--
-- Name: idx_objects_bucket_id_name_lower; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_bucket_id_name_lower ON storage.objects USING btree (bucket_id, lower(name) COLLATE "C");


--
-- Name: idx_objects_current_version; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_objects_current_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (archived_at IS NULL);


--
-- Name: idx_objects_delete_markers; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX idx_objects_delete_markers ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE is_delete_marker;


--
-- Name: idx_objects_null_version; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX idx_objects_null_version ON storage.objects USING btree (bucket_id, name COLLATE "C") WHERE (NOT is_versioned);


--
-- Name: lifecycle_abandoned_artifacts_attempted_at_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX lifecycle_abandoned_artifacts_attempted_at_idx ON storage.lifecycle_abandoned_artifacts USING btree (attempted_at);


--
-- Name: name_prefix_search; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX name_prefix_search ON storage.objects USING btree (name text_pattern_ops);


--
-- Name: objects_archived_due_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE INDEX objects_archived_due_idx ON storage.objects USING btree (bucket_id, archived_at, name COLLATE "C") INCLUDE (id, version, is_delete_marker) WHERE (archived_at IS NOT NULL);


--
-- Name: objects_archived_order_uq; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_archived_order_uq ON storage.objects USING btree (bucket_id, name COLLATE "C", archived_at) WHERE (archived_at IS NOT NULL);


--
-- Name: objects_bucket_id_name_version_key; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX objects_bucket_id_name_version_key ON storage.objects USING btree (bucket_id, name COLLATE "C", version) NULLS NOT DISTINCT;


--
-- Name: vector_indexes_name_bucket_id_idx; Type: INDEX; Schema: storage; Owner: -
--

CREATE UNIQUE INDEX vector_indexes_name_bucket_id_idx ON storage.vector_indexes USING btree (name, bucket_id);


--
-- Name: users on_auth_user_created; Type: TRIGGER; Schema: auth; Owner: -
--

CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();


--
-- Name: accounts accounts_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER accounts_audit AFTER INSERT OR DELETE OR UPDATE ON public.accounts FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: accounts accounts_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER accounts_code BEFORE INSERT ON public.accounts FOR EACH ROW EXECUTE FUNCTION public.assign_code('ACC');


--
-- Name: accounts accounts_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER accounts_touch BEFORE UPDATE ON public.accounts FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: customer_appointments appointments_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER appointments_audit AFTER INSERT OR DELETE OR UPDATE ON public.customer_appointments FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: customer_appointments appointments_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER appointments_code BEFORE INSERT ON public.customer_appointments FOR EACH ROW EXECUTE FUNCTION public.assign_code('APT');


--
-- Name: customer_appointments appointments_customer; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER appointments_customer BEFORE INSERT OR UPDATE ON public.customer_appointments FOR EACH ROW EXECUTE FUNCTION public.validate_customer_appointment();


--
-- Name: customer_appointments appointments_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER appointments_touch BEFORE UPDATE ON public.customer_appointments FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: assembly_consumption assembly_consumption_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER assembly_consumption_audit AFTER INSERT OR DELETE OR UPDATE ON public.assembly_consumption FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: assembly_lines assembly_lines_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER assembly_lines_audit AFTER INSERT OR DELETE OR UPDATE ON public.assembly_lines FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: bom_lines bom_lines_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER bom_lines_audit AFTER INSERT OR DELETE OR UPDATE ON public.bom_lines FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: branches branches_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER branches_audit AFTER INSERT OR DELETE OR UPDATE ON public.branches FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: branches branches_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER branches_code BEFORE INSERT ON public.branches FOR EACH ROW EXECUTE FUNCTION public.assign_code('BR');


--
-- Name: branches branches_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER branches_touch BEFORE UPDATE ON public.branches FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: assembly_consumption check_assembly_stock; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER check_assembly_stock AFTER INSERT OR DELETE OR UPDATE ON public.assembly_consumption DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_assembly_stock();


--
-- Name: accounts chk_acc_accounts; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_accounts AFTER UPDATE ON public.accounts DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('id');


--
-- Name: worker_drawings chk_acc_drw; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_drw AFTER INSERT OR DELETE OR UPDATE ON public.worker_drawings DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('account_id');


--
-- Name: expenses chk_acc_exp; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_exp AFTER INSERT OR DELETE OR UPDATE ON public.expenses DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('account_id');


--
-- Name: purchase_returns chk_acc_pret; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_pret AFTER INSERT OR DELETE OR UPDATE ON public.purchase_returns DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('refund_account_id');


--
-- Name: purchase_invoices chk_acc_pur; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_pur AFTER INSERT OR DELETE OR UPDATE ON public.purchase_invoices DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('account_id');


--
-- Name: customer_receipts chk_acc_receipts; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_receipts AFTER INSERT OR DELETE OR UPDATE ON public.customer_receipts DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('account_id');


--
-- Name: sales_invoices chk_acc_sales; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_sales AFTER INSERT OR DELETE OR UPDATE ON public.sales_invoices DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('account_id');


--
-- Name: supplier_payments chk_acc_spay; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_spay AFTER INSERT OR DELETE OR UPDATE ON public.supplier_payments DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('account_id');


--
-- Name: sales_returns chk_acc_sret; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_sret AFTER INSERT OR DELETE OR UPDATE ON public.sales_returns DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('refund_account_id');


--
-- Name: transfers chk_acc_trf; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_trf AFTER INSERT OR DELETE OR UPDATE ON public.transfers DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('from_account_id', 'to_account_id');


--
-- Name: worker_weeks chk_acc_week; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_week AFTER INSERT OR DELETE OR UPDATE ON public.worker_weeks DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('account_id');


--
-- Name: worker_week_lines chk_acc_week_lines; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_week_lines AFTER INSERT OR DELETE OR UPDATE ON public.worker_week_lines DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_week_line_account();


--
-- Name: worker_payments chk_acc_wpay; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_acc_wpay AFTER INSERT OR DELETE OR UPDATE ON public.worker_payments DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_account_trigger('account_id');


--
-- Name: production_consumption chk_mat_cons; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_mat_cons AFTER INSERT OR DELETE OR UPDATE ON public.production_consumption DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_material_trigger();


--
-- Name: purchase_returns chk_mat_pret; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_mat_pret AFTER INSERT OR DELETE OR UPDATE ON public.purchase_returns DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_material_trigger();


--
-- Name: purchase_invoice_lines chk_mat_pur_lines; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_mat_pur_lines AFTER INSERT OR DELETE OR UPDATE ON public.purchase_invoice_lines DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_material_trigger();


--
-- Name: product_opening_stock chk_prod_opening; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_prod_opening AFTER DELETE OR UPDATE ON public.product_opening_stock DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_product_opening_trigger();


--
-- Name: production_orders chk_prod_orders; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_prod_orders AFTER DELETE OR UPDATE ON public.production_orders DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_branch_source_trigger();


--
-- Name: products chk_prod_products; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_prod_products AFTER UPDATE ON public.products DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_branch_source_trigger();


--
-- Name: sales_invoices chk_prod_sales_header; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_prod_sales_header AFTER UPDATE ON public.sales_invoices DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_invoice_products_trigger();


--
-- Name: sales_invoice_lines chk_prod_sales_lines; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_prod_sales_lines AFTER INSERT OR UPDATE ON public.sales_invoice_lines DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_product_line_trigger();


--
-- Name: sales_returns chk_prod_sret; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_prod_sret AFTER DELETE OR UPDATE ON public.sales_returns DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_branch_source_trigger();


--
-- Name: product_transfers chk_prod_transfers; Type: TRIGGER; Schema: public; Owner: -
--

CREATE CONSTRAINT TRIGGER chk_prod_transfers AFTER INSERT OR DELETE OR UPDATE ON public.product_transfers DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION public.check_product_transfer_trigger();


--
-- Name: customer_receipts customer_receipts_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER customer_receipts_audit AFTER INSERT OR DELETE OR UPDATE ON public.customer_receipts FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: customer_receipts customer_receipts_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER customer_receipts_code BEFORE INSERT ON public.customer_receipts FOR EACH ROW EXECUTE FUNCTION public.assign_code('RCPT');


--
-- Name: customer_receipts customer_receipts_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER customer_receipts_touch BEFORE UPDATE ON public.customer_receipts FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: customers customers_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER customers_audit AFTER INSERT OR DELETE OR UPDATE ON public.customers FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: customers customers_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER customers_code BEFORE INSERT ON public.customers FOR EACH ROW EXECUTE FUNCTION public.assign_code('CUS');


--
-- Name: customers customers_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER customers_touch BEFORE UPDATE ON public.customers FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: expense_types expense_types_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER expense_types_audit AFTER INSERT OR DELETE OR UPDATE ON public.expense_types FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: expense_types expense_types_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER expense_types_code BEFORE INSERT ON public.expense_types FOR EACH ROW EXECUTE FUNCTION public.assign_code('EXT');


--
-- Name: expense_types expense_types_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER expense_types_touch BEFORE UPDATE ON public.expense_types FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: expenses expenses_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER expenses_audit AFTER INSERT OR DELETE OR UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: expenses expenses_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER expenses_code BEFORE INSERT ON public.expenses FOR EACH ROW EXECUTE FUNCTION public.assign_code('EXP');


--
-- Name: expenses expenses_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER expenses_touch BEFORE UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: material_categories material_categories_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER material_categories_audit AFTER INSERT OR DELETE OR UPDATE ON public.material_categories FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: material_categories material_categories_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER material_categories_code BEFORE INSERT ON public.material_categories FOR EACH ROW EXECUTE FUNCTION public.assign_code('MCAT');


--
-- Name: material_categories material_categories_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER material_categories_touch BEFORE UPDATE ON public.material_categories FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: materials materials_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER materials_audit AFTER INSERT OR DELETE OR UPDATE ON public.materials FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: materials materials_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER materials_code BEFORE INSERT ON public.materials FOR EACH ROW EXECUTE FUNCTION public.assign_code('MAT');


--
-- Name: materials materials_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER materials_touch BEFORE UPDATE ON public.materials FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: product_categories product_categories_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_categories_audit AFTER INSERT OR DELETE OR UPDATE ON public.product_categories FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: product_categories product_categories_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_categories_code BEFORE INSERT ON public.product_categories FOR EACH ROW EXECUTE FUNCTION public.assign_code('PCAT');


--
-- Name: product_categories product_categories_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_categories_touch BEFORE UPDATE ON public.product_categories FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: product_opening_stock product_opening_stock_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_opening_stock_audit AFTER INSERT OR DELETE OR UPDATE ON public.product_opening_stock FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: product_opening_stock product_opening_stock_sync; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_opening_stock_sync AFTER INSERT OR DELETE OR UPDATE ON public.product_opening_stock FOR EACH ROW EXECUTE FUNCTION public.sync_product_opening();


--
-- Name: product_opening_stock product_opening_stock_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_opening_stock_touch BEFORE UPDATE ON public.product_opening_stock FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: product_transfers product_transfers_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_transfers_audit AFTER INSERT OR DELETE OR UPDATE ON public.product_transfers FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: product_transfers product_transfers_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_transfers_code BEFORE INSERT ON public.product_transfers FOR EACH ROW EXECUTE FUNCTION public.assign_code('PTR');


--
-- Name: product_transfers product_transfers_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER product_transfers_touch BEFORE UPDATE ON public.product_transfers FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: production_orders production_auto_consume; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER production_auto_consume AFTER INSERT OR UPDATE ON public.production_orders FOR EACH ROW EXECUTE FUNCTION public.production_auto_consume();


--
-- Name: production_consumption production_consumption_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER production_consumption_audit AFTER INSERT OR DELETE OR UPDATE ON public.production_consumption FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: production_consumption production_consumption_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER production_consumption_code BEFORE INSERT ON public.production_consumption FOR EACH ROW EXECUTE FUNCTION public.assign_code('CONS');


--
-- Name: production_orders production_order_status; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER production_order_status BEFORE INSERT OR UPDATE ON public.production_orders FOR EACH ROW EXECUTE FUNCTION public.production_order_status();


--
-- Name: production_orders production_orders_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER production_orders_audit AFTER INSERT OR DELETE OR UPDATE ON public.production_orders FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: production_orders production_orders_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER production_orders_code BEFORE INSERT ON public.production_orders FOR EACH ROW EXECUTE FUNCTION public.assign_code('PO');


--
-- Name: production_orders production_orders_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER production_orders_touch BEFORE UPDATE ON public.production_orders FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: products products_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER products_audit AFTER INSERT OR DELETE OR UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: products products_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER products_code BEFORE INSERT ON public.products FOR EACH ROW EXECUTE FUNCTION public.assign_code('PRD');


--
-- Name: products products_opening_total; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER products_opening_total BEFORE INSERT OR UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.product_opening_total();


--
-- Name: products products_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER products_touch BEFORE UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: profiles profiles_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER profiles_audit AFTER INSERT OR UPDATE ON public.profiles FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: purchase_invoice_lines purchase_invoice_lines_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER purchase_invoice_lines_audit AFTER INSERT OR DELETE OR UPDATE ON public.purchase_invoice_lines FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: purchase_invoices purchase_invoices_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER purchase_invoices_audit AFTER INSERT OR DELETE OR UPDATE ON public.purchase_invoices FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: purchase_invoices purchase_invoices_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER purchase_invoices_code BEFORE INSERT ON public.purchase_invoices FOR EACH ROW EXECUTE FUNCTION public.assign_code('PUR');


--
-- Name: purchase_invoices purchase_invoices_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER purchase_invoices_touch BEFORE UPDATE ON public.purchase_invoices FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: purchase_returns purchase_returns_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER purchase_returns_audit AFTER INSERT OR DELETE OR UPDATE ON public.purchase_returns FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: purchase_returns purchase_returns_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER purchase_returns_code BEFORE INSERT ON public.purchase_returns FOR EACH ROW EXECUTE FUNCTION public.assign_code('PRET');


--
-- Name: purchase_returns purchase_returns_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER purchase_returns_touch BEFORE UPDATE ON public.purchase_returns FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: sales_invoice_lines sales_invoice_lines_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sales_invoice_lines_audit AFTER INSERT OR DELETE OR UPDATE ON public.sales_invoice_lines FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: sales_invoices sales_invoices_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sales_invoices_audit AFTER INSERT OR DELETE OR UPDATE ON public.sales_invoices FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: sales_invoices sales_invoices_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sales_invoices_code BEFORE INSERT ON public.sales_invoices FOR EACH ROW EXECUTE FUNCTION public.assign_code('SALE');


--
-- Name: sales_invoices sales_invoices_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sales_invoices_touch BEFORE UPDATE ON public.sales_invoices FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: sales_returns sales_returns_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sales_returns_audit AFTER INSERT OR DELETE OR UPDATE ON public.sales_returns FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: sales_returns sales_returns_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sales_returns_code BEFORE INSERT ON public.sales_returns FOR EACH ROW EXECUTE FUNCTION public.assign_code('SRET');


--
-- Name: sales_returns sales_returns_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER sales_returns_touch BEFORE UPDATE ON public.sales_returns FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: settings settings_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER settings_audit AFTER INSERT OR DELETE OR UPDATE ON public.settings FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: settings settings_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER settings_touch BEFORE UPDATE ON public.settings FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: supplier_payments supplier_payments_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supplier_payments_audit AFTER INSERT OR DELETE OR UPDATE ON public.supplier_payments FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: supplier_payments supplier_payments_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supplier_payments_code BEFORE INSERT ON public.supplier_payments FOR EACH ROW EXECUTE FUNCTION public.assign_code('SPAY');


--
-- Name: supplier_payments supplier_payments_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER supplier_payments_touch BEFORE UPDATE ON public.supplier_payments FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: suppliers suppliers_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER suppliers_audit AFTER INSERT OR DELETE OR UPDATE ON public.suppliers FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: suppliers suppliers_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER suppliers_code BEFORE INSERT ON public.suppliers FOR EACH ROW EXECUTE FUNCTION public.assign_code('SUP');


--
-- Name: suppliers suppliers_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER suppliers_touch BEFORE UPDATE ON public.suppliers FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: transfers transfers_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER transfers_audit AFTER INSERT OR DELETE OR UPDATE ON public.transfers FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: transfers transfers_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER transfers_code BEFORE INSERT ON public.transfers FOR EACH ROW EXECUTE FUNCTION public.assign_code('TRF');


--
-- Name: transfers transfers_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER transfers_touch BEFORE UPDATE ON public.transfers FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: units units_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER units_audit AFTER INSERT OR DELETE OR UPDATE ON public.units FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: units units_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER units_code BEFORE INSERT ON public.units FOR EACH ROW EXECUTE FUNCTION public.assign_code('UNT');


--
-- Name: units units_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER units_touch BEFORE UPDATE ON public.units FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: user_roles user_roles_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER user_roles_audit AFTER INSERT OR DELETE OR UPDATE ON public.user_roles FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: user_roles user_roles_protect_last_admin; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER user_roles_protect_last_admin BEFORE DELETE ON public.user_roles FOR EACH ROW EXECUTE FUNCTION public.protect_last_admin();


--
-- Name: assembly_lines validate_assembly_line; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_assembly_line BEFORE INSERT OR UPDATE ON public.assembly_lines FOR EACH ROW EXECUTE FUNCTION public.validate_assembly_line();


--
-- Name: production_consumption validate_consumption; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_consumption BEFORE INSERT OR UPDATE ON public.production_consumption FOR EACH ROW EXECUTE FUNCTION public.validate_consumption();


--
-- Name: sales_invoice_lines validate_finished_sale; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_finished_sale BEFORE INSERT OR UPDATE ON public.sales_invoice_lines FOR EACH ROW EXECUTE FUNCTION public.validate_finished_sale();


--
-- Name: products validate_product_kind_usage; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_product_kind_usage BEFORE UPDATE ON public.products FOR EACH ROW EXECUTE FUNCTION public.validate_product_kind_usage();


--
-- Name: production_orders validate_production_path; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_production_path BEFORE INSERT OR UPDATE ON public.production_orders FOR EACH ROW EXECUTE FUNCTION public.validate_production_path();


--
-- Name: purchase_returns validate_purchase_return; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_purchase_return BEFORE INSERT OR UPDATE ON public.purchase_returns FOR EACH ROW EXECUTE FUNCTION public.validate_purchase_return();


--
-- Name: customer_receipts validate_receipt_invoice; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_receipt_invoice BEFORE INSERT OR UPDATE ON public.customer_receipts FOR EACH ROW EXECUTE FUNCTION public.validate_receipt_invoice();


--
-- Name: sales_returns validate_sales_return; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_sales_return BEFORE INSERT OR UPDATE ON public.sales_returns FOR EACH ROW EXECUTE FUNCTION public.validate_sales_return();


--
-- Name: settings validate_settings_logo; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_settings_logo BEFORE INSERT OR UPDATE ON public.settings FOR EACH ROW EXECUTE FUNCTION public.validate_settings_logo();


--
-- Name: supplier_payments validate_supplier_payment_invoice; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER validate_supplier_payment_invoice BEFORE INSERT OR UPDATE ON public.supplier_payments FOR EACH ROW EXECUTE FUNCTION public.validate_supplier_payment_invoice();


--
-- Name: worker_drawings worker_drawings_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_drawings_audit AFTER INSERT OR DELETE OR UPDATE ON public.worker_drawings FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: worker_drawings worker_drawings_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_drawings_code BEFORE INSERT ON public.worker_drawings FOR EACH ROW EXECUTE FUNCTION public.assign_code('DRW');


--
-- Name: worker_drawings worker_drawings_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_drawings_touch BEFORE UPDATE ON public.worker_drawings FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: worker_payments worker_payments_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_payments_audit AFTER INSERT OR DELETE OR UPDATE ON public.worker_payments FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: worker_payments worker_payments_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_payments_code BEFORE INSERT ON public.worker_payments FOR EACH ROW EXECUTE FUNCTION public.assign_code('WPAY');


--
-- Name: worker_payments worker_payments_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_payments_touch BEFORE UPDATE ON public.worker_payments FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: worker_week_lines worker_week_lines_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_week_lines_audit AFTER INSERT OR DELETE OR UPDATE ON public.worker_week_lines FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: worker_weeks worker_weeks_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_weeks_audit AFTER INSERT OR DELETE OR UPDATE ON public.worker_weeks FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: worker_weeks worker_weeks_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_weeks_code BEFORE INSERT ON public.worker_weeks FOR EACH ROW EXECUTE FUNCTION public.assign_code('WEEK');


--
-- Name: worker_weeks worker_weeks_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER worker_weeks_touch BEFORE UPDATE ON public.worker_weeks FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: workers workers_audit; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER workers_audit AFTER INSERT OR DELETE OR UPDATE ON public.workers FOR EACH ROW EXECUTE FUNCTION public.audit_row();


--
-- Name: workers workers_code; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER workers_code BEFORE INSERT ON public.workers FOR EACH ROW EXECUTE FUNCTION public.assign_code('WRK');


--
-- Name: workers workers_touch; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER workers_touch BEFORE UPDATE ON public.workers FOR EACH ROW EXECUTE FUNCTION public.touch_updated_at();


--
-- Name: subscription tr_check_filters; Type: TRIGGER; Schema: realtime; Owner: -
--

CREATE TRIGGER tr_check_filters BEFORE INSERT OR UPDATE ON realtime.subscription FOR EACH ROW EXECUTE FUNCTION realtime.subscription_check_filters();


--
-- Name: buckets enforce_bucket_name_length_trigger; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_bucket_name_length_trigger BEFORE INSERT OR UPDATE OF name ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_name_length();


--
-- Name: buckets enforce_versioning_status_transition; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER enforce_versioning_status_transition BEFORE UPDATE OF versioning_status ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_versioning_status_transition();


--
-- Name: buckets protect_active_lifecycle_states; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_active_lifecycle_states BEFORE DELETE ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_active_lifecycle_states();


--
-- Name: buckets protect_bucket_control_insert; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_insert BEFORE INSERT ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns('service_role');


--
-- Name: buckets protect_bucket_control_update; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_update BEFORE UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.protect_bucket_control_columns();


--
-- Name: buckets protect_bucket_control_update_role; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_bucket_control_update_role AFTER UPDATE OF lifecycle_configuration, lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.enforce_bucket_lifecycle_service_role('service_role');


--
-- Name: buckets protect_buckets_delete; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_buckets_delete BEFORE DELETE ON storage.buckets FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();


--
-- Name: objects protect_objects_delete; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER protect_objects_delete BEFORE DELETE ON storage.objects FOR EACH STATEMENT EXECUTE FUNCTION storage.protect_delete();


--
-- Name: objects update_objects_updated_at; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER update_objects_updated_at BEFORE UPDATE ON storage.objects FOR EACH ROW EXECUTE FUNCTION storage.update_updated_at_column();


--
-- Name: buckets wake_lifecycle_on_policy_write; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER wake_lifecycle_on_policy_write AFTER INSERT OR UPDATE OF lifecycle_configuration_generation ON storage.buckets FOR EACH ROW EXECUTE FUNCTION storage.wake_lifecycle_state();


--
-- Name: buckets wake_lifecycle_on_versioning_enable; Type: TRIGGER; Schema: storage; Owner: -
--

CREATE TRIGGER wake_lifecycle_on_versioning_enable AFTER UPDATE OF versioning_status ON storage.buckets FOR EACH ROW WHEN ((new.lifecycle_configuration IS NOT NULL)) EXECUTE FUNCTION storage.wake_lifecycle_state();


--
-- Name: identities identities_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.identities
    ADD CONSTRAINT identities_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_amr_claims mfa_amr_claims_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_amr_claims
    ADD CONSTRAINT mfa_amr_claims_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: mfa_challenges mfa_challenges_auth_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_challenges
    ADD CONSTRAINT mfa_challenges_auth_factor_id_fkey FOREIGN KEY (factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_factors mfa_factors_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_factors
    ADD CONSTRAINT mfa_factors_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_mfa_factor_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_mfa_factor_id_fkey FOREIGN KEY (mfa_factor_id) REFERENCES auth.mfa_factors(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_code_sets mfa_recovery_code_sets_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_code_sets
    ADD CONSTRAINT mfa_recovery_code_sets_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: mfa_recovery_codes mfa_recovery_codes_mfa_recovery_code_set_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.mfa_recovery_codes
    ADD CONSTRAINT mfa_recovery_codes_mfa_recovery_code_set_id_fkey FOREIGN KEY (mfa_recovery_code_set_id) REFERENCES auth.mfa_recovery_code_sets(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_authorizations oauth_authorizations_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_authorizations
    ADD CONSTRAINT oauth_authorizations_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_client_id_fkey FOREIGN KEY (client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: oauth_consents oauth_consents_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.oauth_consents
    ADD CONSTRAINT oauth_consents_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: one_time_tokens one_time_tokens_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.one_time_tokens
    ADD CONSTRAINT one_time_tokens_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_session_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.refresh_tokens
    ADD CONSTRAINT refresh_tokens_session_id_fkey FOREIGN KEY (session_id) REFERENCES auth.sessions(id) ON DELETE CASCADE;


--
-- Name: saml_providers saml_providers_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_providers
    ADD CONSTRAINT saml_providers_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_flow_state_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_flow_state_id_fkey FOREIGN KEY (flow_state_id) REFERENCES auth.flow_state(id) ON DELETE CASCADE;


--
-- Name: saml_relay_states saml_relay_states_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.saml_relay_states
    ADD CONSTRAINT saml_relay_states_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_tokens scim_tokens_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_tokens
    ADD CONSTRAINT scim_tokens_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_users scim_users_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: scim_users scim_users_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.scim_users
    ADD CONSTRAINT scim_users_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE SET NULL;


--
-- Name: sessions sessions_oauth_client_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_oauth_client_id_fkey FOREIGN KEY (oauth_client_id) REFERENCES auth.oauth_clients(id) ON DELETE CASCADE;


--
-- Name: sessions sessions_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sessions
    ADD CONSTRAINT sessions_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: sso_domains sso_domains_sso_provider_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.sso_domains
    ADD CONSTRAINT sso_domains_sso_provider_id_fkey FOREIGN KEY (sso_provider_id) REFERENCES auth.sso_providers(id) ON DELETE CASCADE;


--
-- Name: webauthn_challenges webauthn_challenges_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_challenges
    ADD CONSTRAINT webauthn_challenges_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: webauthn_credentials webauthn_credentials_user_id_fkey; Type: FK CONSTRAINT; Schema: auth; Owner: -
--

ALTER TABLE ONLY auth.webauthn_credentials
    ADD CONSTRAINT webauthn_credentials_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: accounts accounts_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: assembly_consumption assembly_consumption_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_consumption
    ADD CONSTRAINT assembly_consumption_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: assembly_consumption assembly_consumption_component_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_consumption
    ADD CONSTRAINT assembly_consumption_component_id_fkey FOREIGN KEY (component_id) REFERENCES public.products(id);


--
-- Name: assembly_consumption assembly_consumption_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_consumption
    ADD CONSTRAINT assembly_consumption_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.production_orders(id) ON DELETE CASCADE;


--
-- Name: assembly_lines assembly_lines_component_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_lines
    ADD CONSTRAINT assembly_lines_component_id_fkey FOREIGN KEY (component_id) REFERENCES public.products(id);


--
-- Name: assembly_lines assembly_lines_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assembly_lines
    ADD CONSTRAINT assembly_lines_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: bom_lines bom_lines_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bom_lines
    ADD CONSTRAINT bom_lines_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.materials(id);


--
-- Name: bom_lines bom_lines_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bom_lines
    ADD CONSTRAINT bom_lines_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: customer_appointments customer_appointments_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_appointments
    ADD CONSTRAINT customer_appointments_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: customer_appointments customer_appointments_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_appointments
    ADD CONSTRAINT customer_appointments_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.sales_invoices(id);


--
-- Name: customer_receipts customer_receipts_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_receipts
    ADD CONSTRAINT customer_receipts_account_id_fkey FOREIGN KEY (account_id) REFERENCES public.accounts(id);


--
-- Name: customer_receipts customer_receipts_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_receipts
    ADD CONSTRAINT customer_receipts_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: customer_receipts customer_receipts_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customer_receipts
    ADD CONSTRAINT customer_receipts_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.sales_invoices(id) ON DELETE SET NULL;


--
-- Name: customers customers_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.customers
    ADD CONSTRAINT customers_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: expenses expenses_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_account_id_fkey FOREIGN KEY (account_id) REFERENCES public.accounts(id);


--
-- Name: expenses expenses_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: expenses expenses_expense_type_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_expense_type_id_fkey FOREIGN KEY (expense_type_id) REFERENCES public.expense_types(id);


--
-- Name: materials materials_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.material_categories(id);


--
-- Name: materials materials_purchase_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_purchase_unit_id_fkey FOREIGN KEY (purchase_unit_id) REFERENCES public.units(id);


--
-- Name: materials materials_usage_unit_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.materials
    ADD CONSTRAINT materials_usage_unit_id_fkey FOREIGN KEY (usage_unit_id) REFERENCES public.units(id);


--
-- Name: product_opening_stock product_opening_stock_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_opening_stock
    ADD CONSTRAINT product_opening_stock_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: product_opening_stock product_opening_stock_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_opening_stock
    ADD CONSTRAINT product_opening_stock_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id) ON DELETE CASCADE;


--
-- Name: product_transfers product_transfers_from_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_transfers
    ADD CONSTRAINT product_transfers_from_branch_id_fkey FOREIGN KEY (from_branch_id) REFERENCES public.branches(id);


--
-- Name: product_transfers product_transfers_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_transfers
    ADD CONSTRAINT product_transfers_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: product_transfers product_transfers_to_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product_transfers
    ADD CONSTRAINT product_transfers_to_branch_id_fkey FOREIGN KEY (to_branch_id) REFERENCES public.branches(id);


--
-- Name: production_consumption production_consumption_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_consumption
    ADD CONSTRAINT production_consumption_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.materials(id);


--
-- Name: production_consumption production_consumption_order_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_consumption
    ADD CONSTRAINT production_consumption_order_id_fkey FOREIGN KEY (order_id) REFERENCES public.production_orders(id) ON DELETE CASCADE;


--
-- Name: production_orders production_orders_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_orders
    ADD CONSTRAINT production_orders_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: production_orders production_orders_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_orders
    ADD CONSTRAINT production_orders_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: production_orders production_orders_source_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.production_orders
    ADD CONSTRAINT production_orders_source_branch_id_fkey FOREIGN KEY (source_branch_id) REFERENCES public.branches(id);


--
-- Name: products products_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: products products_category_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.products
    ADD CONSTRAINT products_category_id_fkey FOREIGN KEY (category_id) REFERENCES public.product_categories(id);


--
-- Name: profiles profiles_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.profiles
    ADD CONSTRAINT profiles_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: purchase_invoice_lines purchase_invoice_lines_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_invoice_lines
    ADD CONSTRAINT purchase_invoice_lines_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.purchase_invoices(id) ON DELETE CASCADE;


--
-- Name: purchase_invoice_lines purchase_invoice_lines_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_invoice_lines
    ADD CONSTRAINT purchase_invoice_lines_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.materials(id);


--
-- Name: purchase_invoices purchase_invoices_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_invoices
    ADD CONSTRAINT purchase_invoices_account_id_fkey FOREIGN KEY (account_id) REFERENCES public.accounts(id);


--
-- Name: purchase_invoices purchase_invoices_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_invoices
    ADD CONSTRAINT purchase_invoices_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: purchase_invoices purchase_invoices_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_invoices
    ADD CONSTRAINT purchase_invoices_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: purchase_returns purchase_returns_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_returns
    ADD CONSTRAINT purchase_returns_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.purchase_invoices(id);


--
-- Name: purchase_returns purchase_returns_material_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_returns
    ADD CONSTRAINT purchase_returns_material_id_fkey FOREIGN KEY (material_id) REFERENCES public.materials(id);


--
-- Name: purchase_returns purchase_returns_refund_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_returns
    ADD CONSTRAINT purchase_returns_refund_account_id_fkey FOREIGN KEY (refund_account_id) REFERENCES public.accounts(id);


--
-- Name: purchase_returns purchase_returns_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.purchase_returns
    ADD CONSTRAINT purchase_returns_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: sales_invoice_lines sales_invoice_lines_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_invoice_lines
    ADD CONSTRAINT sales_invoice_lines_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.sales_invoices(id) ON DELETE CASCADE;


--
-- Name: sales_invoice_lines sales_invoice_lines_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_invoice_lines
    ADD CONSTRAINT sales_invoice_lines_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: sales_invoices sales_invoices_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_invoices
    ADD CONSTRAINT sales_invoices_account_id_fkey FOREIGN KEY (account_id) REFERENCES public.accounts(id);


--
-- Name: sales_invoices sales_invoices_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_invoices
    ADD CONSTRAINT sales_invoices_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: sales_invoices sales_invoices_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_invoices
    ADD CONSTRAINT sales_invoices_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: sales_returns sales_returns_customer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_returns
    ADD CONSTRAINT sales_returns_customer_id_fkey FOREIGN KEY (customer_id) REFERENCES public.customers(id);


--
-- Name: sales_returns sales_returns_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_returns
    ADD CONSTRAINT sales_returns_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.sales_invoices(id);


--
-- Name: sales_returns sales_returns_product_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_returns
    ADD CONSTRAINT sales_returns_product_id_fkey FOREIGN KEY (product_id) REFERENCES public.products(id);


--
-- Name: sales_returns sales_returns_refund_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sales_returns
    ADD CONSTRAINT sales_returns_refund_account_id_fkey FOREIGN KEY (refund_account_id) REFERENCES public.accounts(id);


--
-- Name: supplier_payments supplier_payments_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_account_id_fkey FOREIGN KEY (account_id) REFERENCES public.accounts(id);


--
-- Name: supplier_payments supplier_payments_invoice_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_invoice_id_fkey FOREIGN KEY (invoice_id) REFERENCES public.purchase_invoices(id) ON DELETE SET NULL;


--
-- Name: supplier_payments supplier_payments_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.suppliers(id);


--
-- Name: suppliers suppliers_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.suppliers
    ADD CONSTRAINT suppliers_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: transfers transfers_from_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transfers
    ADD CONSTRAINT transfers_from_account_id_fkey FOREIGN KEY (from_account_id) REFERENCES public.accounts(id);


--
-- Name: transfers transfers_to_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transfers
    ADD CONSTRAINT transfers_to_account_id_fkey FOREIGN KEY (to_account_id) REFERENCES public.accounts(id);


--
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;


--
-- Name: worker_drawings worker_drawings_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_drawings
    ADD CONSTRAINT worker_drawings_account_id_fkey FOREIGN KEY (account_id) REFERENCES public.accounts(id);


--
-- Name: worker_drawings worker_drawings_worker_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_drawings
    ADD CONSTRAINT worker_drawings_worker_id_fkey FOREIGN KEY (worker_id) REFERENCES public.workers(id);


--
-- Name: worker_payments worker_payments_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_payments
    ADD CONSTRAINT worker_payments_account_id_fkey FOREIGN KEY (account_id) REFERENCES public.accounts(id);


--
-- Name: worker_payments worker_payments_worker_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_payments
    ADD CONSTRAINT worker_payments_worker_id_fkey FOREIGN KEY (worker_id) REFERENCES public.workers(id);


--
-- Name: worker_week_lines worker_week_lines_week_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_week_lines
    ADD CONSTRAINT worker_week_lines_week_id_fkey FOREIGN KEY (week_id) REFERENCES public.worker_weeks(id) ON DELETE CASCADE;


--
-- Name: worker_week_lines worker_week_lines_worker_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_week_lines
    ADD CONSTRAINT worker_week_lines_worker_id_fkey FOREIGN KEY (worker_id) REFERENCES public.workers(id);


--
-- Name: worker_weeks worker_weeks_account_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.worker_weeks
    ADD CONSTRAINT worker_weeks_account_id_fkey FOREIGN KEY (account_id) REFERENCES public.accounts(id);


--
-- Name: workers workers_branch_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.workers
    ADD CONSTRAINT workers_branch_id_fkey FOREIGN KEY (branch_id) REFERENCES public.branches(id);


--
-- Name: bucket_lifecycle_states bucket_lifecycle_states_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.bucket_lifecycle_states
    ADD CONSTRAINT bucket_lifecycle_states_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id) ON DELETE CASCADE;


--
-- Name: objects objects_bucketId_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.objects
    ADD CONSTRAINT "objects_bucketId_fkey" FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads s3_multipart_uploads_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads
    ADD CONSTRAINT s3_multipart_uploads_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets(id);


--
-- Name: s3_multipart_uploads_parts s3_multipart_uploads_parts_upload_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.s3_multipart_uploads_parts
    ADD CONSTRAINT s3_multipart_uploads_parts_upload_id_fkey FOREIGN KEY (upload_id) REFERENCES storage.s3_multipart_uploads(id) ON DELETE CASCADE;


--
-- Name: vector_indexes vector_indexes_bucket_id_fkey; Type: FK CONSTRAINT; Schema: storage; Owner: -
--

ALTER TABLE ONLY storage.vector_indexes
    ADD CONSTRAINT vector_indexes_bucket_id_fkey FOREIGN KEY (bucket_id) REFERENCES storage.buckets_vectors(id);


--
-- Name: audit_log_entries; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.audit_log_entries ENABLE ROW LEVEL SECURITY;

--
-- Name: flow_state; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.flow_state ENABLE ROW LEVEL SECURITY;

--
-- Name: identities; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.identities ENABLE ROW LEVEL SECURITY;

--
-- Name: instances; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.instances ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_amr_claims; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_amr_claims ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_challenges; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_challenges ENABLE ROW LEVEL SECURITY;

--
-- Name: mfa_factors; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.mfa_factors ENABLE ROW LEVEL SECURITY;

--
-- Name: one_time_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.one_time_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: refresh_tokens; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.refresh_tokens ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: saml_relay_states; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.saml_relay_states ENABLE ROW LEVEL SECURITY;

--
-- Name: schema_migrations; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.schema_migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: sessions; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sessions ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_domains; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_domains ENABLE ROW LEVEL SECURITY;

--
-- Name: sso_providers; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.sso_providers ENABLE ROW LEVEL SECURITY;

--
-- Name: users; Type: ROW SECURITY; Schema: auth; Owner: -
--

ALTER TABLE auth.users ENABLE ROW LEVEL SECURITY;

--
-- Name: accounts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.accounts ENABLE ROW LEVEL SECURITY;

--
-- Name: user_page_permissions admin delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "admin delete" ON public.user_page_permissions FOR DELETE TO authenticated USING (public.has_role(auth.uid(), 'admin'::public.app_role));


--
-- Name: user_page_permissions admin insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "admin insert" ON public.user_page_permissions FOR INSERT TO authenticated WITH CHECK (public.has_role(auth.uid(), 'admin'::public.app_role));


--
-- Name: user_page_permissions admin update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "admin update" ON public.user_page_permissions FOR UPDATE TO authenticated USING (public.has_role(auth.uid(), 'admin'::public.app_role)) WITH CHECK (public.has_role(auth.uid(), 'admin'::public.app_role));


--
-- Name: customer_appointments appointments_delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY appointments_delete ON public.customer_appointments FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: customer_appointments appointments_insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY appointments_insert ON public.customer_appointments FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'::text));


--
-- Name: customer_appointments appointments_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY appointments_read ON public.customer_appointments FOR SELECT TO authenticated USING (public.can_read('sales'::text));


--
-- Name: customer_appointments appointments_update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY appointments_update ON public.customer_appointments FOR UPDATE TO authenticated USING (public.can_write('sales'::text)) WITH CHECK (public.can_write('sales'::text));


--
-- Name: assembly_consumption; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.assembly_consumption ENABLE ROW LEVEL SECURITY;

--
-- Name: assembly_consumption assembly_consumption_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY assembly_consumption_read ON public.assembly_consumption FOR SELECT TO authenticated USING (public.can_read('production'::text));


--
-- Name: assembly_lines; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.assembly_lines ENABLE ROW LEVEL SECURITY;

--
-- Name: assembly_lines assembly_read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY assembly_read ON public.assembly_lines FOR SELECT TO authenticated USING (public.can_read('production'::text));


--
-- Name: assembly_lines assembly_write; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY assembly_write ON public.assembly_lines TO authenticated USING (public.can_write('production'::text)) WITH CHECK (public.can_write('production'::text));


--
-- Name: audit_log audit read managers; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "audit read managers" ON public.audit_log FOR SELECT TO authenticated USING (public.can_delete());


--
-- Name: audit_log; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.audit_log ENABLE ROW LEVEL SECURITY;

--
-- Name: bom_lines; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.bom_lines ENABLE ROW LEVEL SECURITY;

--
-- Name: branches; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.branches ENABLE ROW LEVEL SECURITY;

--
-- Name: code_counters; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.code_counters ENABLE ROW LEVEL SECURITY;

--
-- Name: customer_appointments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.customer_appointments ENABLE ROW LEVEL SECURITY;

--
-- Name: customer_receipts; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.customer_receipts ENABLE ROW LEVEL SECURITY;

--
-- Name: customers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;

--
-- Name: expense_types; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.expense_types ENABLE ROW LEVEL SECURITY;

--
-- Name: expenses; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.expenses ENABLE ROW LEVEL SECURITY;

--
-- Name: accounts managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.accounts FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: branches managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.branches FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: customer_receipts managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.customer_receipts FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: customers managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.customers FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: expense_types managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.expense_types FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: expenses managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.expenses FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: material_categories managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.material_categories FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: materials managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.materials FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: product_categories managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.product_categories FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: product_transfers managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.product_transfers FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: production_orders managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.production_orders FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: products managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.products FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: purchase_invoices managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.purchase_invoices FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: purchase_returns managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.purchase_returns FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: sales_invoices managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.sales_invoices FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: sales_returns managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.sales_returns FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: settings managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.settings FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: supplier_payments managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.supplier_payments FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: suppliers managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.suppliers FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: transfers managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.transfers FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: units managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.units FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: worker_drawings managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.worker_drawings FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: worker_payments managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.worker_payments FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: worker_weeks managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.worker_weeks FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: workers managers delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "managers delete" ON public.workers FOR DELETE TO authenticated USING (public.can_delete());


--
-- Name: material_categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.material_categories ENABLE ROW LEVEL SECURITY;

--
-- Name: materials; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.materials ENABLE ROW LEVEL SECURITY;

--
-- Name: bom_lines module delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module delete" ON public.bom_lines FOR DELETE TO authenticated USING (public.can_write('production'::text));


--
-- Name: product_opening_stock module delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module delete" ON public.product_opening_stock FOR DELETE TO authenticated USING (public.can_write('production'::text));


--
-- Name: production_consumption module delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module delete" ON public.production_consumption FOR DELETE TO authenticated USING (public.can_write('production'::text));


--
-- Name: purchase_invoice_lines module delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module delete" ON public.purchase_invoice_lines FOR DELETE TO authenticated USING (public.can_write('purchases'::text));


--
-- Name: sales_invoice_lines module delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module delete" ON public.sales_invoice_lines FOR DELETE TO authenticated USING (public.can_write('sales'::text));


--
-- Name: worker_week_lines module delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module delete" ON public.worker_week_lines FOR DELETE TO authenticated USING (public.can_write('workers'::text));


--
-- Name: accounts module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.accounts FOR INSERT TO authenticated WITH CHECK (public.can_write('finance'::text));


--
-- Name: bom_lines module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.bom_lines FOR INSERT TO authenticated WITH CHECK (public.can_write('production'::text));


--
-- Name: branches module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.branches FOR INSERT TO authenticated WITH CHECK (public.can_write('admin'::text));


--
-- Name: customer_receipts module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.customer_receipts FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'::text));


--
-- Name: customers module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.customers FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'::text));


--
-- Name: expense_types module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.expense_types FOR INSERT TO authenticated WITH CHECK (public.can_write('finance'::text));


--
-- Name: expenses module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.expenses FOR INSERT TO authenticated WITH CHECK (public.can_write('finance'::text));


--
-- Name: material_categories module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.material_categories FOR INSERT TO authenticated WITH CHECK (public.can_write('purchases'::text));


--
-- Name: materials module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.materials FOR INSERT TO authenticated WITH CHECK (public.can_write('purchases'::text));


--
-- Name: product_categories module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.product_categories FOR INSERT TO authenticated WITH CHECK (public.can_write('production'::text));


--
-- Name: product_opening_stock module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.product_opening_stock FOR INSERT TO authenticated WITH CHECK (public.can_write('production'::text));


--
-- Name: product_transfers module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.product_transfers FOR INSERT TO authenticated WITH CHECK ((public.can_write('production'::text) OR public.can_write('sales'::text)));


--
-- Name: production_consumption module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.production_consumption FOR INSERT TO authenticated WITH CHECK (public.can_write('production'::text));


--
-- Name: production_orders module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.production_orders FOR INSERT TO authenticated WITH CHECK (public.can_write('production'::text));


--
-- Name: products module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.products FOR INSERT TO authenticated WITH CHECK (public.can_write('production'::text));


--
-- Name: purchase_invoice_lines module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.purchase_invoice_lines FOR INSERT TO authenticated WITH CHECK (public.can_write('purchases'::text));


--
-- Name: purchase_invoices module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.purchase_invoices FOR INSERT TO authenticated WITH CHECK (public.can_write('purchases'::text));


--
-- Name: purchase_returns module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.purchase_returns FOR INSERT TO authenticated WITH CHECK (public.can_write('purchases'::text));


--
-- Name: sales_invoice_lines module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.sales_invoice_lines FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'::text));


--
-- Name: sales_invoices module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.sales_invoices FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'::text));


--
-- Name: sales_returns module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.sales_returns FOR INSERT TO authenticated WITH CHECK (public.can_write('sales'::text));


--
-- Name: settings module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.settings FOR INSERT TO authenticated WITH CHECK (public.can_write('admin'::text));


--
-- Name: supplier_payments module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.supplier_payments FOR INSERT TO authenticated WITH CHECK (public.can_write('purchases'::text));


--
-- Name: suppliers module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.suppliers FOR INSERT TO authenticated WITH CHECK (public.can_write('purchases'::text));


--
-- Name: transfers module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.transfers FOR INSERT TO authenticated WITH CHECK (public.can_write('finance'::text));


--
-- Name: units module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.units FOR INSERT TO authenticated WITH CHECK (public.can_write('purchases'::text));


--
-- Name: worker_drawings module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.worker_drawings FOR INSERT TO authenticated WITH CHECK (public.can_write('workers'::text));


--
-- Name: worker_payments module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.worker_payments FOR INSERT TO authenticated WITH CHECK (public.can_write('workers'::text));


--
-- Name: worker_week_lines module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.worker_week_lines FOR INSERT TO authenticated WITH CHECK (public.can_write('workers'::text));


--
-- Name: worker_weeks module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.worker_weeks FOR INSERT TO authenticated WITH CHECK (public.can_write('workers'::text));


--
-- Name: workers module insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module insert" ON public.workers FOR INSERT TO authenticated WITH CHECK (public.can_write('workers'::text));


--
-- Name: accounts module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.accounts FOR SELECT TO authenticated USING (public.can_read('common'::text));


--
-- Name: bom_lines module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.bom_lines FOR SELECT TO authenticated USING (public.can_read('production'::text));


--
-- Name: branches module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.branches FOR SELECT TO authenticated USING (public.can_read('common'::text));


--
-- Name: customer_receipts module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.customer_receipts FOR SELECT TO authenticated USING (public.can_read('sales'::text));


--
-- Name: customers module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.customers FOR SELECT TO authenticated USING (public.can_read('sales'::text));


--
-- Name: expense_types module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.expense_types FOR SELECT TO authenticated USING (public.can_read('finance'::text));


--
-- Name: expenses module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.expenses FOR SELECT TO authenticated USING (public.can_read('finance'::text));


--
-- Name: material_categories module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.material_categories FOR SELECT TO authenticated USING (public.can_read('purchases'::text));


--
-- Name: materials module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.materials FOR SELECT TO authenticated USING (public.can_read('purchases'::text));


--
-- Name: product_categories module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.product_categories FOR SELECT TO authenticated USING (public.can_read('common'::text));


--
-- Name: product_opening_stock module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.product_opening_stock FOR SELECT TO authenticated USING (public.can_read('production'::text));


--
-- Name: product_transfers module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.product_transfers FOR SELECT TO authenticated USING (public.can_read('production'::text));


--
-- Name: production_consumption module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.production_consumption FOR SELECT TO authenticated USING (public.can_read('production'::text));


--
-- Name: production_orders module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.production_orders FOR SELECT TO authenticated USING (public.can_read('production'::text));


--
-- Name: products module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.products FOR SELECT TO authenticated USING (public.can_read('common'::text));


--
-- Name: purchase_invoice_lines module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.purchase_invoice_lines FOR SELECT TO authenticated USING (public.can_read('purchases'::text));


--
-- Name: purchase_invoices module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.purchase_invoices FOR SELECT TO authenticated USING (public.can_read('purchases'::text));


--
-- Name: purchase_returns module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.purchase_returns FOR SELECT TO authenticated USING (public.can_read('purchases'::text));


--
-- Name: sales_invoice_lines module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.sales_invoice_lines FOR SELECT TO authenticated USING (public.can_read('sales'::text));


--
-- Name: sales_invoices module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.sales_invoices FOR SELECT TO authenticated USING (public.can_read('sales'::text));


--
-- Name: sales_returns module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.sales_returns FOR SELECT TO authenticated USING (public.can_read('sales'::text));


--
-- Name: settings module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.settings FOR SELECT TO authenticated USING (public.can_read('common'::text));


--
-- Name: supplier_payments module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.supplier_payments FOR SELECT TO authenticated USING (public.can_read('purchases'::text));


--
-- Name: suppliers module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.suppliers FOR SELECT TO authenticated USING (public.can_read('purchases'::text));


--
-- Name: transfers module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.transfers FOR SELECT TO authenticated USING (public.can_read('finance'::text));


--
-- Name: units module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.units FOR SELECT TO authenticated USING (public.can_read('common'::text));


--
-- Name: worker_drawings module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.worker_drawings FOR SELECT TO authenticated USING (public.can_read('workers'::text));


--
-- Name: worker_payments module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.worker_payments FOR SELECT TO authenticated USING (public.can_read('workers'::text));


--
-- Name: worker_week_lines module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.worker_week_lines FOR SELECT TO authenticated USING (public.can_read('workers'::text));


--
-- Name: worker_weeks module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.worker_weeks FOR SELECT TO authenticated USING (public.can_read('workers'::text));


--
-- Name: workers module read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module read" ON public.workers FOR SELECT TO authenticated USING (public.can_read('workers'::text));


--
-- Name: accounts module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.accounts FOR UPDATE TO authenticated USING (public.can_write('finance'::text)) WITH CHECK (public.can_write('finance'::text));


--
-- Name: bom_lines module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.bom_lines FOR UPDATE TO authenticated USING (public.can_write('production'::text)) WITH CHECK (public.can_write('production'::text));


--
-- Name: branches module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.branches FOR UPDATE TO authenticated USING (public.can_write('admin'::text)) WITH CHECK (public.can_write('admin'::text));


--
-- Name: customer_receipts module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.customer_receipts FOR UPDATE TO authenticated USING (public.can_write('sales'::text)) WITH CHECK (public.can_write('sales'::text));


--
-- Name: customers module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.customers FOR UPDATE TO authenticated USING (public.can_write('sales'::text)) WITH CHECK (public.can_write('sales'::text));


--
-- Name: expense_types module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.expense_types FOR UPDATE TO authenticated USING (public.can_write('finance'::text)) WITH CHECK (public.can_write('finance'::text));


--
-- Name: expenses module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.expenses FOR UPDATE TO authenticated USING (public.can_write('finance'::text)) WITH CHECK (public.can_write('finance'::text));


--
-- Name: material_categories module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.material_categories FOR UPDATE TO authenticated USING (public.can_write('purchases'::text)) WITH CHECK (public.can_write('purchases'::text));


--
-- Name: materials module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.materials FOR UPDATE TO authenticated USING (public.can_write('purchases'::text)) WITH CHECK (public.can_write('purchases'::text));


--
-- Name: product_categories module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.product_categories FOR UPDATE TO authenticated USING (public.can_write('production'::text)) WITH CHECK (public.can_write('production'::text));


--
-- Name: product_opening_stock module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.product_opening_stock FOR UPDATE TO authenticated USING (public.can_write('production'::text)) WITH CHECK (public.can_write('production'::text));


--
-- Name: product_transfers module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.product_transfers FOR UPDATE TO authenticated USING ((public.can_write('production'::text) OR public.can_write('sales'::text))) WITH CHECK ((public.can_write('production'::text) OR public.can_write('sales'::text)));


--
-- Name: production_consumption module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.production_consumption FOR UPDATE TO authenticated USING (public.can_write('production'::text)) WITH CHECK (public.can_write('production'::text));


--
-- Name: production_orders module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.production_orders FOR UPDATE TO authenticated USING (public.can_write('production'::text)) WITH CHECK (public.can_write('production'::text));


--
-- Name: products module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.products FOR UPDATE TO authenticated USING (public.can_write('production'::text)) WITH CHECK (public.can_write('production'::text));


--
-- Name: purchase_invoice_lines module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.purchase_invoice_lines FOR UPDATE TO authenticated USING (public.can_write('purchases'::text)) WITH CHECK (public.can_write('purchases'::text));


--
-- Name: purchase_invoices module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.purchase_invoices FOR UPDATE TO authenticated USING (public.can_write('purchases'::text)) WITH CHECK (public.can_write('purchases'::text));


--
-- Name: purchase_returns module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.purchase_returns FOR UPDATE TO authenticated USING (public.can_write('purchases'::text)) WITH CHECK (public.can_write('purchases'::text));


--
-- Name: sales_invoice_lines module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.sales_invoice_lines FOR UPDATE TO authenticated USING (public.can_write('sales'::text)) WITH CHECK (public.can_write('sales'::text));


--
-- Name: sales_invoices module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.sales_invoices FOR UPDATE TO authenticated USING (public.can_write('sales'::text)) WITH CHECK (public.can_write('sales'::text));


--
-- Name: sales_returns module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.sales_returns FOR UPDATE TO authenticated USING (public.can_write('sales'::text)) WITH CHECK (public.can_write('sales'::text));


--
-- Name: settings module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.settings FOR UPDATE TO authenticated USING (public.can_write('admin'::text)) WITH CHECK (public.can_write('admin'::text));


--
-- Name: supplier_payments module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.supplier_payments FOR UPDATE TO authenticated USING (public.can_write('purchases'::text)) WITH CHECK (public.can_write('purchases'::text));


--
-- Name: suppliers module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.suppliers FOR UPDATE TO authenticated USING (public.can_write('purchases'::text)) WITH CHECK (public.can_write('purchases'::text));


--
-- Name: transfers module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.transfers FOR UPDATE TO authenticated USING (public.can_write('finance'::text)) WITH CHECK (public.can_write('finance'::text));


--
-- Name: units module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.units FOR UPDATE TO authenticated USING (public.can_write('purchases'::text)) WITH CHECK (public.can_write('purchases'::text));


--
-- Name: worker_drawings module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.worker_drawings FOR UPDATE TO authenticated USING (public.can_write('workers'::text)) WITH CHECK (public.can_write('workers'::text));


--
-- Name: worker_payments module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.worker_payments FOR UPDATE TO authenticated USING (public.can_write('workers'::text)) WITH CHECK (public.can_write('workers'::text));


--
-- Name: worker_week_lines module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.worker_week_lines FOR UPDATE TO authenticated USING (public.can_write('workers'::text)) WITH CHECK (public.can_write('workers'::text));


--
-- Name: worker_weeks module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.worker_weeks FOR UPDATE TO authenticated USING (public.can_write('workers'::text)) WITH CHECK (public.can_write('workers'::text));


--
-- Name: workers module update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "module update" ON public.workers FOR UPDATE TO authenticated USING (public.can_write('workers'::text)) WITH CHECK (public.can_write('workers'::text));


--
-- Name: user_page_permissions own or admin read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "own or admin read" ON public.user_page_permissions FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR public.has_role(auth.uid(), 'admin'::public.app_role)));


--
-- Name: product_categories; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.product_categories ENABLE ROW LEVEL SECURITY;

--
-- Name: product_opening_stock; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.product_opening_stock ENABLE ROW LEVEL SECURITY;

--
-- Name: product_transfers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.product_transfers ENABLE ROW LEVEL SECURITY;

--
-- Name: production_consumption; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.production_consumption ENABLE ROW LEVEL SECURITY;

--
-- Name: production_orders; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.production_orders ENABLE ROW LEVEL SECURITY;

--
-- Name: products; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;

--
-- Name: profiles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

--
-- Name: profiles profiles insert own; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "profiles insert own" ON public.profiles FOR INSERT TO authenticated WITH CHECK ((id = auth.uid()));


--
-- Name: profiles profiles read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "profiles read" ON public.profiles FOR SELECT TO authenticated USING (((id = auth.uid()) OR public.can_delete()));


--
-- Name: profiles profiles update; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "profiles update" ON public.profiles FOR UPDATE TO authenticated USING (((id = auth.uid()) OR public.has_role(auth.uid(), 'admin'::public.app_role))) WITH CHECK (((id = auth.uid()) OR public.has_role(auth.uid(), 'admin'::public.app_role)));


--
-- Name: purchase_invoice_lines; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.purchase_invoice_lines ENABLE ROW LEVEL SECURITY;

--
-- Name: purchase_invoices; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.purchase_invoices ENABLE ROW LEVEL SECURITY;

--
-- Name: purchase_returns; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.purchase_returns ENABLE ROW LEVEL SECURITY;

--
-- Name: user_roles roles admin delete; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "roles admin delete" ON public.user_roles FOR DELETE TO authenticated USING (public.has_role(auth.uid(), 'admin'::public.app_role));


--
-- Name: user_roles roles admin insert; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "roles admin insert" ON public.user_roles FOR INSERT TO authenticated WITH CHECK (public.has_role(auth.uid(), 'admin'::public.app_role));


--
-- Name: user_roles roles read; Type: POLICY; Schema: public; Owner: -
--

CREATE POLICY "roles read" ON public.user_roles FOR SELECT TO authenticated USING (((user_id = auth.uid()) OR public.has_role(auth.uid(), 'admin'::public.app_role)));


--
-- Name: sales_invoice_lines; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.sales_invoice_lines ENABLE ROW LEVEL SECURITY;

--
-- Name: sales_invoices; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.sales_invoices ENABLE ROW LEVEL SECURITY;

--
-- Name: sales_returns; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.sales_returns ENABLE ROW LEVEL SECURITY;

--
-- Name: settings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

--
-- Name: supplier_payments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.supplier_payments ENABLE ROW LEVEL SECURITY;

--
-- Name: suppliers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.suppliers ENABLE ROW LEVEL SECURITY;

--
-- Name: transfers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.transfers ENABLE ROW LEVEL SECURITY;

--
-- Name: units; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.units ENABLE ROW LEVEL SECURITY;

--
-- Name: user_page_permissions; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_page_permissions ENABLE ROW LEVEL SECURITY;

--
-- Name: user_roles; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.user_roles ENABLE ROW LEVEL SECURITY;

--
-- Name: worker_drawings; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.worker_drawings ENABLE ROW LEVEL SECURITY;

--
-- Name: worker_payments; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.worker_payments ENABLE ROW LEVEL SECURITY;

--
-- Name: worker_week_lines; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.worker_week_lines ENABLE ROW LEVEL SECURITY;

--
-- Name: worker_weeks; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.worker_weeks ENABLE ROW LEVEL SECURITY;

--
-- Name: workers; Type: ROW SECURITY; Schema: public; Owner: -
--

ALTER TABLE public.workers ENABLE ROW LEVEL SECURITY;

--
-- Name: messages; Type: ROW SECURITY; Schema: realtime; Owner: -
--

ALTER TABLE realtime.messages ENABLE ROW LEVEL SECURITY;

--
-- Name: bucket_lifecycle_states; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.bucket_lifecycle_states ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_analytics; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_analytics ENABLE ROW LEVEL SECURITY;

--
-- Name: buckets_vectors; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.buckets_vectors ENABLE ROW LEVEL SECURITY;

--
-- Name: objects item images readable by app users; Type: POLICY; Schema: storage; Owner: -
--

CREATE POLICY "item images readable by app users" ON storage.objects FOR SELECT TO authenticated USING (((bucket_id = 'item-images'::text) AND (public.can_read('sales'::text) OR public.can_read('purchases'::text) OR public.can_read('production'::text))));


--
-- Name: objects item images removed by product or material editors; Type: POLICY; Schema: storage; Owner: -
--

CREATE POLICY "item images removed by product or material editors" ON storage.objects FOR DELETE TO authenticated USING (((bucket_id = 'item-images'::text) AND (public.can_write('production'::text) OR public.can_write('purchases'::text))));


--
-- Name: objects item images replaced by product or material editors; Type: POLICY; Schema: storage; Owner: -
--

CREATE POLICY "item images replaced by product or material editors" ON storage.objects FOR UPDATE TO authenticated USING (((bucket_id = 'item-images'::text) AND (public.can_write('production'::text) OR public.can_write('purchases'::text))));


--
-- Name: objects item images uploaded by product or material editors; Type: POLICY; Schema: storage; Owner: -
--

CREATE POLICY "item images uploaded by product or material editors" ON storage.objects FOR INSERT TO authenticated WITH CHECK (((bucket_id = 'item-images'::text) AND (public.can_write('production'::text) OR public.can_write('purchases'::text))));


--
-- Name: lifecycle_abandoned_artifacts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.lifecycle_abandoned_artifacts ENABLE ROW LEVEL SECURITY;

--
-- Name: migrations; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.migrations ENABLE ROW LEVEL SECURITY;

--
-- Name: objects; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads ENABLE ROW LEVEL SECURITY;

--
-- Name: s3_multipart_uploads_parts; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.s3_multipart_uploads_parts ENABLE ROW LEVEL SECURITY;

--
-- Name: vector_indexes; Type: ROW SECURITY; Schema: storage; Owner: -
--

ALTER TABLE storage.vector_indexes ENABLE ROW LEVEL SECURITY;

--
-- Name: supabase_realtime; Type: PUBLICATION; Schema: -; Owner: -
--

CREATE PUBLICATION supabase_realtime WITH (publish = 'insert, update, delete, truncate');


--
-- Name: issue_graphql_placeholder; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_graphql_placeholder ON sql_drop
         WHEN TAG IN ('DROP EXTENSION')
   EXECUTE FUNCTION extensions.set_graphql_placeholder();


--
-- Name: issue_pg_cron_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_cron_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_cron_access();


--
-- Name: issue_pg_graphql_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_graphql_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_graphql_access();


--
-- Name: issue_pg_net_access; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER issue_pg_net_access ON ddl_command_end
         WHEN TAG IN ('CREATE EXTENSION')
   EXECUTE FUNCTION extensions.grant_pg_net_access();


--
-- Name: pgrst_ddl_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_ddl_watch ON ddl_command_end
   EXECUTE FUNCTION extensions.pgrst_ddl_watch();


--
-- Name: pgrst_drop_watch; Type: EVENT TRIGGER; Schema: -; Owner: -
--

CREATE EVENT TRIGGER pgrst_drop_watch ON sql_drop
   EXECUTE FUNCTION extensions.pgrst_drop_watch();


--
-- PostgreSQL database dump complete
--

\unrestrict 01ytV9mhFZxM89HOb60osSEplI7LVHKYtmQdxGfbuZ5PtHYj1F8YQ3S4QsTRQ6g

