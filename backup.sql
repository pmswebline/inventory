--
-- PostgreSQL database dump
--

\restrict l37Ej9O9zbzDOKcAE6Nt43jKsREl5RneespVccrjllL52h9DOGHnFBQdGVfmzUq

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: postgres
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
-- Name: brands; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.brands (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    brand_name character varying(100) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.brands OWNER TO postgres;

--
-- Name: brands_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.brands_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.brands_id_seq OWNER TO postgres;

--
-- Name: brands_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.brands_id_seq OWNED BY public.brands.id;


--
-- Name: damage_headers; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.damage_headers (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    damage_no character varying(30) NOT NULL,
    damage_date date NOT NULL,
    total_value numeric(12,2) DEFAULT 0,
    status character varying(20) DEFAULT 'OPEN'::character varying,
    created_by integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.damage_headers OWNER TO postgres;

--
-- Name: damage_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.damage_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.damage_headers_id_seq OWNER TO postgres;

--
-- Name: damage_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.damage_headers_id_seq OWNED BY public.damage_headers.id;


--
-- Name: damage_items; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.damage_items OWNER TO postgres;

--
-- Name: damage_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.damage_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.damage_items_id_seq OWNER TO postgres;

--
-- Name: damage_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.damage_items_id_seq OWNED BY public.damage_items.id;


--
-- Name: goods_receipt_items; Type: TABLE; Schema: public; Owner: postgres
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
    expiry_date date
);


ALTER TABLE public.goods_receipt_items OWNER TO postgres;

--
-- Name: goods_receipt_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.goods_receipt_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.goods_receipt_items_id_seq OWNER TO postgres;

--
-- Name: goods_receipt_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.goods_receipt_items_id_seq OWNED BY public.goods_receipt_items.id;


--
-- Name: goods_receipts; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.goods_receipts OWNER TO postgres;

--
-- Name: goods_receipts_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.goods_receipts_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.goods_receipts_id_seq OWNER TO postgres;

--
-- Name: goods_receipts_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.goods_receipts_id_seq OWNED BY public.goods_receipts.id;


--
-- Name: issue_headers; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.issue_headers OWNER TO postgres;

--
-- Name: issue_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.issue_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.issue_headers_id_seq OWNER TO postgres;

--
-- Name: issue_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.issue_headers_id_seq OWNED BY public.issue_headers.id;


--
-- Name: issue_items; Type: TABLE; Schema: public; Owner: postgres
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
    CONSTRAINT issue_items_qty_check CHECK ((qty > (0)::numeric))
);


ALTER TABLE public.issue_items OWNER TO postgres;

--
-- Name: issue_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.issue_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.issue_items_id_seq OWNER TO postgres;

--
-- Name: issue_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.issue_items_id_seq OWNED BY public.issue_items.id;


--
-- Name: item_groups; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.item_groups (
    id integer NOT NULL,
    outlet_id integer NOT NULL,
    group_name character varying(100) NOT NULL,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.item_groups OWNER TO postgres;

--
-- Name: item_groups_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.item_groups_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_groups_id_seq OWNER TO postgres;

--
-- Name: item_groups_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.item_groups_id_seq OWNED BY public.item_groups.id;


--
-- Name: item_master; Type: TABLE; Schema: public; Owner: postgres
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
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.item_master OWNER TO postgres;

--
-- Name: item_master_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.item_master_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_master_id_seq OWNER TO postgres;

--
-- Name: item_master_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.item_master_id_seq OWNED BY public.item_master.id;


--
-- Name: item_subcategories; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.item_subcategories OWNER TO postgres;

--
-- Name: item_subcategories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.item_subcategories_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.item_subcategories_id_seq OWNER TO postgres;

--
-- Name: item_subcategories_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.item_subcategories_id_seq OWNED BY public.item_subcategories.id;


--
-- Name: numbering_settings; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.numbering_settings OWNER TO postgres;

--
-- Name: numbering_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.numbering_settings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.numbering_settings_id_seq OWNER TO postgres;

--
-- Name: numbering_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.numbering_settings_id_seq OWNED BY public.numbering_settings.id;


--
-- Name: outlets; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.outlets OWNER TO postgres;

--
-- Name: outlets_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.outlets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.outlets_id_seq OWNER TO postgres;

--
-- Name: outlets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.outlets_id_seq OWNED BY public.outlets.id;


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.permissions (
    id integer NOT NULL,
    perm_key character varying(50) NOT NULL,
    perm_label character varying(100) NOT NULL
);


ALTER TABLE public.permissions OWNER TO postgres;

--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.permissions_id_seq OWNER TO postgres;

--
-- Name: permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.permissions_id_seq OWNED BY public.permissions.id;


--
-- Name: property_info; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.property_info OWNER TO postgres;

--
-- Name: property_info_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.property_info_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.property_info_id_seq OWNER TO postgres;

--
-- Name: property_info_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.property_info_id_seq OWNED BY public.property_info.id;


--
-- Name: purchase_order_items; Type: TABLE; Schema: public; Owner: postgres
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
    department character varying(150)
);


