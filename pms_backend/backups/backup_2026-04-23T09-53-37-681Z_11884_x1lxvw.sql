--
-- PostgreSQL database dump
--

\restrict r6E0TQspUG1RsJtMB8YJVcGTsea3IMeYMbsy5VYU0SQnji1Nl2iAg10S3LIU4Ni

-- Dumped from database version 18.1
-- Dumped by pg_dump version 18.1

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

ALTER TABLE ONLY public.user_permissions DROP CONSTRAINT user_permissions_user_id_fkey;
ALTER TABLE ONLY public.system_settings DROP CONSTRAINT system_settings_outlet_id_fkey;
ALTER TABLE ONLY public.supplier_return_items DROP CONSTRAINT supplier_return_items_return_id_fkey;
ALTER TABLE ONLY public.supplier_return_items DROP CONSTRAINT supplier_return_items_item_id_fkey;
ALTER TABLE ONLY public.supplier_return_items DROP CONSTRAINT supplier_return_items_grn_item_id_fkey;
ALTER TABLE ONLY public.supplier_return_headers DROP CONSTRAINT supplier_return_headers_supplier_id_fkey;
ALTER TABLE ONLY public.supplier_return_headers DROP CONSTRAINT supplier_return_headers_grn_id_fkey;
ALTER TABLE ONLY public.supplier_return_headers DROP CONSTRAINT supplier_return_headers_created_by_fkey;
ALTER TABLE ONLY public.supplier_payments DROP CONSTRAINT supplier_payments_supplier_id_fkey;
ALTER TABLE ONLY public.supplier_payments DROP CONSTRAINT supplier_payments_outlet_id_fkey;
ALTER TABLE ONLY public.supplier_payments DROP CONSTRAINT supplier_payments_created_by_fkey;
ALTER TABLE ONLY public.supplier_payments DROP CONSTRAINT supplier_payments_bill_id_fkey;
ALTER TABLE ONLY public.supplier_master DROP CONSTRAINT supplier_master_outlet_id_fkey;
ALTER TABLE ONLY public.supplier_bills DROP CONSTRAINT supplier_bills_supplier_id_fkey;
ALTER TABLE ONLY public.supplier_bills DROP CONSTRAINT supplier_bills_outlet_id_fkey;
ALTER TABLE ONLY public.stock_locations DROP CONSTRAINT stock_locations_outlet_id_fkey;
ALTER TABLE ONLY public.return_items DROP CONSTRAINT return_items_return_id_fkey;
ALTER TABLE ONLY public.return_items DROP CONSTRAINT return_items_item_id_fkey;
ALTER TABLE ONLY public.return_items DROP CONSTRAINT return_items_issue_item_id_fkey;
ALTER TABLE ONLY public.return_headers DROP CONSTRAINT return_headers_issue_id_fkey;
ALTER TABLE ONLY public.return_headers DROP CONSTRAINT return_headers_created_by_fkey;
ALTER TABLE ONLY public.request_items DROP CONSTRAINT request_items_request_id_fkey;
ALTER TABLE ONLY public.request_items DROP CONSTRAINT request_items_item_id_fkey;
ALTER TABLE ONLY public.request_headers DROP CONSTRAINT request_headers_created_by_fkey;
ALTER TABLE ONLY public.purchase_orders DROP CONSTRAINT purchase_orders_supplier_id_fkey;
ALTER TABLE ONLY public.purchase_orders DROP CONSTRAINT purchase_orders_created_by_fkey;
ALTER TABLE ONLY public.purchase_order_items DROP CONSTRAINT purchase_order_items_po_id_fkey;
ALTER TABLE ONLY public.purchase_order_items DROP CONSTRAINT purchase_order_items_item_id_fkey;
ALTER TABLE ONLY public.property_info DROP CONSTRAINT property_info_outlet_id_fkey;
ALTER TABLE ONLY public.numbering_settings DROP CONSTRAINT numbering_settings_outlet_id_fkey;
ALTER TABLE ONLY public.item_subcategories DROP CONSTRAINT item_subcategories_group_id_fkey;
ALTER TABLE ONLY public.item_master DROP CONSTRAINT item_master_subcategory_id_fkey;
ALTER TABLE ONLY public.item_master DROP CONSTRAINT item_master_outlet_id_fkey;
ALTER TABLE ONLY public.item_master DROP CONSTRAINT item_master_group_id_fkey;
ALTER TABLE ONLY public.item_master DROP CONSTRAINT item_master_brand_id_fkey;
ALTER TABLE ONLY public.issue_items DROP CONSTRAINT issue_items_item_id_fkey;
ALTER TABLE ONLY public.issue_items DROP CONSTRAINT issue_items_issue_id_fkey;
ALTER TABLE ONLY public.goods_receipts DROP CONSTRAINT goods_receipts_supplier_id_fkey;
ALTER TABLE ONLY public.goods_receipts DROP CONSTRAINT goods_receipts_created_by_fkey;
ALTER TABLE ONLY public.goods_receipt_items DROP CONSTRAINT goods_receipt_items_item_id_fkey;
ALTER TABLE ONLY public.goods_receipt_items DROP CONSTRAINT goods_receipt_items_grn_id_fkey;
ALTER TABLE ONLY public.damage_items DROP CONSTRAINT damage_items_item_id_fkey;
ALTER TABLE ONLY public.damage_items DROP CONSTRAINT damage_items_damage_id_fkey;
ALTER TABLE ONLY public.audit_logs DROP CONSTRAINT audit_logs_user_id_fkey;
DROP INDEX public.system_settings_outlet_id;
DROP INDEX public.numbering_settings_outlet_id_module_start_date;
DROP INDEX public.item_master_sub_category;
DROP INDEX public.item_master_outlet_id_item_code;
DROP INDEX public.item_master_item_name;
DROP INDEX public.item_master_item_group;
DROP INDEX public.item_master_is_active;
DROP INDEX public.idx_audit_user;
DROP INDEX public.idx_audit_module;
DROP INDEX public.idx_audit_date;
ALTER TABLE ONLY public.users DROP CONSTRAINT users_username_key;
ALTER TABLE ONLY public.users DROP CONSTRAINT users_pkey;
ALTER TABLE ONLY public.user_permissions DROP CONSTRAINT user_permissions_pkey;
ALTER TABLE ONLY public.system_settings DROP CONSTRAINT system_settings_pkey;
ALTER TABLE ONLY public.system_settings DROP CONSTRAINT system_settings_outlet_id_key;
ALTER TABLE ONLY public.system_notifications DROP CONSTRAINT system_notifications_pkey;
ALTER TABLE ONLY public.supplier_return_items DROP CONSTRAINT supplier_return_items_pkey;
ALTER TABLE ONLY public.supplier_return_headers DROP CONSTRAINT supplier_return_headers_return_no_key;
ALTER TABLE ONLY public.supplier_return_headers DROP CONSTRAINT supplier_return_headers_pkey;
ALTER TABLE ONLY public.supplier_payments DROP CONSTRAINT supplier_payments_pkey;
ALTER TABLE ONLY public.supplier_master DROP CONSTRAINT supplier_master_pkey;
ALTER TABLE ONLY public.supplier_master DROP CONSTRAINT supplier_master_outlet_id_supplier_code_key;
ALTER TABLE ONLY public.supplier_bills DROP CONSTRAINT supplier_bills_pkey;
ALTER TABLE ONLY public.supplier_bills DROP CONSTRAINT supplier_bills_outlet_id_supplier_id_bill_no_key;
ALTER TABLE ONLY public.stock_locations DROP CONSTRAINT stock_locations_pkey;
ALTER TABLE ONLY public.stock_locations DROP CONSTRAINT stock_locations_outlet_id_location_code_key;
ALTER TABLE ONLY public.stock_ledger DROP CONSTRAINT stock_ledger_pkey;
ALTER TABLE ONLY public.schema_version DROP CONSTRAINT schema_version_pkey;
ALTER TABLE ONLY public.return_items DROP CONSTRAINT return_items_pkey;
ALTER TABLE ONLY public.return_headers DROP CONSTRAINT return_headers_return_no_key;
ALTER TABLE ONLY public.return_headers DROP CONSTRAINT return_headers_pkey;
ALTER TABLE ONLY public.request_items DROP CONSTRAINT request_items_pkey;
ALTER TABLE ONLY public.request_headers DROP CONSTRAINT request_headers_request_no_key;
ALTER TABLE ONLY public.request_headers DROP CONSTRAINT request_headers_pkey;
ALTER TABLE ONLY public.purchase_orders DROP CONSTRAINT purchase_orders_po_no_key;
ALTER TABLE ONLY public.purchase_orders DROP CONSTRAINT purchase_orders_pkey;
ALTER TABLE ONLY public.purchase_order_items DROP CONSTRAINT purchase_order_items_pkey;
ALTER TABLE ONLY public.property_info DROP CONSTRAINT property_info_pkey;
ALTER TABLE ONLY public.property_info DROP CONSTRAINT property_info_outlet_id_key;
ALTER TABLE ONLY public.permissions DROP CONSTRAINT permissions_pkey;
ALTER TABLE ONLY public.permissions DROP CONSTRAINT permissions_perm_key_key;
ALTER TABLE ONLY public.outlets DROP CONSTRAINT outlets_pkey;
ALTER TABLE ONLY public.outlets DROP CONSTRAINT outlets_outlet_code_key;
ALTER TABLE ONLY public.numbering_settings DROP CONSTRAINT numbering_settings_pkey;
ALTER TABLE ONLY public.numbering_settings DROP CONSTRAINT numbering_settings_outlet_module_date_key;
ALTER TABLE ONLY public.numbering_settings DROP CONSTRAINT numbering_settings_outlet_id_module_start_date_key;
ALTER TABLE ONLY public.item_subcategories DROP CONSTRAINT item_subcategories_pkey;
ALTER TABLE ONLY public.item_master DROP CONSTRAINT item_master_pkey;
ALTER TABLE ONLY public.item_master DROP CONSTRAINT item_master_outlet_id_item_code_key;
ALTER TABLE ONLY public.item_groups DROP CONSTRAINT item_groups_pkey;
ALTER TABLE ONLY public.issue_items DROP CONSTRAINT issue_items_pkey;
ALTER TABLE ONLY public.issue_headers DROP CONSTRAINT issue_headers_pkey;
ALTER TABLE ONLY public.issue_headers DROP CONSTRAINT issue_headers_issue_no_key;
ALTER TABLE ONLY public.goods_receipts DROP CONSTRAINT goods_receipts_pkey;
ALTER TABLE ONLY public.goods_receipts DROP CONSTRAINT goods_receipts_grn_no_key;
ALTER TABLE ONLY public.goods_receipt_items DROP CONSTRAINT goods_receipt_items_pkey;
ALTER TABLE ONLY public.damage_items DROP CONSTRAINT damage_items_pkey;
ALTER TABLE ONLY public.damage_headers DROP CONSTRAINT damage_headers_pkey;
ALTER TABLE ONLY public.damage_headers DROP CONSTRAINT damage_headers_damage_no_key;
ALTER TABLE ONLY public.brands DROP CONSTRAINT brands_pkey;
ALTER TABLE ONLY public.audit_logs DROP CONSTRAINT audit_logs_pkey;
ALTER TABLE public.users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.user_permissions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.system_settings ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.system_notifications ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.supplier_return_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.supplier_return_headers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.supplier_payments ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.supplier_master ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.supplier_bills ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.stock_locations ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.stock_ledger ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.return_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.return_headers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.request_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.request_headers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.purchase_orders ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.purchase_order_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.property_info ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.permissions ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.outlets ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.numbering_settings ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.item_subcategories ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.item_master ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.item_groups ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.issue_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.issue_headers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.goods_receipts ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.goods_receipt_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.damage_items ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.damage_headers ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.brands ALTER COLUMN id DROP DEFAULT;
ALTER TABLE public.audit_logs ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE public.users_id_seq;
DROP TABLE public.users;
DROP SEQUENCE public.user_permissions_id_seq;
DROP TABLE public.user_permissions;
DROP SEQUENCE public.system_settings_id_seq;
DROP TABLE public.system_settings;
DROP SEQUENCE public.system_notifications_id_seq;
DROP TABLE public.system_notifications;
DROP SEQUENCE public.supplier_return_items_id_seq;
DROP TABLE public.supplier_return_items;
DROP SEQUENCE public.supplier_return_headers_id_seq;
DROP TABLE public.supplier_return_headers;
DROP SEQUENCE public.supplier_payments_id_seq;
DROP TABLE public.supplier_payments;
DROP SEQUENCE public.supplier_master_id_seq;
DROP TABLE public.supplier_master;
DROP SEQUENCE public.supplier_bills_id_seq;
DROP TABLE public.supplier_bills;
DROP SEQUENCE public.stock_locations_id_seq;
DROP TABLE public.stock_locations;
DROP SEQUENCE public.stock_ledger_id_seq;
DROP TABLE public.stock_ledger;
DROP TABLE public.schema_version;
DROP SEQUENCE public.return_items_id_seq;
DROP TABLE public.return_items;
DROP SEQUENCE public.return_headers_id_seq;
DROP TABLE public.return_headers;
DROP SEQUENCE public.request_items_id_seq;
DROP TABLE public.request_items;
DROP SEQUENCE public.request_headers_id_seq;
DROP TABLE public.request_headers;
DROP SEQUENCE public.purchase_orders_id_seq;
DROP TABLE public.purchase_orders;
DROP SEQUENCE public.purchase_order_items_id_seq;
DROP TABLE public.purchase_order_items;
DROP SEQUENCE public.property_info_id_seq;
DROP TABLE public.property_info;
DROP SEQUENCE public.permissions_id_seq;
DROP TABLE public.permissions;
DROP SEQUENCE public.outlets_id_seq;
DROP TABLE public.outlets;
DROP SEQUENCE public.numbering_settings_id_seq;
DROP TABLE public.numbering_settings;
DROP SEQUENCE public.item_subcategories_id_seq;
DROP TABLE public.item_subcategories;
DROP SEQUENCE public.item_master_id_seq;
DROP TABLE public.item_master;
DROP SEQUENCE public.item_groups_id_seq;
DROP TABLE public.item_groups;
DROP SEQUENCE public.issue_items_id_seq;
DROP TABLE public.issue_items;
DROP SEQUENCE public.issue_headers_id_seq;
DROP TABLE public.issue_headers;
DROP SEQUENCE public.goods_receipts_id_seq;
DROP TABLE public.goods_receipts;
DROP SEQUENCE public.goods_receipt_items_id_seq;
DROP TABLE public.goods_receipt_items;
DROP SEQUENCE public.damage_items_id_seq;
DROP TABLE public.damage_items;
DROP SEQUENCE public.damage_headers_id_seq;
DROP TABLE public.damage_headers;
DROP SEQUENCE public.brands_id_seq;
DROP TABLE public.brands;
DROP SEQUENCE public.audit_logs_id_seq;
DROP TABLE public.audit_logs;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.audit_logs (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    user_id integer,
    module character varying(50),
    action character varying(50),
    table_name character varying(50),
    record_id integer,
    old_data jsonb,
    new_data jsonb,
    ip_address character varying(45),
    user_agent text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.audit_logs OWNER TO inv_admin;

--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.audit_logs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.audit_logs_id_seq OWNER TO inv_admin;

--
-- Name: audit_logs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.audit_logs_id_seq OWNED BY public.audit_logs.id;


--
-- Name: brands; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.brands (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    brand_name character varying(100) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.brands OWNER TO inv_admin;

--
-- Name: brands_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.brands_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.brands_id_seq OWNER TO inv_admin;

--
-- Name: brands_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.brands_id_seq OWNED BY public.brands.id;


--
-- Name: damage_headers; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.damage_headers (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    damage_no character varying(30) NOT NULL,
    damage_date date NOT NULL,
    total_value numeric(12,2) DEFAULT 0,
    status character varying(20) DEFAULT 'OPEN'::character varying,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    approval_status character varying(20) DEFAULT 'PENDING'::character varying
);


ALTER TABLE public.damage_headers OWNER TO inv_admin;

--
-- Name: damage_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.damage_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.damage_headers_id_seq OWNER TO inv_admin;

--
-- Name: damage_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.damage_headers_id_seq OWNED BY public.damage_headers.id;


--
-- Name: damage_items; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.damage_items (
    id integer NOT NULL,
    damage_id integer,
    item_id integer,
    qty numeric(12,2) NOT NULL,
    rate numeric(12,2) NOT NULL,
    remarks text,
    amount numeric(12,2),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT damage_items_qty_check CHECK ((qty > (0)::numeric))
);


ALTER TABLE public.damage_items OWNER TO inv_admin;

--
-- Name: damage_items_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.damage_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.damage_items_id_seq OWNER TO inv_admin;

--
-- Name: damage_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.damage_items_id_seq OWNED BY public.damage_items.id;


--
-- Name: goods_receipt_items; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.goods_receipt_items (
    id integer NOT NULL,
    grn_id integer,
    item_code character varying(30),
    item_name character varying(150),
    brand character varying(100),
    unit character varying(20),
    qty numeric(12,2) NOT NULL,
    rate numeric(12,2) NOT NULL,
    tax numeric(5,2) NOT NULL,
    amount numeric(12,2) NOT NULL,
    gst_amount numeric(12,2) NOT NULL,
    expiry_date date,
    item_id integer,
    status character varying(20) DEFAULT 'CLOSED'::character varying
);


ALTER TABLE public.goods_receipt_items OWNER TO inv_admin;

--
-- Name: goods_receipt_items_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.goods_receipt_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.goods_receipt_items_id_seq OWNER TO inv_admin;

--
-- Name: goods_receipt_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.goods_receipt_items_id_seq OWNED BY public.goods_receipt_items.id;


--
-- Name: goods_receipts; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.goods_receipts (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    grn_no character varying(30) NOT NULL,
    manual_no character varying(30),
    po_no character varying(30),
    supplier_id integer,
    receipt_date date NOT NULL,
    supplier_bill_no character varying(50),
    total_amount numeric(12,2) DEFAULT 0,
    total_gst numeric(12,2) DEFAULT 0,
    net_amount numeric(12,2) DEFAULT 0,
    status character varying(20) DEFAULT 'OPEN'::character varying,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.goods_receipts OWNER TO inv_admin;

--
-- Name: goods_receipts_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.goods_receipts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.goods_receipts_id_seq OWNER TO inv_admin;

--
-- Name: goods_receipts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.goods_receipts_id_seq OWNED BY public.goods_receipts.id;


--
-- Name: issue_headers; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.issue_headers (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    issue_no character varying(30) NOT NULL,
    department character varying(100),
    indent_no character varying(50),
    issue_type character varying(30),
    issue_date date NOT NULL,
    open_request_no character varying(50),
    status character varying(20) DEFAULT 'OPEN'::character varying,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.issue_headers OWNER TO inv_admin;

--
-- Name: issue_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.issue_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.issue_headers_id_seq OWNER TO inv_admin;

--
-- Name: issue_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.issue_headers_id_seq OWNED BY public.issue_headers.id;


--
-- Name: issue_items; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.issue_items (
    id integer NOT NULL,
    issue_id integer,
    item_id integer,
    qty numeric(12,2) NOT NULL,
    rate numeric(12,2) NOT NULL,
    tax numeric(5,2) DEFAULT 0,
    amount numeric(12,2),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    item_code character varying(30),
    status character varying(20) DEFAULT 'CLOSED'::character varying,
    CONSTRAINT issue_items_qty_check CHECK ((qty > (0)::numeric))
);


ALTER TABLE public.issue_items OWNER TO inv_admin;

--
-- Name: issue_items_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.issue_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.issue_items_id_seq OWNER TO inv_admin;

--
-- Name: issue_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.issue_items_id_seq OWNED BY public.issue_items.id;


--
-- Name: item_groups; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.item_groups (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    group_name character varying(100) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.item_groups OWNER TO inv_admin;

--
-- Name: item_groups_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.item_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_groups_id_seq OWNER TO inv_admin;

--
-- Name: item_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.item_groups_id_seq OWNED BY public.item_groups.id;


--
-- Name: item_master; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.item_master (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    item_code character varying(30) NOT NULL,
    item_name character varying(150) NOT NULL,
    item_group character varying(100) NOT NULL,
    sub_category character varying(100) NOT NULL,
    brand character varying(100),
    unit character varying(20) NOT NULL,
    rate numeric(12,2) DEFAULT 0,
    opening_balance numeric(12,2) DEFAULT 0,
    min_level integer DEFAULT 0,
    max_level integer DEFAULT 0,
    stockable boolean DEFAULT true,
    is_active boolean DEFAULT true,
    group_id integer,
    subcategory_id integer,
    brand_id integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    tax integer
);


ALTER TABLE public.item_master OWNER TO inv_admin;

--
-- Name: item_master_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.item_master_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_master_id_seq OWNER TO inv_admin;

--
-- Name: item_master_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.item_master_id_seq OWNED BY public.item_master.id;


--
-- Name: item_subcategories; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.item_subcategories (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    group_id integer NOT NULL,
    subcategory_name character varying(100) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.item_subcategories OWNER TO inv_admin;

--
-- Name: item_subcategories_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.item_subcategories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_subcategories_id_seq OWNER TO inv_admin;

--
-- Name: item_subcategories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.item_subcategories_id_seq OWNED BY public.item_subcategories.id;


--
-- Name: numbering_settings; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.numbering_settings (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    module character varying(50) NOT NULL,
    start_date date NOT NULL,
    start_no integer NOT NULL,
    prefix character varying(20),
    postfix character varying(20),
    last_used_no integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.numbering_settings OWNER TO inv_admin;

--
-- Name: numbering_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.numbering_settings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.numbering_settings_id_seq OWNER TO inv_admin;

--
-- Name: numbering_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.numbering_settings_id_seq OWNED BY public.numbering_settings.id;


--
-- Name: outlets; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.outlets (
    id integer NOT NULL,
    outlet_code character varying(20),
    outlet_name character varying(100),
    outlet_type character varying(50),
    contact_email character varying(150),
    contact_phone character varying(20),
    recovery_pin_hash character varying(255),
    tax_id character varying(50),
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.outlets OWNER TO inv_admin;

--
-- Name: outlets_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.outlets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.outlets_id_seq OWNER TO inv_admin;

--
-- Name: outlets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.outlets_id_seq OWNED BY public.outlets.id;


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.permissions (
    id integer NOT NULL,
    perm_key character varying(50) NOT NULL,
    perm_label character varying(100) NOT NULL
);


ALTER TABLE public.permissions OWNER TO inv_admin;

--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.permissions_id_seq OWNER TO inv_admin;

--
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- Name: property_info; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.property_info (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    property_name character varying(150) NOT NULL,
    legal_name character varying(150),
    address text,
    city character varying(100),
    state character varying(100),
    pin_code character varying(10),
    contact_person character varying(100),
    mobile character varying(20),
    email character varying(100),
    gst_no character varying(20),
    pan_no character varying(20),
    fssai_no character varying(30),
    logo_path text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.property_info OWNER TO inv_admin;

--
-- Name: property_info_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.property_info_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.property_info_id_seq OWNER TO inv_admin;

--
-- Name: property_info_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.property_info_id_seq OWNED BY public.property_info.id;


--
-- Name: purchase_order_items; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.purchase_order_items (
    id integer NOT NULL,
    po_id integer,
    item_id integer,
    item_code character varying(30),
    item_name character varying(150),
    brand character varying(100),
    unit character varying(20),
    qty numeric(12,2) NOT NULL,
    rate numeric(12,2) NOT NULL,
    amount numeric(12,2) NOT NULL,
    department character varying(150),
    tax integer,
    status character varying(20) DEFAULT 'OPEN'::character varying
);


ALTER TABLE public.purchase_order_items OWNER TO inv_admin;

--
-- Name: purchase_order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.purchase_order_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.purchase_order_items_id_seq OWNER TO inv_admin;

--
-- Name: purchase_order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.purchase_order_items_id_seq OWNED BY public.purchase_order_items.id;


--
-- Name: purchase_orders; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.purchase_orders (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    po_no character varying(30) NOT NULL,
    manual_no character varying(30),
    supplier_id integer,
    po_date date NOT NULL,
    total_amount numeric(12,2) DEFAULT 0,
    status character varying(20) DEFAULT 'OPEN'::character varying,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    approval_status character varying(20) DEFAULT 'PENDING'::character varying
);


ALTER TABLE public.purchase_orders OWNER TO inv_admin;

--
-- Name: purchase_orders_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.purchase_orders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.purchase_orders_id_seq OWNER TO inv_admin;

--
-- Name: purchase_orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.purchase_orders_id_seq OWNED BY public.purchase_orders.id;


--
-- Name: request_headers; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.request_headers (
    id integer NOT NULL,
    request_no character varying(30) NOT NULL,
    department character varying(100) NOT NULL,
    request_date date NOT NULL,
    open_request_no character varying(30),
    status character varying(20) DEFAULT 'OPEN'::character varying,
    outlet_id integer NOT NULL,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    approval_status character varying(20) DEFAULT 'PENDING'::character varying
);


ALTER TABLE public.request_headers OWNER TO inv_admin;

--
-- Name: request_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.request_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.request_headers_id_seq OWNER TO inv_admin;

--
-- Name: request_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.request_headers_id_seq OWNED BY public.request_headers.id;


--
-- Name: request_items; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.request_items (
    id integer NOT NULL,
    request_id integer NOT NULL,
    item_id integer NOT NULL,
    item_code character varying(30),
    qty numeric(12,2) NOT NULL,
    rate numeric(12,2) NOT NULL,
    tax integer,
    status character varying(20) DEFAULT 'OPEN'::character varying,
    CONSTRAINT request_items_qty_check CHECK ((qty > (0)::numeric))
);


ALTER TABLE public.request_items OWNER TO inv_admin;

--
-- Name: request_items_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.request_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.request_items_id_seq OWNER TO inv_admin;

--
-- Name: request_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.request_items_id_seq OWNED BY public.request_items.id;


--
-- Name: return_headers; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.return_headers (
    id integer NOT NULL,
    return_no character varying(30) NOT NULL,
    issue_id integer NOT NULL,
    return_date date NOT NULL,
    outlet_id integer NOT NULL,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.return_headers OWNER TO inv_admin;

--
-- Name: return_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.return_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.return_headers_id_seq OWNER TO inv_admin;

--
-- Name: return_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.return_headers_id_seq OWNED BY public.return_headers.id;


--
-- Name: return_items; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.return_items (
    id integer NOT NULL,
    return_id integer NOT NULL,
    issue_item_id integer NOT NULL,
    item_id integer NOT NULL,
    qty numeric(12,2) NOT NULL,
    rate numeric(12,2) NOT NULL,
    CONSTRAINT return_items_qty_check CHECK ((qty > (0)::numeric))
);


ALTER TABLE public.return_items OWNER TO inv_admin;

--
-- Name: return_items_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.return_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.return_items_id_seq OWNER TO inv_admin;

--
-- Name: return_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.return_items_id_seq OWNED BY public.return_items.id;


--
-- Name: schema_version; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.schema_version (
    version integer NOT NULL,
    applied_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.schema_version OWNER TO inv_admin;

--
-- Name: stock_ledger; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.stock_ledger (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    item_code character varying(30),
    txn_date date,
    txn_type character varying(20),
    ref_no character varying(30),
    qty_in numeric(12,2) DEFAULT 0,
    qty_out numeric(12,2) DEFAULT 0,
    balance numeric(12,2),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.stock_ledger OWNER TO inv_admin;

--
-- Name: stock_ledger_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.stock_ledger_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.stock_ledger_id_seq OWNER TO inv_admin;

--
-- Name: stock_ledger_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.stock_ledger_id_seq OWNED BY public.stock_ledger.id;


--
-- Name: stock_locations; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.stock_locations (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    location_code character varying(30) NOT NULL,
    location_name character varying(150) NOT NULL,
    description text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.stock_locations OWNER TO inv_admin;

--
-- Name: stock_locations_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.stock_locations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.stock_locations_id_seq OWNER TO inv_admin;

--
-- Name: stock_locations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.stock_locations_id_seq OWNED BY public.stock_locations.id;


--
-- Name: supplier_bills; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.supplier_bills (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    supplier_id integer NOT NULL,
    bill_no character varying(50) NOT NULL,
    bill_date date NOT NULL,
    bill_amount numeric(12,2) NOT NULL,
    paid_amount numeric(12,2) DEFAULT 0,
    status character varying(20) DEFAULT 'UNPAID'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT supplier_bills_status_check CHECK (((status)::text = ANY (ARRAY[('PAID'::character varying)::text, ('UNPAID'::character varying)::text, ('PARTIAL'::character varying)::text])))
);


ALTER TABLE public.supplier_bills OWNER TO inv_admin;

--
-- Name: supplier_bills_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.supplier_bills_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supplier_bills_id_seq OWNER TO inv_admin;

--
-- Name: supplier_bills_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.supplier_bills_id_seq OWNED BY public.supplier_bills.id;


--
-- Name: supplier_master; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.supplier_master (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    supplier_code character varying(30) NOT NULL,
    supplier_name character varying(150) NOT NULL,
    address text,
    phone character varying(20),
    is_active boolean DEFAULT true,
    tax_id_number character varying(100),
    tax_id_type character varying(50),
    tax_country_code character varying(10),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.supplier_master OWNER TO inv_admin;

--
-- Name: supplier_master_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.supplier_master_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supplier_master_id_seq OWNER TO inv_admin;

--
-- Name: supplier_master_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.supplier_master_id_seq OWNED BY public.supplier_master.id;


--
-- Name: supplier_payments; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.supplier_payments (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    supplier_id integer NOT NULL,
    bill_id integer NOT NULL,
    payment_date date NOT NULL,
    amount numeric(12,2) NOT NULL,
    payment_mode character varying(20),
    reference_no character varying(50),
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT supplier_payments_payment_mode_check CHECK (((payment_mode)::text = ANY (ARRAY[('CASH'::character varying)::text, ('CARD'::character varying)::text, ('UPI'::character varying)::text, ('BANK'::character varying)::text])))
);


ALTER TABLE public.supplier_payments OWNER TO inv_admin;

--
-- Name: supplier_payments_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.supplier_payments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supplier_payments_id_seq OWNER TO inv_admin;

--
-- Name: supplier_payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.supplier_payments_id_seq OWNED BY public.supplier_payments.id;


--
-- Name: supplier_return_headers; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.supplier_return_headers (
    id integer NOT NULL,
    return_no character varying(30) NOT NULL,
    grn_id integer NOT NULL,
    supplier_id integer,
    return_date date NOT NULL,
    outlet_id integer NOT NULL,
    status character varying(20) DEFAULT 'OPEN'::character varying,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.supplier_return_headers OWNER TO inv_admin;

--
-- Name: supplier_return_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.supplier_return_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supplier_return_headers_id_seq OWNER TO inv_admin;

--
-- Name: supplier_return_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.supplier_return_headers_id_seq OWNED BY public.supplier_return_headers.id;


--
-- Name: supplier_return_items; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.supplier_return_items (
    id integer NOT NULL,
    return_id integer NOT NULL,
    grn_item_id integer NOT NULL,
    item_id integer NOT NULL,
    item_code character varying(30),
    qty numeric(12,2) NOT NULL,
    rate numeric(12,2) NOT NULL,
    remarks text,
    CONSTRAINT supplier_return_items_qty_check CHECK ((qty > (0)::numeric))
);


ALTER TABLE public.supplier_return_items OWNER TO inv_admin;

--
-- Name: supplier_return_items_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.supplier_return_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supplier_return_items_id_seq OWNER TO inv_admin;

--
-- Name: supplier_return_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.supplier_return_items_id_seq OWNED BY public.supplier_return_items.id;


--
-- Name: system_notifications; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.system_notifications (
    id integer NOT NULL,
    outlet_id integer,
    module character varying(50),
    title character varying(150),
    message text,
    type character varying(30),
    entity_id integer,
    is_read boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT now()
);


ALTER TABLE public.system_notifications OWNER TO inv_admin;

--
-- Name: system_notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.system_notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_notifications_id_seq OWNER TO inv_admin;

--
-- Name: system_notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.system_notifications_id_seq OWNED BY public.system_notifications.id;


--
-- Name: system_settings; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.system_settings (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    auto_reorder boolean DEFAULT true,
    allow_negative_stock boolean DEFAULT false,
    damage_approval_required boolean DEFAULT true,
    enable_audit_log boolean DEFAULT true,
    auto_print_on_save boolean DEFAULT false,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    is_cloud_enabled boolean DEFAULT false
);


ALTER TABLE public.system_settings OWNER TO inv_admin;

--
-- Name: system_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.system_settings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_settings_id_seq OWNER TO inv_admin;

--
-- Name: system_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.system_settings_id_seq OWNED BY public.system_settings.id;


--
-- Name: user_permissions; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.user_permissions (
    id integer NOT NULL,
    user_id integer,
    perm_key character varying(50)
);


ALTER TABLE public.user_permissions OWNER TO inv_admin;

--
-- Name: user_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.user_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_permissions_id_seq OWNER TO inv_admin;

--
-- Name: user_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.user_permissions_id_seq OWNED BY public.user_permissions.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: inv_admin
--

CREATE TABLE public.users (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    username character varying(50) NOT NULL,
    password_hash text NOT NULL,
    full_name character varying(100) NOT NULL,
    mobile character varying(15),
    role character varying(30) NOT NULL,
    is_active boolean DEFAULT true,
    last_login timestamp without time zone,
    reset_token character varying(255),
    reset_token_expires timestamp without time zone,
    contact_email character varying(150),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.users OWNER TO inv_admin;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: inv_admin
--

CREATE SEQUENCE public.users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.users_id_seq OWNER TO inv_admin;

--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: inv_admin
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: audit_logs id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.audit_logs ALTER COLUMN id SET DEFAULT nextval('public.audit_logs_id_seq'::regclass);


--
-- Name: brands id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.brands ALTER COLUMN id SET DEFAULT nextval('public.brands_id_seq'::regclass);


--
-- Name: damage_headers id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.damage_headers ALTER COLUMN id SET DEFAULT nextval('public.damage_headers_id_seq'::regclass);


--
-- Name: damage_items id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.damage_items ALTER COLUMN id SET DEFAULT nextval('public.damage_items_id_seq'::regclass);


--
-- Name: goods_receipt_items id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipt_items ALTER COLUMN id SET DEFAULT nextval('public.goods_receipt_items_id_seq'::regclass);


--
-- Name: goods_receipts id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipts ALTER COLUMN id SET DEFAULT nextval('public.goods_receipts_id_seq'::regclass);


--
-- Name: issue_headers id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.issue_headers ALTER COLUMN id SET DEFAULT nextval('public.issue_headers_id_seq'::regclass);


--
-- Name: issue_items id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.issue_items ALTER COLUMN id SET DEFAULT nextval('public.issue_items_id_seq'::regclass);


--
-- Name: item_groups id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_groups ALTER COLUMN id SET DEFAULT nextval('public.item_groups_id_seq'::regclass);


--
-- Name: item_master id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_master ALTER COLUMN id SET DEFAULT nextval('public.item_master_id_seq'::regclass);


--
-- Name: item_subcategories id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_subcategories ALTER COLUMN id SET DEFAULT nextval('public.item_subcategories_id_seq'::regclass);


--
-- Name: numbering_settings id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.numbering_settings ALTER COLUMN id SET DEFAULT nextval('public.numbering_settings_id_seq'::regclass);


--
-- Name: outlets id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.outlets ALTER COLUMN id SET DEFAULT nextval('public.outlets_id_seq'::regclass);


--
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- Name: property_info id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.property_info ALTER COLUMN id SET DEFAULT nextval('public.property_info_id_seq'::regclass);


--
-- Name: purchase_order_items id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_order_items ALTER COLUMN id SET DEFAULT nextval('public.purchase_order_items_id_seq'::regclass);


--
-- Name: purchase_orders id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_orders ALTER COLUMN id SET DEFAULT nextval('public.purchase_orders_id_seq'::regclass);


--
-- Name: request_headers id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.request_headers ALTER COLUMN id SET DEFAULT nextval('public.request_headers_id_seq'::regclass);


--
-- Name: request_items id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.request_items ALTER COLUMN id SET DEFAULT nextval('public.request_items_id_seq'::regclass);


--
-- Name: return_headers id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_headers ALTER COLUMN id SET DEFAULT nextval('public.return_headers_id_seq'::regclass);


--
-- Name: return_items id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_items ALTER COLUMN id SET DEFAULT nextval('public.return_items_id_seq'::regclass);


--
-- Name: stock_ledger id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.stock_ledger ALTER COLUMN id SET DEFAULT nextval('public.stock_ledger_id_seq'::regclass);


--
-- Name: stock_locations id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.stock_locations ALTER COLUMN id SET DEFAULT nextval('public.stock_locations_id_seq'::regclass);


--
-- Name: supplier_bills id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_bills ALTER COLUMN id SET DEFAULT nextval('public.supplier_bills_id_seq'::regclass);


--
-- Name: supplier_master id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_master ALTER COLUMN id SET DEFAULT nextval('public.supplier_master_id_seq'::regclass);


--
-- Name: supplier_payments id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_payments ALTER COLUMN id SET DEFAULT nextval('public.supplier_payments_id_seq'::regclass);


--
-- Name: supplier_return_headers id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_headers ALTER COLUMN id SET DEFAULT nextval('public.supplier_return_headers_id_seq'::regclass);


--
-- Name: supplier_return_items id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_items ALTER COLUMN id SET DEFAULT nextval('public.supplier_return_items_id_seq'::regclass);


--
-- Name: system_notifications id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.system_notifications ALTER COLUMN id SET DEFAULT nextval('public.system_notifications_id_seq'::regclass);


--
-- Name: system_settings id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.system_settings ALTER COLUMN id SET DEFAULT nextval('public.system_settings_id_seq'::regclass);


--
-- Name: user_permissions id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.user_permissions ALTER COLUMN id SET DEFAULT nextval('public.user_permissions_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.audit_logs (id, outlet_id, user_id, module, action, table_name, record_id, old_data, new_data, ip_address, user_agent, created_at) FROM stdin;
1	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:30:26.209
2	1	1	SYSTEM_SETTINGS	CREATE	system_settings	1	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:30:35.041
3	1	1	PROPERTY_INFO	CREATE	property_info	\N	\N	{"id": 1, "city": "Dehradun", "email": "pms@webline.in", "state": "Uttarakhand", "gst_no": "GSTIN", "mobile": "6395059482", "pan_no": "PAN", "address": "Dehradun", "fssai_no": "", "pin_code": "248001", "is_active": true, "logo_path": null, "outlet_id": 1, "created_at": "2026-04-17T01:01:21.525Z", "legal_name": "Hotel Webline", "updated_at": "2026-04-17T01:01:21.525Z", "property_name": "Hotel Webline", "contact_person": "AJAY"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:31:21.534
4	1	1	NUMBERING_SETTINGS	CREATE	numbering_settings	1	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:32:04.923
5	1	1	NUMBERING_SETTINGS	CREATE	numbering_settings	2	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:32:04.978
6	1	1	NUMBERING_SETTINGS	CREATE	numbering_settings	3	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:32:04.986
7	1	1	STOCK_LOCATION	CREATE	stock_locations	1	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:32:51.149
8	1	1	STOCK_LOCATION	CREATE	stock_locations	2	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:32:58.925
9	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-17 06:40:10.999
10	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 06:06:15.086
11	2	2	AUTH	LOGIN	users	2	\N	{"username": "admin_OUTLET202604211138"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 06:10:14.583
12	2	2	SYSTEM_SETTINGS	CREATE	system_settings	2	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 06:10:24.614
13	2	2	AUTH	LOGIN	users	2	\N	{"username": "admin_OUTLET202604211138"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 06:10:50.769
14	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 10:56:32.488
15	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 11:01:31.443
16	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 11:22:44.591
17	1	1	SYSTEM_SETTINGS	UPDATE	system_settings	1	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 11:44:22.601
18	1	1	SYSTEM_SETTINGS	UPDATE	system_settings	1	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 11:44:23.665
19	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 12:08:58.842
20	1	1	PROPERTY_INFO	UPDATE	property_info	\N	\N	{"id": 1, "city": "Dehradun", "email": "pms@webline.in", "state": "Uttarakhand", "gst_no": "GSTIN", "mobile": "6395059482", "pan_no": "PAN", "address": "Dehradun", "fssai_no": "", "pin_code": "248001", "is_active": true, "logo_path": null, "outlet_id": 1, "created_at": "2026-04-17T01:01:21.525Z", "legal_name": "Hotel Webline", "updated_at": "2026-04-17T01:01:21.525Z", "property_name": "Hotel Webline", "contact_person": "AJAY"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 12:11:00.972
21	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 04:36:40.628
22	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 04:40:16.561
23	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 04:47:45.221
24	1	1	SYSTEM_SETTINGS	UPDATE	system_settings	1	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 05:08:15.106
25	1	1	SYSTEM_SETTINGS	UPDATE	system_settings	1	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 05:08:17.641
26	1	1	ITEM_MASTER	UPDATE	item_master	46	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 06:38:23.201
27	1	1	SUPPLIER_MASTER	BULK_IMPORT	supplier_master	\N	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 06:55:24.023
28	1	1	PURCHASE_ORDER	CREATE	purchase_orders	1	\N	{"items": [{"qty": 10, "tax": 5, "rate": 80, "unit": "Nos", "brand": "India Gate", "item_id": 202, "item_code": "ITM001", "item_name": "Basmati Rice", "department": ""}, {"qty": 20, "tax": 12, "rate": 10, "unit": "Nos", "brand": "Parle-G", "item_id": 219, "item_code": "ITM018", "item_name": "Biscuits", "department": ""}], "po_no": "PO-1-26", "po_date": "2026-04-23T12:25:35.512823", "manual_no": "", "supplier_id": 3}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 06:55:53.725
29	1	1	request_item	CREATE_REQUEST	request_headers	1	\N	{"id": 1, "status": "OPEN", "outlet_id": 1, "created_at": "2026-04-23T01:26:39.351Z", "created_by": null, "department": "BAR", "request_no": "REQ-1", "request_date": "2026-04-23", "approval_status": "PENDING", "open_request_no": "REQ-1"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 06:56:39.368
30	1	1	RECEIVING	CREATE	goods_receipts	1	\N	{"items": [{"qty": 10, "tax": 5, "code": "ITM001", "name": "Basmati Rice", "rate": 80, "unit": "Nos", "brand": "India Gate", "status": "CLOSED", "item_id": "202", "expiry_date": "2026-04-23"}, {"qty": 20, "tax": 12, "code": "ITM018", "name": "Biscuits", "rate": 10, "unit": "Nos", "brand": "Parle-G", "status": "CLOSED", "item_id": "219", "expiry_date": "2026-04-23"}], "po_no": 1, "grn_no": "REC-1-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 3, "receipt_date": "2026-04-23T12:27:06.002646", "supplier_bill_no": "0"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 06:57:13.936
31	1	1	ISSUE	CREATE	issue_headers	1	\N	{"id": 1, "status": "CLOSED", "issue_no": "INT-1-26", "indent_no": "INT-1-26", "outlet_id": 1, "created_by": null, "department": "BAR", "issue_date": "2026-04-23", "issue_type": "Internal", "open_request_no": "1"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 06:57:25.219
32	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 07:09:40.965
33	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 07:33:08.044
34	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202604171159"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 07:33:36.789
\.


--
-- Data for Name: brands; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.brands (id, outlet_id, brand_name, is_active, created_at, updated_at) FROM stdin;
1	1	India Gate	t	2026-04-23 06:37:36.486	2026-04-23 06:37:36.486
2	1	Aashirvaad	t	2026-04-23 06:37:36.665	2026-04-23 06:37:36.665
3	1	Madhur	t	2026-04-23 06:37:36.731	2026-04-23 06:37:36.731
4	1	Tata	t	2026-04-23 06:37:36.742	2026-04-23 06:37:36.742
5	1	Everest	t	2026-04-23 06:37:36.751	2026-04-23 06:37:36.751
6	1	Catch	t	2026-04-23 06:37:36.765	2026-04-23 06:37:36.765
7	1	MDH	t	2026-04-23 06:37:36.77	2026-04-23 06:37:36.77
8	1	Fortune	t	2026-04-23 06:37:36.776	2026-04-23 06:37:36.776
9	1	Dhara	t	2026-04-23 06:37:36.788	2026-04-23 06:37:36.788
10	1	Amul	t	2026-04-23 06:37:36.793	2026-04-23 06:37:36.793
11	1	Britannia	t	2026-04-23 06:37:36.809	2026-04-23 06:37:36.809
12	1	Mother Dairy	t	2026-04-23 06:37:36.822	2026-04-23 06:37:36.822
13	1	Harvest	t	2026-04-23 06:37:36.84	2026-04-23 06:37:36.84
14	1	Parle-G	t	2026-04-23 06:37:36.846	2026-04-23 06:37:36.846
15	1	Haldiram	t	2026-04-23 06:37:36.856	2026-04-23 06:37:36.856
16	1	Lays	t	2026-04-23 06:37:36.863	2026-04-23 06:37:36.863
17	1	Coca-Cola	t	2026-04-23 06:37:36.87	2026-04-23 06:37:36.87
18	1	Real	t	2026-04-23 06:37:36.88	2026-04-23 06:37:36.88
19	1	Tata Tea	t	2026-04-23 06:37:36.887	2026-04-23 06:37:36.887
20	1	Nescafe	t	2026-04-23 06:37:36.894	2026-04-23 06:37:36.894
21	1	Bisleri	t	2026-04-23 06:37:36.901	2026-04-23 06:37:36.901
22	1	Local	t	2026-04-23 06:37:36.909	2026-04-23 06:37:36.909
23	1	Fresh	t	2026-04-23 06:37:36.917	2026-04-23 06:37:36.917
24	1	Colgate	t	2026-04-23 06:37:36.936	2026-04-23 06:37:36.936
25	1	Lux	t	2026-04-23 06:37:36.945	2026-04-23 06:37:36.945
26	1	Clinic Plus	t	2026-04-23 06:37:36.954	2026-04-23 06:37:36.954
27	1	Parachute	t	2026-04-23 06:37:36.961	2026-04-23 06:37:36.961
28	1	Himalaya	t	2026-04-23 06:37:36.965	2026-04-23 06:37:36.965
29	1	Surf Excel	t	2026-04-23 06:37:36.977	2026-04-23 06:37:36.977
30	1	Vim	t	2026-04-23 06:37:36.987	2026-04-23 06:37:36.987
31	1	Lizol	t	2026-04-23 06:37:36.994	2026-04-23 06:37:36.994
32	1	Harpic	t	2026-04-23 06:37:37.001	2026-04-23 06:37:37.001
33	1	Odonil	t	2026-04-23 06:37:37.008	2026-04-23 06:37:37.008
34	1	Classmate	t	2026-04-23 06:37:37.014	2026-04-23 06:37:37.014
35	1	Reynolds	t	2026-04-23 06:37:37.024	2026-04-23 06:37:37.024
36	1	Nataraj	t	2026-04-23 06:37:37.031	2026-04-23 06:37:37.031
37	1	Apsara	t	2026-04-23 06:37:37.036	2026-04-23 06:37:37.036
38	1	JK	t	2026-04-23 06:37:37.042	2026-04-23 06:37:37.042
39	1	Kangaro	t	2026-04-23 06:37:37.046	2026-04-23 06:37:37.046
40	1	Fevicol	t	2026-04-23 06:37:37.054	2026-04-23 06:37:37.054
41	1	Camlin	t	2026-04-23 06:37:37.059	2026-04-23 06:37:37.059
\.


--
-- Data for Name: damage_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.damage_headers (id, outlet_id, damage_no, damage_date, total_value, status, created_by, created_at, approval_status) FROM stdin;
\.


--
-- Data for Name: damage_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.damage_items (id, damage_id, item_id, qty, rate, remarks, amount, created_at) FROM stdin;
\.


--
-- Data for Name: goods_receipt_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.goods_receipt_items (id, grn_id, item_code, item_name, brand, unit, qty, rate, tax, amount, gst_amount, expiry_date, item_id, status) FROM stdin;
1	1	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	5.00	800.00	40.00	2026-04-23	202	CLOSED
2	1	ITM018	Biscuits	Parle-G	Nos	20.00	10.00	12.00	200.00	24.00	2026-04-23	219	CLOSED
\.


--
-- Data for Name: goods_receipts; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.goods_receipts (id, outlet_id, grn_no, manual_no, po_no, supplier_id, receipt_date, supplier_bill_no, total_amount, total_gst, net_amount, status, created_by, created_at, updated_at) FROM stdin;
1	1	REC-1-26	1276	1	3	2026-04-23	0	1000.00	64.00	1064.00	CLOSED	\N	2026-04-23 06:57:13.865	2026-04-23 06:57:13.865
\.


--
-- Data for Name: issue_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.issue_headers (id, outlet_id, issue_no, department, indent_no, issue_type, issue_date, open_request_no, status, created_by, created_at) FROM stdin;
1	1	INT-1-26	BAR	INT-1-26	Internal	2026-04-23	1	CLOSED	\N	2026-04-23 06:57:25.155886
\.


--
-- Data for Name: issue_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.issue_items (id, issue_id, item_id, qty, rate, tax, amount, created_at, item_code, status) FROM stdin;
1	1	213	20.00	55.00	12.00	\N	2026-04-23 06:57:25.155886	ITM012	CLOSED
2	1	247	10.00	250.00	12.00	\N	2026-04-23 06:57:25.155886	ITM046	CLOSED
\.


--
-- Data for Name: item_groups; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.item_groups (id, outlet_id, group_name, is_active, created_at, updated_at) FROM stdin;
1	1	Food Grains	t	2026-04-23 06:37:36.639	2026-04-23 06:37:36.639
2	1	Spices	t	2026-04-23 06:37:36.756	2026-04-23 06:37:36.756
3	1	Grocery	t	2026-04-23 06:37:36.78	2026-04-23 06:37:36.78
4	1	Dairy	t	2026-04-23 06:37:36.796	2026-04-23 06:37:36.796
5	1	Bakery	t	2026-04-23 06:37:36.831	2026-04-23 06:37:36.831
6	1	Snacks	t	2026-04-23 06:37:36.849	2026-04-23 06:37:36.849
7	1	Beverage	t	2026-04-23 06:37:36.873	2026-04-23 06:37:36.873
8	1	Poultry	t	2026-04-23 06:37:36.911	2026-04-23 06:37:36.911
9	1	Meat	t	2026-04-23 06:37:36.92	2026-04-23 06:37:36.92
10	1	Personal Care	t	2026-04-23 06:37:36.939	2026-04-23 06:37:36.939
11	1	Cleaning	t	2026-04-23 06:37:36.979	2026-04-23 06:37:36.979
12	1	Stationery	t	2026-04-23 06:37:37.017	2026-04-23 06:37:37.017
\.


--
-- Data for Name: item_master; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.item_master (id, outlet_id, item_code, item_name, item_group, sub_category, brand, unit, rate, opening_balance, min_level, max_level, stockable, is_active, group_id, subcategory_id, brand_id, created_at, updated_at, tax) FROM stdin;
202	1	ITM001	Basmati Rice	Food Grains	Rice	India Gate	Nos	80.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.248	2026-04-23 06:51:23.248	5
203	1	ITM002	Wheat Flour	Food Grains	Atta	Aashirvaad	Nos	45.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.254	2026-04-23 06:51:23.254	5
204	1	ITM003	Sugar	Food Grains	Sweetener	Madhur	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.258	2026-04-23 06:51:23.259	5
205	1	ITM004	Salt	Food Grains	Spices	Tata	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.263	2026-04-23 06:51:23.263	5
206	1	ITM005	Turmeric Powder	Spices	Masala	Everest	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.268	2026-04-23 06:51:23.268	5
207	1	ITM006	Red Chilli Powder	Spices	Masala	Catch	Nos	70.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.272	2026-04-23 06:51:23.272	5
208	1	ITM007	Coriander Powder	Spices	Masala	MDH	Nos	65.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.276	2026-04-23 06:51:23.276	5
209	1	ITM008	Garam Masala	Spices	Masala	Everest	Nos	90.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.277	2026-04-23 06:51:23.277	5
210	1	ITM009	Cooking Oil	Grocery	Oil	Fortune	Nos	150.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.283	2026-04-23 06:51:23.283	5
211	1	ITM010	Mustard Oil	Grocery	Oil	Dhara	Nos	170.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.289	2026-04-23 06:51:23.289	5
212	1	ITM011	Milk 1L	Dairy	Milk	Amul	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.295	2026-04-23 06:51:23.295	5
213	1	ITM012	Butter	Dairy	Butter	Amul	Nos	55.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.297	2026-04-23 06:51:23.298	12
214	1	ITM013	Cheese	Dairy	Cheese	Britannia	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.302	2026-04-23 06:51:23.302	12
215	1	ITM014	Paneer	Dairy	Paneer	Amul	Nos	80.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.305	2026-04-23 06:51:23.305	5
216	1	ITM015	Curd	Dairy	Curd	Mother Dairy	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.31	2026-04-23 06:51:23.31	5
217	1	ITM016	Bread	Bakery	Bread	Britannia	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.314	2026-04-23 06:51:23.314	5
218	1	ITM017	Brown Bread	Bakery	Bread	Harvest	Nos	45.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.317	2026-04-23 06:51:23.317	5
219	1	ITM018	Biscuits	Snacks	Biscuits	Parle-G	Nos	10.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.322	2026-04-23 06:51:23.322	12
220	1	ITM019	Namkeen	Snacks	Namkeen	Haldiram	Nos	30.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.326	2026-04-23 06:51:23.326	12
221	1	ITM020	Chips	Snacks	Chips	Lays	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.33	2026-04-23 06:51:23.33	12
222	1	ITM021	Soft Drink	Beverage	Cold Drink	Coca-Cola	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.335	2026-04-23 06:51:23.335	28
223	1	ITM022	Juice	Beverage	Juice	Real	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.339	2026-04-23 06:51:23.34	12
224	1	ITM023	Tea	Beverage	Tea	Tata Tea	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.343	2026-04-23 06:51:23.343	5
225	1	ITM024	Coffee	Beverage	Coffee	Nescafe	Nos	300.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.347	2026-04-23 06:51:23.347	12
226	1	ITM025	Mineral Water	Beverage	Water	Bisleri	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.351	2026-04-23 06:51:23.351	5
227	1	ITM026	Eggs	Poultry	Egg	Local	Nos	6.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.356	2026-04-23 06:51:23.356	0
228	1	ITM027	Chicken	Meat	Poultry	Fresh	Nos	220.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.361	2026-04-23 06:51:23.361	5
229	1	ITM028	Mutton	Meat	Red Meat	Fresh	Nos	650.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.365	2026-04-23 06:51:23.365	5
230	1	ITM029	Fish	Meat	Seafood	Fresh	Nos	300.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.369	2026-04-23 06:51:23.369	5
231	1	ITM030	Toothpaste	Personal Care	Oral	Colgate	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.375	2026-04-23 06:51:23.375	18
232	1	ITM031	Soap	Personal Care	Bath	Lux	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.379	2026-04-23 06:51:23.379	18
233	1	ITM032	Shampoo	Personal Care	Hair	Clinic Plus	Nos	150.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.385	2026-04-23 06:51:23.385	18
234	1	ITM033	Hair Oil	Personal Care	Hair	Parachute	Nos	140.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.388	2026-04-23 06:51:23.388	18
235	1	ITM034	Face Wash	Personal Care	Skin	Himalaya	Nos	130.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.406	2026-04-23 06:51:23.406	18
236	1	ITM035	Detergent Powder	Cleaning	Laundry	Surf Excel	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.411	2026-04-23 06:51:23.411	18
237	1	ITM036	Dishwash Liquid	Cleaning	Utensils	Vim	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.417	2026-04-23 06:51:23.417	18
238	1	ITM037	Floor Cleaner	Cleaning	Home	Lizol	Nos	180.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.422	2026-04-23 06:51:23.422	18
239	1	ITM038	Toilet Cleaner	Cleaning	Bathroom	Harpic	Nos	95.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.426	2026-04-23 06:51:23.426	18
240	1	ITM039	Room Freshener	Cleaning	Home	Odonil	Nos	110.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.43	2026-04-23 06:51:23.43	18
241	1	ITM040	Phenyl	Cleaning	Home	Local	Nos	90.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.433	2026-04-23 06:51:23.433	18
242	1	ITM041	Notebook	Stationery	Paper	Classmate	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.439	2026-04-23 06:51:23.439	12
243	1	ITM042	Pen	Stationery	Writing	Reynolds	Nos	10.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.443	2026-04-23 06:51:23.443	12
244	1	ITM043	Pencil	Stationery	Writing	Nataraj	Nos	5.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.448	2026-04-23 06:51:23.448	12
245	1	ITM044	Eraser	Stationery	Writing	Apsara	Nos	3.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.45	2026-04-23 06:51:23.45	12
246	1	ITM045	Sharpener	Stationery	Writing	Apsara	Nos	5.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.452	2026-04-23 06:51:23.452	12
247	1	ITM046	A4 Paper	Stationery	Paper	JK	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.455	2026-04-23 06:51:23.455	12
248	1	ITM047	Stapler	Stationery	Office	Kangaro	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.459	2026-04-23 06:51:23.459	18
249	1	ITM048	Stapler Pins	Stationery	Office	Kangaro	Nos	30.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.461	2026-04-23 06:51:23.461	18
250	1	ITM049	Glue	Stationery	Office	Fevicol	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.464	2026-04-23 06:51:23.464	18
251	1	ITM050	Marker	Stationery	Writing	Camlin	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 06:51:23.468	2026-04-23 06:51:23.468	18
\.


--
-- Data for Name: item_subcategories; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.item_subcategories (id, outlet_id, group_id, subcategory_name, is_active, created_at, updated_at) FROM stdin;
1	1	1	Rice	t	2026-04-23 06:37:36.645	2026-04-23 06:37:36.645
2	1	1	Atta	t	2026-04-23 06:37:36.721	2026-04-23 06:37:36.721
3	1	1	Sweetener	t	2026-04-23 06:37:36.735	2026-04-23 06:37:36.735
4	1	1	Spices	t	2026-04-23 06:37:36.745	2026-04-23 06:37:36.745
5	1	2	Masala	t	2026-04-23 06:37:36.759	2026-04-23 06:37:36.759
6	1	3	Oil	t	2026-04-23 06:37:36.783	2026-04-23 06:37:36.783
7	1	4	Milk	t	2026-04-23 06:37:36.799	2026-04-23 06:37:36.799
8	1	4	Butter	t	2026-04-23 06:37:36.804	2026-04-23 06:37:36.804
9	1	4	Cheese	t	2026-04-23 06:37:36.812	2026-04-23 06:37:36.812
10	1	4	Paneer	t	2026-04-23 06:37:36.817	2026-04-23 06:37:36.817
11	1	4	Curd	t	2026-04-23 06:37:36.825	2026-04-23 06:37:36.825
12	1	5	Bread	t	2026-04-23 06:37:36.834	2026-04-23 06:37:36.834
13	1	6	Biscuits	t	2026-04-23 06:37:36.852	2026-04-23 06:37:36.852
14	1	6	Namkeen	t	2026-04-23 06:37:36.859	2026-04-23 06:37:36.859
15	1	6	Chips	t	2026-04-23 06:37:36.866	2026-04-23 06:37:36.866
16	1	7	Cold Drink	t	2026-04-23 06:37:36.876	2026-04-23 06:37:36.876
17	1	7	Juice	t	2026-04-23 06:37:36.883	2026-04-23 06:37:36.883
18	1	7	Tea	t	2026-04-23 06:37:36.89	2026-04-23 06:37:36.89
19	1	7	Coffee	t	2026-04-23 06:37:36.897	2026-04-23 06:37:36.897
20	1	7	Water	t	2026-04-23 06:37:36.904	2026-04-23 06:37:36.904
21	1	8	Egg	t	2026-04-23 06:37:36.913	2026-04-23 06:37:36.913
22	1	9	Poultry	t	2026-04-23 06:37:36.922	2026-04-23 06:37:36.922
23	1	9	Red Meat	t	2026-04-23 06:37:36.926	2026-04-23 06:37:36.926
24	1	9	Seafood	t	2026-04-23 06:37:36.931	2026-04-23 06:37:36.931
25	1	10	Oral	t	2026-04-23 06:37:36.941	2026-04-23 06:37:36.941
26	1	10	Bath	t	2026-04-23 06:37:36.95	2026-04-23 06:37:36.95
27	1	10	Hair	t	2026-04-23 06:37:36.957	2026-04-23 06:37:36.957
28	1	10	Skin	t	2026-04-23 06:37:36.968	2026-04-23 06:37:36.968
29	1	11	Laundry	t	2026-04-23 06:37:36.982	2026-04-23 06:37:36.982
30	1	11	Utensils	t	2026-04-23 06:37:36.989	2026-04-23 06:37:36.989
31	1	11	Home	t	2026-04-23 06:37:36.997	2026-04-23 06:37:36.997
32	1	11	Bathroom	t	2026-04-23 06:37:37.004	2026-04-23 06:37:37.004
33	1	12	Paper	t	2026-04-23 06:37:37.019	2026-04-23 06:37:37.019
34	1	12	Writing	t	2026-04-23 06:37:37.026	2026-04-23 06:37:37.026
35	1	12	Office	t	2026-04-23 06:37:37.049	2026-04-23 06:37:37.049
\.


--
-- Data for Name: numbering_settings; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.numbering_settings (id, outlet_id, module, start_date, start_no, prefix, postfix, last_used_no, created_at, updated_at) FROM stdin;
1	1	PO	2026-01-01	1	PO-	-26	0	2026-04-17 06:32:04.917	2026-04-17 06:32:04.917
2	1	RECEIVING	2026-01-01	1	REC-	-26	0	2026-04-17 06:32:04.974	2026-04-17 06:32:04.974
3	1	INDENT	2026-01-01	1	INT-	-26	0	2026-04-17 06:32:04.984	2026-04-17 06:32:04.984
\.


--
-- Data for Name: outlets; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.outlets (id, outlet_code, outlet_name, outlet_type, contact_email, contact_phone, recovery_pin_hash, tax_id, is_active, created_at, updated_at) FROM stdin;
1	OUTLET202604171159	hotel xyz	STORE	pms@webline.in		$2b$10$KGPuu.f6Y/s18ly34PtgfeiVqZrXs5gdIvVJVOPTJhrF.XcKivOTK		t	2026-04-17 06:29:51.339	2026-04-17 06:29:51.339
2	OUTLET202604211138	Hotel xyz	STORE	pms@webline.in		$2b$10$/ltle4DfnNN2jGkzduCHSOpD92QudNxT5/AyTl/nv/aGSlLlNVpCW		t	2026-04-21 06:09:31.761	2026-04-21 06:09:31.761
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.permissions (id, perm_key, perm_label) FROM stdin;
\.


--
-- Data for Name: property_info; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.property_info (id, outlet_id, property_name, legal_name, address, city, state, pin_code, contact_person, mobile, email, gst_no, pan_no, fssai_no, logo_path, is_active, created_at, updated_at) FROM stdin;
1	1	Hotel Webline	Hotel Webline	Dehradun	Dehradun	Uttarakhand	248001	AJAY	6395059482	pms@webline.in	GSTIN	PAN		\N	t	2026-04-17 06:31:21.525	2026-04-17 06:31:21.525
\.


--
-- Data for Name: purchase_order_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.purchase_order_items (id, po_id, item_id, item_code, item_name, brand, unit, qty, rate, amount, department, tax, status) FROM stdin;
1	1	202	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	800.00		5	CLOSED
2	1	219	ITM018	Biscuits	Parle-G	Nos	20.00	10.00	200.00		12	CLOSED
\.


--
-- Data for Name: purchase_orders; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.purchase_orders (id, outlet_id, po_no, manual_no, supplier_id, po_date, total_amount, status, created_by, created_at, updated_at, approval_status) FROM stdin;
1	1	PO-1-26		3	2026-04-23	1000.00	CLOSED	1	2026-04-23 06:55:53.677	2026-04-23 06:57:13.934	APPROVED
\.


--
-- Data for Name: request_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.request_headers (id, request_no, department, request_date, open_request_no, status, outlet_id, created_by, created_at, approval_status) FROM stdin;
1	REQ-1	BAR	2026-04-23	REQ-1	CLOSED	1	\N	2026-04-23 06:56:39.351	APPROVED
\.


--
-- Data for Name: request_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.request_items (id, request_id, item_id, item_code, qty, rate, tax, status) FROM stdin;
2	1	213	ITM012	20.00	55.00	12	CLOSED
1	1	247	ITM046	10.00	250.00	12	CLOSED
\.


--
-- Data for Name: return_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.return_headers (id, return_no, issue_id, return_date, outlet_id, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: return_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.return_items (id, return_id, issue_item_id, item_id, qty, rate) FROM stdin;
\.


--
-- Data for Name: schema_version; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.schema_version (version, applied_at) FROM stdin;
1	2026-04-17 05:21:48.458796
3	2026-04-17 05:21:48.46708
4	2026-04-17 05:21:48.471218
6	2026-04-17 05:21:48.476345
7	2026-04-17 05:21:48.485036
8	2026-04-17 05:21:48.493752
9	2026-04-17 05:21:48.511977
10	2026-04-17 06:29:05.8377
\.


--
-- Data for Name: stock_ledger; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.stock_ledger (id, outlet_id, item_code, txn_date, txn_type, ref_no, qty_in, qty_out, balance, created_at) FROM stdin;
1	1	ITM001	2026-04-23	IN	REC-1-26	10.00	0.00	60.00	2026-04-23 06:57:13.902
2	1	ITM018	2026-04-23	IN	REC-1-26	20.00	0.00	70.00	2026-04-23 06:57:13.917
3	1	ITM012	2026-04-23	ISSUE	INT-1-26	0.00	20.00	30.00	2026-04-23 06:57:25.175
4	1	ITM046	2026-04-23	ISSUE	INT-1-26	0.00	10.00	40.00	2026-04-23 06:57:25.209
\.


--
-- Data for Name: stock_locations; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.stock_locations (id, outlet_id, location_code, location_name, description, is_active, created_at, updated_at) FROM stdin;
1	1	LOC1	KITCHEN	KITCHEN	t	2026-04-17 06:32:51.095	2026-04-17 06:32:51.095
2	1	LOC2	BAR	BAR	t	2026-04-17 06:32:58.918	2026-04-17 06:32:58.918
\.


--
-- Data for Name: supplier_bills; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.supplier_bills (id, outlet_id, supplier_id, bill_no, bill_date, bill_amount, paid_amount, status, created_at, updated_at) FROM stdin;
1	1	3	0	2026-04-23	1064.00	0.00	UNPAID	2026-04-23 06:57:13.921	2026-04-23 06:57:13.921
\.


--
-- Data for Name: supplier_master; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.supplier_master (id, outlet_id, supplier_code, supplier_name, address, phone, is_active, tax_id_number, tax_id_type, tax_country_code, created_at, updated_at) FROM stdin;
1	1	SUP001	Sharma Traders	Mumbai, Maharashtra	9876543210	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
2	1	SUP002	Gupta Enterprises	Delhi	9812345678	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
3	1	SUP003	Agarwal Supplies	Jaipur, Rajasthan	9823456781	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
4	1	SUP004	Patel Distributors	Ahmedabad, Gujarat	9898765432	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
5	1	SUP005	Singh & Sons	Lucknow, Uttar Pradesh	9834567890	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
6	1	SUP006	Reddy Traders	Hyderabad, Telangana	9845678901	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
7	1	SUP007	Nair Agencies	Kochi, Kerala	9856789012	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
8	1	SUP008	Iyer Suppliers	Chennai, Tamil Nadu	9867890123	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
9	1	SUP009	Khan Enterprises	Bhopal, Madhya Pradesh	9878901234	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
10	1	SUP010	Das & Co	Kolkata, West Bengal	9889012345	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
11	1	SUP011	Mehta Trading Co	Surat, Gujarat	9890123456	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
12	1	SUP012	Choudhary Traders	Jodhpur, Rajasthan	9801234567	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
13	1	SUP013	Yadav Suppliers	Patna, Bihar	9813456789	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
14	1	SUP014	Mishra Enterprises	Varanasi, Uttar Pradesh	9824567890	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
15	1	SUP015	Jain Distributors	Indore, Madhya Pradesh	9835678901	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
16	1	SUP016	Kapoor & Sons	Ludhiana, Punjab	9846789012	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
17	1	SUP017	Verma Agencies	Kanpur, Uttar Pradesh	9857890123	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
18	1	SUP018	Banerjee Traders	Howrah, West Bengal	9868901234	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
19	1	SUP019	Pillai Supplies	Trivandrum, Kerala	9879012345	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
20	1	SUP020	Shetty Distributors	Mangalore, Karnataka	9880123456	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
21	1	SUP021	Goswami Traders	Guwahati, Assam	9891234567	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
22	1	SUP022	Dutta Enterprises	Siliguri, West Bengal	9802345678	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
23	1	SUP023	Rajput Suppliers	Udaipur, Rajasthan	9814567890	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
24	1	SUP024	Thakur & Co	Shimla, Himachal Pradesh	9825678901	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
25	1	SUP025	Saxena Agencies	Noida, Uttar Pradesh	9836789012	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
26	1	SUP026	Tiwari Traders	Allahabad, Uttar Pradesh	9847890123	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
27	1	SUP027	Malik Enterprises	Gurgaon, Haryana	9858901234	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
28	1	SUP028	Bansal Distributors	Panipat, Haryana	9869012345	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
29	1	SUP029	Soni Traders	Nagpur, Maharashtra	9870123456	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
30	1	SUP030	Kulkarni Supplies	Pune, Maharashtra	9881234567	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
31	1	SUP031	Naidu Enterprises	Vijayawada, Andhra Pradesh	9892345678	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
32	1	SUP032	Gowda Traders	Mysore, Karnataka	9803456789	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
33	1	SUP033	Bora Suppliers	Shillong, Meghalaya	9815678901	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
34	1	SUP034	Paul & Sons	Agartala, Tripura	9826789012	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
35	1	SUP035	Ali Traders	Srinagar, Jammu & Kashmir	9837890123	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
36	1	SUP036	Qureshi Enterprises	Aligarh, Uttar Pradesh	9848901234	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
37	1	SUP037	Ansari Suppliers	Meerut, Uttar Pradesh	9859012345	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
38	1	SUP038	Kamble Traders	Solapur, Maharashtra	9860123456	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
39	1	SUP039	Pawar Agencies	Nashik, Maharashtra	9871234567	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
40	1	SUP040	Jadhav Enterprises	Kolhapur, Maharashtra	9882345678	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
41	1	SUP041	Rathore Traders	Bikaner, Rajasthan	9893456789	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
42	1	SUP042	Sen Distributors	Durgapur, West Bengal	9804567890	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
43	1	SUP043	Chatterjee Suppliers	Asansol, West Bengal	9816789012	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
44	1	SUP044	Deshmukh Traders	Aurangabad, Maharashtra	9827890123	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
45	1	SUP045	Hegde Enterprises	Udupi, Karnataka	9838901234	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
46	1	SUP046	Khatri Suppliers	Rajkot, Gujarat	9849012345	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
47	1	SUP047	Modi Traders	Vadodara, Gujarat	9850123456	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
48	1	SUP048	Bisht Agencies	Dehradun, Uttarakhand	9861234567	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
49	1	SUP049	Rawat Enterprises	Haridwar, Uttarakhand	9872345678	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
50	1	SUP050	Sahu Traders	Raipur, Chhattisgarh	9883456789	t	\N	\N	\N	2026-04-23 06:55:23.995	2026-04-23 06:55:23.995
\.


--
-- Data for Name: supplier_payments; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.supplier_payments (id, outlet_id, supplier_id, bill_id, payment_date, amount, payment_mode, reference_no, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: supplier_return_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.supplier_return_headers (id, return_no, grn_id, supplier_id, return_date, outlet_id, status, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: supplier_return_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.supplier_return_items (id, return_id, grn_item_id, item_id, item_code, qty, rate, remarks) FROM stdin;
\.


--
-- Data for Name: system_notifications; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.system_notifications (id, outlet_id, module, title, message, type, entity_id, is_read, created_at) FROM stdin;
2	1	REQUEST	New Item Request	Request #1 created	INFO	1	t	2026-04-23 06:56:39.366
1	1	PURCHASE	New Purchase Order	PO #1 created	INFO	1	t	2026-04-23 06:55:53.722
4	1	PURCHASE	PO APPROVED	PO #1 approved	SUCCESS	1	t	2026-04-23 06:57:03.448
3	1	REQUEST	Request APPROVED	Request #1 approved	SUCCESS	1	t	2026-04-23 06:56:58.437
\.


--
-- Data for Name: system_settings; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.system_settings (id, outlet_id, auto_reorder, allow_negative_stock, damage_approval_required, enable_audit_log, auto_print_on_save, created_at, updated_at, is_cloud_enabled) FROM stdin;
2	2	t	f	t	t	f	2026-04-21 06:10:24.606	2026-04-21 06:10:24.606	t
1	1	t	f	t	t	f	2026-04-17 06:30:35.036	2026-04-23 05:08:17.626	t
\.


--
-- Data for Name: user_permissions; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.user_permissions (id, user_id, perm_key) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.users (id, outlet_id, username, password_hash, full_name, mobile, role, is_active, last_login, reset_token, reset_token_expires, contact_email, created_at, updated_at) FROM stdin;
2	2	admin_OUTLET202604211138	$2b$10$vguwy6AcnjD/LB1Vk2Db.OlqmYDRJEK8EjFHkLtc2xPopG.Zx33Xq	System Admin		ADMIN	t	2026-04-21 06:10:50.773	\N	\N	pms@webline.in	2026-04-21 06:09:31.897	2026-04-21 06:10:50.773
1	1	admin_OUTLET202604171159	$2b$10$1ZVIEt9wi0FnEMvk5.SIjeAqaVtAEXgB5CVkE83NI82WzxKXnYqy.	System Admin		ADMIN	t	2026-04-23 07:33:36.803	\N	\N	pms@webline.in	2026-04-17 06:29:51.462	2026-04-23 07:33:36.803
\.


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 34, true);


--
-- Name: brands_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.brands_id_seq', 41, true);


--
-- Name: damage_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.damage_headers_id_seq', 1, false);


--
-- Name: damage_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.damage_items_id_seq', 1, false);


--
-- Name: goods_receipt_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.goods_receipt_items_id_seq', 2, true);


--
-- Name: goods_receipts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.goods_receipts_id_seq', 1, true);


--
-- Name: issue_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.issue_headers_id_seq', 1, true);


--
-- Name: issue_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.issue_items_id_seq', 2, true);


--
-- Name: item_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.item_groups_id_seq', 12, true);


--
-- Name: item_master_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.item_master_id_seq', 251, true);


--
-- Name: item_subcategories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.item_subcategories_id_seq', 35, true);


--
-- Name: numbering_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.numbering_settings_id_seq', 3, true);


--
-- Name: outlets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.outlets_id_seq', 2, true);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.permissions_id_seq', 1, false);


--
-- Name: property_info_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.property_info_id_seq', 1, true);


--
-- Name: purchase_order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.purchase_order_items_id_seq', 2, true);


--
-- Name: purchase_orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.purchase_orders_id_seq', 1, true);


--
-- Name: request_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.request_headers_id_seq', 1, true);


--
-- Name: request_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.request_items_id_seq', 2, true);


--
-- Name: return_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.return_headers_id_seq', 1, false);


--
-- Name: return_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.return_items_id_seq', 1, false);


--
-- Name: stock_ledger_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.stock_ledger_id_seq', 4, true);


--
-- Name: stock_locations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.stock_locations_id_seq', 2, true);


--
-- Name: supplier_bills_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_bills_id_seq', 1, true);


--
-- Name: supplier_master_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_master_id_seq', 50, true);


--
-- Name: supplier_payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_payments_id_seq', 1, false);


--
-- Name: supplier_return_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_return_headers_id_seq', 1, false);


--
-- Name: supplier_return_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_return_items_id_seq', 1, false);


--
-- Name: system_notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.system_notifications_id_seq', 4, true);


--
-- Name: system_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.system_settings_id_seq', 6, true);


--
-- Name: user_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.user_permissions_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.users_id_seq', 2, true);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: brands brands_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_pkey PRIMARY KEY (id);


--
-- Name: damage_headers damage_headers_damage_no_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.damage_headers
    ADD CONSTRAINT damage_headers_damage_no_key UNIQUE (damage_no);


--
-- Name: damage_headers damage_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.damage_headers
    ADD CONSTRAINT damage_headers_pkey PRIMARY KEY (id);


--
-- Name: damage_items damage_items_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.damage_items
    ADD CONSTRAINT damage_items_pkey PRIMARY KEY (id);


--
-- Name: goods_receipt_items goods_receipt_items_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_pkey PRIMARY KEY (id);


--
-- Name: goods_receipts goods_receipts_grn_no_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_grn_no_key UNIQUE (grn_no);


--
-- Name: goods_receipts goods_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_pkey PRIMARY KEY (id);


--
-- Name: issue_headers issue_headers_issue_no_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.issue_headers
    ADD CONSTRAINT issue_headers_issue_no_key UNIQUE (issue_no);


--
-- Name: issue_headers issue_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.issue_headers
    ADD CONSTRAINT issue_headers_pkey PRIMARY KEY (id);


--
-- Name: issue_items issue_items_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.issue_items
    ADD CONSTRAINT issue_items_pkey PRIMARY KEY (id);


--
-- Name: item_groups item_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_groups
    ADD CONSTRAINT item_groups_pkey PRIMARY KEY (id);


--
-- Name: item_master item_master_outlet_id_item_code_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_outlet_id_item_code_key UNIQUE (outlet_id, item_code);


--
-- Name: item_master item_master_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_pkey PRIMARY KEY (id);


--
-- Name: item_subcategories item_subcategories_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_subcategories
    ADD CONSTRAINT item_subcategories_pkey PRIMARY KEY (id);


--
-- Name: numbering_settings numbering_settings_outlet_id_module_start_date_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.numbering_settings
    ADD CONSTRAINT numbering_settings_outlet_id_module_start_date_key UNIQUE (outlet_id, module, start_date);


--
-- Name: numbering_settings numbering_settings_outlet_module_date_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.numbering_settings
    ADD CONSTRAINT numbering_settings_outlet_module_date_key UNIQUE (outlet_id, module, start_date);


--
-- Name: numbering_settings numbering_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.numbering_settings
    ADD CONSTRAINT numbering_settings_pkey PRIMARY KEY (id);


--
-- Name: outlets outlets_outlet_code_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.outlets
    ADD CONSTRAINT outlets_outlet_code_key UNIQUE (outlet_code);


--
-- Name: outlets outlets_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.outlets
    ADD CONSTRAINT outlets_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_perm_key_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_perm_key_key UNIQUE (perm_key);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: property_info property_info_outlet_id_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.property_info
    ADD CONSTRAINT property_info_outlet_id_key UNIQUE (outlet_id);


--
-- Name: property_info property_info_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.property_info
    ADD CONSTRAINT property_info_pkey PRIMARY KEY (id);


--
-- Name: purchase_order_items purchase_order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_pkey PRIMARY KEY (id);


--
-- Name: purchase_orders purchase_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_pkey PRIMARY KEY (id);


--
-- Name: purchase_orders purchase_orders_po_no_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_po_no_key UNIQUE (po_no);


--
-- Name: request_headers request_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.request_headers
    ADD CONSTRAINT request_headers_pkey PRIMARY KEY (id);


--
-- Name: request_headers request_headers_request_no_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.request_headers
    ADD CONSTRAINT request_headers_request_no_key UNIQUE (request_no);


--
-- Name: request_items request_items_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_pkey PRIMARY KEY (id);


--
-- Name: return_headers return_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_headers
    ADD CONSTRAINT return_headers_pkey PRIMARY KEY (id);


--
-- Name: return_headers return_headers_return_no_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_headers
    ADD CONSTRAINT return_headers_return_no_key UNIQUE (return_no);


--
-- Name: return_items return_items_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_items
    ADD CONSTRAINT return_items_pkey PRIMARY KEY (id);


--
-- Name: schema_version schema_version_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.schema_version
    ADD CONSTRAINT schema_version_pkey PRIMARY KEY (version);


--
-- Name: stock_ledger stock_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.stock_ledger
    ADD CONSTRAINT stock_ledger_pkey PRIMARY KEY (id);


--
-- Name: stock_locations stock_locations_outlet_id_location_code_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.stock_locations
    ADD CONSTRAINT stock_locations_outlet_id_location_code_key UNIQUE (outlet_id, location_code);


--
-- Name: stock_locations stock_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.stock_locations
    ADD CONSTRAINT stock_locations_pkey PRIMARY KEY (id);


--
-- Name: supplier_bills supplier_bills_outlet_id_supplier_id_bill_no_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_bills
    ADD CONSTRAINT supplier_bills_outlet_id_supplier_id_bill_no_key UNIQUE (outlet_id, supplier_id, bill_no);


--
-- Name: supplier_bills supplier_bills_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_bills
    ADD CONSTRAINT supplier_bills_pkey PRIMARY KEY (id);


--
-- Name: supplier_master supplier_master_outlet_id_supplier_code_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_master
    ADD CONSTRAINT supplier_master_outlet_id_supplier_code_key UNIQUE (outlet_id, supplier_code);


--
-- Name: supplier_master supplier_master_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_master
    ADD CONSTRAINT supplier_master_pkey PRIMARY KEY (id);


--
-- Name: supplier_payments supplier_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_pkey PRIMARY KEY (id);


--
-- Name: supplier_return_headers supplier_return_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_headers
    ADD CONSTRAINT supplier_return_headers_pkey PRIMARY KEY (id);


--
-- Name: supplier_return_headers supplier_return_headers_return_no_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_headers
    ADD CONSTRAINT supplier_return_headers_return_no_key UNIQUE (return_no);


--
-- Name: supplier_return_items supplier_return_items_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_items
    ADD CONSTRAINT supplier_return_items_pkey PRIMARY KEY (id);


--
-- Name: system_notifications system_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.system_notifications
    ADD CONSTRAINT system_notifications_pkey PRIMARY KEY (id);


--
-- Name: system_settings system_settings_outlet_id_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_outlet_id_key UNIQUE (outlet_id);


--
-- Name: system_settings system_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_pkey PRIMARY KEY (id);


--
-- Name: user_permissions user_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.user_permissions
    ADD CONSTRAINT user_permissions_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: idx_audit_date; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE INDEX idx_audit_date ON public.audit_logs USING btree (created_at);


--
-- Name: idx_audit_module; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE INDEX idx_audit_module ON public.audit_logs USING btree (module);


--
-- Name: idx_audit_user; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE INDEX idx_audit_user ON public.audit_logs USING btree (user_id);


--
-- Name: item_master_is_active; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE INDEX item_master_is_active ON public.item_master USING btree (is_active);


--
-- Name: item_master_item_group; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE INDEX item_master_item_group ON public.item_master USING btree (item_group);


--
-- Name: item_master_item_name; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE INDEX item_master_item_name ON public.item_master USING btree (item_name);


--
-- Name: item_master_outlet_id_item_code; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE UNIQUE INDEX item_master_outlet_id_item_code ON public.item_master USING btree (outlet_id, item_code);


--
-- Name: item_master_sub_category; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE INDEX item_master_sub_category ON public.item_master USING btree (sub_category);


--
-- Name: numbering_settings_outlet_id_module_start_date; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE UNIQUE INDEX numbering_settings_outlet_id_module_start_date ON public.numbering_settings USING btree (outlet_id, module, start_date);


--
-- Name: system_settings_outlet_id; Type: INDEX; Schema: public; Owner: inv_admin
--

CREATE UNIQUE INDEX system_settings_outlet_id ON public.system_settings USING btree (outlet_id);


--
-- Name: audit_logs audit_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: damage_items damage_items_damage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.damage_items
    ADD CONSTRAINT damage_items_damage_id_fkey FOREIGN KEY (damage_id) REFERENCES public.damage_headers(id) ON DELETE CASCADE;


--
-- Name: damage_items damage_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.damage_items
    ADD CONSTRAINT damage_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: goods_receipt_items goods_receipt_items_grn_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_grn_id_fkey FOREIGN KEY (grn_id) REFERENCES public.goods_receipts(id) ON DELETE CASCADE;


--
-- Name: goods_receipt_items goods_receipt_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: goods_receipts goods_receipts_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: goods_receipts goods_receipts_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: issue_items issue_items_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.issue_items
    ADD CONSTRAINT issue_items_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.issue_headers(id) ON DELETE CASCADE;


--
-- Name: issue_items issue_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.issue_items
    ADD CONSTRAINT issue_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: item_master item_master_brand_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_brand_id_fkey FOREIGN KEY (brand_id) REFERENCES public.brands(id);


--
-- Name: item_master item_master_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.item_groups(id);


--
-- Name: item_master item_master_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: item_master item_master_subcategory_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_subcategory_id_fkey FOREIGN KEY (subcategory_id) REFERENCES public.item_subcategories(id);


--
-- Name: item_subcategories item_subcategories_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.item_subcategories
    ADD CONSTRAINT item_subcategories_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.item_groups(id);


--
-- Name: numbering_settings numbering_settings_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.numbering_settings
    ADD CONSTRAINT numbering_settings_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: property_info property_info_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.property_info
    ADD CONSTRAINT property_info_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: purchase_order_items purchase_order_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: purchase_order_items purchase_order_items_po_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_po_id_fkey FOREIGN KEY (po_id) REFERENCES public.purchase_orders(id) ON DELETE CASCADE;


--
-- Name: purchase_orders purchase_orders_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: purchase_orders purchase_orders_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: request_headers request_headers_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.request_headers
    ADD CONSTRAINT request_headers_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: request_items request_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: request_items request_items_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_request_id_fkey FOREIGN KEY (request_id) REFERENCES public.request_headers(id) ON DELETE CASCADE;


--
-- Name: return_headers return_headers_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_headers
    ADD CONSTRAINT return_headers_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: return_headers return_headers_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_headers
    ADD CONSTRAINT return_headers_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.issue_headers(id);


--
-- Name: return_items return_items_issue_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_items
    ADD CONSTRAINT return_items_issue_item_id_fkey FOREIGN KEY (issue_item_id) REFERENCES public.issue_items(id);


--
-- Name: return_items return_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_items
    ADD CONSTRAINT return_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: return_items return_items_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.return_items
    ADD CONSTRAINT return_items_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.return_headers(id) ON DELETE CASCADE;


--
-- Name: stock_locations stock_locations_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.stock_locations
    ADD CONSTRAINT stock_locations_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: supplier_bills supplier_bills_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_bills
    ADD CONSTRAINT supplier_bills_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: supplier_bills supplier_bills_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_bills
    ADD CONSTRAINT supplier_bills_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: supplier_master supplier_master_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_master
    ADD CONSTRAINT supplier_master_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: supplier_payments supplier_payments_bill_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_bill_id_fkey FOREIGN KEY (bill_id) REFERENCES public.supplier_bills(id);


--
-- Name: supplier_payments supplier_payments_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: supplier_payments supplier_payments_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: supplier_payments supplier_payments_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: supplier_return_headers supplier_return_headers_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_headers
    ADD CONSTRAINT supplier_return_headers_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: supplier_return_headers supplier_return_headers_grn_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_headers
    ADD CONSTRAINT supplier_return_headers_grn_id_fkey FOREIGN KEY (grn_id) REFERENCES public.goods_receipts(id);


--
-- Name: supplier_return_headers supplier_return_headers_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_headers
    ADD CONSTRAINT supplier_return_headers_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: supplier_return_items supplier_return_items_grn_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_items
    ADD CONSTRAINT supplier_return_items_grn_item_id_fkey FOREIGN KEY (grn_item_id) REFERENCES public.goods_receipt_items(id);


--
-- Name: supplier_return_items supplier_return_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_items
    ADD CONSTRAINT supplier_return_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: supplier_return_items supplier_return_items_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.supplier_return_items
    ADD CONSTRAINT supplier_return_items_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.supplier_return_headers(id) ON DELETE CASCADE;


--
-- Name: system_settings system_settings_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: user_permissions user_permissions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: inv_admin
--

ALTER TABLE ONLY public.user_permissions
    ADD CONSTRAINT user_permissions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict r6E0TQspUG1RsJtMB8YJVcGTsea3IMeYMbsy5VYU0SQnji1Nl2iAg10S3LIU4Ni

