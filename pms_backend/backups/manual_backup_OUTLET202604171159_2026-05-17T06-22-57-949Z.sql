--
-- PostgreSQL database dump
--

\restrict QdTf9QbLgI3gIJBAFWrClOzGDYY6ZL5P3vX2hj7JRmjZgo7cP2l3QnSMLUHpInd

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
    is_cloud_enabled boolean DEFAULT false,
    enable_notifications boolean DEFAULT true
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
11	2	2	AUTH	LOGIN	users	2	\N	{"username": "admin_OUTLET202604211138"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 06:10:14.583
12	2	2	SYSTEM_SETTINGS	CREATE	system_settings	2	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 06:10:24.614
13	2	2	AUTH	LOGIN	users	2	\N	{"username": "admin_OUTLET202604211138"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-21 06:10:50.769
77	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:06:37.246
78	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:06:37.255
37	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:20:34.512
38	3	3	SYSTEM_SETTINGS	CREATE	system_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:20:40.229
39	3	3	PROPERTY_INFO	CREATE	property_info	\N	\N	{"id": 2, "city": "Dehradun", "email": "pms@webline.in", "state": "Uttarakhand", "gst_no": "GSTIN", "mobile": "6395059482", "pan_no": "PAN", "address": "Dehradun", "fssai_no": "", "pin_code": "248001", "is_active": true, "logo_path": null, "outlet_id": 3, "created_at": "2026-04-23T04:51:25.837Z", "legal_name": "Hotel JRJ", "updated_at": "2026-04-23T04:51:25.837Z", "property_name": "Hotel JRJ", "contact_person": "Vijay"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:21:25.845
40	3	3	NUMBERING_SETTINGS	CREATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:22:01.636
41	3	3	NUMBERING_SETTINGS	CREATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:22:01.69
42	3	3	NUMBERING_SETTINGS	CREATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:22:01.696
43	3	3	SUPPLIER_MASTER	BULK_IMPORT	supplier_master	\N	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:22:34.895
44	3	3	STOCK_LOCATION	CREATE	stock_locations	3	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:22:52.881
47	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:28:05.454
48	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:29:51.268
49	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:29:51.317
50	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:29:51.321
51	3	3	PURCHASE_ORDER	CREATE	purchase_orders	8	\N	{"items": [{"qty": 10, "tax": 12, "rate": 250, "unit": "Nos", "brand": "JK", "item_id": 297, "item_code": "ITM046", "item_name": "A4 Paper", "department": ""}], "po_no": "PO-1-26/27", "po_date": "2026-04-23T15:59:53.994985", "manual_no": "", "supplier_id": 53}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:30:02.664
52	3	3	RECEIVING	CREATE	goods_receipts	3	\N	{"items": [{"qty": 10, "tax": 5, "code": "ITM001", "name": "Basmati Rice", "rate": 80, "unit": "Nos", "brand": "India Gate", "status": "CLOSED", "item_id": "252", "expiry_date": "2026-04-23"}], "po_no": null, "grn_no": "REC-1-26/27", "status": "CLOSED", "manual_no": "1276", "supplier_id": 85, "receipt_date": "2026-04-23T16:00:21.702302", "supplier_bill_no": "11"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:30:35.455
53	3	3	ISSUE	CREATE	issue_headers	2	\N	{"id": 2, "status": "CLOSED", "issue_no": "IND-1-26/27", "indent_no": "IND-1-26/27", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-04-23", "issue_type": "Internal", "open_request_no": null}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:30:49.35
54	3	3	DAMAGE_CREATE	damage_headers	damage_headers	1	\N	{"items": [{"qty": 10, "rate": 250, "item_id": 297, "remarks": "HHG", "item_code": "ITM046"}], "header": {"damage_no": "DMG-0001", "damage_date": "2026-04-23T16:01:00.261524"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:31:09.615
55	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:06.78
56	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:06.857
57	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:06.862
58	3	3	NUMBERING_SETTINGS	CREATE	numbering_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:06.876
59	3	3	NUMBERING_SETTINGS	CREATE	numbering_settings	8	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:06.882
60	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:20.645
61	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:20.711
62	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:20.719
63	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:20.723
64	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	8	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 10:58:20.726
65	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:31.6
66	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:31.67
67	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:31.673
68	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:31.678
69	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	8	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:31.683
70	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:39.614
71	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:39.619
72	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:39.622
73	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:39.627
74	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	8	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:05:39.633
75	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:06:29.628
76	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:06:37.239
79	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:06:37.261
80	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	8	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:06:37.267
81	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:07:02.276
82	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:07:02.36
83	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:07:02.367
84	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:07:02.372
85	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	8	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:07:02.379
86	3	3	PURCHASE_ORDER	CREATE	purchase_orders	9	\N	{"items": [{"qty": 10, "tax": 5, "rate": 80, "unit": "Nos", "brand": "India Gate", "item_id": 252, "item_code": "ITM001", "item_name": "Basmati Rice", "department": ""}], "po_no": "PO1-2-26", "po_date": "2026-04-23T16:37:42.958754", "manual_no": "", "supplier_id": 85}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:07:51.694
87	3	3	request_item	CREATE_REQUEST	request_headers	4	\N	{"id": 4, "status": "OPEN", "outlet_id": 3, "created_at": "2026-04-23T05:38:11.670Z", "created_by": null, "department": "CAFE", "request_no": "REQ-1-26", "request_date": "2026-04-23", "approval_status": "PENDING", "open_request_no": "REQ-1-26"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:08:11.69
88	3	3	RECEIVING	CREATE	goods_receipts	4	\N	{"items": [{"qty": 10, "tax": 12, "code": "ITM046", "name": "A4 Paper", "rate": 250, "unit": "Nos", "brand": "JK", "status": "CLOSED", "item_id": "297", "expiry_date": "2026-04-23"}], "po_no": null, "grn_no": "RE1-2-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 85, "receipt_date": "2026-04-23T16:38:16.289688", "supplier_bill_no": "0"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:08:30.043
89	3	3	DAMAGE_CREATE	damage_headers	damage_headers	2	\N	{"items": [{"qty": 10, "rate": 80, "item_id": 252, "remarks": "J", "item_code": "ITM001"}], "header": {"damage_no": "DM-2-26", "damage_date": "2026-04-23T16:38:35.897236"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:08:44.133
90	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:14:58.505
316	1	1	DATA_RESET	DELETE_TRANSACTIONAL_DATA	MULTIPLE_TRANSACTION_TABLES	\N	\N	{"reason": "delete", "outlet_id": 1, "confirm_text": "delete all data confirm", "deleted_counts": {"audit_logs": 13, "issue_items": 0, "damage_items": 0, "return_items": 0, "stock_ledger": 0, "issue_headers": 0, "request_items": 2, "damage_headers": 0, "goods_receipts": 0, "return_headers": 0, "supplier_bills": 0, "purchase_orders": 3, "request_headers": 2, "supplier_payments": 0, "goods_receipt_items": 0, "purchase_order_items": 3, "system_notifications": 10, "supplier_return_items": 0, "supplier_return_headers": 0}, "deleted_by_admin": "ADMIN"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-16 07:59:43.884
111	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:20:02.931
112	3	3	PURCHASE_ORDER	CREATE	purchase_orders	11	\N	{"items": [{"qty": 10, "tax": 5, "rate": 80, "unit": "Nos", "brand": "India Gate", "item_id": 252, "item_code": "ITM001", "item_name": "Basmati Rice", "department": ""}], "po_no": "PO1-3-26", "po_date": "2026-04-23T16:50:27.774608", "manual_no": "", "supplier_id": 87}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:20:38.511
139	3	3	SYSTEM_SETTINGS	UPDATE	system_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 08:19:40.077
113	3	3	request_item	CREATE_REQUEST	request_headers	6	\N	{"id": 6, "status": "OPEN", "outlet_id": 3, "created_at": "2026-04-23T05:50:56.132Z", "created_by": null, "department": "CAFE", "request_no": "REQ-2-26", "request_date": "2026-04-23", "approval_status": "PENDING", "open_request_no": "REQ-2-26"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:20:56.14
114	3	3	RECEIVING	CREATE	goods_receipts	6	\N	{"items": [{"qty": 10, "tax": 12, "code": "ITM046", "name": "A4 Paper", "rate": 250, "unit": "Nos", "brand": "JK", "status": "CLOSED", "item_id": "297", "expiry_date": "2026-04-23"}], "po_no": null, "grn_no": "RE1-3-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 85, "receipt_date": "2026-04-23T16:51:00.830555", "supplier_bill_no": "122"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:21:20.804
115	3	3	ISSUE	CREATE	issue_headers	4	\N	{"id": 4, "status": "CLOSED", "issue_no": "IS-2-26", "indent_no": "IS-2-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-04-23", "issue_type": "Internal", "open_request_no": null}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:21:40.256
116	3	3	DAMAGE_CREATE	damage_headers	damage_headers	4	\N	{"items": [{"qty": 10, "rate": 250, "item_id": 297, "remarks": "10", "item_code": "ITM046"}], "header": {"damage_no": "DM-3-26", "damage_date": "2026-04-23T16:51:49.435259"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:22:04.135
117	3	3	PURCHASE_ORDER	CREATE	purchase_orders	12	\N	{"items": [{"qty": 10, "tax": 5, "rate": 80, "unit": "Nos", "brand": "India Gate", "item_id": 252, "item_code": "ITM001", "item_name": "Basmati Rice", "department": ""}], "po_no": "PO1-4-26", "po_date": "2026-04-23T17:01:58.253343", "manual_no": "", "supplier_id": 53}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:32:06.966
311	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-16 07:54:23.752
120	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:33:24.587
121	3	3	PURCHASE_ORDER	CREATE	purchase_orders	14	\N	{"items": [{"qty": 10, "tax": 5, "rate": 80, "unit": "Nos", "brand": "India Gate", "item_id": 252, "item_code": "ITM001", "item_name": "Basmati Rice", "department": ""}], "po_no": "PO1-5-26", "po_date": "2026-04-23T17:03:29.974434", "manual_no": "", "supplier_id": 68}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:33:39.975
122	3	3	PURCHASE_ORDER	CREATE	purchase_orders	15	\N	{"items": [{"qty": 10, "tax": 12, "rate": 250, "unit": "Nos", "brand": "JK", "item_id": 297, "item_code": "ITM046", "item_name": "A4 Paper", "department": ""}], "po_no": "PO1-6-26", "po_date": "2026-04-23T17:03:45.651389", "manual_no": "", "supplier_id": 53}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:33:54.369
123	3	3	PURCHASE_ORDER	CREATE	purchase_orders	16	\N	{"items": [{"qty": 10, "tax": 5, "rate": 80, "unit": "Nos", "brand": "India Gate", "item_id": 252, "item_code": "ITM001", "item_name": "Basmati Rice", "department": ""}], "po_no": "PO1-7-26", "po_date": "2026-04-23T17:04:01.143863", "manual_no": "", "supplier_id": 68}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-23 11:34:08.307
317	1	1	PURCHASE_ORDER	CREATE	purchase_orders	28	\N	{"items": [{"qty": 10, "tax": 12, "rate": 250, "unit": "Nos", "brand": "JK", "item_id": 247, "item_code": "ITM046", "item_name": "A4 Paper", "department": ""}], "po_no": "PO-1-26", "po_date": "2026-05-16T15:57:49.498918", "manual_no": "", "supplier_id": 35}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-16 10:28:06.848
128	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:38:07.555
129	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	4	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:38:58.641
130	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	5	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:38:58.692
131	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	6	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:38:58.701
132	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:38:58.706
133	3	3	NUMBERING_SETTINGS	UPDATE	numbering_settings	8	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:38:58.71
134	3	3	RECEIVING	CREATE	goods_receipts	10	\N	{"items": [{"qty": 10, "tax": 5, "code": "ITM001", "name": "Basmati Rice", "rate": 80, "unit": "Nos", "brand": "India Gate", "status": "CLOSED", "item_id": "252", "expiry_date": "2026-04-28"}], "po_no": 9, "grn_no": "RE1-4-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 85, "receipt_date": "2026-04-28T13:09:07.240953", "supplier_bill_no": "111"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:39:20.699
135	3	3	PURCHASE_ORDER	CREATE	purchase_orders	18	\N	{"items": [{"qty": 1, "tax": 12, "rate": 10, "unit": "Nos", "brand": "Parle-G", "item_id": 269, "item_code": "ITM018", "item_name": "Biscuits", "department": ""}], "po_no": "PO1-8-26", "po_date": "2026-04-28T13:09:24.531023", "manual_no": "", "supplier_id": 53}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:39:33.667
136	3	3	DAMAGE_CREATE	damage_headers	damage_headers	5	\N	{"items": [{"qty": 10, "rate": 250, "item_id": 297, "remarks": "uyt", "item_code": "ITM046"}], "header": {"damage_no": "DM-4-26", "damage_date": "2026-04-28T13:09:37.858982"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:39:48.795
137	3	3	SYSTEM_SETTINGS	UPDATE	system_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:55:41.938
138	3	3	SYSTEM_SETTINGS	UPDATE	system_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 07:55:44.303
140	3	3	PURCHASE_ORDER	CREATE	purchase_orders	19	\N	{"items": [{"qty": 10, "tax": 12, "rate": 250, "unit": "Nos", "brand": "JK", "item_id": 297, "item_code": "ITM046", "item_name": "A4 Paper", "department": ""}], "po_no": "PO1-9-26", "po_date": "2026-04-28T13:49:44.813879", "manual_no": "", "supplier_id": 53}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 08:19:54.207
141	3	3	SYSTEM_SETTINGS	UPDATE	system_settings	7	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-28 08:20:25.21
142	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-30 04:49:04.918
143	3	3	ISSUE	CREATE	issue_headers	5	\N	{"id": 5, "status": "CLOSED", "issue_no": "IS-3-26", "indent_no": "IS-3-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-04-30", "issue_type": "Internal", "open_request_no": null}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-30 04:52:18.808
144	3	3	RECEIVING	CREATE	goods_receipts	11	\N	{"items": [{"qty": 10, "tax": 12, "code": "ITM046", "name": "A4 Paper", "rate": 250, "unit": "Nos", "brand": "JK", "status": "CLOSED", "item_id": "297", "expiry_date": "2026-04-30"}], "po_no": 8, "grn_no": "RE1-5-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 53, "receipt_date": "2026-04-30T10:22:31.792255", "supplier_bill_no": "0"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-30 04:52:34.698
145	3	3	RECEIVING	CREATE	goods_receipts	12	\N	{"items": [{"qty": 100, "tax": 5, "code": "ITM001", "name": "Basmati Rice", "rate": 80, "unit": "Nos", "brand": "India Gate", "status": "CLOSED", "item_id": "252", "expiry_date": "2026-04-30"}], "po_no": null, "grn_no": "RE1-6-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 85, "receipt_date": "2026-04-30T10:22:44.807950", "supplier_bill_no": "1111"}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-30 04:52:58.806
146	3	3	DAMAGE_CREATE	damage_headers	damage_headers	6	\N	{"items": [{"qty": 10, "rate": 10, "item_id": 269, "remarks": "fff", "item_code": "ITM018"}], "header": {"damage_no": "DM-5-26", "damage_date": "2026-04-30T10:23:10.113960"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-04-30 04:53:19.283
147	3	3	SUPPLIER_PAYMENT	PAY	supplier_bills	11	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-04-30 04:53:45.135
149	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-03 08:24:12.728
150	3	3	DAMAGE_CREATE	damage_headers	damage_headers	7	\N	{"items": [{"qty": 10, "rate": 80, "item_id": 252, "remarks": "io", "item_code": "ITM001"}], "header": {"damage_no": "DM-6-26", "damage_date": "2026-05-03T13:55:20.374042"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-03 08:25:29.985
151	3	3	DAMAGE_CREATE	damage_headers	damage_headers	8	\N	{"items": [{"qty": 40, "rate": 10, "item_id": 269, "remarks": "hfg", "item_code": "ITM018"}], "header": {"damage_no": "DM-7-26", "damage_date": "2026-05-03T13:56:03.010328"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-03 08:26:16.808
312	3	3	PURCHASE_ORDER	CREATE	purchase_orders	27	\N	{"items": [{"qty": 10, "tax": 5, "rate": 80, "unit": "Nos", "brand": "India Gate", "item_id": 252, "item_code": "ITM001", "item_name": "Basmati Rice", "department": ""}], "po_no": "PO1-11-26", "po_date": "2026-05-16T13:24:47.234442", "manual_no": "", "supplier_id": 53}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-16 07:55:00.837
318	1	1	request_item	CREATE_REQUEST	request_headers	14	\N	{"id": 14, "status": "OPEN", "outlet_id": 1, "created_at": "2026-05-16T04:58:38.435Z", "created_by": null, "department": "BAR", "request_no": "req-1-26", "request_date": "2026-05-16", "approval_status": "PENDING", "open_request_no": "req-1-26"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-16 10:28:38.445
313	3	3	RECEIVING	CREATE	goods_receipts	32	\N	{"items": [{"qty": 10, "tax": 12, "code": "ITM018", "name": "Biscuits", "rate": 10, "unit": "Nos", "brand": "Parle-G", "status": "CLOSED", "item_id": "269", "expiry_date": "2026-05-16"}], "po_no": null, "grn_no": "RE1-15-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 87, "receipt_date": "2026-05-16T13:25:34.755091", "supplier_bill_no": "0"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-16 07:55:51.539
171	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 06:55:13.334
174	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:07:04.578
175	3	3	request_item	CREATE_REQUEST	request_headers	8	\N	{"id": 8, "status": "OPEN", "outlet_id": 3, "created_at": "2026-05-10T04:38:12.394Z", "created_by": null, "department": "CAFE", "request_no": "REQ-3-26", "request_date": "2026-05-10", "approval_status": "PENDING", "open_request_no": "REQ-3-26"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:08:12.409
176	3	3	request_item	CREATE_REQUEST	request_headers	9	\N	{"id": 9, "status": "OPEN", "outlet_id": 3, "created_at": "2026-05-10T04:38:41.612Z", "created_by": null, "department": "CAFE", "request_no": "REQ-4-26", "request_date": "2026-05-10", "approval_status": "PENDING", "open_request_no": "REQ-4-26"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:08:41.619
177	3	3	request_item	CREATE_REQUEST	request_headers	10	\N	{"id": 10, "status": "OPEN", "outlet_id": 3, "created_at": "2026-05-10T04:39:11.705Z", "created_by": null, "department": "CAFE", "request_no": "REQ-5-26", "request_date": "2026-05-10", "approval_status": "PENDING", "open_request_no": "REQ-5-26"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:09:11.713
178	3	3	RECEIVING	CREATE	goods_receipts	21	\N	{"items": [{"qty": 10, "tax": 12, "code": "ITM046", "name": "A4 Paper", "rate": 250, "unit": "Nos", "brand": "JK", "status": "CLOSED", "item_id": "297", "expiry_date": "2026-05-10"}], "po_no": 19, "grn_no": "RE1-7-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 53, "receipt_date": "2026-05-10T15:39:30.830217", "supplier_bill_no": "10"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:10:01.71
179	3	3	RECEIVING	CREATE	goods_receipts	22	\N	{"items": [{"qty": 1, "tax": 12, "code": "ITM018", "name": "Biscuits", "rate": 10, "unit": "Nos", "brand": "Parle-G", "status": "CLOSED", "item_id": "269", "expiry_date": "2026-05-10"}], "po_no": 18, "grn_no": "RE1-8-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 53, "receipt_date": "2026-05-10T15:39:30.830217", "supplier_bill_no": "11"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:10:08.161
180	3	3	RECEIVING	CREATE	goods_receipts	23	\N	{"items": [{"qty": 10, "tax": 5, "code": "ITM001", "name": "Basmati Rice", "rate": 80, "unit": "Nos", "brand": "India Gate", "status": "CLOSED", "item_id": "252", "expiry_date": "2026-05-10"}], "po_no": 16, "grn_no": "RE1-9-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 68, "receipt_date": "2026-05-10T15:39:30.830217", "supplier_bill_no": "44"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:10:13.147
181	3	3	RECEIVING	CREATE	goods_receipts	24	\N	{"items": [{"qty": 10, "tax": 12, "code": "ITM046", "name": "A4 Paper", "rate": 250, "unit": "Nos", "brand": "JK", "status": "CLOSED", "item_id": "297", "expiry_date": "2026-05-10"}], "po_no": 15, "grn_no": "RE1-10-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 53, "receipt_date": "2026-05-10T15:39:30.830217", "supplier_bill_no": ""}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:10:18.544
182	3	3	RECEIVING	CREATE	goods_receipts	25	\N	{"items": [{"qty": 10, "tax": 5, "code": "ITM001", "name": "Basmati Rice", "rate": 80, "unit": "Nos", "brand": "India Gate", "status": "CLOSED", "item_id": "252", "expiry_date": "2026-05-10"}], "po_no": 14, "grn_no": "RE1-11-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 68, "receipt_date": "2026-05-10T15:39:30.830217", "supplier_bill_no": "475"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:10:28.32
183	3	3	RECEIVING	CREATE	goods_receipts	26	\N	{"items": [{"qty": 10, "tax": 5, "code": "ITM001", "name": "Basmati Rice", "rate": 80, "unit": "Nos", "brand": "India Gate", "status": "CLOSED", "item_id": "252", "expiry_date": "2026-05-10"}], "po_no": 12, "grn_no": "RE1-12-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 53, "receipt_date": "2026-05-10T15:39:30.830217", "supplier_bill_no": "445"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:10:35.136
184	3	3	ISSUE	CREATE	issue_headers	8	\N	{"id": 8, "status": "CLOSED", "issue_no": "IS-4-26", "indent_no": "IS-4-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-10", "issue_type": "Internal", "open_request_no": "10"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:10:51.932
185	3	3	ISSUE	CREATE	issue_headers	9	\N	{"id": 9, "status": "CLOSED", "issue_no": "IS-5-26", "indent_no": "IS-5-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-10", "issue_type": "Internal", "open_request_no": "9"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:10:56.205
186	3	3	ISSUE	CREATE	issue_headers	13	\N	{"id": 13, "status": "CLOSED", "issue_no": "IS-6-26", "indent_no": "IS-6-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-10", "issue_type": "Internal", "open_request_no": "8"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:11:12.758
187	3	3	ISSUE	CREATE	issue_headers	15	\N	{"id": 15, "status": "CLOSED", "issue_no": "IS-7-26", "indent_no": "IS-7-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-10", "issue_type": "Internal", "open_request_no": "8"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:11:33.486
188	3	3	ISSUE	CREATE	issue_headers	16	\N	{"id": 16, "status": "CLOSED", "issue_no": "IS-8-26", "indent_no": "IS-8-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-10", "issue_type": "Internal", "open_request_no": "6"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:11:41.219
189	3	3	ISSUE	CREATE	issue_headers	17	\N	{"id": 17, "status": "CLOSED", "issue_no": "IS-9-26", "indent_no": "IS-9-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-10", "issue_type": "Internal", "open_request_no": "4"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:11:44.546
190	3	3	DAMAGE_CREATE	damage_headers	damage_headers	10	\N	{"items": [{"qty": 20, "rate": 250, "item_id": 297, "remarks": "op", "item_code": "ITM046"}], "header": {"damage_no": "DM-8-26", "damage_date": "2026-05-10T15:41:58.723283"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:12:06.829
191	3	3	SUPPLIER_PAYMENT	PAY	supplier_bills	26	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:12:34.413
192	3	3	SUPPLIER_PAYMENT	PAY	supplier_bills	23	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:13:06.384
193	3	3	SUPPLIER_PAYMENT	PAY	supplier_bills	12	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:13:37.188
194	3	3	SUPPLIER_PAYMENT	PAY	supplier_bills	3	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 10:13:41.011
195	4	4	AUTH	LOGIN	users	4	\N	{"username": "admin_OUTLET202605101634"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:05:53.608
196	4	4	PROPERTY_INFO	CREATE	property_info	\N	\N	{"id": 3, "city": "Dehradun", "email": "pms@webline.in", "state": "Uttarakhand", "gst_no": "1234582922", "mobile": "6395059482", "pan_no": "PANDGTRR", "address": "3, Court Rd, opposite district court, near saurabh hotel, Prince Chowk, Race Course, Dehradun, Uttarakhand 248001", "fssai_no": "", "pin_code": "248001", "is_active": true, "logo_path": null, "outlet_id": 4, "created_at": "2026-05-10T05:37:45.857Z", "legal_name": "HOTEL JRJ", "updated_at": "2026-05-10T05:37:45.857Z", "property_name": "HOTEL JRJ", "contact_person": "HOTEL JRJ"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:07:45.862
197	4	4	NUMBERING_SETTINGS	CREATE	numbering_settings	11	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:08:05.06
198	4	4	NUMBERING_SETTINGS	CREATE	numbering_settings	12	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:08:05.127
199	4	4	NUMBERING_SETTINGS	CREATE	numbering_settings	13	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:08:05.133
200	4	4	NUMBERING_SETTINGS	CREATE	numbering_settings	14	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:08:05.139
201	4	4	NUMBERING_SETTINGS	CREATE	numbering_settings	15	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:08:05.145
202	4	4	NUMBERING_SETTINGS	UPDATE	numbering_settings	11	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:09:05.624
203	4	4	NUMBERING_SETTINGS	UPDATE	numbering_settings	12	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:09:05.691
204	4	4	NUMBERING_SETTINGS	UPDATE	numbering_settings	13	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:09:05.697
205	4	4	NUMBERING_SETTINGS	UPDATE	numbering_settings	14	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:09:05.708
206	4	4	NUMBERING_SETTINGS	UPDATE	numbering_settings	15	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:09:05.714
207	4	4	SUPPLIER_MASTER	BULK_IMPORT	supplier_master	\N	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:09:51.183
208	4	4	STOCK_LOCATION	CREATE	stock_locations	4	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:10:12.105
209	4	4	STOCK_LOCATION	CREATE	stock_locations	5	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:10:16.858
210	4	5	AUTH	LOGIN	users	5	\N	{"username": "ajay"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:12:11.032
211	4	4	AUTH	LOGIN	users	4	\N	{"username": "admin_OUTLET202605101634"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:12:48.234
212	4	4	USER	UPDATE_PERMISSIONS	user_permissions	4	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:13:22.237
213	4	5	AUTH	LOGIN	users	5	\N	{"username": "ajay"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:13:38.496
214	4	4	AUTH	LOGIN	users	4	\N	{"username": "admin_OUTLET202605101634"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:14:22.139
215	4	4	USER	UPDATE_PERMISSIONS	user_permissions	5	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:14:53.892
216	4	5	AUTH	LOGIN	users	5	\N	{"username": "ajay"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:15:06.828
217	4	5	PURCHASE_ORDER	CREATE	purchase_orders	21	\N	{"items": [{"qty": 10, "tax": 5, "rate": 80, "unit": "Nos", "brand": "India Gate", "item_id": 302, "item_code": "ITM001", "item_name": "Basmati Rice", "department": ""}], "po_no": "PO2-1-26/27", "po_date": "2026-05-10T16:45:19.835735", "manual_no": "", "supplier_id": 103}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:15:28.101
218	4	5	request_item	CREATE_REQUEST	request_headers	11	\N	{"id": 11, "status": "OPEN", "outlet_id": 4, "created_at": "2026-05-10T05:45:52.452Z", "created_by": null, "department": "KITCHEN", "request_no": "REQ2-1-26/27", "request_date": "2026-05-10", "approval_status": "PENDING", "open_request_no": "REQ2-1-26/27"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:15:52.459
219	4	5	ISSUE	CREATE	issue_headers	18	\N	{"id": 18, "status": "CLOSED", "issue_no": "ISU2-1-26/27", "indent_no": "ISU2-1-26/27", "outlet_id": 4, "created_by": null, "department": "KITCHEN", "issue_date": "2026-05-10", "issue_type": "Internal", "open_request_no": "11"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:16:28.411
220	4	5	SYSTEM_SETTINGS	CREATE	system_settings	15	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:16:35.688
221	4	5	RECEIVING	CREATE	goods_receipts	27	\N	{"items": [{"qty": 10, "tax": 5, "code": "ITM001", "name": "Basmati Rice", "rate": 80, "unit": "Nos", "brand": "India Gate", "status": "CLOSED", "item_id": "302", "expiry_date": "2026-05-10"}], "po_no": 21, "grn_no": "REC2-1-26/27", "status": "CLOSED", "manual_no": "1276", "supplier_id": 103, "receipt_date": "2026-05-10T16:46:52.327508", "supplier_bill_no": "0"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:16:55.971
222	4	5	SUPPLIER_PAYMENT	PAY	supplier_bills	27	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:17:07.801
223	4	5	SUPPLIER_RETURN	RETURN_ITEMS	supplier_return_headers	2	\N	{"items": [{"qty": 10, "rate": 80, "item_id": 302, "remarks": "", "item_code": "ITM001", "grn_item_id": 28}], "grn_id": 27, "return_date": "2026-05-10"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:17:56.786
224	5	6	AUTH	LOGIN	users	6	\N	{"username": "admin_OUTLET202605101702"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:34:00.374
225	5	6	PROPERTY_INFO	CREATE	property_info	\N	\N	{"id": 4, "city": "ytut", "email": "67@gmail.com", "state": "tuut", "gst_no": "676", "mobile": "667765", "pan_no": "8686", "address": "tty", "fssai_no": "", "pin_code": "65", "is_active": true, "logo_path": null, "outlet_id": 5, "created_at": "2026-05-10T06:04:26.240Z", "legal_name": "Jammu", "updated_at": "2026-05-10T06:04:26.240Z", "property_name": "Jammu", "contact_person": "tyty"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:34:26.245
226	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	16	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:35:53.081
227	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	17	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:03.194
228	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	18	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:03.202
229	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	19	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:03.211
230	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	20	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:03.218
231	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	21	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:11.577
232	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	22	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:11.583
233	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	23	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:11.589
234	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	24	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:11.598
235	5	6	NUMBERING_SETTINGS	CREATE	numbering_settings	25	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:11.604
236	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	21	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:29.825
237	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	22	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:29.88
238	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	23	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:29.886
239	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	24	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:29.894
240	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	25	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:29.899
241	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	21	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:33.806
242	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	22	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:33.813
243	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	23	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:33.817
244	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	21	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:39.333
245	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	22	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:39.341
246	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	23	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:39.345
247	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	24	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:39.352
248	5	6	NUMBERING_SETTINGS	UPDATE	numbering_settings	25	\N	\N	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:36:39.358
249	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	192.168.1.59	Dart/3.10 (dart:io)	2026-05-10 11:37:38.243
250	3	3	DAMAGE_CREATE	damage_headers	damage_headers	11	\N	{"items": [{"qty": 1, "rate": 10, "item_id": 269, "remarks": "EWWERW", "item_code": "ITM018"}], "header": {"damage_no": "DM-9-26", "damage_date": "2026-05-10T17:18:04.656504"}}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:48:18.935
251	3	3	ISSUE	CREATE	issue_headers	19	\N	{"id": 19, "status": "CLOSED", "issue_no": "IS-10-26", "indent_no": "IS-10-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-10", "issue_type": "Internal", "open_request_no": null}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:49:02.675
252	3	3	RECEIVING	CREATE	goods_receipts	30	\N	{"items": [{"qty": 10, "tax": 12, "code": "ITM018", "name": "Biscuits", "rate": 10, "unit": "Nos", "brand": "Parle-G", "status": "CLOSED", "item_id": "269", "expiry_date": "2026-05-10"}], "po_no": null, "grn_no": "RE1-13-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 85, "receipt_date": "2026-05-10T17:19:24.775643", "supplier_bill_no": "111111"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:49:48.831
253	3	3	RETURN_ITEMS	RETURN_ITEMS	RETURN_ITEMS	3	\N	{"items": [{"qty": 10, "rate": 45, "item_id": 268, "item_code": "ITM017", "issue_item_id": 9}], "issue_id": 8, "return_date": "2026-05-10"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:50:01.961
254	3	3	PURCHASE_ORDER	CREATE	purchase_orders	22	\N	{"items": [{"qty": 10, "tax": 5, "rate": 40, "unit": "Nos", "brand": "Britannia", "item_id": 267, "item_code": "ITM016", "item_name": "Bread", "department": ""}], "po_no": "PO1-10-26", "po_date": "2026-05-10T17:20:25.017102", "manual_no": "", "supplier_id": 85}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:50:36.387
255	3	3	RECEIVING	CREATE	goods_receipts	31	\N	{"items": [{"qty": 10, "tax": 5, "code": "ITM016", "name": "Bread", "rate": 40, "unit": "Nos", "brand": "Britannia", "status": "CLOSED", "item_id": "267", "expiry_date": "2026-05-10"}], "po_no": 22, "grn_no": "RE1-14-26", "status": "CLOSED", "manual_no": "1276", "supplier_id": 85, "receipt_date": "2026-05-10T17:20:52.247017", "supplier_bill_no": "044"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:50:58.946
256	3	3	ISSUE	CREATE	issue_headers	20	\N	{"id": 20, "status": "CLOSED", "issue_no": "IS-11-26", "indent_no": "IS-11-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-10", "issue_type": "Guest", "open_request_no": null}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:53:02.292
314	3	3	ISSUE	CREATE	issue_headers	22	\N	{"id": 22, "status": "CLOSED", "issue_no": "IS-12-26", "indent_no": "IS-12-26", "outlet_id": 3, "created_by": null, "department": "CAFE", "issue_date": "2026-05-16", "issue_type": "Guest", "open_request_no": null}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-16 07:56:19.561
260	4	5	AUTH	LOGIN	users	5	\N	{"username": "ajay"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:56:37.812
261	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 11:57:32.155
262	3	3	SUPPLIER_RETURN	RETURN_ITEMS	supplier_return_headers	3	\N	{"items": [{"qty": 10, "rate": 250, "item_id": 297, "remarks": "", "item_code": "ITM046", "grn_item_id": 22}], "grn_id": 21, "return_date": "2026-05-10"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 12:01:42.952
263	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 12:05:05.245
264	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-22 12:08:59.285
265	3	3	AUTH	LOGIN	users	3	\N	{"username": "admin_OUTLET202604231549"}	127.0.0.1	Dart/3.10 (dart:io)	2026-05-10 12:10:50.702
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
42	3	India Gate	t	2026-04-23 10:22:22.699	2026-04-23 10:22:22.699
43	3	Aashirvaad	t	2026-04-23 10:22:22.858	2026-04-23 10:22:22.858
44	3	Madhur	t	2026-04-23 10:22:22.87	2026-04-23 10:22:22.87
45	3	Tata	t	2026-04-23 10:22:22.879	2026-04-23 10:22:22.879
46	3	Everest	t	2026-04-23 10:22:22.888	2026-04-23 10:22:22.888
47	3	Catch	t	2026-04-23 10:22:22.9	2026-04-23 10:22:22.9
48	3	MDH	t	2026-04-23 10:22:22.905	2026-04-23 10:22:22.905
49	3	Fortune	t	2026-04-23 10:22:22.914	2026-04-23 10:22:22.914
50	3	Dhara	t	2026-04-23 10:22:22.928	2026-04-23 10:22:22.928
51	3	Amul	t	2026-04-23 10:22:22.934	2026-04-23 10:22:22.934
52	3	Britannia	t	2026-04-23 10:22:22.955	2026-04-23 10:22:22.955
53	3	Mother Dairy	t	2026-04-23 10:22:22.969	2026-04-23 10:22:22.969
54	3	Harvest	t	2026-04-23 10:22:22.987	2026-04-23 10:22:22.987
55	3	Parle-G	t	2026-04-23 10:22:22.992	2026-04-23 10:22:22.992
56	3	Haldiram	t	2026-04-23 10:22:23.002	2026-04-23 10:22:23.002
57	3	Lays	t	2026-04-23 10:22:23.012	2026-04-23 10:22:23.012
58	3	Coca-Cola	t	2026-04-23 10:22:23.022	2026-04-23 10:22:23.022
59	3	Real	t	2026-04-23 10:22:23.036	2026-04-23 10:22:23.036
60	3	Tata Tea	t	2026-04-23 10:22:23.045	2026-04-23 10:22:23.045
61	3	Nescafe	t	2026-04-23 10:22:23.052	2026-04-23 10:22:23.052
62	3	Bisleri	t	2026-04-23 10:22:23.059	2026-04-23 10:22:23.059
63	3	Local	t	2026-04-23 10:22:23.067	2026-04-23 10:22:23.067
64	3	Fresh	t	2026-04-23 10:22:23.078	2026-04-23 10:22:23.078
65	3	Colgate	t	2026-04-23 10:22:23.097	2026-04-23 10:22:23.097
66	3	Lux	t	2026-04-23 10:22:23.108	2026-04-23 10:22:23.108
67	3	Clinic Plus	t	2026-04-23 10:22:23.117	2026-04-23 10:22:23.117
68	3	Parachute	t	2026-04-23 10:22:23.124	2026-04-23 10:22:23.124
69	3	Himalaya	t	2026-04-23 10:22:23.129	2026-04-23 10:22:23.129
70	3	Surf Excel	t	2026-04-23 10:22:23.138	2026-04-23 10:22:23.138
71	3	Vim	t	2026-04-23 10:22:23.149	2026-04-23 10:22:23.149
72	3	Lizol	t	2026-04-23 10:22:23.2	2026-04-23 10:22:23.2
73	3	Harpic	t	2026-04-23 10:22:23.209	2026-04-23 10:22:23.209
74	3	Odonil	t	2026-04-23 10:22:23.217	2026-04-23 10:22:23.217
75	3	Classmate	t	2026-04-23 10:22:23.223	2026-04-23 10:22:23.223
76	3	Reynolds	t	2026-04-23 10:22:23.242	2026-04-23 10:22:23.242
77	3	Nataraj	t	2026-04-23 10:22:23.255	2026-04-23 10:22:23.255
78	3	Apsara	t	2026-04-23 10:22:23.26	2026-04-23 10:22:23.26
79	3	JK	t	2026-04-23 10:22:23.268	2026-04-23 10:22:23.268
80	3	Kangaro	t	2026-04-23 10:22:23.273	2026-04-23 10:22:23.273
81	3	Fevicol	t	2026-04-23 10:22:23.283	2026-04-23 10:22:23.283
82	3	Camlin	t	2026-04-23 10:22:23.296	2026-04-23 10:22:23.296
83	4	India Gate	t	2026-05-10 11:09:37.384	2026-05-10 11:09:37.384
84	4	Aashirvaad	t	2026-05-10 11:09:37.549	2026-05-10 11:09:37.549
85	4	Madhur	t	2026-05-10 11:09:37.56	2026-05-10 11:09:37.56
86	4	Tata	t	2026-05-10 11:09:37.57	2026-05-10 11:09:37.57
87	4	Everest	t	2026-05-10 11:09:37.579	2026-05-10 11:09:37.579
88	4	Catch	t	2026-05-10 11:09:37.594	2026-05-10 11:09:37.594
89	4	MDH	t	2026-05-10 11:09:37.6	2026-05-10 11:09:37.6
90	4	Fortune	t	2026-05-10 11:09:37.607	2026-05-10 11:09:37.607
91	4	Dhara	t	2026-05-10 11:09:37.62	2026-05-10 11:09:37.62
92	4	Amul	t	2026-05-10 11:09:37.625	2026-05-10 11:09:37.625
93	4	Britannia	t	2026-05-10 11:09:37.645	2026-05-10 11:09:37.645
94	4	Mother Dairy	t	2026-05-10 11:09:37.658	2026-05-10 11:09:37.658
95	4	Harvest	t	2026-05-10 11:09:37.675	2026-05-10 11:09:37.675
96	4	Parle-G	t	2026-05-10 11:09:37.68	2026-05-10 11:09:37.68
97	4	Haldiram	t	2026-05-10 11:09:37.69	2026-05-10 11:09:37.69
98	4	Lays	t	2026-05-10 11:09:37.698	2026-05-10 11:09:37.698
99	4	Coca-Cola	t	2026-05-10 11:09:37.709	2026-05-10 11:09:37.709
100	4	Real	t	2026-05-10 11:09:37.722	2026-05-10 11:09:37.722
101	4	Tata Tea	t	2026-05-10 11:09:37.729	2026-05-10 11:09:37.729
102	4	Nescafe	t	2026-05-10 11:09:37.737	2026-05-10 11:09:37.737
103	4	Bisleri	t	2026-05-10 11:09:37.746	2026-05-10 11:09:37.746
104	4	Local	t	2026-05-10 11:09:37.754	2026-05-10 11:09:37.754
105	4	Fresh	t	2026-05-10 11:09:37.764	2026-05-10 11:09:37.764
106	4	Colgate	t	2026-05-10 11:09:37.786	2026-05-10 11:09:37.786
107	4	Lux	t	2026-05-10 11:09:37.797	2026-05-10 11:09:37.797
108	4	Clinic Plus	t	2026-05-10 11:09:37.805	2026-05-10 11:09:37.805
109	4	Parachute	t	2026-05-10 11:09:37.812	2026-05-10 11:09:37.812
110	4	Himalaya	t	2026-05-10 11:09:37.817	2026-05-10 11:09:37.817
111	4	Surf Excel	t	2026-05-10 11:09:37.824	2026-05-10 11:09:37.824
112	4	Vim	t	2026-05-10 11:09:37.837	2026-05-10 11:09:37.837
113	4	Lizol	t	2026-05-10 11:09:37.845	2026-05-10 11:09:37.845
114	4	Harpic	t	2026-05-10 11:09:37.852	2026-05-10 11:09:37.852
115	4	Odonil	t	2026-05-10 11:09:37.869	2026-05-10 11:09:37.869
116	4	Classmate	t	2026-05-10 11:09:37.876	2026-05-10 11:09:37.876
117	4	Reynolds	t	2026-05-10 11:09:37.887	2026-05-10 11:09:37.887
118	4	Nataraj	t	2026-05-10 11:09:37.894	2026-05-10 11:09:37.894
119	4	Apsara	t	2026-05-10 11:09:37.898	2026-05-10 11:09:37.898
120	4	JK	t	2026-05-10 11:09:37.905	2026-05-10 11:09:37.905
121	4	Kangaro	t	2026-05-10 11:09:37.909	2026-05-10 11:09:37.909
122	4	Fevicol	t	2026-05-10 11:09:37.917	2026-05-10 11:09:37.917
123	4	Camlin	t	2026-05-10 11:09:37.922	2026-05-10 11:09:37.922
\.


--
-- Data for Name: damage_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.damage_headers (id, outlet_id, damage_no, damage_date, total_value, status, created_by, created_at, approval_status) FROM stdin;
1	3	DMG-0001	2026-04-23	2500.00	OPEN	\N	2026-04-23 10:31:09.602976	APPROVED
2	3	DM-2-26	2026-04-23	800.00	OPEN	\N	2026-04-23 11:08:44.108624	APPROVED
4	3	DM-3-26	2026-04-23	2500.00	OPEN	\N	2026-04-23 11:22:04.114852	APPROVED
7	3	DM-6-26	2026-05-03	800.00	OPEN	\N	2026-05-03 08:25:29.96218	APPROVED
6	3	DM-5-26	2026-04-30	100.00	OPEN	\N	2026-04-30 04:53:19.264383	APPROVED
5	3	DM-4-26	2026-04-28	2500.00	OPEN	\N	2026-04-28 07:39:48.780157	APPROVED
8	3	DM-7-26	2026-05-03	400.00	OPEN	\N	2026-05-03 08:26:16.792566	APPROVED
10	3	DM-8-26	2026-05-10	5000.00	OPEN	\N	2026-05-10 10:12:06.811396	APPROVED
11	3	DM-9-26	2026-05-10	10.00	OPEN	\N	2026-05-10 11:48:18.902633	APPROVED
\.


--
-- Data for Name: damage_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.damage_items (id, damage_id, item_id, qty, rate, remarks, amount, created_at) FROM stdin;
1	1	297	10.00	250.00	HHG	2500.00	2026-04-23 10:31:09.602976
2	2	252	10.00	80.00	J	800.00	2026-04-23 11:08:44.108624
4	4	297	10.00	250.00	10	2500.00	2026-04-23 11:22:04.114852
5	5	297	10.00	250.00	uyt	2500.00	2026-04-28 07:39:48.780157
6	6	269	10.00	10.00	fff	100.00	2026-04-30 04:53:19.264383
7	7	252	10.00	80.00	io	800.00	2026-05-03 08:25:29.96218
8	8	269	40.00	10.00	hfg	400.00	2026-05-03 08:26:16.792566
10	10	297	20.00	250.00	op	5000.00	2026-05-10 10:12:06.811396
11	11	269	1.00	10.00	EWWERW	10.00	2026-05-10 11:48:18.902633
\.


--
-- Data for Name: goods_receipt_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.goods_receipt_items (id, grn_id, item_code, item_name, brand, unit, qty, rate, tax, amount, gst_amount, expiry_date, item_id, status) FROM stdin;
4	3	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	5.00	800.00	40.00	2026-04-23	252	CLOSED
5	4	ITM046	A4 Paper	JK	Nos	10.00	250.00	12.00	2500.00	300.00	2026-04-23	297	CLOSED
7	6	ITM046	A4 Paper	JK	Nos	10.00	250.00	12.00	2500.00	300.00	2026-04-23	297	CLOSED
11	10	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	5.00	800.00	40.00	2026-04-28	252	CLOSED
12	11	ITM046	A4 Paper	JK	Nos	10.00	250.00	12.00	2500.00	300.00	2026-04-30	297	CLOSED
13	12	ITM001	Basmati Rice	India Gate	Nos	100.00	80.00	5.00	8000.00	400.00	2026-04-30	252	CLOSED
22	21	ITM046	A4 Paper	JK	Nos	10.00	250.00	12.00	2500.00	300.00	2026-05-10	297	CLOSED
23	22	ITM018	Biscuits	Parle-G	Nos	1.00	10.00	12.00	10.00	1.20	2026-05-10	269	CLOSED
24	23	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	5.00	800.00	40.00	2026-05-10	252	CLOSED
25	24	ITM046	A4 Paper	JK	Nos	10.00	250.00	12.00	2500.00	300.00	2026-05-10	297	CLOSED
26	25	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	5.00	800.00	40.00	2026-05-10	252	CLOSED
27	26	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	5.00	800.00	40.00	2026-05-10	252	CLOSED
28	27	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	5.00	800.00	40.00	2026-05-10	302	CLOSED
31	30	ITM018	Biscuits	Parle-G	Nos	10.00	10.00	12.00	100.00	12.00	2026-05-10	269	CLOSED
32	31	ITM016	Bread	Britannia	Nos	10.00	40.00	5.00	400.00	20.00	2026-05-10	267	CLOSED
33	32	ITM018	Biscuits	Parle-G	Nos	10.00	10.00	12.00	100.00	12.00	2026-05-16	269	CLOSED
\.


--
-- Data for Name: goods_receipts; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.goods_receipts (id, outlet_id, grn_no, manual_no, po_no, supplier_id, receipt_date, supplier_bill_no, total_amount, total_gst, net_amount, status, created_by, created_at, updated_at) FROM stdin;
3	3	REC-1-26/27	1276	\N	85	2026-04-23	11	800.00	40.00	840.00	CLOSED	\N	2026-04-23 10:30:35.424	2026-04-23 10:30:35.424
4	3	RE1-2-26	1276	\N	85	2026-04-23	0	2500.00	300.00	2800.00	CLOSED	\N	2026-04-23 11:08:30.006	2026-04-23 11:08:30.006
6	3	RE1-3-26	1276	\N	85	2026-04-23	122	2500.00	300.00	2800.00	CLOSED	\N	2026-04-23 11:21:20.783	2026-04-23 11:21:20.783
10	3	RE1-4-26	1276	9	85	2026-04-28	111	800.00	40.00	840.00	CLOSED	\N	2026-04-28 07:39:20.68	2026-04-28 07:39:20.68
11	3	RE1-5-26	1276	8	53	2026-04-30	0	2500.00	300.00	2800.00	CLOSED	\N	2026-04-30 04:52:34.656	2026-04-30 04:52:34.656
12	3	RE1-6-26	1276	\N	85	2026-04-30	1111	8000.00	400.00	8400.00	CLOSED	\N	2026-04-30 04:52:58.784	2026-04-30 04:52:58.784
21	3	RE1-7-26	1276	19	53	2026-05-10	10	2500.00	300.00	2800.00	CLOSED	\N	2026-05-10 10:10:01.67	2026-05-10 10:10:01.67
22	3	RE1-8-26	1276	18	53	2026-05-10	11	10.00	1.20	11.20	CLOSED	\N	2026-05-10 10:10:08.141	2026-05-10 10:10:08.141
23	3	RE1-9-26	1276	16	68	2026-05-10	44	800.00	40.00	840.00	CLOSED	\N	2026-05-10 10:10:13.13	2026-05-10 10:10:13.13
24	3	RE1-10-26	1276	15	53	2026-05-10		2500.00	300.00	2800.00	CLOSED	\N	2026-05-10 10:10:18.528	2026-05-10 10:10:18.528
25	3	RE1-11-26	1276	14	68	2026-05-10	475	800.00	40.00	840.00	CLOSED	\N	2026-05-10 10:10:28.3	2026-05-10 10:10:28.3
26	3	RE1-12-26	1276	12	53	2026-05-10	445	800.00	40.00	840.00	CLOSED	\N	2026-05-10 10:10:35.106	2026-05-10 10:10:35.106
27	4	REC2-1-26/27	1276	21	103	2026-05-10	0	800.00	40.00	840.00	CLOSED	\N	2026-05-10 11:16:55.936	2026-05-10 11:16:55.936
30	3	RE1-13-26	1276	\N	85	2026-05-10	111111	100.00	12.00	112.00	CLOSED	\N	2026-05-10 11:49:48.811	2026-05-10 11:49:48.811
31	3	RE1-14-26	1276	22	85	2026-05-10	044	400.00	20.00	420.00	CLOSED	\N	2026-05-10 11:50:58.926	2026-05-10 11:50:58.926
32	3	RE1-15-26	1276	\N	87	2026-05-16	0	100.00	12.00	112.00	CLOSED	\N	2026-05-16 07:55:51.483	2026-05-16 07:55:51.483
\.


--
-- Data for Name: issue_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.issue_headers (id, outlet_id, issue_no, department, indent_no, issue_type, issue_date, open_request_no, status, created_by, created_at) FROM stdin;
2	3	IND-1-26/27	CAFE	IND-1-26/27	Internal	2026-04-23	\N	CLOSED	\N	2026-04-23 10:30:49.331797
4	3	IS-2-26	CAFE	IS-2-26	Internal	2026-04-23	\N	CLOSED	\N	2026-04-23 11:21:40.233893
5	3	IS-3-26	CAFE	IS-3-26	Internal	2026-04-30	\N	CLOSED	\N	2026-04-30 04:52:18.739594
8	3	IS-4-26	CAFE	IS-4-26	Internal	2026-05-10	10	CLOSED	\N	2026-05-10 10:10:51.89177
9	3	IS-5-26	CAFE	IS-5-26	Internal	2026-05-10	9	CLOSED	\N	2026-05-10 10:10:56.171896
13	3	IS-6-26	CAFE	IS-6-26	Internal	2026-05-10	8	CLOSED	\N	2026-05-10 10:11:12.700137
15	3	IS-7-26	CAFE	IS-7-26	Internal	2026-05-10	8	CLOSED	\N	2026-05-10 10:11:33.464383
16	3	IS-8-26	CAFE	IS-8-26	Internal	2026-05-10	6	CLOSED	\N	2026-05-10 10:11:41.200454
17	3	IS-9-26	CAFE	IS-9-26	Internal	2026-05-10	4	CLOSED	\N	2026-05-10 10:11:44.529773
18	4	ISU2-1-26/27	KITCHEN	ISU2-1-26/27	Internal	2026-05-10	11	CLOSED	\N	2026-05-10 11:16:28.3867
19	3	IS-10-26	CAFE	IS-10-26	Internal	2026-05-10	\N	CLOSED	\N	2026-05-10 11:49:02.644405
20	3	IS-11-26	CAFE	IS-11-26	Guest	2026-05-10	\N	CLOSED	\N	2026-05-10 11:53:02.253597
22	3	IS-12-26	CAFE	IS-12-26	Guest	2026-05-16	\N	CLOSED	\N	2026-05-16 07:56:19.526834
\.


--
-- Data for Name: issue_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.issue_items (id, issue_id, item_id, qty, rate, tax, amount, created_at, item_code, status) FROM stdin;
3	2	252	10.00	80.00	5.00	\N	2026-04-23 10:30:49.331797	ITM001	CLOSED
5	4	252	20.00	80.00	5.00	\N	2026-04-23 11:21:40.233893	ITM001	CLOSED
6	5	297	10.00	250.00	12.00	\N	2026-04-30 04:52:18.739594	ITM046	CLOSED
9	8	268	10.00	45.00	5.00	\N	2026-05-10 10:10:51.89177	ITM017	CLOSED
10	9	268	10.00	45.00	5.00	\N	2026-05-10 10:10:56.171896	ITM017	CLOSED
23	13	252	20.00	80.00	5.00	\N	2026-05-10 10:11:12.700137	ITM001	CLOSED
24	13	263	20.00	55.00	12.00	\N	2026-05-10 10:11:12.700137	ITM012	CLOSED
25	13	267	14.00	40.00	5.00	\N	2026-05-10 10:11:12.700137	ITM016	CLOSED
27	15	268	20.00	45.00	5.00	\N	2026-05-10 10:11:33.464383	ITM017	CLOSED
28	16	297	10.00	250.00	12.00	\N	2026-05-10 10:11:41.200454	ITM046	CLOSED
29	17	252	10.00	80.00	5.00	\N	2026-05-10 10:11:44.529773	ITM001	CLOSED
30	18	319	10.00	10.00	12.00	\N	2026-05-10 11:16:28.3867	ITM018	CLOSED
31	19	297	10.00	250.00	12.00	\N	2026-05-10 11:49:02.644405	ITM046	CLOSED
32	20	269	10.00	10.00	12.00	\N	2026-05-10 11:53:02.253597	ITM018	CLOSED
34	22	269	10.00	10.00	12.00	\N	2026-05-16 07:56:19.526834	ITM018	CLOSED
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
13	3	Food Grains	t	2026-04-23 10:22:22.843	2026-04-23 10:22:22.843
14	3	Spices	t	2026-04-23 10:22:22.891	2026-04-23 10:22:22.891
15	3	Grocery	t	2026-04-23 10:22:22.919	2026-04-23 10:22:22.919
16	3	Dairy	t	2026-04-23 10:22:22.937	2026-04-23 10:22:22.937
17	3	Bakery	t	2026-04-23 10:22:22.979	2026-04-23 10:22:22.979
18	3	Snacks	t	2026-04-23 10:22:22.995	2026-04-23 10:22:22.995
19	3	Beverage	t	2026-04-23 10:22:23.027	2026-04-23 10:22:23.027
20	3	Poultry	t	2026-04-23 10:22:23.07	2026-04-23 10:22:23.07
21	3	Meat	t	2026-04-23 10:22:23.08	2026-04-23 10:22:23.08
22	3	Personal Care	t	2026-04-23 10:22:23.1	2026-04-23 10:22:23.1
23	3	Cleaning	t	2026-04-23 10:22:23.141	2026-04-23 10:22:23.141
24	3	Stationery	t	2026-04-23 10:22:23.227	2026-04-23 10:22:23.227
25	4	Food Grains	t	2026-05-10 11:09:37.535	2026-05-10 11:09:37.535
26	4	Spices	t	2026-05-10 11:09:37.584	2026-05-10 11:09:37.584
27	4	Grocery	t	2026-05-10 11:09:37.61	2026-05-10 11:09:37.61
28	4	Dairy	t	2026-05-10 11:09:37.63	2026-05-10 11:09:37.63
29	4	Bakery	t	2026-05-10 11:09:37.666	2026-05-10 11:09:37.666
30	4	Snacks	t	2026-05-10 11:09:37.683	2026-05-10 11:09:37.683
31	4	Beverage	t	2026-05-10 11:09:37.713	2026-05-10 11:09:37.713
32	4	Poultry	t	2026-05-10 11:09:37.757	2026-05-10 11:09:37.757
33	4	Meat	t	2026-05-10 11:09:37.767	2026-05-10 11:09:37.767
34	4	Personal Care	t	2026-05-10 11:09:37.789	2026-05-10 11:09:37.789
35	4	Cleaning	t	2026-05-10 11:09:37.827	2026-05-10 11:09:37.827
36	4	Stationery	t	2026-05-10 11:09:37.879	2026-05-10 11:09:37.879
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
252	3	ITM001	Basmati Rice	Food Grains	Rice	India Gate	Nos	80.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.852	2026-04-23 10:22:22.852	5
253	3	ITM002	Wheat Flour	Food Grains	Atta	Aashirvaad	Nos	45.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.865	2026-04-23 10:22:22.865	5
254	3	ITM003	Sugar	Food Grains	Sweetener	Madhur	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.875	2026-04-23 10:22:22.875	5
255	3	ITM004	Salt	Food Grains	Spices	Tata	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.885	2026-04-23 10:22:22.885	5
256	3	ITM005	Turmeric Powder	Spices	Masala	Everest	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.897	2026-04-23 10:22:22.897	5
257	3	ITM006	Red Chilli Powder	Spices	Masala	Catch	Nos	70.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.902	2026-04-23 10:22:22.902	5
258	3	ITM007	Coriander Powder	Spices	Masala	MDH	Nos	65.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.907	2026-04-23 10:22:22.907	5
259	3	ITM008	Garam Masala	Spices	Masala	Everest	Nos	90.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.909	2026-04-23 10:22:22.909	5
260	3	ITM009	Cooking Oil	Grocery	Oil	Fortune	Nos	150.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.924	2026-04-23 10:22:22.925	5
261	3	ITM010	Mustard Oil	Grocery	Oil	Dhara	Nos	170.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.93	2026-04-23 10:22:22.93	5
262	3	ITM011	Milk 1L	Dairy	Milk	Amul	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.946	2026-04-23 10:22:22.947	5
263	3	ITM012	Butter	Dairy	Butter	Amul	Nos	55.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.952	2026-04-23 10:22:22.953	12
264	3	ITM013	Cheese	Dairy	Cheese	Britannia	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.961	2026-04-23 10:22:22.961	12
265	3	ITM014	Paneer	Dairy	Paneer	Amul	Nos	80.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.965	2026-04-23 10:22:22.965	5
266	3	ITM015	Curd	Dairy	Curd	Mother Dairy	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.975	2026-04-23 10:22:22.975	5
267	3	ITM016	Bread	Bakery	Bread	Britannia	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.984	2026-04-23 10:22:22.984	5
268	3	ITM017	Brown Bread	Bakery	Bread	Harvest	Nos	45.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.99	2026-04-23 10:22:22.99	5
269	3	ITM018	Biscuits	Snacks	Biscuits	Parle-G	Nos	10.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:22.999	2026-04-23 10:22:22.999	12
270	3	ITM019	Namkeen	Snacks	Namkeen	Haldiram	Nos	30.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.009	2026-04-23 10:22:23.009	12
271	3	ITM020	Chips	Snacks	Chips	Lays	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.017	2026-04-23 10:22:23.017	12
272	3	ITM021	Soft Drink	Beverage	Cold Drink	Coca-Cola	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.032	2026-04-23 10:22:23.032	28
273	3	ITM022	Juice	Beverage	Juice	Real	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.041	2026-04-23 10:22:23.041	12
274	3	ITM023	Tea	Beverage	Tea	Tata Tea	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.049	2026-04-23 10:22:23.049	5
275	3	ITM024	Coffee	Beverage	Coffee	Nescafe	Nos	300.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.057	2026-04-23 10:22:23.057	12
276	3	ITM025	Mineral Water	Beverage	Water	Bisleri	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.064	2026-04-23 10:22:23.064	5
277	3	ITM026	Eggs	Poultry	Egg	Local	Nos	6.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.075	2026-04-23 10:22:23.075	0
278	3	ITM027	Chicken	Meat	Poultry	Fresh	Nos	220.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.086	2026-04-23 10:22:23.086	5
279	3	ITM028	Mutton	Meat	Red Meat	Fresh	Nos	650.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.09	2026-04-23 10:22:23.09	5
280	3	ITM029	Fish	Meat	Seafood	Fresh	Nos	300.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.094	2026-04-23 10:22:23.094	5
281	3	ITM030	Toothpaste	Personal Care	Oral	Colgate	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.105	2026-04-23 10:22:23.105	18
282	3	ITM031	Soap	Personal Care	Bath	Lux	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.113	2026-04-23 10:22:23.113	18
283	3	ITM032	Shampoo	Personal Care	Hair	Clinic Plus	Nos	150.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.122	2026-04-23 10:22:23.122	18
284	3	ITM033	Hair Oil	Personal Care	Hair	Parachute	Nos	140.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.126	2026-04-23 10:22:23.126	18
285	3	ITM034	Face Wash	Personal Care	Skin	Himalaya	Nos	130.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.136	2026-04-23 10:22:23.136	18
286	3	ITM035	Detergent Powder	Cleaning	Laundry	Surf Excel	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.146	2026-04-23 10:22:23.146	18
287	3	ITM036	Dishwash Liquid	Cleaning	Utensils	Vim	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.189	2026-04-23 10:22:23.189	18
288	3	ITM037	Floor Cleaner	Cleaning	Home	Lizol	Nos	180.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.206	2026-04-23 10:22:23.206	18
289	3	ITM038	Toilet Cleaner	Cleaning	Bathroom	Harpic	Nos	95.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.214	2026-04-23 10:22:23.214	18
290	3	ITM039	Room Freshener	Cleaning	Home	Odonil	Nos	110.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.219	2026-04-23 10:22:23.219	18
291	3	ITM040	Phenyl	Cleaning	Home	Local	Nos	90.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.22	2026-04-23 10:22:23.22	18
292	3	ITM041	Notebook	Stationery	Paper	Classmate	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.238	2026-04-23 10:22:23.238	12
293	3	ITM042	Pen	Stationery	Writing	Reynolds	Nos	10.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.252	2026-04-23 10:22:23.253	12
294	3	ITM043	Pencil	Stationery	Writing	Nataraj	Nos	5.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.257	2026-04-23 10:22:23.257	12
295	3	ITM044	Eraser	Stationery	Writing	Apsara	Nos	3.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.262	2026-04-23 10:22:23.262	12
296	3	ITM045	Sharpener	Stationery	Writing	Apsara	Nos	5.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.264	2026-04-23 10:22:23.264	12
297	3	ITM046	A4 Paper	Stationery	Paper	JK	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.27	2026-04-23 10:22:23.27	12
298	3	ITM047	Stapler	Stationery	Office	Kangaro	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.279	2026-04-23 10:22:23.279	18
299	3	ITM048	Stapler Pins	Stationery	Office	Kangaro	Nos	30.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.28	2026-04-23 10:22:23.28	18
300	3	ITM049	Glue	Stationery	Office	Fevicol	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.286	2026-04-23 10:22:23.286	18
301	3	ITM050	Marker	Stationery	Writing	Camlin	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-04-23 10:22:23.298	2026-04-23 10:22:23.298	18
302	4	ITM001	Basmati Rice	Food Grains	Rice	India Gate	Nos	80.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.543	2026-05-10 11:09:37.544	5
303	4	ITM002	Wheat Flour	Food Grains	Atta	Aashirvaad	Nos	45.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.555	2026-05-10 11:09:37.555	5
304	4	ITM003	Sugar	Food Grains	Sweetener	Madhur	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.566	2026-05-10 11:09:37.566	5
305	4	ITM004	Salt	Food Grains	Spices	Tata	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.574	2026-05-10 11:09:37.575	5
306	4	ITM005	Turmeric Powder	Spices	Masala	Everest	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.59	2026-05-10 11:09:37.59	5
307	4	ITM006	Red Chilli Powder	Spices	Masala	Catch	Nos	70.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.597	2026-05-10 11:09:37.597	5
308	4	ITM007	Coriander Powder	Spices	Masala	MDH	Nos	65.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.601	2026-05-10 11:09:37.601	5
309	4	ITM008	Garam Masala	Spices	Masala	Everest	Nos	90.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.603	2026-05-10 11:09:37.603	5
310	4	ITM009	Cooking Oil	Grocery	Oil	Fortune	Nos	150.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.617	2026-05-10 11:09:37.617	5
311	4	ITM010	Mustard Oil	Grocery	Oil	Dhara	Nos	170.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.622	2026-05-10 11:09:37.622	5
312	4	ITM011	Milk 1L	Dairy	Milk	Amul	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.635	2026-05-10 11:09:37.635	5
313	4	ITM012	Butter	Dairy	Butter	Amul	Nos	55.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.64	2026-05-10 11:09:37.64	12
314	4	ITM013	Cheese	Dairy	Cheese	Britannia	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.651	2026-05-10 11:09:37.651	12
315	4	ITM014	Paneer	Dairy	Paneer	Amul	Nos	80.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.656	2026-05-10 11:09:37.656	5
316	4	ITM015	Curd	Dairy	Curd	Mother Dairy	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.663	2026-05-10 11:09:37.664	5
317	4	ITM016	Bread	Bakery	Bread	Britannia	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.671	2026-05-10 11:09:37.671	5
318	4	ITM017	Brown Bread	Bakery	Bread	Harvest	Nos	45.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.677	2026-05-10 11:09:37.677	5
319	4	ITM018	Biscuits	Snacks	Biscuits	Parle-G	Nos	10.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.687	2026-05-10 11:09:37.687	12
320	4	ITM019	Namkeen	Snacks	Namkeen	Haldiram	Nos	30.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.696	2026-05-10 11:09:37.696	12
321	4	ITM020	Chips	Snacks	Chips	Lays	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.704	2026-05-10 11:09:37.705	12
322	4	ITM021	Soft Drink	Beverage	Cold Drink	Coca-Cola	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.718	2026-05-10 11:09:37.719	28
323	4	ITM022	Juice	Beverage	Juice	Real	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.727	2026-05-10 11:09:37.727	12
324	4	ITM023	Tea	Beverage	Tea	Tata Tea	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.734	2026-05-10 11:09:37.734	5
325	4	ITM024	Coffee	Beverage	Coffee	Nescafe	Nos	300.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.743	2026-05-10 11:09:37.743	12
326	4	ITM025	Mineral Water	Beverage	Water	Bisleri	Nos	20.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.75	2026-05-10 11:09:37.751	5
327	4	ITM026	Eggs	Poultry	Egg	Local	Nos	6.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.762	2026-05-10 11:09:37.762	0
328	4	ITM027	Chicken	Meat	Poultry	Fresh	Nos	220.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.772	2026-05-10 11:09:37.772	5
329	4	ITM028	Mutton	Meat	Red Meat	Fresh	Nos	650.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.778	2026-05-10 11:09:37.778	5
330	4	ITM029	Fish	Meat	Seafood	Fresh	Nos	300.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.783	2026-05-10 11:09:37.783	5
331	4	ITM030	Toothpaste	Personal Care	Oral	Colgate	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.795	2026-05-10 11:09:37.795	18
332	4	ITM031	Soap	Personal Care	Bath	Lux	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.802	2026-05-10 11:09:37.802	18
333	4	ITM032	Shampoo	Personal Care	Hair	Clinic Plus	Nos	150.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.809	2026-05-10 11:09:37.809	18
334	4	ITM033	Hair Oil	Personal Care	Hair	Parachute	Nos	140.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.814	2026-05-10 11:09:37.814	18
335	4	ITM034	Face Wash	Personal Care	Skin	Himalaya	Nos	130.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.822	2026-05-10 11:09:37.822	18
336	4	ITM035	Detergent Powder	Cleaning	Laundry	Surf Excel	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.832	2026-05-10 11:09:37.832	18
337	4	ITM036	Dishwash Liquid	Cleaning	Utensils	Vim	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.842	2026-05-10 11:09:37.842	18
338	4	ITM037	Floor Cleaner	Cleaning	Home	Lizol	Nos	180.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.849	2026-05-10 11:09:37.85	18
339	4	ITM038	Toilet Cleaner	Cleaning	Bathroom	Harpic	Nos	95.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.857	2026-05-10 11:09:37.857	18
340	4	ITM039	Room Freshener	Cleaning	Home	Odonil	Nos	110.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.871	2026-05-10 11:09:37.871	18
341	4	ITM040	Phenyl	Cleaning	Home	Local	Nos	90.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.873	2026-05-10 11:09:37.873	18
342	4	ITM041	Notebook	Stationery	Paper	Classmate	Nos	50.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.884	2026-05-10 11:09:37.884	12
343	4	ITM042	Pen	Stationery	Writing	Reynolds	Nos	10.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.891	2026-05-10 11:09:37.891	12
344	4	ITM043	Pencil	Stationery	Writing	Nataraj	Nos	5.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.896	2026-05-10 11:09:37.896	12
345	4	ITM044	Eraser	Stationery	Writing	Apsara	Nos	3.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.9	2026-05-10 11:09:37.901	12
346	4	ITM045	Sharpener	Stationery	Writing	Apsara	Nos	5.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.902	2026-05-10 11:09:37.902	12
347	4	ITM046	A4 Paper	Stationery	Paper	JK	Nos	250.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.906	2026-05-10 11:09:37.906	12
348	4	ITM047	Stapler	Stationery	Office	Kangaro	Nos	120.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.913	2026-05-10 11:09:37.913	18
349	4	ITM048	Stapler Pins	Stationery	Office	Kangaro	Nos	30.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.915	2026-05-10 11:09:37.915	18
350	4	ITM049	Glue	Stationery	Office	Fevicol	Nos	60.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.919	2026-05-10 11:09:37.919	18
351	4	ITM050	Marker	Stationery	Writing	Camlin	Nos	40.00	50.00	10	200	t	t	\N	\N	\N	2026-05-10 11:09:37.923	2026-05-10 11:09:37.923	18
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
36	3	13	Rice	t	2026-04-23 10:22:22.849	2026-04-23 10:22:22.849
37	3	13	Atta	t	2026-04-23 10:22:22.862	2026-04-23 10:22:22.862
38	3	13	Sweetener	t	2026-04-23 10:22:22.873	2026-04-23 10:22:22.873
39	3	13	Spices	t	2026-04-23 10:22:22.882	2026-04-23 10:22:22.882
40	3	14	Masala	t	2026-04-23 10:22:22.895	2026-04-23 10:22:22.895
41	3	15	Oil	t	2026-04-23 10:22:22.922	2026-04-23 10:22:22.922
42	3	16	Milk	t	2026-04-23 10:22:22.943	2026-04-23 10:22:22.943
43	3	16	Butter	t	2026-04-23 10:22:22.951	2026-04-23 10:22:22.951
44	3	16	Cheese	t	2026-04-23 10:22:22.959	2026-04-23 10:22:22.959
45	3	16	Paneer	t	2026-04-23 10:22:22.963	2026-04-23 10:22:22.963
46	3	16	Curd	t	2026-04-23 10:22:22.972	2026-04-23 10:22:22.972
47	3	17	Bread	t	2026-04-23 10:22:22.982	2026-04-23 10:22:22.982
48	3	18	Biscuits	t	2026-04-23 10:22:22.998	2026-04-23 10:22:22.998
49	3	18	Namkeen	t	2026-04-23 10:22:23.006	2026-04-23 10:22:23.006
50	3	18	Chips	t	2026-04-23 10:22:23.015	2026-04-23 10:22:23.015
51	3	19	Cold Drink	t	2026-04-23 10:22:23.03	2026-04-23 10:22:23.03
52	3	19	Juice	t	2026-04-23 10:22:23.04	2026-04-23 10:22:23.04
53	3	19	Tea	t	2026-04-23 10:22:23.047	2026-04-23 10:22:23.047
54	3	19	Coffee	t	2026-04-23 10:22:23.055	2026-04-23 10:22:23.055
55	3	19	Water	t	2026-04-23 10:22:23.062	2026-04-23 10:22:23.062
56	3	20	Egg	t	2026-04-23 10:22:23.073	2026-04-23 10:22:23.073
57	3	21	Poultry	t	2026-04-23 10:22:23.084	2026-04-23 10:22:23.084
58	3	21	Red Meat	t	2026-04-23 10:22:23.088	2026-04-23 10:22:23.088
59	3	21	Seafood	t	2026-04-23 10:22:23.093	2026-04-23 10:22:23.093
60	3	22	Oral	t	2026-04-23 10:22:23.103	2026-04-23 10:22:23.103
61	3	22	Bath	t	2026-04-23 10:22:23.111	2026-04-23 10:22:23.111
62	3	22	Hair	t	2026-04-23 10:22:23.12	2026-04-23 10:22:23.12
63	3	22	Skin	t	2026-04-23 10:22:23.134	2026-04-23 10:22:23.134
64	3	23	Laundry	t	2026-04-23 10:22:23.144	2026-04-23 10:22:23.144
65	3	23	Utensils	t	2026-04-23 10:22:23.153	2026-04-23 10:22:23.153
66	3	23	Home	t	2026-04-23 10:22:23.204	2026-04-23 10:22:23.204
67	3	23	Bathroom	t	2026-04-23 10:22:23.212	2026-04-23 10:22:23.212
68	3	24	Paper	t	2026-04-23 10:22:23.23	2026-04-23 10:22:23.23
69	3	24	Writing	t	2026-04-23 10:22:23.25	2026-04-23 10:22:23.25
70	3	24	Office	t	2026-04-23 10:22:23.277	2026-04-23 10:22:23.277
71	4	25	Rice	t	2026-05-10 11:09:37.541	2026-05-10 11:09:37.541
72	4	25	Atta	t	2026-05-10 11:09:37.553	2026-05-10 11:09:37.553
73	4	25	Sweetener	t	2026-05-10 11:09:37.564	2026-05-10 11:09:37.564
74	4	25	Spices	t	2026-05-10 11:09:37.573	2026-05-10 11:09:37.573
75	4	26	Masala	t	2026-05-10 11:09:37.587	2026-05-10 11:09:37.587
76	4	27	Oil	t	2026-05-10 11:09:37.615	2026-05-10 11:09:37.615
77	4	28	Milk	t	2026-05-10 11:09:37.634	2026-05-10 11:09:37.634
78	4	28	Butter	t	2026-05-10 11:09:37.638	2026-05-10 11:09:37.638
79	4	28	Cheese	t	2026-05-10 11:09:37.649	2026-05-10 11:09:37.649
80	4	28	Paneer	t	2026-05-10 11:09:37.654	2026-05-10 11:09:37.654
81	4	28	Curd	t	2026-05-10 11:09:37.661	2026-05-10 11:09:37.661
82	4	29	Bread	t	2026-05-10 11:09:37.669	2026-05-10 11:09:37.669
83	4	30	Biscuits	t	2026-05-10 11:09:37.685	2026-05-10 11:09:37.685
84	4	30	Namkeen	t	2026-05-10 11:09:37.694	2026-05-10 11:09:37.694
85	4	30	Chips	t	2026-05-10 11:09:37.701	2026-05-10 11:09:37.701
86	4	31	Cold Drink	t	2026-05-10 11:09:37.716	2026-05-10 11:09:37.716
87	4	31	Juice	t	2026-05-10 11:09:37.724	2026-05-10 11:09:37.724
88	4	31	Tea	t	2026-05-10 11:09:37.732	2026-05-10 11:09:37.732
89	4	31	Coffee	t	2026-05-10 11:09:37.74	2026-05-10 11:09:37.74
90	4	31	Water	t	2026-05-10 11:09:37.749	2026-05-10 11:09:37.749
91	4	32	Egg	t	2026-05-10 11:09:37.76	2026-05-10 11:09:37.76
92	4	33	Poultry	t	2026-05-10 11:09:37.77	2026-05-10 11:09:37.77
93	4	33	Red Meat	t	2026-05-10 11:09:37.776	2026-05-10 11:09:37.776
94	4	33	Seafood	t	2026-05-10 11:09:37.781	2026-05-10 11:09:37.781
95	4	34	Oral	t	2026-05-10 11:09:37.792	2026-05-10 11:09:37.792
96	4	34	Bath	t	2026-05-10 11:09:37.8	2026-05-10 11:09:37.8
97	4	34	Hair	t	2026-05-10 11:09:37.808	2026-05-10 11:09:37.808
98	4	34	Skin	t	2026-05-10 11:09:37.82	2026-05-10 11:09:37.82
99	4	35	Laundry	t	2026-05-10 11:09:37.831	2026-05-10 11:09:37.831
100	4	35	Utensils	t	2026-05-10 11:09:37.84	2026-05-10 11:09:37.84
101	4	35	Home	t	2026-05-10 11:09:37.847	2026-05-10 11:09:37.847
102	4	35	Bathroom	t	2026-05-10 11:09:37.856	2026-05-10 11:09:37.856
103	4	36	Paper	t	2026-05-10 11:09:37.882	2026-05-10 11:09:37.882
104	4	36	Writing	t	2026-05-10 11:09:37.89	2026-05-10 11:09:37.89
105	4	36	Office	t	2026-05-10 11:09:37.912	2026-05-10 11:09:37.912
\.


--
-- Data for Name: numbering_settings; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.numbering_settings (id, outlet_id, module, start_date, start_no, prefix, postfix, last_used_no, created_at, updated_at) FROM stdin;
1	1	PO	2026-01-01	1	PO-	-26	0	2026-04-17 06:32:04.917	2026-04-17 06:32:04.917
2	1	RECEIVING	2026-01-01	1	REC-	-26	0	2026-04-17 06:32:04.974	2026-04-17 06:32:04.974
4	3	PO	2026-01-01	1	PO1-	-26	0	2026-04-23 10:22:01.632	2026-04-23 11:06:37.237
5	3	RECEIVING	2026-01-01	1	RE1-	-26	0	2026-04-23 10:22:01.688	2026-04-23 11:06:37.245
6	3	ISSUE	2026-01-01	1	IS-	-26	0	2026-04-23 10:22:01.694	2026-04-23 11:07:02.365
7	3	DAMAGE	2026-01-01	1	DM-	-26	0	2026-04-23 10:58:06.869	2026-04-23 11:07:02.371
8	3	REQUEST	2026-01-01	1	REQ-	-26	0	2026-04-23 10:58:06.88	2026-04-23 11:07:02.377
3	1	ISSUE	2026-01-01	1	INT-	-26	0	2026-04-17 06:32:04.984	2026-04-23 11:17:04.584
9	1	DAMAGE	2026-01-01	1	Dmg-	-26	0	2026-04-23 11:17:04.593	2026-04-23 11:17:04.593
10	1	REQUEST	2026-01-01	1	req-	-26	0	2026-04-23 11:17:04.605	2026-04-23 11:17:04.605
11	4	PO	2026-01-01	1	PO2-	-26/27	0	2026-05-10 11:08:05.056	2026-05-10 11:09:05.621
12	4	RECEIVING	2026-01-01	1	REC2-	-26/27	0	2026-05-10 11:08:05.126	2026-05-10 11:09:05.69
13	4	ISSUE	2026-01-01	1	ISU2-	-26/27	0	2026-05-10 11:08:05.131	2026-05-10 11:09:05.696
14	4	DAMAGE	2026-01-01	1	DMG2-	-26/27	0	2026-05-10 11:08:05.138	2026-05-10 11:09:05.707
15	4	REQUEST	2026-01-01	1	REQ2-	-26/27	0	2026-05-10 11:08:05.144	2026-05-10 11:09:05.712
21	5	PO	2026-01-01	1	PO3-	-26/27	0	2026-05-10 11:36:11.575	2026-05-10 11:36:11.575
22	5	RECEIVING	2026-01-01	1	REC3-	-26/27	0	2026-05-10 11:36:11.581	2026-05-10 11:36:11.581
23	5	ISSUE	2026-01-01	1	ISU-	-26/27	0	2026-05-10 11:36:11.587	2026-05-10 11:36:11.587
25	5	REQUEST	2026-01-01	1	REQ3-	-26/27	0	2026-05-10 11:36:11.602	2026-05-10 11:36:11.602
24	5	DAMAGE	2026-01-01	1	DMG-	-26/27	0	2026-05-10 11:36:11.595	2026-05-10 11:36:39.35
\.


--
-- Data for Name: outlets; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.outlets (id, outlet_code, outlet_name, outlet_type, contact_email, contact_phone, recovery_pin_hash, tax_id, is_active, created_at, updated_at) FROM stdin;
1	OUTLET202604171159	hotel xyz	STORE	pms@webline.in		$2b$10$KGPuu.f6Y/s18ly34PtgfeiVqZrXs5gdIvVJVOPTJhrF.XcKivOTK		t	2026-04-17 06:29:51.339	2026-04-17 06:29:51.339
2	OUTLET202604211138	Hotel xyz	STORE	pms@webline.in		$2b$10$/ltle4DfnNN2jGkzduCHSOpD92QudNxT5/AyTl/nv/aGSlLlNVpCW		t	2026-04-21 06:09:31.761	2026-04-21 06:09:31.761
3	OUTLET202604231549	Hotel Webline	RESTAURANT	pms@webline.in		$2b$10$MBfcWAVvRdm1xpku2ub2O.mtXIRAWOtdJarezQgIp7lKbwpfElMkq		t	2026-04-23 10:19:50.4	2026-04-23 10:19:50.4
4	OUTLET202605101634	HOTEL JRJ	STORE	pms@webline.in		$2b$10$oOcVzT/CulL1A62Y1uqsIuCJk7IkvNdpyNQeD4rhSAWP8eTiJc6pC		t	2026-05-10 11:05:14.713	2026-05-10 11:05:14.713
5	OUTLET202605101702	Hotel JAMMU	STORE	pmswebline@gmail.com		$2b$10$03Xl6fT7g7yd3ahBPaH45e4icUjPQb3H4qkvI6e6VTpyr/pyAQH4O		t	2026-05-10 11:33:29.434	2026-05-10 11:33:29.434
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
2	3	Hotel JRJ	Hotel JRJ	Dehradun	Dehradun	Uttarakhand	248001	Vijay	6395059482	pms@webline.in	GSTIN	PAN		\N	t	2026-04-23 10:21:25.837	2026-04-23 10:21:25.837
3	4	HOTEL JRJ	HOTEL JRJ	3, Court Rd, opposite district court, near saurabh hotel, Prince Chowk, Race Course, Dehradun, Uttarakhand 248001	Dehradun	Uttarakhand	248001	HOTEL JRJ	6395059482	pms@webline.in	1234582922	PANDGTRR		\N	t	2026-05-10 11:07:45.857	2026-05-10 11:07:45.857
4	5	Jammu	Jammu	tty	ytut	tuut	65	tyty	667765	67@gmail.com	676	8686		\N	t	2026-05-10 11:34:26.24	2026-05-10 11:34:26.24
\.


--
-- Data for Name: purchase_order_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.purchase_order_items (id, po_id, item_id, item_code, item_name, brand, unit, qty, rate, amount, department, tax, status) FROM stdin;
8	11	252	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	800.00		5	OPEN
6	9	252	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	800.00		5	CLOSED
5	8	297	ITM046	A4 Paper	JK	Nos	10.00	250.00	2500.00		12	CLOSED
16	19	297	ITM046	A4 Paper	JK	Nos	10.00	250.00	2500.00		12	CLOSED
15	18	269	ITM018	Biscuits	Parle-G	Nos	1.00	10.00	10.00		12	CLOSED
13	16	252	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	800.00		5	CLOSED
12	15	297	ITM046	A4 Paper	JK	Nos	10.00	250.00	2500.00		12	CLOSED
11	14	252	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	800.00		5	CLOSED
9	12	252	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	800.00		5	CLOSED
18	21	302	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	800.00		5	CLOSED
19	22	267	ITM016	Bread	Britannia	Nos	10.00	40.00	400.00		5	CLOSED
24	27	252	ITM001	Basmati Rice	India Gate	Nos	10.00	80.00	800.00		5	OPEN
25	28	247	ITM046	A4 Paper	JK	Nos	10.00	250.00	2500.00		12	OPEN
\.


--
-- Data for Name: purchase_orders; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.purchase_orders (id, outlet_id, po_no, manual_no, supplier_id, po_date, total_amount, status, created_by, created_at, updated_at, approval_status) FROM stdin;
11	3	PO1-3-26		87	2026-04-23	800.00	OPEN	3	2026-04-23 11:20:38.495	2026-04-23 11:22:52.203	REJECTED
9	3	PO1-2-26		85	2026-04-23	800.00	CLOSED	3	2026-04-23 11:07:51.684	2026-04-28 07:39:20.697	APPROVED
8	3	PO-1-26/27		53	2026-04-23	2500.00	CLOSED	3	2026-04-23 10:30:02.655	2026-04-30 04:52:34.696	APPROVED
19	3	PO1-9-26		53	2026-04-28	2500.00	CLOSED	3	2026-04-28 08:19:54.195	2026-05-10 10:10:01.708	APPROVED
18	3	PO1-8-26		53	2026-04-28	10.00	CLOSED	3	2026-04-28 07:39:33.657	2026-05-10 10:10:08.158	APPROVED
16	3	PO1-7-26		68	2026-04-23	800.00	CLOSED	3	2026-04-23 11:34:08.303	2026-05-10 10:10:13.146	APPROVED
15	3	PO1-6-26		53	2026-04-23	2500.00	CLOSED	3	2026-04-23 11:33:54.359	2026-05-10 10:10:18.543	APPROVED
14	3	PO1-5-26		68	2026-04-23	800.00	CLOSED	3	2026-04-23 11:33:39.965	2026-05-10 10:10:28.318	APPROVED
12	3	PO1-4-26		53	2026-04-23	800.00	CLOSED	3	2026-04-23 11:32:06.95	2026-05-10 10:10:35.134	APPROVED
21	4	PO2-1-26/27		103	2026-05-10	800.00	CLOSED	5	2026-05-10 11:15:28.091	2026-05-10 11:16:55.969	APPROVED
22	3	PO1-10-26		85	2026-05-10	400.00	CLOSED	3	2026-05-10 11:50:36.371	2026-05-10 11:50:58.945	APPROVED
27	3	PO1-11-26		53	2026-05-16	800.00	OPEN	3	2026-05-16 07:55:00.804	2026-05-16 07:55:00.804	PENDING
28	1	PO-1-26		35	2026-05-16	2500.00	OPEN	1	2026-05-16 10:28:06.788	2026-05-16 10:28:06.788	PENDING
\.


--
-- Data for Name: request_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.request_headers (id, request_no, department, request_date, open_request_no, status, outlet_id, created_by, created_at, approval_status) FROM stdin;
10	REQ-5-26	CAFE	2026-05-10	REQ-5-26	CLOSED	3	\N	2026-05-10 10:09:11.705	APPROVED
9	REQ-4-26	CAFE	2026-05-10	REQ-4-26	CLOSED	3	\N	2026-05-10 10:08:41.612	APPROVED
8	REQ-3-26	CAFE	2026-05-10	REQ-3-26	CLOSED	3	\N	2026-05-10 10:08:12.394	APPROVED
6	REQ-2-26	CAFE	2026-04-23	REQ-2-26	CLOSED	3	\N	2026-04-23 11:20:56.132	APPROVED
4	REQ-1-26	CAFE	2026-04-23	REQ-1-26	CLOSED	3	\N	2026-04-23 11:08:11.67	APPROVED
11	REQ2-1-26/27	KITCHEN	2026-05-10	REQ2-1-26/27	CLOSED	4	\N	2026-05-10 11:15:52.452	APPROVED
14	req-1-26	BAR	2026-05-16	req-1-26	OPEN	1	\N	2026-05-16 10:28:38.435	PENDING
\.


--
-- Data for Name: request_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.request_items (id, request_id, item_id, item_code, qty, rate, tax, status) FROM stdin;
12	10	268	ITM017	10.00	45.00	5	CLOSED
11	9	268	ITM017	10.00	45.00	5	CLOSED
7	8	252	ITM001	20.00	80.00	5	CLOSED
9	8	263	ITM012	20.00	55.00	12	CLOSED
10	8	267	ITM016	14.00	40.00	5	CLOSED
8	8	268	ITM017	50.00	45.00	5	CLOSED
5	6	297	ITM046	10.00	250.00	12	CLOSED
3	4	252	ITM001	10.00	80.00	5	CLOSED
13	11	319	ITM018	10.00	10.00	12	CLOSED
16	14	247	ITM046	10.00	250.00	12	OPEN
\.


--
-- Data for Name: return_headers; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.return_headers (id, return_no, issue_id, return_date, outlet_id, created_by, created_at) FROM stdin;
2	RET-1778413801869	8	2026-05-10	3	\N	2026-05-10 11:50:01.87
\.


--
-- Data for Name: return_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.return_items (id, return_id, issue_item_id, item_id, qty, rate) FROM stdin;
2	2	9	268	10.00	45.00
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
11	2026-04-28 07:55:00.342487
\.


--
-- Data for Name: stock_ledger; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.stock_ledger (id, outlet_id, item_code, txn_date, txn_type, ref_no, qty_in, qty_out, balance, created_at) FROM stdin;
6	3	ITM001	2026-04-23	IN	REC-1-26/27	10.00	0.00	60.00	2026-04-23 10:30:35.448
7	3	ITM001	2026-04-23	ISSUE	IND-1-26/27	0.00	10.00	50.00	2026-04-23 10:30:49.346
8	3	ITM046	2026-04-23	IN	RE1-2-26	10.00	0.00	60.00	2026-04-23 11:08:30.034
11	3	ITM046	2026-04-23	IN	RE1-3-26	10.00	0.00	70.00	2026-04-23 11:21:20.795
12	3	ITM001	2026-04-23	ISSUE	IS-2-26	0.00	20.00	30.00	2026-04-23 11:21:40.252
13	3	ITM046	2026-04-23	DAMAGE	DMG-0001	0.00	10.00	60.00	2026-04-23 11:22:54.833
14	3	ITM001	2026-04-23	DAMAGE	DM-2-26	0.00	10.00	20.00	2026-04-23 11:22:55.041
15	3	ITM046	2026-04-23	DAMAGE	DM-3-26	0.00	10.00	50.00	2026-04-23 11:22:55.182
19	3	ITM001	2026-04-28	IN	RE1-4-26	10.00	0.00	30.00	2026-04-28 07:39:20.687
20	3	ITM046	2026-04-30	ISSUE	IS-3-26	0.00	10.00	40.00	2026-04-30 04:52:18.787
21	3	ITM046	2026-04-30	IN	RE1-5-26	10.00	0.00	50.00	2026-04-30 04:52:34.683
22	3	ITM001	2026-04-30	IN	RE1-6-26	100.00	0.00	130.00	2026-04-30 04:52:58.8
23	3	ITM001	2026-05-03	DAMAGE	DM-6-26	0.00	10.00	120.00	2026-05-03 08:25:48.077
24	3	ITM018	2026-04-30	DAMAGE	DM-5-26	0.00	10.00	40.00	2026-05-03 08:25:48.741
25	3	ITM046	2026-04-28	DAMAGE	DM-4-26	0.00	10.00	40.00	2026-05-03 08:25:48.948
40	3	ITM018	2026-05-03	DAMAGE	DM-7-26	0.00	40.00	0.00	2026-05-10 10:07:25.221
41	3	ITM046	2026-05-10	IN	RE1-7-26	10.00	0.00	50.00	2026-05-10 10:10:01.695
42	3	ITM018	2026-05-10	IN	RE1-8-26	1.00	0.00	1.00	2026-05-10 10:10:08.148
43	3	ITM001	2026-05-10	IN	RE1-9-26	10.00	0.00	130.00	2026-05-10 10:10:13.139
44	3	ITM046	2026-05-10	IN	RE1-10-26	10.00	0.00	60.00	2026-05-10 10:10:18.536
45	3	ITM001	2026-05-10	IN	RE1-11-26	10.00	0.00	140.00	2026-05-10 10:10:28.311
46	3	ITM001	2026-05-10	IN	RE1-12-26	10.00	0.00	150.00	2026-05-10 10:10:35.127
47	3	ITM017	2026-05-10	ISSUE	IS-4-26	0.00	10.00	40.00	2026-05-10 10:10:51.924
48	3	ITM017	2026-05-10	ISSUE	IS-5-26	0.00	10.00	30.00	2026-05-10 10:10:56.199
58	3	ITM001	2026-05-10	ISSUE	IS-6-26	0.00	20.00	130.00	2026-05-10 10:11:12.72
59	3	ITM012	2026-05-10	ISSUE	IS-6-26	0.00	20.00	30.00	2026-05-10 10:11:12.738
60	3	ITM016	2026-05-10	ISSUE	IS-6-26	0.00	14.00	36.00	2026-05-10 10:11:12.751
61	3	ITM017	2026-05-10	ISSUE	IS-7-26	0.00	20.00	10.00	2026-05-10 10:11:33.474
62	3	ITM046	2026-05-10	ISSUE	IS-8-26	0.00	10.00	50.00	2026-05-10 10:11:41.211
63	3	ITM001	2026-05-10	ISSUE	IS-9-26	0.00	10.00	120.00	2026-05-10 10:11:44.541
64	3	ITM046	2026-05-10	DAMAGE	DM-8-26	0.00	20.00	30.00	2026-05-10 10:12:13.867
65	4	ITM018	2026-05-10	ISSUE	ISU2-1-26/27	0.00	10.00	40.00	2026-05-10 11:16:28.405
66	4	ITM001	2026-05-10	IN	REC2-1-26/27	10.00	0.00	60.00	2026-05-10 11:16:55.96
67	4	ITM001	2026-05-10	SUPPLIER_RETURN	SRET-1778411876745	0.00	10.00	50.00	2026-05-10 11:17:56.771
68	3	ITM018	2026-05-10	DAMAGE	DM-9-26	0.00	1.00	0.00	2026-05-10 11:48:39.593
69	3	ITM046	2026-05-10	ISSUE	IS-10-26	0.00	10.00	20.00	2026-05-10 11:49:02.671
72	3	ITM018	2026-05-10	IN	RE1-13-26	10.00	0.00	10.00	2026-05-10 11:49:48.82
73	3	ITM017	2026-05-10	RETURN	RET-1778413801869	10.00	0.00	20.00	2026-05-10 11:50:01.957
74	3	ITM016	2026-05-10	IN	RE1-14-26	10.00	0.00	46.00	2026-05-10 11:50:58.935
75	3	ITM018	2026-05-10	ISSUE	IS-11-26	0.00	10.00	0.00	2026-05-10 11:53:02.287
77	3	ITM046	2026-05-10	SUPPLIER_RETURN	SRET-1778414502930	0.00	10.00	10.00	2026-05-10 12:01:42.945
78	3	ITM018	2026-05-16	IN	RE1-15-26	10.00	0.00	10.00	2026-05-16 07:55:51.521
79	3	ITM018	2026-05-16	ISSUE	IS-12-26	0.00	10.00	0.00	2026-05-16 07:56:19.555
\.


--
-- Data for Name: stock_locations; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.stock_locations (id, outlet_id, location_code, location_name, description, is_active, created_at, updated_at) FROM stdin;
1	1	LOC1	KITCHEN	KITCHEN	t	2026-04-17 06:32:51.095	2026-04-17 06:32:51.095
2	1	LOC2	BAR	BAR	t	2026-04-17 06:32:58.918	2026-04-17 06:32:58.918
3	3	LOC1	CAFE	DD	t	2026-04-23 10:22:52.865	2026-04-23 10:22:52.865
4	4	LOC1	KITCHEN	Kitchen	t	2026-05-10 11:10:12.026	2026-05-10 11:10:12.026
5	4	LOC2	BAR	bar	t	2026-05-10 11:10:16.852	2026-05-10 11:10:16.852
\.


--
-- Data for Name: supplier_bills; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.supplier_bills (id, outlet_id, supplier_id, bill_no, bill_date, bill_amount, paid_amount, status, created_at, updated_at) FROM stdin;
4	3	85	0	2026-04-23	2800.00	0.00	UNPAID	2026-04-23 11:08:30.038	2026-04-23 11:08:30.038
6	3	85	122	2026-04-23	2800.00	0.00	UNPAID	2026-04-23 11:21:20.798	2026-04-23 11:21:20.798
10	3	85	111	2026-04-28	840.00	0.00	UNPAID	2026-04-28 07:39:20.689	2026-04-28 07:39:20.689
11	3	53	0	2026-04-30	2800.00	2800.00	PAID	2026-04-30 04:52:34.687	2026-04-30 04:53:45.131
21	3	53	10	2026-05-10	2800.00	0.00	UNPAID	2026-05-10 10:10:01.698	2026-05-10 10:10:01.698
22	3	53	11	2026-05-10	11.20	0.00	UNPAID	2026-05-10 10:10:08.154	2026-05-10 10:10:08.154
24	3	53		2026-05-10	2800.00	0.00	UNPAID	2026-05-10 10:10:18.539	2026-05-10 10:10:18.539
25	3	68	475	2026-05-10	840.00	0.00	UNPAID	2026-05-10 10:10:28.313	2026-05-10 10:10:28.313
26	3	53	445	2026-05-10	840.00	840.00	PAID	2026-05-10 10:10:35.129	2026-05-10 10:12:34.41
23	3	68	44	2026-05-10	840.00	840.00	PAID	2026-05-10 10:10:13.142	2026-05-10 10:13:06.376
12	3	85	1111	2026-04-30	8400.00	8400.00	PAID	2026-04-30 04:52:58.803	2026-05-10 10:13:37.183
3	3	85	11	2026-04-23	840.00	840.00	PAID	2026-04-23 10:30:35.451	2026-05-10 10:13:41.006
27	4	103	0	2026-05-10	840.00	840.00	PAID	2026-05-10 11:16:55.963	2026-05-10 11:17:07.798
30	3	85	111111	2026-05-10	112.00	0.00	UNPAID	2026-05-10 11:49:48.827	2026-05-10 11:49:48.827
31	3	85	044	2026-05-10	420.00	0.00	UNPAID	2026-05-10 11:50:58.938	2026-05-10 11:50:58.938
32	3	87	0	2026-05-16	112.00	0.00	UNPAID	2026-05-16 07:55:51.529	2026-05-16 07:55:51.529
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
51	3	SUP001	Sharma Traders	Mumbai, Maharashtra	9876543210	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
52	3	SUP002	Gupta Enterprises	Delhi	9812345678	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
53	3	SUP003	Agarwal Supplies	Jaipur, Rajasthan	9823456781	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
54	3	SUP004	Patel Distributors	Ahmedabad, Gujarat	9898765432	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
55	3	SUP005	Singh & Sons	Lucknow, Uttar Pradesh	9834567890	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
56	3	SUP006	Reddy Traders	Hyderabad, Telangana	9845678901	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
57	3	SUP007	Nair Agencies	Kochi, Kerala	9856789012	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
58	3	SUP008	Iyer Suppliers	Chennai, Tamil Nadu	9867890123	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
59	3	SUP009	Khan Enterprises	Bhopal, Madhya Pradesh	9878901234	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
60	3	SUP010	Das & Co	Kolkata, West Bengal	9889012345	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
61	3	SUP011	Mehta Trading Co	Surat, Gujarat	9890123456	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
62	3	SUP012	Choudhary Traders	Jodhpur, Rajasthan	9801234567	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
63	3	SUP013	Yadav Suppliers	Patna, Bihar	9813456789	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
64	3	SUP014	Mishra Enterprises	Varanasi, Uttar Pradesh	9824567890	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
65	3	SUP015	Jain Distributors	Indore, Madhya Pradesh	9835678901	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
66	3	SUP016	Kapoor & Sons	Ludhiana, Punjab	9846789012	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
67	3	SUP017	Verma Agencies	Kanpur, Uttar Pradesh	9857890123	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
68	3	SUP018	Banerjee Traders	Howrah, West Bengal	9868901234	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
69	3	SUP019	Pillai Supplies	Trivandrum, Kerala	9879012345	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
70	3	SUP020	Shetty Distributors	Mangalore, Karnataka	9880123456	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
71	3	SUP021	Goswami Traders	Guwahati, Assam	9891234567	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
72	3	SUP022	Dutta Enterprises	Siliguri, West Bengal	9802345678	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
73	3	SUP023	Rajput Suppliers	Udaipur, Rajasthan	9814567890	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
74	3	SUP024	Thakur & Co	Shimla, Himachal Pradesh	9825678901	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
75	3	SUP025	Saxena Agencies	Noida, Uttar Pradesh	9836789012	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
76	3	SUP026	Tiwari Traders	Allahabad, Uttar Pradesh	9847890123	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
77	3	SUP027	Malik Enterprises	Gurgaon, Haryana	9858901234	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
78	3	SUP028	Bansal Distributors	Panipat, Haryana	9869012345	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
79	3	SUP029	Soni Traders	Nagpur, Maharashtra	9870123456	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
80	3	SUP030	Kulkarni Supplies	Pune, Maharashtra	9881234567	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
81	3	SUP031	Naidu Enterprises	Vijayawada, Andhra Pradesh	9892345678	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
82	3	SUP032	Gowda Traders	Mysore, Karnataka	9803456789	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
83	3	SUP033	Bora Suppliers	Shillong, Meghalaya	9815678901	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
84	3	SUP034	Paul & Sons	Agartala, Tripura	9826789012	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
85	3	SUP035	Ali Traders	Srinagar, Jammu & Kashmir	9837890123	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
86	3	SUP036	Qureshi Enterprises	Aligarh, Uttar Pradesh	9848901234	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
87	3	SUP037	Ansari Suppliers	Meerut, Uttar Pradesh	9859012345	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
88	3	SUP038	Kamble Traders	Solapur, Maharashtra	9860123456	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
89	3	SUP039	Pawar Agencies	Nashik, Maharashtra	9871234567	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
90	3	SUP040	Jadhav Enterprises	Kolhapur, Maharashtra	9882345678	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
91	3	SUP041	Rathore Traders	Bikaner, Rajasthan	9893456789	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
92	3	SUP042	Sen Distributors	Durgapur, West Bengal	9804567890	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
93	3	SUP043	Chatterjee Suppliers	Asansol, West Bengal	9816789012	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
94	3	SUP044	Deshmukh Traders	Aurangabad, Maharashtra	9827890123	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
95	3	SUP045	Hegde Enterprises	Udupi, Karnataka	9838901234	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
96	3	SUP046	Khatri Suppliers	Rajkot, Gujarat	9849012345	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
97	3	SUP047	Modi Traders	Vadodara, Gujarat	9850123456	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
98	3	SUP048	Bisht Agencies	Dehradun, Uttarakhand	9861234567	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
99	3	SUP049	Rawat Enterprises	Haridwar, Uttarakhand	9872345678	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
100	3	SUP050	Sahu Traders	Raipur, Chhattisgarh	9883456789	t	\N	\N	\N	2026-04-23 10:22:34.861	2026-04-23 10:22:34.861
101	4	SUP001	Sharma Traders	Mumbai, Maharashtra	9876543210	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
102	4	SUP002	Gupta Enterprises	Delhi	9812345678	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
103	4	SUP003	Agarwal Supplies	Jaipur, Rajasthan	9823456781	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
104	4	SUP004	Patel Distributors	Ahmedabad, Gujarat	9898765432	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
105	4	SUP005	Singh & Sons	Lucknow, Uttar Pradesh	9834567890	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
106	4	SUP006	Reddy Traders	Hyderabad, Telangana	9845678901	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
107	4	SUP007	Nair Agencies	Kochi, Kerala	9856789012	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
108	4	SUP008	Iyer Suppliers	Chennai, Tamil Nadu	9867890123	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
109	4	SUP009	Khan Enterprises	Bhopal, Madhya Pradesh	9878901234	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
110	4	SUP010	Das & Co	Kolkata, West Bengal	9889012345	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
111	4	SUP011	Mehta Trading Co	Surat, Gujarat	9890123456	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
112	4	SUP012	Choudhary Traders	Jodhpur, Rajasthan	9801234567	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
113	4	SUP013	Yadav Suppliers	Patna, Bihar	9813456789	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
114	4	SUP014	Mishra Enterprises	Varanasi, Uttar Pradesh	9824567890	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
115	4	SUP015	Jain Distributors	Indore, Madhya Pradesh	9835678901	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
116	4	SUP016	Kapoor & Sons	Ludhiana, Punjab	9846789012	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
117	4	SUP017	Verma Agencies	Kanpur, Uttar Pradesh	9857890123	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
118	4	SUP018	Banerjee Traders	Howrah, West Bengal	9868901234	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
119	4	SUP019	Pillai Supplies	Trivandrum, Kerala	9879012345	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
120	4	SUP020	Shetty Distributors	Mangalore, Karnataka	9880123456	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
121	4	SUP021	Goswami Traders	Guwahati, Assam	9891234567	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
122	4	SUP022	Dutta Enterprises	Siliguri, West Bengal	9802345678	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
123	4	SUP023	Rajput Suppliers	Udaipur, Rajasthan	9814567890	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
124	4	SUP024	Thakur & Co	Shimla, Himachal Pradesh	9825678901	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
125	4	SUP025	Saxena Agencies	Noida, Uttar Pradesh	9836789012	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
126	4	SUP026	Tiwari Traders	Allahabad, Uttar Pradesh	9847890123	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
127	4	SUP027	Malik Enterprises	Gurgaon, Haryana	9858901234	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
128	4	SUP028	Bansal Distributors	Panipat, Haryana	9869012345	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
129	4	SUP029	Soni Traders	Nagpur, Maharashtra	9870123456	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
130	4	SUP030	Kulkarni Supplies	Pune, Maharashtra	9881234567	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
131	4	SUP031	Naidu Enterprises	Vijayawada, Andhra Pradesh	9892345678	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
132	4	SUP032	Gowda Traders	Mysore, Karnataka	9803456789	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
133	4	SUP033	Bora Suppliers	Shillong, Meghalaya	9815678901	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
134	4	SUP034	Paul & Sons	Agartala, Tripura	9826789012	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
135	4	SUP035	Ali Traders	Srinagar, Jammu & Kashmir	9837890123	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
136	4	SUP036	Qureshi Enterprises	Aligarh, Uttar Pradesh	9848901234	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
137	4	SUP037	Ansari Suppliers	Meerut, Uttar Pradesh	9859012345	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
138	4	SUP038	Kamble Traders	Solapur, Maharashtra	9860123456	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
139	4	SUP039	Pawar Agencies	Nashik, Maharashtra	9871234567	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
140	4	SUP040	Jadhav Enterprises	Kolhapur, Maharashtra	9882345678	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
141	4	SUP041	Rathore Traders	Bikaner, Rajasthan	9893456789	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
142	4	SUP042	Sen Distributors	Durgapur, West Bengal	9804567890	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
143	4	SUP043	Chatterjee Suppliers	Asansol, West Bengal	9816789012	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
144	4	SUP044	Deshmukh Traders	Aurangabad, Maharashtra	9827890123	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
145	4	SUP045	Hegde Enterprises	Udupi, Karnataka	9838901234	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
146	4	SUP046	Khatri Suppliers	Rajkot, Gujarat	9849012345	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
147	4	SUP047	Modi Traders	Vadodara, Gujarat	9850123456	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
148	4	SUP048	Bisht Agencies	Dehradun, Uttarakhand	9861234567	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
149	4	SUP049	Rawat Enterprises	Haridwar, Uttarakhand	9872345678	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
150	4	SUP050	Sahu Traders	Raipur, Chhattisgarh	9883456789	t	\N	\N	\N	2026-05-10 11:09:51.16	2026-05-10 11:09:51.16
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
2	SRET-1778411876745	27	103	2026-05-10	4	OPEN	\N	2026-05-10 11:17:56.745
3	SRET-1778414502930	21	53	2026-05-10	3	OPEN	\N	2026-05-10 12:01:42.93
\.


--
-- Data for Name: supplier_return_items; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.supplier_return_items (id, return_id, grn_item_id, item_id, item_code, qty, rate, remarks) FROM stdin;
2	2	28	302	ITM001	10.00	80.00	
3	3	22	297	ITM046	10.00	250.00	
\.


--
-- Data for Name: system_notifications; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.system_notifications (id, outlet_id, module, title, message, type, entity_id, is_read, created_at) FROM stdin;
7	3	PURCHASE	New Purchase Order	PO #8 created	INFO	8	t	2026-04-23 10:30:02.662
8	3	DAMAGE	Damage Pending Approval	Damage #1 waiting for approval	WARNING	1	t	2026-04-23 10:31:09.613
16	3	REQUEST	New Item Request	Request #6 created	INFO	6	t	2026-04-23 11:20:56.137
15	3	PURCHASE	New Purchase Order	PO #11 created	INFO	11	t	2026-04-23 11:20:38.508
11	3	DAMAGE	Damage Pending Approval	Damage #2 waiting for approval	WARNING	2	t	2026-04-23 11:08:44.126
10	3	REQUEST	New Item Request	Request #4 created	INFO	4	t	2026-04-23 11:08:11.688
9	3	PURCHASE	New Purchase Order	PO #9 created	INFO	9	t	2026-04-23 11:07:51.692
30	3	PURCHASE	New Purchase Order	PO #16 created	INFO	16	t	2026-04-23 11:34:08.306
28	3	PURCHASE	New Purchase Order	PO #14 created	INFO	14	t	2026-04-23 11:33:39.973
24	3	DAMAGE	Damage APPROVED	Damage #2 approved	SUCCESS	2	t	2026-04-23 11:22:55.047
26	3	PURCHASE	New Purchase Order	PO #12 created	INFO	12	t	2026-04-23 11:32:06.962
25	3	DAMAGE	Damage APPROVED	Damage #4 approved	SUCCESS	4	t	2026-04-23 11:22:55.188
23	3	DAMAGE	Damage APPROVED	Damage #1 approved	SUCCESS	1	t	2026-04-23 11:22:54.838
22	3	PURCHASE	PO REJECTED	PO #11 rejected	WARNING	11	t	2026-04-23 11:22:52.204
21	3	PURCHASE	PO APPROVED	PO #9 approved	SUCCESS	9	t	2026-04-23 11:22:50.902
20	3	PURCHASE	PO APPROVED	PO #8 approved	SUCCESS	8	t	2026-04-23 11:22:50.714
19	3	REQUEST	Request APPROVED	Request #6 approved	SUCCESS	6	t	2026-04-23 11:22:48.335
18	3	REQUEST	Request APPROVED	Request #4 approved	SUCCESS	4	t	2026-04-23 11:22:47.867
17	3	DAMAGE	Damage Pending Approval	Damage #4 waiting for approval	WARNING	4	t	2026-04-23 11:22:04.128
29	3	PURCHASE	New Purchase Order	PO #15 created	INFO	15	t	2026-04-23 11:33:54.366
33	3	DAMAGE	Damage Pending Approval	Damage #5 waiting for approval	WARNING	5	t	2026-04-28 07:39:48.793
32	3	PURCHASE	New Purchase Order	PO #18 created	INFO	18	t	2026-04-28 07:39:33.666
34	3	PURCHASE	New Purchase Order	PO #19 created	INFO	19	f	2026-04-28 08:19:54.203
35	3	DAMAGE	Damage Pending Approval	Damage #6 waiting for approval	WARNING	6	f	2026-04-30 04:53:19.277
36	3	DAMAGE	Damage Pending Approval	Damage #7 waiting for approval	WARNING	7	f	2026-05-03 08:25:29.98
37	3	DAMAGE	Damage APPROVED	Damage #7 approved	SUCCESS	7	f	2026-05-03 08:25:48.084
38	3	DAMAGE	Damage APPROVED	Damage #6 approved	SUCCESS	6	f	2026-05-03 08:25:48.746
39	3	DAMAGE	Damage APPROVED	Damage #5 approved	SUCCESS	5	f	2026-05-03 08:25:48.954
40	3	DAMAGE	Damage Pending Approval	Damage #8 waiting for approval	WARNING	8	f	2026-05-03 08:26:16.806
56	3	PURCHASE	PO APPROVED	PO #18 approved	SUCCESS	18	f	2026-05-10 10:07:22.31
57	3	PURCHASE	PO APPROVED	PO #19 approved	SUCCESS	19	f	2026-05-10 10:07:22.485
58	3	PURCHASE	PO APPROVED	PO #12 approved	SUCCESS	12	f	2026-05-10 10:07:22.825
59	3	PURCHASE	PO APPROVED	PO #14 approved	SUCCESS	14	f	2026-05-10 10:07:22.99
60	3	PURCHASE	PO APPROVED	PO #15 approved	SUCCESS	15	f	2026-05-10 10:07:23.147
61	3	PURCHASE	PO APPROVED	PO #16 approved	SUCCESS	16	f	2026-05-10 10:07:23.317
62	3	STOCK	Low Stock Alert	Biscuits stock is low (0)	WARNING	269	f	2026-05-10 10:07:25.226
63	3	DAMAGE	Damage APPROVED	Damage #8 approved	SUCCESS	8	f	2026-05-10 10:07:25.229
64	3	REQUEST	New Item Request	Request #8 created	INFO	8	f	2026-05-10 10:08:12.406
65	3	REQUEST	New Item Request	Request #9 created	INFO	9	f	2026-05-10 10:08:41.617
66	3	REQUEST	New Item Request	Request #10 created	INFO	10	f	2026-05-10 10:09:11.71
67	3	REQUEST	Request APPROVED	Request #8 approved	SUCCESS	8	f	2026-05-10 10:09:27.558
68	3	REQUEST	Request APPROVED	Request #9 approved	SUCCESS	9	f	2026-05-10 10:09:27.876
69	3	REQUEST	Request APPROVED	Request #10 approved	SUCCESS	10	f	2026-05-10 10:09:28.047
70	3	STOCK	Low Stock Alert	Biscuits stock is low (1)	WARNING	269	f	2026-05-10 10:10:08.151
71	3	STOCK	Low Stock Alert	Brown Bread stock is low (10)	WARNING	268	f	2026-05-10 10:11:33.479
72	3	DAMAGE	Damage Pending Approval	Damage #10 waiting for approval	WARNING	10	f	2026-05-10 10:12:06.826
73	3	DAMAGE	Damage APPROVED	Damage #10 approved	SUCCESS	10	f	2026-05-10 10:12:13.87
74	4	PURCHASE	New Purchase Order	PO #21 created	INFO	21	f	2026-05-10 11:15:28.098
75	4	PURCHASE	PO APPROVED	PO #21 approved	SUCCESS	21	f	2026-05-10 11:15:33.457
76	4	REQUEST	New Item Request	Request #11 created	INFO	11	f	2026-05-10 11:15:52.457
77	4	REQUEST	Request APPROVED	Request #11 approved	SUCCESS	11	f	2026-05-10 11:16:15.972
78	4	SUPPLIER_RETURN	Supplier Return	Return #SRET-1778411876745 recorded	SUCCESS	2	f	2026-05-10 11:17:56.774
79	3	DAMAGE	Damage Pending Approval	Damage #11 waiting for approval	WARNING	11	f	2026-05-10 11:48:18.921
80	3	STOCK	Low Stock Alert	Biscuits stock is low (0)	WARNING	269	f	2026-05-10 11:48:39.597
81	3	DAMAGE	Damage APPROVED	Damage #11 approved	SUCCESS	11	f	2026-05-10 11:48:39.603
84	3	STOCK	Low Stock Alert	Biscuits stock is low (10)	WARNING	269	f	2026-05-10 11:49:48.824
85	3	RETURN	Items Returned	Return #RET-1778413801869 recorded	SUCCESS	2	f	2026-05-10 11:50:01.96
86	3	PURCHASE	New Purchase Order	PO #22 created	INFO	22	f	2026-05-10 11:50:36.384
87	3	PURCHASE	PO APPROVED	PO #22 approved	SUCCESS	22	f	2026-05-10 11:50:48.364
88	3	STOCK	Low Stock Alert	Biscuits stock is low (0)	WARNING	269	f	2026-05-10 11:53:02.289
91	3	STOCK	Low Stock Alert	A4 Paper stock is low (10)	WARNING	297	f	2026-05-10 12:01:42.948
92	3	SUPPLIER_RETURN	Supplier Return	Return #SRET-1778414502930 recorded	SUCCESS	3	f	2026-05-10 12:01:42.95
103	3	PURCHASE	New Purchase Order	PO #27 created	INFO	27	f	2026-05-16 07:55:00.822
104	3	STOCK	Low Stock Alert	Biscuits stock is low (10)	WARNING	269	f	2026-05-16 07:55:51.526
105	3	STOCK	Low Stock Alert	Biscuits stock is low (0)	WARNING	269	f	2026-05-16 07:56:19.558
106	1	PURCHASE	New Purchase Order	PO #28 created	INFO	28	f	2026-05-16 10:28:06.834
107	1	REQUEST	New Item Request	Request #14 created	INFO	14	f	2026-05-16 10:28:38.441
\.


--
-- Data for Name: system_settings; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.system_settings (id, outlet_id, auto_reorder, allow_negative_stock, damage_approval_required, enable_audit_log, auto_print_on_save, created_at, updated_at, is_cloud_enabled, enable_notifications) FROM stdin;
2	2	t	f	t	t	f	2026-04-21 06:10:24.606	2026-04-21 06:10:24.606	t	t
7	3	t	f	t	t	t	2026-04-23 10:20:40.222	2026-04-28 08:20:25.207	t	f
15	4	t	f	t	t	f	2026-05-10 11:16:35.683	2026-05-10 11:16:35.683	f	f
1	1	t	f	t	t	f	2026-04-17 06:30:35.036	2026-05-16 07:27:07.319	t	f
\.


--
-- Data for Name: user_permissions; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.user_permissions (id, user_id, perm_key) FROM stdin;
1	4	ITEM_REQUEST
2	4	PURCHASE_ORDER
3	4	APPROVALS
4	4	STOCK_IN
5	4	STOCK_OUT
6	4	RETURN
7	4	SUPPLIER_RETURN
8	4	DAMAGE
9	4	SUPPLIER_PAYMENT
10	4	MODIFY_REQUEST
11	4	MODIFY_PURCHASE
12	4	MODIFY_RECEIVING
13	4	MODIFY_ISSUE
14	4	ITEM_MASTER
15	4	SUPPLIER_MASTER
16	4	STOCK_LOCATION
17	4	PROPERTY_INFORMATION
18	4	NUMBERING_SETTINGS
19	4	REPORTS
20	4	STOCK_BALANCE
21	4	DAMAGE_SUMMARY
22	4	STOCK_IN_REPORT
23	4	STOCK_OUT_REPORT
24	4	CLOSING_REPORT
25	4	PURCHASE_REPORT
26	4	RETURN_REPORT
27	4	REQUEST_REPORT
28	4	DAMAGE_REPORT
29	4	SUPPLIER_RETURN_REPORT
30	4	USER_MANAGEMENT
31	4	SETTINGS
32	5	ITEM_REQUEST
33	5	PURCHASE_ORDER
34	5	STOCK_IN
35	5	APPROVALS
36	5	STOCK_OUT
37	5	RETURN
38	5	SUPPLIER_RETURN
39	5	DAMAGE
40	5	SUPPLIER_PAYMENT
41	5	MODIFY_REQUEST
42	5	MODIFY_PURCHASE
43	5	MODIFY_RECEIVING
44	5	MODIFY_ISSUE
45	5	ITEM_MASTER
46	5	SUPPLIER_MASTER
47	5	STOCK_LOCATION
48	5	NUMBERING_SETTINGS
49	5	PROPERTY_INFORMATION
50	5	REPORTS
51	5	STOCK_BALANCE
52	5	DAMAGE_SUMMARY
53	5	STOCK_IN_REPORT
54	5	STOCK_OUT_REPORT
55	5	CLOSING_REPORT
56	5	PURCHASE_REPORT
57	5	RETURN_REPORT
58	5	DAMAGE_REPORT
59	5	REQUEST_REPORT
60	5	SUPPLIER_RETURN_REPORT
61	5	SETTINGS
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: inv_admin
--

COPY public.users (id, outlet_id, username, password_hash, full_name, mobile, role, is_active, last_login, reset_token, reset_token_expires, contact_email, created_at, updated_at) FROM stdin;
2	2	admin_OUTLET202604211138	$2b$10$vguwy6AcnjD/LB1Vk2Db.OlqmYDRJEK8EjFHkLtc2xPopG.Zx33Xq	System Admin		ADMIN	t	2026-04-21 06:10:50.773	\N	\N	pms@webline.in	2026-04-21 06:09:31.897	2026-04-21 06:10:50.773
4	4	admin_OUTLET202605101634	$2b$10$LAWp5/as/s/xQYs1wLNp.unB4eIoBDzdNB4yA.p8DTc1A/B1Wrt3m	System Admin		ADMIN	t	2026-05-10 11:14:22.143	\N	\N	pms@webline.in	2026-05-10 11:05:14.85	2026-05-10 11:14:22.143
6	5	admin_OUTLET202605101702	$2b$10$jVaAjagybZbestE7Bhnj/.kUdOPoSI/EEY3nMGN.FgGzD18wti6cS	System Admin		ADMIN	t	2026-05-10 11:34:00.403	\N	\N	pmswebline@gmail.com	2026-05-10 11:33:29.544	2026-05-10 11:34:00.403
5	4	ajay	$2b$10$loHdSEhTa42sD4vnli/mrOWSYjr1Zb9okTtRffipege6O2t7yv58q	AJay p	6395059482	STORE	t	2026-05-10 11:56:37.815	\N	\N	pmswebline@gmail.com	2026-05-10 11:11:39.36	2026-05-10 11:56:37.816
3	3	admin_OUTLET202604231549	$2b$10$Q6u4ITaEkScE8eMGoHcqQukk2.JeGQNdaOc8xJOVxnp72uzy8u2u.	System Admin		ADMIN	t	2026-05-16 07:54:23.768	\N	\N	pms@webline.in	2026-04-23 10:19:50.526	2026-05-16 07:54:23.768
1	1	admin_OUTLET202604171159	$2b$10$OWydPQGf4jPT.kQHlAuPJumigm9DDjky89O6LU5OZfk2Lzx2v7fvC	System Admin		ADMIN	t	2026-05-16 07:58:05.416	\N	\N	pms@webline.in	2026-04-17 06:29:51.462	2026-05-16 07:58:05.416
\.


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 318, true);


--
-- Name: brands_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.brands_id_seq', 123, true);


--
-- Name: damage_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.damage_headers_id_seq', 11, true);


--
-- Name: damage_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.damage_items_id_seq', 11, true);


--
-- Name: goods_receipt_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.goods_receipt_items_id_seq', 33, true);


--
-- Name: goods_receipts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.goods_receipts_id_seq', 32, true);


--
-- Name: issue_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.issue_headers_id_seq', 22, true);


--
-- Name: issue_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.issue_items_id_seq', 34, true);


--
-- Name: item_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.item_groups_id_seq', 36, true);


--
-- Name: item_master_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.item_master_id_seq', 351, true);


--
-- Name: item_subcategories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.item_subcategories_id_seq', 105, true);


--
-- Name: numbering_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.numbering_settings_id_seq', 25, true);


--
-- Name: outlets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.outlets_id_seq', 5, true);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.permissions_id_seq', 1, false);


--
-- Name: property_info_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.property_info_id_seq', 4, true);


--
-- Name: purchase_order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.purchase_order_items_id_seq', 25, true);


--
-- Name: purchase_orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.purchase_orders_id_seq', 28, true);


--
-- Name: request_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.request_headers_id_seq', 14, true);


--
-- Name: request_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.request_items_id_seq', 16, true);


--
-- Name: return_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.return_headers_id_seq', 2, true);


--
-- Name: return_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.return_items_id_seq', 2, true);


--
-- Name: stock_ledger_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.stock_ledger_id_seq', 79, true);


--
-- Name: stock_locations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.stock_locations_id_seq', 5, true);


--
-- Name: supplier_bills_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_bills_id_seq', 32, true);


--
-- Name: supplier_master_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_master_id_seq', 150, true);


--
-- Name: supplier_payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_payments_id_seq', 1, false);


--
-- Name: supplier_return_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_return_headers_id_seq', 3, true);


--
-- Name: supplier_return_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.supplier_return_items_id_seq', 3, true);


--
-- Name: system_notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.system_notifications_id_seq', 107, true);


--
-- Name: system_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.system_settings_id_seq', 17, true);


--
-- Name: user_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.user_permissions_id_seq', 61, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: inv_admin
--

SELECT pg_catalog.setval('public.users_id_seq', 6, true);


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

\unrestrict QdTf9QbLgI3gIJBAFWrClOzGDYY6ZL5P3vX2hj7JRmjZgo7cP2l3QnSMLUHpInd

