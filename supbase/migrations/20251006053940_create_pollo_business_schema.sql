/*
  # Pollo Business Database Schema

  ## Overview
  This migration creates the complete database schema for a chicken business website with public modules and employee portal.

  ## 1. New Tables
  
  ### Public-facing tables:
    - `recipes` - Menu items/products catalog
      - `id` (uuid, primary key)
      - `name` (text) - Product name
      - `description` (text) - Product description
      - `price` (numeric) - Product price
      - `image_url` (text) - Product image
      - `category` (text) - Product category
      - `is_active` (boolean) - Product availability
      - `created_at` (timestamptz)
      
    - `branches` - Business locations/sucursales
      - `id` (uuid, primary key)
      - `name` (text) - Branch name
      - `address` (text) - Full address
      - `phone` (text) - Contact phone
      - `hours` (text) - Operating hours
      - `lat` (numeric) - Latitude
      - `lng` (numeric) - Longitude
      - `is_active` (boolean)
      - `created_at` (timestamptz)
      
    - `promotions` - Current promotions
      - `id` (uuid, primary key)
      - `title` (text) - Promotion title
      - `description` (text) - Promotion details
      - `image_url` (text) - Promotion image
      - `valid_from` (timestamptz) - Start date
      - `valid_until` (timestamptz) - End date
      - `is_active` (boolean)
      - `created_at` (timestamptz)
      
    - `contact_messages` - Contact form submissions
      - `id` (uuid, primary key)
      - `name` (text) - Sender name
      - `email` (text) - Sender email
      - `phone` (text) - Sender phone
      - `message` (text) - Message content
      - `created_at` (timestamptz)
      
  ### Employee portal tables:
    - `employees` - Employee accounts
      - `id` (uuid, primary key, references auth.users)
      - `full_name` (text) - Employee full name
      - `email` (text) - Employee email
      - `role` (text) - Employee role (admin, cashier, delivery, manager)
      - `branch_id` (uuid) - Assigned branch
      - `is_active` (boolean)
      - `created_at` (timestamptz)
      
    - `inventory` - Product inventory
      - `id` (uuid, primary key)
      - `branch_id` (uuid) - Branch reference
      - `product_name` (text) - Product name
      - `quantity` (numeric) - Current quantity
      - `unit` (text) - Unit of measurement
      - `min_stock` (numeric) - Minimum stock level
      - `last_updated` (timestamptz)
      - `updated_by` (uuid) - Employee who updated
      
    - `routes` - Delivery routes
      - `id` (uuid, primary key)
      - `driver_id` (uuid) - Employee assigned
      - `branch_id` (uuid) - Starting branch
      - `route_date` (date) - Route date
      - `status` (text) - pending, in_progress, completed
      - `stops` (jsonb) - Array of delivery stops
      - `created_at` (timestamptz)
      - `completed_at` (timestamptz)
      
    - `sales` - Point of sale transactions
      - `id` (uuid, primary key)
      - `branch_id` (uuid) - Branch where sale occurred
      - `cashier_id` (uuid) - Employee who processed
      - `items` (jsonb) - Array of sold items
      - `subtotal` (numeric) - Subtotal amount
      - `tax` (numeric) - Tax amount
      - `total` (numeric) - Total amount
      - `payment_method` (text) - cash, card, transfer
      - `created_at` (timestamptz)

  ## 2. Security
    - Enable RLS on all tables
    - Public tables: Read access for everyone, write only for authenticated employees
    - Employee tables: Access restricted to authenticated employees only
    - Role-based policies for different employee types

  ## Important Notes
    1. All tables use UUIDs for primary keys
    2. Timestamps use timestamptz for timezone awareness
    3. Boolean fields default to appropriate values
    4. Foreign keys maintain referential integrity
    5. RLS policies ensure data security
*/

-- Create public-facing tables