ALTER TABLE public.purchase_order_items OWNER TO postgres;

--
-- Name: purchase_order_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.purchase_order_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.purchase_order_items_id_seq OWNER TO postgres;

--
-- Name: purchase_order_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.purchase_order_items_id_seq OWNED BY public.purchase_order_items.id;


--
-- Name: purchase_orders; Type: TABLE; Schema: public; Owner: postgres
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
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.purchase_orders OWNER TO postgres;

--
-- Name: purchase_orders_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.purchase_orders_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.purchase_orders_id_seq OWNER TO postgres;

--
-- Name: purchase_orders_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.purchase_orders_id_seq OWNED BY public.purchase_orders.id;


--
-- Name: request_headers; Type: TABLE; Schema: public; Owner: postgres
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
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.request_headers OWNER TO postgres;

--
-- Name: request_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.request_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.request_headers_id_seq OWNER TO postgres;

--
-- Name: request_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.request_headers_id_seq OWNED BY public.request_headers.id;


--
-- Name: request_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.request_items (
    id integer NOT NULL,
    request_id integer NOT NULL,
    item_id integer NOT NULL,
    item_code character varying(30),
    qty numeric(12,2) NOT NULL,
    rate numeric(12,2) NOT NULL,
    CONSTRAINT request_items_qty_check CHECK ((qty > (0)::numeric))
);


ALTER TABLE public.request_items OWNER TO postgres;

--
-- Name: request_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.request_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.request_items_id_seq OWNER TO postgres;

--
-- Name: request_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.request_items_id_seq OWNED BY public.request_items.id;


--
-- Name: return_headers; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.return_headers OWNER TO postgres;

--
-- Name: return_headers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.return_headers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.return_headers_id_seq OWNER TO postgres;

--
-- Name: return_headers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.return_headers_id_seq OWNED BY public.return_headers.id;


--
-- Name: return_items; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.return_items OWNER TO postgres;

--
-- Name: return_items_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.return_items_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.return_items_id_seq OWNER TO postgres;

--
-- Name: return_items_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.return_items_id_seq OWNED BY public.return_items.id;


--
-- Name: schema_version; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.schema_version (
    version integer NOT NULL,
    applied_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.schema_version OWNER TO postgres;

--
-- Name: stock_ledger; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.stock_ledger OWNER TO postgres;

--
-- Name: stock_ledger_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_ledger_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.stock_ledger_id_seq OWNER TO postgres;

--
-- Name: stock_ledger_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_ledger_id_seq OWNED BY public.stock_ledger.id;


--
-- Name: stock_locations; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.stock_locations OWNER TO postgres;

--
-- Name: stock_locations_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.stock_locations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.stock_locations_id_seq OWNER TO postgres;

--
-- Name: stock_locations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.stock_locations_id_seq OWNED BY public.stock_locations.id;


--
-- Name: supplier_bills; Type: TABLE; Schema: public; Owner: postgres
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
    CONSTRAINT supplier_bills_status_check CHECK (((status)::text = ANY ((ARRAY['PAID'::character varying, 'UNPAID'::character varying, 'PARTIAL'::character varying])::text[])))
);


ALTER TABLE public.supplier_bills OWNER TO postgres;

--
-- Name: supplier_bills_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.supplier_bills_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supplier_bills_id_seq OWNER TO postgres;

--
-- Name: supplier_bills_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.supplier_bills_id_seq OWNED BY public.supplier_bills.id;


--
-- Name: supplier_master; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.supplier_master OWNER TO postgres;

--
-- Name: supplier_master_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.supplier_master_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supplier_master_id_seq OWNER TO postgres;

--
-- Name: supplier_master_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.supplier_master_id_seq OWNED BY public.supplier_master.id;


