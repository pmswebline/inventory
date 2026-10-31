const migrations = [


  {
    version: 1,
    description: "Initial schema",
    up: async (db) => {

      await db.query(`
BEGIN;

-- -- =========================
-- -- OUTLETS 
-- -- =========================
CREATE TABLE IF NOT EXISTS outlets (
  id SERIAL PRIMARY KEY,
  outlet_code VARCHAR(20) UNIQUE,
  outlet_name VARCHAR(100),
  outlet_type VARCHAR(50),
  contact_email VARCHAR(150),          -- Used to send password reset links or OTPs
  contact_phone VARCHAR(20),           -- Used for SMS verification
  recovery_pin_hash VARCHAR(255),      -- A hashed 4 or 6-digit PIN set during initial setup specifically for recovery
  tax_id VARCHAR(50),
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
-- USERS
-- ===============================

CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  outlet_id INT NOT NULL,
  username VARCHAR(50) UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  full_name VARCHAR(100) NOT NULL,
  mobile VARCHAR(15),
  role VARCHAR(30) NOT NULL,  -- ADMIN, STORE, ACCOUNTS
  is_active BOOLEAN DEFAULT TRUE,
  last_login TIMESTAMP,
  reset_token VARCHAR(255),
  reset_token_expires TIMESTAMP,
  contact_email VARCHAR(150),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ===============================
-- SUPPLIER MASTER
-- ===============================
CREATE TABLE IF NOT EXISTS supplier_master (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL REFERENCES outlets(id),

  supplier_code VARCHAR(30) NOT NULL,
  supplier_name VARCHAR(150) NOT NULL,
  address TEXT,
  phone VARCHAR(20),
  is_active BOOLEAN DEFAULT TRUE,
  tax_id_number VARCHAR(100),
  tax_id_type VARCHAR(50),
   tax_country_code VARCHAR(10),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE (outlet_id, supplier_code)
);


-- ===============================
-- ITEM MASTER
-- ===============================

CREATE TABLE IF NOT EXISTS item_groups (
    id SERIAL PRIMARY KEY,
    outlet_id INTEGER NOT NULL,
    group_name VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS item_subcategories (
    id SERIAL PRIMARY KEY,
    outlet_id INTEGER NOT NULL,
    group_id INTEGER NOT NULL REFERENCES item_groups(id),
    subcategory_name VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS brands (
    id SERIAL PRIMARY KEY,
    outlet_id INTEGER NOT NULL,
    brand_name VARCHAR(100) NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS item_master (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL REFERENCES outlets(id),

  item_code VARCHAR(30) NOT NULL,
  item_name VARCHAR(150) NOT NULL,

  item_group VARCHAR(100) NOT NULL,
  sub_category VARCHAR(100) NOT NULL,
  brand VARCHAR(100),

  unit VARCHAR(20) NOT NULL,

  rate NUMERIC(12,2) DEFAULT 0,
  opening_balance NUMERIC(12,2) DEFAULT 0,

  min_level INT DEFAULT 0,
  max_level INT DEFAULT 0,

  stockable BOOLEAN DEFAULT TRUE,
  is_active BOOLEAN DEFAULT TRUE,
  group_id INTEGER REFERENCES item_groups(id),
  subcategory_id INTEGER REFERENCES item_subcategories(id),
  brand_id INTEGER REFERENCES brands(id),

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE (outlet_id, item_code)
);


-- ===============================
-- SUPPLIER BILL
-- ===============================

CREATE TABLE IF NOT EXISTS supplier_bills (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL REFERENCES outlets(id),
  supplier_id INT NOT NULL REFERENCES supplier_master(id),

  bill_no VARCHAR(50) NOT NULL,
  bill_date DATE NOT NULL,

  bill_amount NUMERIC(12,2) NOT NULL,
  paid_amount NUMERIC(12,2) DEFAULT 0,

  status VARCHAR(20) 
    CHECK (status IN ('PAID','UNPAID','PARTIAL'))
    DEFAULT 'UNPAID',

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE (outlet_id, supplier_id, bill_no)
);

-- ===============================
-- SUPPLIER PAYMENT
-- ===============================

CREATE TABLE IF NOT EXISTS supplier_payments (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL REFERENCES outlets(id),
  supplier_id INT NOT NULL REFERENCES supplier_master(id),
  bill_id INT NOT NULL REFERENCES supplier_bills(id),

  payment_date DATE NOT NULL,
  amount NUMERIC(12,2) NOT NULL,

  payment_mode VARCHAR(20)
    CHECK (payment_mode IN ('CASH','CARD','UPI','BANK')),

  reference_no VARCHAR(50),
  created_by INT REFERENCES users(id),

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
-- Department MASTER
-- ===============================
CREATE TABLE IF NOT EXISTS stock_locations (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL REFERENCES outlets(id),

  location_code VARCHAR(30) NOT NULL,
  location_name VARCHAR(150) NOT NULL,
  description TEXT,

  is_active BOOLEAN DEFAULT TRUE,

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE (outlet_id, location_code)
);

-- ===============================
-- NUMBERING SETTINGS
-- ===============================
CREATE TABLE IF NOT EXISTS numbering_settings (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL REFERENCES outlets(id),

  module VARCHAR(50) NOT NULL,
  start_date DATE NOT NULL,

  start_no INT NOT NULL,
  prefix VARCHAR(20),
  postfix VARCHAR(20),

  last_used_no INT DEFAULT 0,

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE (outlet_id, module, start_date)
);

-- ===============================
-- PROPERTY INFORMATION
-- ===============================
CREATE TABLE IF NOT EXISTS property_info (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL REFERENCES outlets(id),

  property_name VARCHAR(150) NOT NULL,
  legal_name VARCHAR(150),

  address TEXT,
  city VARCHAR(100),
  state VARCHAR(100),
  pin_code VARCHAR(10),

  contact_person VARCHAR(100),
  mobile VARCHAR(20),
  email VARCHAR(100),

  gst_no VARCHAR(20),
  pan_no VARCHAR(20),
  fssai_no VARCHAR(30),

  logo_path TEXT,

  is_active BOOLEAN DEFAULT TRUE,

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE (outlet_id)
);

-- ===============================
-- SYSTEM / INVENTORY SETTINGS
-- ===============================
CREATE TABLE IF NOT EXISTS system_settings (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL REFERENCES outlets(id),

  auto_reorder BOOLEAN DEFAULT TRUE,
  allow_negative_stock BOOLEAN DEFAULT FALSE,
  damage_approval_required BOOLEAN DEFAULT TRUE,
  enable_audit_log BOOLEAN DEFAULT TRUE,
  auto_print_on_save BOOLEAN DEFAULT FALSE,

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  UNIQUE (outlet_id)
);


-- ===============================
-- PERMISSIONS
-- ===============================

CREATE TABLE IF NOT EXISTS permissions (
  id SERIAL PRIMARY KEY,
  perm_key VARCHAR(50) UNIQUE NOT NULL,
  perm_label VARCHAR(100) NOT NULL
);

-- ===============================
-- USER PERMISSIONS
-- ===============================

CREATE TABLE IF NOT EXISTS user_permissions (
  id SERIAL PRIMARY KEY,
  user_id INT REFERENCES users(id) ON DELETE CASCADE,
  perm_key VARCHAR(50)
);
-- ===============================
-- AUDIT LOG
-- ===============================

CREATE TABLE IF NOT EXISTS audit_logs (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL,
  user_id INT REFERENCES users(id),

  module VARCHAR(50),          -- ITEM_MASTER, ISSUE, RECEIVING, LOGIN, etc
  action VARCHAR(50),          -- CREATE, UPDATE, DELETE, LOGIN, LOGOUT
  table_name VARCHAR(50),
  record_id INT,

  old_data JSONB,              -- before change
  new_data JSONB,              -- after change

  ip_address VARCHAR(45),
  user_agent TEXT,

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_audit_user ON audit_logs(user_id);
CREATE INDEX IF NOT EXISTS idx_audit_module ON audit_logs(module);
CREATE INDEX IF NOT EXISTS idx_audit_date ON audit_logs(created_at);



-- ===============================
-- PURCHASE ORDER
-- ===============================

CREATE TABLE IF NOT EXISTS purchase_orders (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL,
  po_no VARCHAR(30) UNIQUE NOT NULL,
  manual_no VARCHAR(30),

  supplier_id INT REFERENCES supplier_master(id),
  po_date DATE NOT NULL,

  total_amount NUMERIC(12,2) DEFAULT 0,
  status VARCHAR(20) DEFAULT 'OPEN', -- OPEN / CLOSED / CANCELLED

  created_by INT REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
-- PURCHASE ORDER ITEMS
-- ===============================

CREATE TABLE IF NOT EXISTS purchase_order_items (
  id SERIAL PRIMARY KEY,
  po_id INT REFERENCES purchase_orders(id) ON DELETE CASCADE,
  item_id INT REFERENCES item_master(id),
  item_code VARCHAR(30),
  item_name VARCHAR(150),
  brand VARCHAR(100),
  unit VARCHAR(20),
  qty NUMERIC(12,2) NOT NULL,
  rate NUMERIC(12,2) NOT NULL,
  amount NUMERIC(12,2) NOT NULL,
  department VARCHAR(150)
);

-- ===============================
-- RECEIVING RECEIVING
-- ===============================



CREATE TABLE IF NOT EXISTS goods_receipts (
  id SERIAL PRIMARY KEY,

  outlet_id INT NOT NULL,
  grn_no VARCHAR(30) UNIQUE NOT NULL,
  manual_no VARCHAR(30),

  po_no VARCHAR(30),
  supplier_id INT REFERENCES supplier_master(id),

  receipt_date DATE NOT NULL,
  supplier_bill_no VARCHAR(50),

  total_amount NUMERIC(12,2) DEFAULT 0,
  total_gst NUMERIC(12,2) DEFAULT 0,
  net_amount NUMERIC(12,2) DEFAULT 0,

  status VARCHAR(20) DEFAULT 'OPEN', -- OPEN / CLOSE

  created_by INT REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ===============================
-- RECEIVING RECEIVING ITEMS
-- ===============================

CREATE TABLE IF NOT EXISTS goods_receipt_items (
  id SERIAL PRIMARY KEY,

  grn_id INT REFERENCES goods_receipts(id) ON DELETE CASCADE,
  item_code VARCHAR(30),
  item_name VARCHAR(150),
  brand VARCHAR(100),
  unit VARCHAR(20),

  qty NUMERIC(12,2) NOT NULL,
  rate NUMERIC(12,2) NOT NULL,
  tax NUMERIC(5,2) NOT NULL,

  amount NUMERIC(12,2) NOT NULL,
  gst_amount NUMERIC(12,2) NOT NULL,
  expiry_date DATE
);

-- ===============================
-- STOCK LEDGER
-- ===============================


CREATE TABLE IF NOT EXISTS stock_ledger (
  id SERIAL PRIMARY KEY,
  outlet_id INT NOT NULL,
  item_code VARCHAR(30),
  txn_date DATE,
  txn_type VARCHAR(20), -- IN / OUT / RETURN / DAMAGE
  ref_no VARCHAR(30),

  qty_in NUMERIC(12,2) DEFAULT 0,
  qty_out NUMERIC(12,2) DEFAULT 0,
  balance NUMERIC(12,2),

  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- ===============================
-- ISSUE HEADER
-- ===============================

CREATE TABLE IF NOT EXISTS issue_headers (
  id SERIAL PRIMARY KEY,
  outlet_id INT NOT NULL,
  issue_no VARCHAR(30) UNIQUE NOT NULL,
  department VARCHAR(100),
  indent_no VARCHAR(50),
  issue_type VARCHAR(30),
  issue_date DATE NOT NULL,
  open_request_no VARCHAR(50),
  status VARCHAR(20) DEFAULT 'OPEN',
  created_by INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
-- ISSUE ITEMS
-- ===============================

CREATE TABLE IF NOT EXISTS issue_items (
  id SERIAL PRIMARY KEY,
  issue_id INT REFERENCES issue_headers(id) ON DELETE CASCADE,
  item_id INT REFERENCES item_master(id),
  qty NUMERIC(12,2) NOT NULL CHECK (qty > 0),
  rate NUMERIC(12,2) NOT NULL,
  tax NUMERIC(5,2) DEFAULT 0,
  amount NUMERIC(12,2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
-- DAMAGE HEADER
-- ===============================

CREATE TABLE IF NOT EXISTS damage_headers (
  id SERIAL PRIMARY KEY,
  outlet_id INT NOT NULL,
  damage_no VARCHAR(30) UNIQUE NOT NULL,
  damage_date DATE NOT NULL,
  total_value NUMERIC(12,2) DEFAULT 0,
  status VARCHAR(20) DEFAULT 'OPEN',
  created_by INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
-- DAMAGE ITEMS
-- ===============================

CREATE TABLE IF NOT EXISTS damage_items (
  id SERIAL PRIMARY KEY,
  damage_id INT REFERENCES damage_headers(id) ON DELETE CASCADE,
  item_id INT REFERENCES item_master(id),
  qty NUMERIC(12,2) NOT NULL CHECK (qty > 0),
  rate NUMERIC(12,2) NOT NULL,
  remarks TEXT,
  amount NUMERIC(12,2),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
-- RETURN HEADERS
-- ===============================


CREATE TABLE IF NOT EXISTS return_headers (
  id SERIAL PRIMARY KEY,
  return_no VARCHAR(30) UNIQUE NOT NULL,
  issue_id INT NOT NULL REFERENCES issue_headers(id),
  return_date DATE NOT NULL,
  outlet_id INT NOT NULL,
  created_by INT REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ===============================
-- RETURN ITEMS
-- ===============================

CREATE TABLE IF NOT EXISTS return_items (
  id SERIAL PRIMARY KEY,
  return_id INT NOT NULL REFERENCES return_headers(id) ON DELETE CASCADE,
  issue_item_id INT NOT NULL REFERENCES issue_items(id),
  item_id INT NOT NULL REFERENCES item_master(id),
  qty NUMERIC(12,2) NOT NULL CHECK (qty > 0),
  rate NUMERIC(12,2) NOT NULL
);

-- ===============================
-- REQUEST ITEMS
-- ===============================


CREATE TABLE IF NOT EXISTS request_headers (
  id SERIAL PRIMARY KEY,
  request_no VARCHAR(30) UNIQUE NOT NULL,
  department VARCHAR(100) NOT NULL,
  request_date DATE NOT NULL,
  open_request_no VARCHAR(30),
  status VARCHAR(20) DEFAULT 'OPEN',
  outlet_id INT NOT NULL,
  created_by INT REFERENCES users(id),
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE IF NOT EXISTS system_notifications (
    id SERIAL PRIMARY KEY,
    outlet_id INT,
    module VARCHAR(50),
    title VARCHAR(150),
    message TEXT,
    type VARCHAR(30), -- INFO | WARNING | ERROR | SUCCESS
    entity_id INT,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT NOW()
);
-- ===============================
-- REQUEST ITEMS
-- ===============================


-- CREATE OR REPLACE FUNCTION notify_low_stock()
-- RETURNS trigger AS $$
-- BEGIN
--    IF NEW.qty < NEW.min_level THEN
--       INSERT INTO system_notifications
--       (outlet_id,module,title,message,type)
--       VALUES
--       (NEW.outlet_id,'STOCK','Low Stock Alert',
--        NEW.item_name || ' below minimum level','WARNING');
--    END IF;

--    RETURN NEW;
-- END;
-- $$ LANGUAGE plpgsql;

-- CREATE TRIGGER trg_low_stock
-- AFTER UPDATE ON stock_balance
-- FOR EACH ROW
-- EXECUTE FUNCTION notify_low_stock();

CREATE TABLE IF NOT EXISTS request_items (
  id SERIAL PRIMARY KEY,
  request_id INT NOT NULL REFERENCES request_headers(id) ON DELETE CASCADE,
  item_id INT NOT NULL REFERENCES item_master(id),
  item_code VARCHAR(30),
  qty NUMERIC(12,2) NOT NULL CHECK (qty > 0),
  rate NUMERIC(12,2) NOT NULL
);


-- ALTER TABLE item_master
-- ADD COLUMN group_id INTEGER REFERENCES item_groups(id),
-- ADD COLUMN subcategory_id INTEGER REFERENCES item_subcategories(id),
-- ADD COLUMN brand_id INTEGER REFERENCES brands(id);

COMMIT;

      `);

    }
  },

  {
    version: 3,
    description: "Alter Itemmaster",
    up: async (db) => {

      await db.query(`
BEGIN;

ALTER TABLE item_master ADD COLUMN IF NOT EXISTS tax INT;

     COMMIT;

      `);

    }
  },

  {
    version: 4,
    description: "Alter Purchase_order/Request",
    up: async (db) => {

      await db.query(`
BEGIN;

ALTER TABLE purchase_order_items ADD COLUMN IF NOT EXISTS tax INT;

ALTER TABLE request_items ADD COLUMN IF NOT EXISTS tax INT;

     COMMIT;

      `);

    }
  },
  {
    version: 6,
    description: "Alter system_settings",
    up: async (db) => {
      await db.query(`
        BEGIN;
        -- Changed to snake_case to match your other columns
        ALTER TABLE system_settings ADD COLUMN IF NOT EXISTS is_cloud_enabled BOOLEAN DEFAULT FALSE;
        COMMIT;
      `);
    }
  },
  {
    version: 7,
    description: "Add item-level status tracking",
    up: async (db) => {
      await db.query(`
        BEGIN;

        ALTER TABLE purchase_order_items
          ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'OPEN';

        ALTER TABLE request_items
          ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'OPEN';

        ALTER TABLE goods_receipt_items
          ADD COLUMN IF NOT EXISTS item_id INT REFERENCES item_master(id),
          ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'CLOSED';

        ALTER TABLE issue_items
          ADD COLUMN IF NOT EXISTS item_code VARCHAR(30),
          ADD COLUMN IF NOT EXISTS status VARCHAR(20) DEFAULT 'CLOSED';

        UPDATE purchase_order_items SET status = COALESCE(status, 'OPEN');
        UPDATE request_items SET status = COALESCE(status, 'OPEN');
        UPDATE goods_receipt_items SET status = COALESCE(status, 'CLOSED');
        UPDATE issue_items SET status = COALESCE(status, 'CLOSED');

        COMMIT;
      `);
    }
  },
  {
    version: 8,
    description: "Add approval status tracking",
    up: async (db) => {
      await db.query(`
        BEGIN;

        ALTER TABLE request_headers
          ADD COLUMN IF NOT EXISTS approval_status VARCHAR(20) DEFAULT 'PENDING';

        ALTER TABLE purchase_orders
          ADD COLUMN IF NOT EXISTS approval_status VARCHAR(20) DEFAULT 'PENDING';

        ALTER TABLE damage_headers
          ADD COLUMN IF NOT EXISTS approval_status VARCHAR(20) DEFAULT 'PENDING';

        UPDATE request_headers SET approval_status = COALESCE(approval_status, 'PENDING');
        UPDATE purchase_orders SET approval_status = COALESCE(approval_status, 'PENDING');
        UPDATE damage_headers SET approval_status = COALESCE(approval_status, 'PENDING');

        COMMIT;
      `);
    }
  },
  {
    version: 9,
    description: "Add supplier return tables",
    up: async (db) => {
      await db.query(`
        BEGIN;

        CREATE TABLE IF NOT EXISTS supplier_return_headers (
          id SERIAL PRIMARY KEY,
          return_no VARCHAR(30) UNIQUE NOT NULL,
          grn_id INT NOT NULL REFERENCES goods_receipts(id),
          supplier_id INT REFERENCES supplier_master(id),
          return_date DATE NOT NULL,
          outlet_id INT NOT NULL,
          status VARCHAR(20) DEFAULT 'OPEN',
          created_by INT REFERENCES users(id),
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );

        CREATE TABLE IF NOT EXISTS supplier_return_items (
          id SERIAL PRIMARY KEY,
          return_id INT NOT NULL REFERENCES supplier_return_headers(id) ON DELETE CASCADE,
          grn_item_id INT NOT NULL REFERENCES goods_receipt_items(id),
          item_id INT NOT NULL REFERENCES item_master(id),
          item_code VARCHAR(30),
          qty NUMERIC(12,2) NOT NULL CHECK (qty > 0),
          rate NUMERIC(12,2) NOT NULL,
          remarks TEXT
        );

        COMMIT;
      `);
    }
  },

  {
    version: 10,
    description: "Add numbering_settings Index",
    up: async (db) => {
      await db.query(`
      BEGIN;
        -- Use IF EXISTS to prevent crashing on fresh installations
        ALTER TABLE numbering_settings 
        DROP CONSTRAINT IF EXISTS numbering_settings_outlet_id_module_key;

        ALTER TABLE numbering_settings 
        ADD CONSTRAINT numbering_settings_outlet_module_date_key UNIQUE (outlet_id, module, start_date);
      COMMIT;
    `);
    }
  }, {
    version: 11,
    description: "Alter system_settings",
    up: async (db) => {
      await db.query(`
        BEGIN;
        ALTER TABLE system_settings ADD COLUMN IF NOT EXISTS enable_notifications BOOLEAN DEFAULT TRUE;
        UPDATE system_settings SET enable_notifications = COALESCE(enable_notifications, TRUE);
        COMMIT;
      `);
    }
  },
  {
    version: 12,
    description: "Add outlet_id to transaction line tables",
    up: async (db) => {
      await db.query(`
        BEGIN;

        ALTER TABLE purchase_order_items ADD COLUMN IF NOT EXISTS outlet_id INT;
        UPDATE purchase_order_items poi
        SET outlet_id = po.outlet_id
        FROM purchase_orders po
        WHERE poi.po_id = po.id
          AND poi.outlet_id IS NULL;

        ALTER TABLE goods_receipt_items ADD COLUMN IF NOT EXISTS outlet_id INT;
        UPDATE goods_receipt_items gri
        SET outlet_id = gr.outlet_id
        FROM goods_receipts gr
        WHERE gri.grn_id = gr.id
          AND gri.outlet_id IS NULL;

        ALTER TABLE issue_items ADD COLUMN IF NOT EXISTS outlet_id INT;
        UPDATE issue_items ii
        SET outlet_id = ih.outlet_id
        FROM issue_headers ih
        WHERE ii.issue_id = ih.id
          AND ii.outlet_id IS NULL;

        ALTER TABLE damage_items ADD COLUMN IF NOT EXISTS outlet_id INT;
        UPDATE damage_items di
        SET outlet_id = dh.outlet_id
        FROM damage_headers dh
        WHERE di.damage_id = dh.id
          AND di.outlet_id IS NULL;

        ALTER TABLE return_items ADD COLUMN IF NOT EXISTS outlet_id INT;
        UPDATE return_items ri
        SET outlet_id = rh.outlet_id
        FROM return_headers rh
        WHERE ri.return_id = rh.id
          AND ri.outlet_id IS NULL;

        ALTER TABLE request_items ADD COLUMN IF NOT EXISTS outlet_id INT;
        UPDATE request_items ri
        SET outlet_id = rh.outlet_id
        FROM request_headers rh
        WHERE ri.request_id = rh.id
          AND ri.outlet_id IS NULL;

        ALTER TABLE supplier_return_items ADD COLUMN IF NOT EXISTS outlet_id INT;
        UPDATE supplier_return_items sri
        SET outlet_id = srh.outlet_id
        FROM supplier_return_headers srh
        WHERE sri.return_id = srh.id
          AND sri.outlet_id IS NULL;

        COMMIT;
      `);
    }
  },
  {
    version: 14,
    description: "Add HRMS employee profile columns",
    up: async (db) => {
      await db.query(`
        BEGIN;

        CREATE TABLE IF NOT EXISTS hrms_employees (
          id SERIAL PRIMARY KEY,
          outlet_id INT NOT NULL,
          user_id INT,
          employee_code VARCHAR(50) NOT NULL,
          employee_name VARCHAR(100) NOT NULL,
          father_name VARCHAR(100),
          dob DATE,
          phone VARCHAR(20),
          email VARCHAR(100),
          join_date DATE,
          salary_grade_id INT,
          shift_id INT,
          leave_policy_id INT,
          loan_limit DECIMAL(14, 2) DEFAULT 0,
          salary_amount DECIMAL(14, 2) DEFAULT 0,
          address TEXT,
          status VARCHAR(20) DEFAULT 'ACTIVE',
          created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
          updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        );

        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS designation_id INT;
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS department_id INT;
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS designation VARCHAR(255);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS department VARCHAR(255);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS city VARCHAR(255);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS state VARCHAR(255);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS pincode VARCHAR(50);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS bank_name VARCHAR(255);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS ifsc VARCHAR(50);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS bank_account VARCHAR(100);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS epf_no VARCHAR(100);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS pan_no VARCHAR(100);
        ALTER TABLE IF EXISTS hrms_employees ADD COLUMN IF NOT EXISTS aadhar_no VARCHAR(100);

        COMMIT;
      `);
    }
  },

  {
    version: 15,
    description: "Add opening_rate to item_master for Weighted Average Rate",
    up: async (db) => {
      await db.query(`
        BEGIN;
        ALTER TABLE item_master ADD COLUMN IF NOT EXISTS opening_rate NUMERIC(12,2);
        UPDATE item_master SET opening_rate = rate WHERE opening_rate IS NULL;
        COMMIT;
      `);
    }
  },
  {
    version: 16,
    description: "Add remarks to returned issue items",
    up: async (db) => {
      await db.query(`ALTER TABLE return_items ADD COLUMN IF NOT EXISTS remarks TEXT;`);
    }
  },
  {
    version: 17,
    description: "Repair missing opening_rate after restoring older schemas",
    up: async (db) => {
      await db.query(`
        ALTER TABLE IF EXISTS item_master
          ADD COLUMN IF NOT EXISTS opening_rate NUMERIC(12,2);
        UPDATE item_master
        SET opening_rate = rate
        WHERE opening_rate IS NULL;
      `);
    }
  },

];

module.exports = migrations;
