-- 1. ALTER TABLE customers - tambah kolom auth_id
ALTER TABLE public.customers 
ADD COLUMN IF NOT EXISTS auth_id UUID REFERENCES auth.users(id);

-- 2. CREATE TABLE orders untuk menyimpan pemesanan
CREATE TABLE IF NOT EXISTS public.orders (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  customer_id UUID REFERENCES public.customers(auth_id),
  total_amount INTEGER NOT NULL,
  shipping_address TEXT,
  payment_method TEXT,
  payment_status TEXT DEFAULT 'pending', -- pending/paid/failed
  order_status TEXT DEFAULT 'processing', -- processing/shipping/delivered
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. CREATE TABLE order_items untuk detail item dalam order
CREATE TABLE IF NOT EXISTS public.order_items (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  order_id UUID REFERENCES public.orders(id) ON DELETE CASCADE,
  product_id UUID REFERENCES public.products(id),
  quantity INTEGER NOT NULL,
  unit_price INTEGER NOT NULL
);

-- 4. Enable RLS untuk semua tabel
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;

-- 5. GRANT privileges untuk role anon & authenticated
GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON TABLE public.customers TO anon, authenticated;
GRANT ALL ON TABLE public.products TO anon, authenticated;
GRANT ALL ON TABLE public.orders TO anon, authenticated;
GRANT ALL ON TABLE public.order_items TO anon, authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;

-- 6. Policy untuk tabel orders (customer hanya lihat ordernya sendiri)
CREATE POLICY "Users can insert own orders" ON public.orders
  FOR INSERT TO authenticated
  WITH CHECK (auth.uid() = customer_id);

CREATE POLICY "Users can view own orders" ON public.orders
  FOR SELECT TO authenticated
  USING (auth.uid() = customer_id);

-- 7. Policy untuk order_items (akses via order)
CREATE POLICY "Users can view own order items" ON public.order_items
  FOR SELECT TO authenticated
  USING (EXISTS (
    SELECT 1 FROM public.orders 
    WHERE orders.id = order_items.order_id 
    AND orders.customer_id = auth.uid()
  ));

CREATE POLICY "Users can insert own order items" ON public.order_items
  FOR INSERT TO authenticated
  WITH CHECK (EXISTS (
    SELECT 1 FROM public.orders 
    WHERE orders.id = order_items.order_id 
    AND orders.customer_id = auth.uid()
  ));

-- 8. Policy untuk tabel customers (update)
CREATE POLICY "Users can view own customer data" ON public.customers
  FOR SELECT TO authenticated
  USING (auth.uid() = auth_id);

CREATE POLICY "Users can update own customer data" ON public.customers
  FOR UPDATE TO authenticated
  USING (auth.uid() = auth_id);
  
CREATE POLICY "Allow public insert for registration" ON public.customers
  FOR INSERT TO anon
  WITH CHECK (true);