--
-- Name: supplier_payments; Type: TABLE; Schema: public; Owner: postgres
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
    CONSTRAINT supplier_payments_payment_mode_check CHECK (((payment_mode)::text = ANY ((ARRAY['CASH'::character varying, 'CARD'::character varying, 'UPI'::character varying, 'BANK'::character varying])::text[])))
);


ALTER TABLE public.supplier_payments OWNER TO postgres;

--
-- Name: supplier_payments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.supplier_payments_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.supplier_payments_id_seq OWNER TO postgres;

--
-- Name: supplier_payments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.supplier_payments_id_seq OWNED BY public.supplier_payments.id;


--
-- Name: system_notifications; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.system_notifications OWNER TO postgres;

--
-- Name: system_notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_notifications_id_seq OWNER TO postgres;

--
-- Name: system_notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.system_notifications_id_seq OWNED BY public.system_notifications.id;


--
-- Name: system_settings; Type: TABLE; Schema: public; Owner: postgres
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
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.system_settings OWNER TO postgres;

--
-- Name: system_settings_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.system_settings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.system_settings_id_seq OWNER TO postgres;

--
-- Name: system_settings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.system_settings_id_seq OWNED BY public.system_settings.id;


--
-- Name: user_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.user_permissions (
    id integer NOT NULL,
    user_id integer,
    perm_key character varying(50)
);


ALTER TABLE public.user_permissions OWNER TO postgres;

--
-- Name: user_permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.user_permissions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.user_permissions_id_seq OWNER TO postgres;

--
-- Name: user_permissions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.user_permissions_id_seq OWNED BY public.user_permissions.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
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
-- Name: brands id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.brands ALTER COLUMN id SET DEFAULT nextval('public.brands_id_seq'::regclass);


--
-- Name: damage_headers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.damage_headers ALTER COLUMN id SET DEFAULT nextval('public.damage_headers_id_seq'::regclass);


--
-- Name: damage_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.damage_items ALTER COLUMN id SET DEFAULT nextval('public.damage_items_id_seq'::regclass);


--
-- Name: goods_receipt_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items ALTER COLUMN id SET DEFAULT nextval('public.goods_receipt_items_id_seq'::regclass);


--
-- Name: goods_receipts id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts ALTER COLUMN id SET DEFAULT nextval('public.goods_receipts_id_seq'::regclass);


--
-- Name: issue_headers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_headers ALTER COLUMN id SET DEFAULT nextval('public.issue_headers_id_seq'::regclass);


--
-- Name: issue_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_items ALTER COLUMN id SET DEFAULT nextval('public.issue_items_id_seq'::regclass);


--
-- Name: item_groups id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_groups ALTER COLUMN id SET DEFAULT nextval('public.item_groups_id_seq'::regclass);


--
-- Name: item_master id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_master ALTER COLUMN id SET DEFAULT nextval('public.item_master_id_seq'::regclass);


--
-- Name: item_subcategories id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_subcategories ALTER COLUMN id SET DEFAULT nextval('public.item_subcategories_id_seq'::regclass);


--
-- Name: numbering_settings id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.numbering_settings ALTER COLUMN id SET DEFAULT nextval('public.numbering_settings_id_seq'::regclass);


--
-- Name: outlets id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.outlets ALTER COLUMN id SET DEFAULT nextval('public.outlets_id_seq'::regclass);


--
-- Name: permissions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions ALTER COLUMN id SET DEFAULT nextval('public.permissions_id_seq'::regclass);


--
-- Name: property_info id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.property_info ALTER COLUMN id SET DEFAULT nextval('public.property_info_id_seq'::regclass);


--
-- Name: purchase_order_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items ALTER COLUMN id SET DEFAULT nextval('public.purchase_order_items_id_seq'::regclass);


--
-- Name: purchase_orders id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders ALTER COLUMN id SET DEFAULT nextval('public.purchase_orders_id_seq'::regclass);


--
-- Name: request_headers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.request_headers ALTER COLUMN id SET DEFAULT nextval('public.request_headers_id_seq'::regclass);


--
-- Name: request_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.request_items ALTER COLUMN id SET DEFAULT nextval('public.request_items_id_seq'::regclass);


--
-- Name: return_headers id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_headers ALTER COLUMN id SET DEFAULT nextval('public.return_headers_id_seq'::regclass);


--
-- Name: return_items id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_items ALTER COLUMN id SET DEFAULT nextval('public.return_items_id_seq'::regclass);


