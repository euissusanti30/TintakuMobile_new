-- Migration: Ubah tabel customers menjadi users dengan role
-- Eksekusi di Supabase SQL Editor

-- 1. Rename tabel customers menjadi users
ALTER TABLE IF EXISTS customers RENAME TO users;

-- 2. Tambah kolom role jika belum ada
DO $$ 
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM information_schema.columns 
    WHERE table_name = 'users' AND column_name = 'role'
  ) THEN
    ALTER TABLE users ADD COLUMN role TEXT DEFAULT 'customer';
  END IF;
END $$;

-- 3. Update constraint dan index
ALTER TABLE users ADD CONSTRAINT users_role_check CHECK (role IN ('admin', 'customer'));

-- 4. Buat index untuk role
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_users_auth_id ON users(auth_id);

-- 5. Update RLS policies untuk tabel users
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Policy: User bisa baca data sendiri
DROP POLICY IF EXISTS "Users can read own data" ON users;
CREATE POLICY "Users can read own data" ON users
  FOR SELECT
  USING (auth.uid() = auth_id);

-- Policy: User bisa update data sendiri
DROP POLICY IF EXISTS "Users can update own data" ON users;
CREATE POLICY "Users can update own data" ON users
  FOR UPDATE
  USING (auth.uid() = auth_id);

-- Policy: Admin bisa baca semua data
DROP POLICY IF EXISTS "Admin can read all users" ON users;
CREATE POLICY "Admin can read all users" ON users
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM users 
      WHERE auth_id = auth.uid() AND role = 'admin'
    )
  );

-- 6. Insert akun admin default (ganti email/password sesuai kebutuhan)
-- Password akan di-handle via Supabase Auth, ini hanya insert row users
-- Pastikan sudah buat user di Auth terlebih dahulu via Dashboard atau kode
-- Contoh: INSERT setelah register admin via Auth
-- INSERT INTO users (auth_id, email, nama, role) 
-- VALUES ('AUTH_UID_HERE', 'admin@tintaku.com', 'Administrator', 'admin')
-- ON CONFLICT (email) DO NOTHING;

COMMENT ON TABLE users IS 'Tabel pengguna dengan role admin dan customer';
COMMENT ON COLUMN users.role IS 'Role: admin atau customer';
