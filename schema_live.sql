COLUMN customers.address text notnull=t default=-
COLUMN customers.auth_id uuid notnull=f default=-
COLUMN customers.created_at timestamp with time zone notnull=f default=now()
COLUMN customers.email text notnull=t default=-
COLUMN customers.id uuid notnull=t default=gen_random_uuid()
COLUMN customers.name text notnull=t default=-
COLUMN customers.phone text notnull=f default=-
COLUMN order_items.id uuid notnull=t default=gen_random_uuid()
COLUMN order_items.order_id uuid notnull=t default=-
COLUMN order_items.product_id uuid notnull=t default=-
COLUMN order_items.product_name text notnull=t default=''::text
COLUMN order_items.quantity integer notnull=t default=-
COLUMN order_items.unit_price integer notnull=t default=-
COLUMN orders.created_at timestamp with time zone notnull=f default=now()
COLUMN orders.customer_id uuid notnull=t default=-
COLUMN orders.id uuid notnull=t default=gen_random_uuid()
COLUMN orders.order_status text notnull=f default='processing'::text
COLUMN orders.payment_method text notnull=f default=-
COLUMN orders.payment_status text notnull=f default='pending'::text
COLUMN orders.shipping_address text notnull=f default=-
COLUMN orders.total_amount integer notnull=t default=-
COLUMN products.active boolean notnull=f default=true
COLUMN products.brand text notnull=f default=-
COLUMN products.category text notnull=f default=-
COLUMN products.created_at timestamp with time zone notnull=f default=now()
COLUMN products.description text notnull=f default=-
COLUMN products.id uuid notnull=t default=gen_random_uuid()
COLUMN products.image_url text notnull=f default=-
COLUMN products.name text notnull=t default=-
COLUMN products.price numeric notnull=f default=-
COLUMN products.stock integer notnull=f default=0
COLUMN users.alamat text notnull=f default=-
COLUMN users.created_at timestamp with time zone notnull=f default=now()
COLUMN users.email text notnull=t default=-
COLUMN users.id uuid notnull=t default=-
COLUMN users.nama text notnull=t default=-
COLUMN users.no_telp text notnull=f default=-
COLUMN users.role text notnull=t default='customer'::text
COLUMN users.updated_at timestamp with time zone notnull=f default=now()
CONSTRAINT customers customers_auth_id_fkey: FOREIGN KEY (auth_id) REFERENCES auth.users(id)
CONSTRAINT customers customers_auth_id_unique: UNIQUE (auth_id)
CONSTRAINT customers customers_email_key: UNIQUE (email)
CONSTRAINT customers customers_pkey: PRIMARY KEY (id)
CONSTRAINT order_items order_items_order_id_fkey: FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE
CONSTRAINT order_items order_items_pkey: PRIMARY KEY (id)
CONSTRAINT order_items order_items_product_id_fkey: FOREIGN KEY (product_id) REFERENCES products(id)
CONSTRAINT orders orders_customer_id_fkey: FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE SET NULL
CONSTRAINT orders orders_pkey: PRIMARY KEY (id)
CONSTRAINT products products_pkey: PRIMARY KEY (id)
CONSTRAINT users users_email_key: UNIQUE (email)
CONSTRAINT users users_id_fkey: FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE
CONSTRAINT users users_pkey: PRIMARY KEY (id)
RLS customers enabled=t
RLS order_items enabled=t
RLS orders enabled=t
RLS products enabled=t
RLS users enabled=t
POLICY public.customers Users can insert own data PERMISSIVE cmd=INSERT roles={public} using=- check=(auth.uid() = auth_id)
POLICY public.customers Users can update own data PERMISSIVE cmd=UPDATE roles={public} using=(auth.uid() = auth_id) check=-
POLICY public.customers Users can view own data PERMISSIVE cmd=SELECT roles={public} using=(auth.uid() = auth_id) check=-
POLICY public.customers delet_cust PERMISSIVE cmd=DELETE roles={public} using=true check=-
POLICY public.customers insert_cust PERMISSIVE cmd=INSERT roles={public} using=- check=true
POLICY public.customers select_cust PERMISSIVE cmd=SELECT roles={public} using=true check=-
POLICY public.customers update_cust PERMISSIVE cmd=UPDATE roles={public} using=true check=true
POLICY public.order_items Users can insert own order items PERMISSIVE cmd=INSERT roles={authenticated} using=- check=(EXISTS ( SELECT 1
   FROM orders
  WHERE ((orders.id = order_items.order_id) AND (orders.customer_id = auth.uid()))))