CREATE TABLE IF NOT EXISTS recipes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  description text DEFAULT '',
  price numeric NOT NULL DEFAULT 0,
  image_url text DEFAULT '',
  category text DEFAULT 'general',
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS branches (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  address text NOT NULL,
  phone text DEFAULT '',
  hours text DEFAULT '',
  lat numeric,
  lng numeric,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS promotions (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  title text NOT NULL,
  description text DEFAULT '',
  image_url text DEFAULT '',
  valid_from timestamptz DEFAULT now(),
  valid_until timestamptz,
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS contact_messages (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  email text NOT NULL,
  phone text DEFAULT '',
  message text NOT NULL,
  created_at timestamptz DEFAULT now()
);

-- Create employee portal tables

CREATE TABLE IF NOT EXISTS employees (
  id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  full_name text NOT NULL,
  email text NOT NULL UNIQUE,
  role text NOT NULL DEFAULT 'employee',
  branch_id uuid REFERENCES branches(id),
  is_active boolean DEFAULT true,
  created_at timestamptz DEFAULT now()
);

CREATE TABLE IF NOT EXISTS inventory (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id uuid REFERENCES branches(id) NOT NULL,
  product_name text NOT NULL,
  quantity numeric NOT NULL DEFAULT 0,
  unit text DEFAULT 'units',
  min_stock numeric DEFAULT 0,
  last_updated timestamptz DEFAULT now(),
  updated_by uuid REFERENCES employees(id)
);

CREATE TABLE IF NOT EXISTS routes (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  driver_id uuid REFERENCES employees(id) NOT NULL,
  branch_id uuid REFERENCES branches(id) NOT NULL,
  route_date date NOT NULL DEFAULT CURRENT_DATE,
  status text DEFAULT 'pending',
  stops jsonb DEFAULT '[]'::jsonb,
  created_at timestamptz DEFAULT now(),
  completed_at timestamptz
);

CREATE TABLE IF NOT EXISTS sales (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  branch_id uuid REFERENCES branches(id) NOT NULL,
  cashier_id uuid REFERENCES employees(id) NOT NULL,
  items jsonb NOT NULL DEFAULT '[]'::jsonb,
  subtotal numeric NOT NULL DEFAULT 0,
  tax numeric NOT NULL DEFAULT 0,
  total numeric NOT NULL DEFAULT 0,
  payment_method text DEFAULT 'cash',
  created_at timestamptz DEFAULT now()
);

-- Enable Row Level Security

ALTER TABLE recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE branches ENABLE ROW LEVEL SECURITY;
ALTER TABLE promotions ENABLE ROW LEVEL SECURITY;
ALTER TABLE contact_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory ENABLE ROW LEVEL SECURITY;
ALTER TABLE routes ENABLE ROW LEVEL SECURITY;
ALTER TABLE sales ENABLE ROW LEVEL SECURITY;

-- Public tables policies (recipes, branches, promotions)

CREATE POLICY "Anyone can view active recipes"
  ON recipes FOR SELECT
  USING (is_active = true);

CREATE POLICY "Employees can manage recipes"
  ON recipes FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND employees.role IN ('admin', 'manager')
    )
  );

CREATE POLICY "Anyone can view active branches"
  ON branches FOR SELECT
  USING (is_active = true);

CREATE POLICY "Employees can manage branches"
  ON branches FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND employees.role = 'admin'
    )
  );

CREATE POLICY "Anyone can view active promotions"
  ON promotions FOR SELECT
  USING (is_active = true);

CREATE POLICY "Employees can manage promotions"
  ON promotions FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND employees.role IN ('admin', 'manager')
    )
  );

-- Contact messages policies

CREATE POLICY "Anyone can submit contact messages"
  ON contact_messages FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Employees can view contact messages"
  ON contact_messages FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
    )
  );

-- Employee policies

CREATE POLICY "Employees can view own profile"
  ON employees FOR SELECT
  TO authenticated
  USING (id = auth.uid());

CREATE POLICY "Admins can view all employees"
  ON employees FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.role = 'admin'
    )
  );

CREATE POLICY "Admins can manage employees"
  ON employees FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.role = 'admin'
    )
  );

-- Inventory policies

CREATE POLICY "Employees can view branch inventory"
  ON inventory FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND (employees.branch_id = inventory.branch_id OR employees.role IN ('admin', 'manager'))
    )
  );

CREATE POLICY "Employees can update branch inventory"
  ON inventory FOR UPDATE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND (employees.branch_id = inventory.branch_id OR employees.role IN ('admin', 'manager'))
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND (employees.branch_id = inventory.branch_id OR employees.role IN ('admin', 'manager'))
    )
  );

CREATE POLICY "Managers can insert inventory"
  ON inventory FOR INSERT
  TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND employees.role IN ('admin', 'manager')
    )
  );

CREATE POLICY "Managers can delete inventory"
  ON inventory FOR DELETE
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND employees.role IN ('admin', 'manager')
    )
  );

-- Routes policies

CREATE POLICY "Drivers can view assigned routes"
  ON routes FOR SELECT
  TO authenticated
  USING (
    driver_id = auth.uid() OR
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.role IN ('admin', 'manager')
    )
  );

CREATE POLICY "Drivers can update assigned routes"
  ON routes FOR UPDATE
  TO authenticated
  USING (driver_id = auth.uid())
  WITH CHECK (driver_id = auth.uid());

CREATE POLICY "Managers can manage routes"
  ON routes FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.role IN ('admin', 'manager')
    )
  );

-- Sales policies

CREATE POLICY "Cashiers can view branch sales"
  ON sales FOR SELECT
  TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND (employees.branch_id = sales.branch_id OR employees.role IN ('admin', 'manager'))
    )
  );

CREATE POLICY "Cashiers can create sales"
  ON sales FOR INSERT
  TO authenticated
  WITH CHECK (
    cashier_id = auth.uid() AND
    EXISTS (
      SELECT 1 FROM employees
      WHERE employees.id = auth.uid()
      AND employees.is_active = true
      AND employees.role IN ('cashier', 'admin', 'manager')
    )
  );