--
-- Name: stock_ledger id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_ledger ALTER COLUMN id SET DEFAULT nextval('public.stock_ledger_id_seq'::regclass);


--
-- Name: stock_locations id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_locations ALTER COLUMN id SET DEFAULT nextval('public.stock_locations_id_seq'::regclass);


--
-- Name: supplier_bills id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_bills ALTER COLUMN id SET DEFAULT nextval('public.supplier_bills_id_seq'::regclass);


--
-- Name: supplier_master id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_master ALTER COLUMN id SET DEFAULT nextval('public.supplier_master_id_seq'::regclass);


--
-- Name: supplier_payments id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_payments ALTER COLUMN id SET DEFAULT nextval('public.supplier_payments_id_seq'::regclass);


--
-- Name: system_notifications id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_notifications ALTER COLUMN id SET DEFAULT nextval('public.system_notifications_id_seq'::regclass);


--
-- Name: system_settings id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_settings ALTER COLUMN id SET DEFAULT nextval('public.system_settings_id_seq'::regclass);


--
-- Name: user_permissions id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_permissions ALTER COLUMN id SET DEFAULT nextval('public.user_permissions_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.audit_logs (id, outlet_id, user_id, module, action, table_name, record_id, old_data, new_data, ip_address, user_agent, created_at) FROM stdin;
1	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202603261554"}	127.0.0.1	Dart/3.10 (dart:io)	2026-03-26 11:07:32.07
2	2	2	AUTH	LOGIN	users	2	\N	{"username": "admin_OUTLET202603261726"}	127.0.0.1	Dart/3.10 (dart:io)	2026-03-26 12:04:52.01
3	2	2	USER	UPDATE	users	3	\N	\N	127.0.0.1	Dart/3.10 (dart:io)	2026-03-26 12:07:50.688
4	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202603261554"}	127.0.0.1	Dart/3.10 (dart:io)	2026-03-27 06:32:42.335
5	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202603261554"}	127.0.0.1	Dart/3.10 (dart:io)	2026-03-27 07:01:00.428
6	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202603261554"}	127.0.0.1	Dart/3.10 (dart:io)	2026-03-27 07:16:01.492
7	1	1	AUTH	LOGIN	users	1	\N	{"username": "admin_OUTLET202603261554"}	127.0.0.1	Dart/3.10 (dart:io)	2026-03-27 07:16:50.774
\.


--
-- Data for Name: brands; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.brands (id, outlet_id, brand_name, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: damage_headers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.damage_headers (id, outlet_id, damage_no, damage_date, total_value, status, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: damage_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.damage_items (id, damage_id, item_id, qty, rate, remarks, amount, created_at) FROM stdin;
\.


--
-- Data for Name: goods_receipt_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.goods_receipt_items (id, grn_id, item_code, item_name, brand, unit, qty, rate, tax, amount, gst_amount, expiry_date) FROM stdin;
\.


--
-- Data for Name: goods_receipts; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.goods_receipts (id, outlet_id, grn_no, manual_no, po_no, supplier_id, receipt_date, supplier_bill_no, total_amount, total_gst, net_amount, status, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: issue_headers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.issue_headers (id, outlet_id, issue_no, department, indent_no, issue_type, issue_date, open_request_no, status, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: issue_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.issue_items (id, issue_id, item_id, qty, rate, tax, amount, created_at) FROM stdin;
\.


--
-- Data for Name: item_groups; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.item_groups (id, outlet_id, group_name, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: item_master; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.item_master (id, outlet_id, item_code, item_name, item_group, sub_category, brand, unit, rate, opening_balance, min_level, max_level, stockable, is_active, group_id, subcategory_id, brand_id, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: item_subcategories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.item_subcategories (id, outlet_id, group_id, subcategory_name, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: numbering_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.numbering_settings (id, outlet_id, module, start_date, start_no, prefix, postfix, last_used_no, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: outlets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.outlets (id, outlet_code, outlet_name, outlet_type, contact_email, contact_phone, recovery_pin_hash, tax_id, is_active, created_at, updated_at) FROM stdin;
1	OUTLET202603261554	Hotel xyz	HOTEL	pms@webline.in	6395059482	$2b$10$wxo8LRwmzmLHiqFdamr61e07TcGkhDi9lQg9siQCih7bUQi4ZgxlG		t	2026-03-26 10:24:39.49	2026-03-26 10:24:39.49
2	OUTLET202603261726	hOTEL XYZ	HOTEL	PMS@WEBLINE.IN	6395059482	$2b$10$H1M4nVCm0zM03jZnZ15kU./8yRHVCanq6KgMubC6109zSXSIpq8jC		t	2026-03-26 11:58:08.93	2026-03-26 11:58:08.93
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.permissions (id, perm_key, perm_label) FROM stdin;
\.


--
-- Data for Name: property_info; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.property_info (id, outlet_id, property_name, legal_name, address, city, state, pin_code, contact_person, mobile, email, gst_no, pan_no, fssai_no, logo_path, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: purchase_order_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_order_items (id, po_id, item_id, item_code, item_name, brand, unit, qty, rate, amount, department) FROM stdin;
\.


--
-- Data for Name: purchase_orders; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.purchase_orders (id, outlet_id, po_no, manual_no, supplier_id, po_date, total_amount, status, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: request_headers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.request_headers (id, request_no, department, request_date, open_request_no, status, outlet_id, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: request_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.request_items (id, request_id, item_id, item_code, qty, rate) FROM stdin;
\.


--
-- Data for Name: return_headers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return_headers (id, return_no, issue_id, return_date, outlet_id, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: return_items; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.return_items (id, return_id, issue_item_id, item_id, qty, rate) FROM stdin;
\.


--
-- Data for Name: schema_version; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.schema_version (version, applied_at) FROM stdin;
1	2026-03-26 10:24:02.652372
\.


--
-- Data for Name: stock_ledger; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_ledger (id, outlet_id, item_code, txn_date, txn_type, ref_no, qty_in, qty_out, balance, created_at) FROM stdin;
\.


--
-- Data for Name: stock_locations; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.stock_locations (id, outlet_id, location_code, location_name, description, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: supplier_bills; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.supplier_bills (id, outlet_id, supplier_id, bill_no, bill_date, bill_amount, paid_amount, status, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: supplier_master; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.supplier_master (id, outlet_id, supplier_code, supplier_name, address, phone, is_active, tax_id_number, tax_id_type, tax_country_code, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: supplier_payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.supplier_payments (id, outlet_id, supplier_id, bill_id, payment_date, amount, payment_mode, reference_no, created_by, created_at) FROM stdin;
\.


--
-- Data for Name: system_notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_notifications (id, outlet_id, module, title, message, type, entity_id, is_read, created_at) FROM stdin;
\.


--
-- Data for Name: system_settings; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.system_settings (id, outlet_id, auto_reorder, allow_negative_stock, damage_approval_required, enable_audit_log, auto_print_on_save, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: user_permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_permissions (id, user_id, perm_key) FROM stdin;
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, outlet_id, username, password_hash, full_name, mobile, role, is_active, last_login, reset_token, reset_token_expires, contact_email, created_at, updated_at) FROM stdin;
2	2	admin_OUTLET202603261726	$2b$10$zMrFtMMjnZLO7VLrwTe8J.Iq7k1xPyx5eVZtemy42XRAnukQW/BZS	System Admin	6395059482	ADMIN	t	2026-03-26 12:04:52.019	\N	\N	PMS@WEBLINE.IN	2026-03-26 11:58:09.147	2026-03-26 12:04:52.02
3	2	aJAY	$2b$10$m.Y.Cj3G0BXgLjgSOSlSsO1Hx.Zvzii5aLWbgQnMSFrRnD4Y5NnsC	aJAY	0	STORE	t	\N	\N	\N	pms@webline.in	2026-03-26 12:06:22.202	2026-03-26 12:07:50.685
1	1	admin_OUTLET202603261554	$2b$10$smH8iVwTM9OXWqIRgrOjROv1t41aU/wkK6VzAECOqNSQRjOX2pGMG	System Admin	6395059482	ADMIN	t	2026-03-27 07:16:50.838	\N	\N	pms@webline.in	2026-03-26 10:24:39.611	2026-03-27 07:16:50.839
\.


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 7, true);


--
-- Name: brands_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.brands_id_seq', 1, false);


--
-- Name: damage_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.damage_headers_id_seq', 1, false);


--
-- Name: damage_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.damage_items_id_seq', 1, false);


--
-- Name: goods_receipt_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.goods_receipt_items_id_seq', 1, false);


--
-- Name: goods_receipts_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.goods_receipts_id_seq', 1, false);


--
-- Name: issue_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.issue_headers_id_seq', 1, false);


--
-- Name: issue_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.issue_items_id_seq', 1, false);


--
-- Name: item_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.item_groups_id_seq', 1, false);


--
-- Name: item_master_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.item_master_id_seq', 1, false);


--
-- Name: item_subcategories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.item_subcategories_id_seq', 1, false);


--
-- Name: numbering_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.numbering_settings_id_seq', 1, false);


--
-- Name: outlets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.outlets_id_seq', 2, true);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.permissions_id_seq', 1, false);


--
-- Name: property_info_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.property_info_id_seq', 1, false);


--
-- Name: purchase_order_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.purchase_order_items_id_seq', 1, false);


--
-- Name: purchase_orders_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.purchase_orders_id_seq', 1, false);


--
-- Name: request_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.request_headers_id_seq', 1, false);


--
-- Name: request_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.request_items_id_seq', 1, false);


--
-- Name: return_headers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.return_headers_id_seq', 1, false);


--
-- Name: return_items_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.return_items_id_seq', 1, false);


--
-- Name: stock_ledger_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.stock_ledger_id_seq', 1, false);


--
-- Name: stock_locations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.stock_locations_id_seq', 1, false);


--
-- Name: supplier_bills_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.supplier_bills_id_seq', 1, false);


--
-- Name: supplier_master_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.supplier_master_id_seq', 1, false);


--
-- Name: supplier_payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.supplier_payments_id_seq', 1, false);


--
-- Name: system_notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_notifications_id_seq', 1, false);


--
-- Name: system_settings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.system_settings_id_seq', 1, false);


--
-- Name: user_permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.user_permissions_id_seq', 1, false);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 3, true);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: brands brands_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.brands
    ADD CONSTRAINT brands_pkey PRIMARY KEY (id);


--
-- Name: damage_headers damage_headers_damage_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.damage_headers
    ADD CONSTRAINT damage_headers_damage_no_key UNIQUE (damage_no);


--
-- Name: damage_headers damage_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.damage_headers
    ADD CONSTRAINT damage_headers_pkey PRIMARY KEY (id);


--
-- Name: damage_items damage_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.damage_items
    ADD CONSTRAINT damage_items_pkey PRIMARY KEY (id);


--
-- Name: goods_receipt_items goods_receipt_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_pkey PRIMARY KEY (id);


--
-- Name: goods_receipts goods_receipts_grn_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_grn_no_key UNIQUE (grn_no);


--
-- Name: goods_receipts goods_receipts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_pkey PRIMARY KEY (id);


--
-- Name: issue_headers issue_headers_issue_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_headers
    ADD CONSTRAINT issue_headers_issue_no_key UNIQUE (issue_no);


--
-- Name: issue_headers issue_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_headers
    ADD CONSTRAINT issue_headers_pkey PRIMARY KEY (id);


--
-- Name: issue_items issue_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_items
    ADD CONSTRAINT issue_items_pkey PRIMARY KEY (id);


--
-- Name: item_groups item_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_groups
    ADD CONSTRAINT item_groups_pkey PRIMARY KEY (id);


--
-- Name: item_master item_master_outlet_id_item_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_outlet_id_item_code_key UNIQUE (outlet_id, item_code);


--
-- Name: item_master item_master_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_pkey PRIMARY KEY (id);


--
-- Name: item_subcategories item_subcategories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_subcategories
    ADD CONSTRAINT item_subcategories_pkey PRIMARY KEY (id);


--
-- Name: numbering_settings numbering_settings_outlet_id_module_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.numbering_settings
    ADD CONSTRAINT numbering_settings_outlet_id_module_key UNIQUE (outlet_id, module);


--
-- Name: numbering_settings numbering_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.numbering_settings
    ADD CONSTRAINT numbering_settings_pkey PRIMARY KEY (id);


--
-- Name: outlets outlets_outlet_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.outlets
    ADD CONSTRAINT outlets_outlet_code_key UNIQUE (outlet_code);


--
-- Name: outlets outlets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.outlets
    ADD CONSTRAINT outlets_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_perm_key_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_perm_key_key UNIQUE (perm_key);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: property_info property_info_outlet_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.property_info
    ADD CONSTRAINT property_info_outlet_id_key UNIQUE (outlet_id);


--
-- Name: property_info property_info_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.property_info
    ADD CONSTRAINT property_info_pkey PRIMARY KEY (id);


--
-- Name: purchase_order_items purchase_order_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_pkey PRIMARY KEY (id);


--
-- Name: purchase_orders purchase_orders_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_pkey PRIMARY KEY (id);


--
-- Name: purchase_orders purchase_orders_po_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_po_no_key UNIQUE (po_no);


--
-- Name: request_headers request_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.request_headers
    ADD CONSTRAINT request_headers_pkey PRIMARY KEY (id);


--
-- Name: request_headers request_headers_request_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.request_headers
    ADD CONSTRAINT request_headers_request_no_key UNIQUE (request_no);


--
-- Name: request_items request_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_pkey PRIMARY KEY (id);


--
-- Name: return_headers return_headers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_headers
    ADD CONSTRAINT return_headers_pkey PRIMARY KEY (id);


--
-- Name: return_headers return_headers_return_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_headers
    ADD CONSTRAINT return_headers_return_no_key UNIQUE (return_no);


--
-- Name: return_items return_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_items
    ADD CONSTRAINT return_items_pkey PRIMARY KEY (id);


--
-- Name: schema_version schema_version_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.schema_version
    ADD CONSTRAINT schema_version_pkey PRIMARY KEY (version);


--
-- Name: stock_ledger stock_ledger_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_ledger
    ADD CONSTRAINT stock_ledger_pkey PRIMARY KEY (id);


--
-- Name: stock_locations stock_locations_outlet_id_location_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_locations
    ADD CONSTRAINT stock_locations_outlet_id_location_code_key UNIQUE (outlet_id, location_code);


--
-- Name: stock_locations stock_locations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_locations
    ADD CONSTRAINT stock_locations_pkey PRIMARY KEY (id);


--
-- Name: supplier_bills supplier_bills_outlet_id_supplier_id_bill_no_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_bills
    ADD CONSTRAINT supplier_bills_outlet_id_supplier_id_bill_no_key UNIQUE (outlet_id, supplier_id, bill_no);


--
-- Name: supplier_bills supplier_bills_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_bills
    ADD CONSTRAINT supplier_bills_pkey PRIMARY KEY (id);


--
-- Name: supplier_master supplier_master_outlet_id_supplier_code_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_master
    ADD CONSTRAINT supplier_master_outlet_id_supplier_code_key UNIQUE (outlet_id, supplier_code);


--
-- Name: supplier_master supplier_master_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_master
    ADD CONSTRAINT supplier_master_pkey PRIMARY KEY (id);


--
-- Name: supplier_payments supplier_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_pkey PRIMARY KEY (id);


--
-- Name: system_notifications system_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_notifications
    ADD CONSTRAINT system_notifications_pkey PRIMARY KEY (id);


--
-- Name: system_settings system_settings_outlet_id_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_outlet_id_key UNIQUE (outlet_id);


--
-- Name: system_settings system_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_pkey PRIMARY KEY (id);


--
-- Name: user_permissions user_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_permissions
    ADD CONSTRAINT user_permissions_pkey PRIMARY KEY (id);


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
-- Name: idx_audit_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_date ON public.audit_logs USING btree (created_at);


--
-- Name: idx_audit_module; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_module ON public.audit_logs USING btree (module);


--
-- Name: idx_audit_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_audit_user ON public.audit_logs USING btree (user_id);


--
-- Name: item_master_is_active; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX item_master_is_active ON public.item_master USING btree (is_active);


--
-- Name: item_master_item_group; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX item_master_item_group ON public.item_master USING btree (item_group);


--
-- Name: item_master_item_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX item_master_item_name ON public.item_master USING btree (item_name);


--
-- Name: item_master_outlet_id_item_code; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX item_master_outlet_id_item_code ON public.item_master USING btree (outlet_id, item_code);


--
-- Name: item_master_sub_category; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX item_master_sub_category ON public.item_master USING btree (sub_category);


--
-- Name: system_settings_outlet_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX system_settings_outlet_id ON public.system_settings USING btree (outlet_id);


--
-- Name: audit_logs audit_logs_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: damage_items damage_items_damage_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.damage_items
    ADD CONSTRAINT damage_items_damage_id_fkey FOREIGN KEY (damage_id) REFERENCES public.damage_headers(id) ON DELETE CASCADE;


--
-- Name: damage_items damage_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.damage_items
    ADD CONSTRAINT damage_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: goods_receipt_items goods_receipt_items_grn_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipt_items
    ADD CONSTRAINT goods_receipt_items_grn_id_fkey FOREIGN KEY (grn_id) REFERENCES public.goods_receipts(id) ON DELETE CASCADE;


--
-- Name: goods_receipts goods_receipts_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: goods_receipts goods_receipts_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goods_receipts
    ADD CONSTRAINT goods_receipts_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: issue_items issue_items_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_items
    ADD CONSTRAINT issue_items_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.issue_headers(id) ON DELETE CASCADE;


--
-- Name: issue_items issue_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.issue_items
    ADD CONSTRAINT issue_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: item_master item_master_brand_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_brand_id_fkey FOREIGN KEY (brand_id) REFERENCES public.brands(id);


--
-- Name: item_master item_master_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.item_groups(id);


--
-- Name: item_master item_master_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: item_master item_master_subcategory_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_master
    ADD CONSTRAINT item_master_subcategory_id_fkey FOREIGN KEY (subcategory_id) REFERENCES public.item_subcategories(id);


--
-- Name: item_subcategories item_subcategories_group_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.item_subcategories
    ADD CONSTRAINT item_subcategories_group_id_fkey FOREIGN KEY (group_id) REFERENCES public.item_groups(id);


--
-- Name: numbering_settings numbering_settings_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.numbering_settings
    ADD CONSTRAINT numbering_settings_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: property_info property_info_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.property_info
    ADD CONSTRAINT property_info_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: purchase_order_items purchase_order_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: purchase_order_items purchase_order_items_po_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_order_items
    ADD CONSTRAINT purchase_order_items_po_id_fkey FOREIGN KEY (po_id) REFERENCES public.purchase_orders(id) ON DELETE CASCADE;


--
-- Name: purchase_orders purchase_orders_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: purchase_orders purchase_orders_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.purchase_orders
    ADD CONSTRAINT purchase_orders_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: request_headers request_headers_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.request_headers
    ADD CONSTRAINT request_headers_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: request_items request_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: request_items request_items_request_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.request_items
    ADD CONSTRAINT request_items_request_id_fkey FOREIGN KEY (request_id) REFERENCES public.request_headers(id) ON DELETE CASCADE;


--
-- Name: return_headers return_headers_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_headers
    ADD CONSTRAINT return_headers_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: return_headers return_headers_issue_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_headers
    ADD CONSTRAINT return_headers_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES public.issue_headers(id);


--
-- Name: return_items return_items_issue_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_items
    ADD CONSTRAINT return_items_issue_item_id_fkey FOREIGN KEY (issue_item_id) REFERENCES public.issue_items(id);


--
-- Name: return_items return_items_item_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_items
    ADD CONSTRAINT return_items_item_id_fkey FOREIGN KEY (item_id) REFERENCES public.item_master(id);


--
-- Name: return_items return_items_return_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.return_items
    ADD CONSTRAINT return_items_return_id_fkey FOREIGN KEY (return_id) REFERENCES public.return_headers(id) ON DELETE CASCADE;


--
-- Name: stock_locations stock_locations_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.stock_locations
    ADD CONSTRAINT stock_locations_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: supplier_bills supplier_bills_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_bills
    ADD CONSTRAINT supplier_bills_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: supplier_bills supplier_bills_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_bills
    ADD CONSTRAINT supplier_bills_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: supplier_master supplier_master_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_master
    ADD CONSTRAINT supplier_master_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: supplier_payments supplier_payments_bill_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_bill_id_fkey FOREIGN KEY (bill_id) REFERENCES public.supplier_bills(id);


--
-- Name: supplier_payments supplier_payments_created_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_created_by_fkey FOREIGN KEY (created_by) REFERENCES public.users(id);


--
-- Name: supplier_payments supplier_payments_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: supplier_payments supplier_payments_supplier_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.supplier_payments
    ADD CONSTRAINT supplier_payments_supplier_id_fkey FOREIGN KEY (supplier_id) REFERENCES public.supplier_master(id);


--
-- Name: system_settings system_settings_outlet_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.system_settings
    ADD CONSTRAINT system_settings_outlet_id_fkey FOREIGN KEY (outlet_id) REFERENCES public.outlets(id);


--
-- Name: user_permissions user_permissions_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_permissions
    ADD CONSTRAINT user_permissions_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict l37Ej9O9zbzDOKcAE6Nt43jKsREl5RneespVccrjllL52h9DOGHnFBQdGVfmzUq