POLICY public.order_items Users can view own order items PERMISSIVE cmd=SELECT roles={authenticated} using=(EXISTS ( SELECT 1
   FROM orders
  WHERE ((orders.id = order_items.order_id) AND (orders.customer_id = auth.uid())))) check=-
POLICY public.order_items admin can manage order items PERMISSIVE cmd=ALL roles={authenticated} using=(EXISTS ( SELECT 1
   FROM users
  WHERE ((users.id = auth.uid()) AND (users.role = 'admin'::text)))) check=(EXISTS ( SELECT 1
   FROM users
  WHERE ((users.id = auth.uid()) AND (users.role = 'admin'::text))))
POLICY public.orders Users can insert own orders PERMISSIVE cmd=INSERT roles={authenticated} using=- check=(auth.uid() = customer_id)
POLICY public.orders Users can view own orders PERMISSIVE cmd=SELECT roles={authenticated} using=(auth.uid() = customer_id) check=-
POLICY public.orders admin can manage orders PERMISSIVE cmd=ALL roles={authenticated} using=(EXISTS ( SELECT 1
   FROM users
  WHERE ((users.id = auth.uid()) AND (users.role = 'admin'::text)))) check=(EXISTS ( SELECT 1
   FROM users
  WHERE ((users.id = auth.uid()) AND (users.role = 'admin'::text))))
POLICY public.products admin can manage products PERMISSIVE cmd=ALL roles={authenticated} using=(EXISTS ( SELECT 1
   FROM users
  WHERE ((users.id = auth.uid()) AND (users.role = 'admin'::text)))) check=(EXISTS ( SELECT 1
   FROM users
  WHERE ((users.id = auth.uid()) AND (users.role = 'admin'::text))))
POLICY public.products admin read products PERMISSIVE cmd=SELECT roles={public} using=true check=-
POLICY public.products delet_product PERMISSIVE cmd=DELETE roles={public} using=true check=-
POLICY public.products insert_product PERMISSIVE cmd=INSERT roles={public} using=- check=true
POLICY public.products products readable by everyone PERMISSIVE cmd=SELECT roles={public} using=true check=-
POLICY public.products public can read active products PERMISSIVE cmd=SELECT roles={public} using=(active = true) check=-
POLICY public.products update_product PERMISSIVE cmd=UPDATE roles={public} using=true check=true
POLICY public.users Enable insert for authenticated users only PERMISSIVE cmd=INSERT roles={public} using=- check=(auth.uid() = id)
POLICY public.users Users can read own data PERMISSIVE cmd=SELECT roles={public} using=(auth.uid() = id) check=-
POLICY public.users Users can update own data PERMISSIVE cmd=UPDATE roles={public} using=(auth.uid() = id) check=-
POLICY public.users admins manage users PERMISSIVE cmd=ALL roles={authenticated} using=is_admin() check=is_admin()
POLICY public.users admins read all users PERMISSIVE cmd=SELECT roles={authenticated} using=is_admin() check=-
POLICY public.users users read own profile PERMISSIVE cmd=SELECT roles={authenticated} using=(id = auth.uid()) check=-
POLICY public.users users update own profile PERMISSIVE cmd=UPDATE roles={authenticated} using=(id = auth.uid()) check=(id = auth.uid())
POLICY public.users users_can_read_own PERMISSIVE cmd=SELECT roles={public} using=(auth.uid() = id) check=-
POLICY storage.objects authenticated delete product images PERMISSIVE cmd=DELETE roles={authenticated} using=(bucket_id = 'product-images'::text) check=-
POLICY storage.objects authenticated update product images PERMISSIVE cmd=UPDATE roles={authenticated} using=(bucket_id = 'product-images'::text) check=(bucket_id = 'product-images'::text)
POLICY storage.objects authenticated upload product images PERMISSIVE cmd=INSERT roles={authenticated} using=- check=(bucket_id = 'product-images'::text)
POLICY storage.objects public read product images PERMISSIVE cmd=SELECT roles={public} using=(bucket_id = 'product-images'::text) check=-
GRANT DELETE ON customers TO anon
GRANT DELETE ON customers TO authenticated
GRANT DELETE ON order_items TO anon
GRANT DELETE ON order_items TO authenticated
GRANT DELETE ON orders TO anon
GRANT DELETE ON orders TO authenticated
GRANT DELETE ON products TO anon
GRANT DELETE ON products TO authenticated
GRANT INSERT ON customers TO anon
GRANT INSERT ON customers TO authenticated
GRANT INSERT ON order_items TO anon
GRANT INSERT ON order_items TO authenticated
GRANT INSERT ON orders TO anon
GRANT INSERT ON orders TO authenticated
GRANT INSERT ON products TO anon
GRANT INSERT ON products TO authenticated
GRANT INSERT ON users TO authenticated
GRANT REFERENCES ON customers TO anon
GRANT REFERENCES ON customers TO authenticated
GRANT REFERENCES ON order_items TO anon
GRANT REFERENCES ON order_items TO authenticated
GRANT REFERENCES ON orders TO anon
GRANT REFERENCES ON orders TO authenticated
GRANT REFERENCES ON products TO anon
GRANT REFERENCES ON products TO authenticated
GRANT REFERENCES ON users TO anon
GRANT REFERENCES ON users TO authenticated
GRANT SELECT ON customers TO anon
GRANT SELECT ON customers TO authenticated
GRANT SELECT ON order_items TO anon
GRANT SELECT ON order_items TO authenticated
GRANT SELECT ON orders TO anon
GRANT SELECT ON orders TO authenticated
GRANT SELECT ON products TO anon
GRANT SELECT ON products TO authenticated
GRANT SELECT ON users TO authenticated
GRANT TRIGGER ON customers TO anon
GRANT TRIGGER ON customers TO authenticated
GRANT TRIGGER ON order_items TO anon
GRANT TRIGGER ON order_items TO authenticated
GRANT TRIGGER ON orders TO anon
GRANT TRIGGER ON orders TO authenticated
GRANT TRIGGER ON products TO anon
GRANT TRIGGER ON products TO authenticated
GRANT TRIGGER ON users TO anon
GRANT TRIGGER ON users TO authenticated
GRANT TRUNCATE ON customers TO anon
GRANT TRUNCATE ON customers TO authenticated
GRANT TRUNCATE ON order_items TO anon
GRANT TRUNCATE ON order_items TO authenticated
GRANT TRUNCATE ON orders TO anon
GRANT TRUNCATE ON orders TO authenticated
GRANT TRUNCATE ON products TO anon
GRANT TRUNCATE ON products TO authenticated
GRANT TRUNCATE ON users TO anon
GRANT TRUNCATE ON users TO authenticated
GRANT UPDATE ON customers TO anon
GRANT UPDATE ON customers TO authenticated
GRANT UPDATE ON order_items TO anon
GRANT UPDATE ON order_items TO authenticated
GRANT UPDATE ON orders TO anon
GRANT UPDATE ON orders TO authenticated
GRANT UPDATE ON products TO anon
GRANT UPDATE ON products TO authenticated
GRANT UPDATE ON users TO authenticated
CREATE TRIGGER on_auth_user_created AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION handle_new_user()
CREATE OR REPLACE FUNCTION public.handle_new_user()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into public.users (
    id,
    email,
    nama,
    alamat,
    no_telp,
    role
  )
  values (
    new.id,
    coalesce(new.email, ''),
    coalesce(new.raw_user_meta_data->>'nama', ''),
    new.raw_user_meta_data->>'alamat',
    new.raw_user_meta_data->>'no_telp',
    'customer'
  )
  on conflict (id) do update set
    email = excluded.email,
    nama = nullif(excluded.nama, ''),
    alamat = excluded.alamat,
    no_telp = excluded.no_telp;

  return new;
end;
$function$

CREATE OR REPLACE FUNCTION public.is_admin()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists (
    select 1
    from public.users
    where id = auth.uid()
      and role = 'admin'
  );
$function$
