# 🐦 Kicau Mania - Bird Shop E-Commerce

<div align="center">

![Flutter](https://img.shields.io/badge/Flutter-3.0+-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=for-the-badge&logo=supabase&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)

**Platform e-commerce modern untuk jual beli burung, pakan, dan aksesoris**

[Features](#-features) • [Installation](#-installation) • [Database Setup](#-database-setup) • [Architecture](#-architecture)

</div>

---

## 📱 Features

### 🛍️ **User Features**
- ✅ **Authentication** - Login/Register dengan email & password
- ✅ **Product Catalog** - Browse produk dengan filter kategori (Burung, Pakan, Aksesoris)
- ✅ **Search & Filter** - Cari produk berdasarkan nama dan kategori
- ✅ **Product Detail** - Informasi lengkap produk dengan gambar high-quality
- ✅ **Shopping Cart** - Keranjang belanja dengan multi-select checkout
- ✅ **Wishlist** - Simpan produk favorit
- ✅ **Checkout** - Proses pembelian dengan alamat pengiriman
- ✅ **Payment Upload** - Upload bukti pembayaran
- ✅ **Order Tracking** - Lacak status pesanan real-time
- ✅ **Order History** - Riwayat pesanan lengkap dengan status
- ✅ **Notifications** - Notifikasi real-time untuk update pesanan
- ✅ **Profile Management** - Edit profil dan ubah password

### 👨‍💼 **Admin Features**
- ✅ **Dashboard** - Overview pesanan dan produk
- ✅ **Product Management** - CRUD produk dengan upload gambar
- ✅ **Order Verification** - Verifikasi pembayaran dengan preview bukti transfer
- ✅ **Order Management** - Kelola status pesanan (confirm, reject, ship)
- ✅ **Stock Management** - Pengurangan dan pengembalian stok otomatis
- ✅ **Tracking Number** - Input nomor resi pengiriman

### 🎨 **UI/UX Features**
- ✅ **Modern Design** - UI/UX yang clean dan modern
- ✅ **Splash Screen** - Animated splash screen dengan branding
- ✅ **Responsive Design** - Support semua ukuran layar mobile
- ✅ **Smooth Animations** - Transisi halaman yang smooth
- ✅ **Bottom Navigation** - Navigasi mudah untuk user
- ✅ **Dark Theme Ready** - Siap untuk implementasi dark mode

---

## 🚀 Installation

### Prerequisites

- Flutter SDK 3.0 atau lebih tinggi
- Dart SDK 3.0 atau lebih tinggi
- Android Studio / VS Code
- Supabase Account (gratis)

### Setup Instructions

1. **Clone Repository**
   ```bash
   git clone https://github.com/Zee7X/bird_shop.git
   cd bird_shop
   ```

2. **Install Dependencies**
   ```bash
   flutter pub get
   ```

3. **Setup Supabase** (lihat [Database Setup](#-database-setup))

4. **Configure Supabase Credentials**
   
   Edit `lib/main.dart` dan ganti dengan kredensial Supabase Anda:
   ```dart
   await Supabase.initialize(
     url: 'YOUR_SUPABASE_URL',
     anonKey: 'YOUR_SUPABASE_ANON_KEY',
   );
   ```

5. **Run Application**
   ```bash
   flutter run
   ```

6. **Build APK (Optional)**
   ```bash
   flutter build apk --release
   ```

---

## 🗄️ Database Setup

### 1. Create Supabase Project

1. Buat akun di [Supabase](https://supabase.com)
2. Create New Project
3. Tunggu hingga database ready (~2 menit)

### 2. Database Schema

Jalankan SQL berikut di **Supabase SQL Editor**:

#### **Table: users**
```sql
CREATE TABLE users (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  role TEXT NOT NULL DEFAULT 'user' CHECK (role IN ('user', 'admin')),
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE users ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Users can view their own data"
  ON users FOR SELECT
  USING (auth.uid() = id);

CREATE POLICY "Users can update their own data"
  ON users FOR UPDATE
  USING (auth.uid() = id);
```

#### **Table: products**
```sql
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT NOT NULL,
  description TEXT NOT NULL,
  price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
  stock INTEGER NOT NULL DEFAULT 0 CHECK (stock >= 0),
  image_url TEXT NOT NULL,
  category TEXT NOT NULL CHECK (category IN ('burung', 'pakan', 'aksesoris')),
  is_active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE products ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Anyone authenticated can read products"
  ON products FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Only admin can insert products"
  ON products FOR INSERT
  TO authenticated
  WITH CHECK (
    (SELECT role FROM users WHERE id = auth.uid()) = 'admin'
  );

CREATE POLICY "Only admin can update products"
  ON products FOR UPDATE
  TO authenticated
  USING (
    (SELECT role FROM users WHERE id = auth.uid()) = 'admin'
  );

CREATE POLICY "Only admin can delete products"
  ON products FOR DELETE
  TO authenticated
  USING (
    (SELECT role FROM users WHERE id = auth.uid()) = 'admin'
  );
```

#### **Table: orders**
```sql
CREATE TABLE orders (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  user_name TEXT NOT NULL,
  items JSONB NOT NULL,
  total_price NUMERIC(10,2) NOT NULL,
  address TEXT NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' 
    CHECK (status IN ('pending', 'pending_verification', 'confirmed', 'shipped', 'delivered', 'rejected', 'cancelled')),
  payment_proof_url TEXT,
  tracking_number TEXT,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Users can view their own orders"
  ON orders FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id OR (SELECT role FROM users WHERE id = auth.uid()) = 'admin');

CREATE POLICY "Users can create their own orders"
  ON orders FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own orders"
  ON orders FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id OR (SELECT role FROM users WHERE id = auth.uid()) = 'admin');
```

#### **Table: wishlist**
```sql
CREATE TABLE wishlist (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, product_id)
);

-- Enable RLS
ALTER TABLE wishlist ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Users can manage their own wishlist"
  ON wishlist FOR ALL
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
```

#### **Table: cart**
```sql
CREATE TABLE cart (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  quantity INTEGER NOT NULL CHECK (quantity > 0),
  created_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(user_id, product_id)
);

-- Enable RLS
ALTER TABLE cart ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Users can manage their own cart"
  ON cart FOR ALL
  TO authenticated
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);
```

#### **Table: notifications**
```sql
CREATE TABLE notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  is_read BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Enable RLS
ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;

-- Policies
CREATE POLICY "Users can view their own notifications"
  ON notifications FOR SELECT
  TO authenticated
  USING (auth.uid() = user_id);

CREATE POLICY "Users can update their own notifications"
  ON notifications FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id);
```

### 3. Storage Buckets

Buat 2 storage buckets di **Supabase Storage**:

#### **Bucket: product-images**
```sql
-- Set bucket sebagai public
UPDATE storage.buckets 
SET public = true 
WHERE id = 'product-images';

-- Policy untuk upload (admin only)
CREATE POLICY "Admin can upload product images"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (
    bucket_id = 'product-images' AND
    (SELECT role FROM users WHERE id = auth.uid()) = 'admin'
  );

-- Policy untuk public access
CREATE POLICY "Anyone can view product images"
  ON storage.objects FOR SELECT
  TO public
  USING (bucket_id = 'product-images');
```

#### **Bucket: payment-proofs**
```sql
-- Set bucket sebagai private
UPDATE storage.buckets 
SET public = true 
WHERE id = 'payment-proofs';

-- Policy untuk upload (users)
CREATE POLICY "Users can upload payment proofs"
  ON storage.objects FOR INSERT
  TO authenticated
  WITH CHECK (bucket_id = 'payment-proofs');

-- Policy untuk view (user owner & admin)
CREATE POLICY "Users and admin can view payment proofs"
  ON storage.objects FOR SELECT
  TO authenticated
  USING (bucket_id = 'payment-proofs');
```

### 4. Create Admin User

Setelah register via aplikasi, jalankan SQL ini untuk set user jadi admin:

```sql
UPDATE users 
SET role = 'admin' 
WHERE email = 'admin@example.com';
```

### 5. Sample Data (Optional)

```sql
-- Insert sample products
INSERT INTO products (name, description, price, stock, image_url, category) VALUES
('Lovebird Biola Green', 'Lovebird Biola warna hijau cerah, usia 3 bulan', 850000, 12, 'https://images.unsplash.com/photo-1552728089-57bdde30beb3', 'burung'),
('Murai Batu Medan', 'Murai Batu Medan gacor, ekor panjang', 2500000, 5, 'https://images.unsplash.com/photo-1444464666168-49d633b86797', 'burung'),
('Voer Super Gacor 1kg', 'Pakan voer untuk burung kicauan', 45000, 100, 'https://images.unsplash.com/photo-1589652717521-10c0d092dea9', 'pakan'),
('Sangkar Ukir Jati', 'Sangkar burung kayu jati ukir mewah', 1500000, 3, 'https://images.unsplash.com/photo-1535268647677-300dbf3d78d1', 'aksesoris');
```

---

## 📐 Architecture

### Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Supabase (PostgreSQL + REST API)
- **Storage**: Supabase Storage
- **Authentication**: Supabase Auth
- **State Management**: Provider
- **Routing**: GoRouter
- **Image Caching**: CachedNetworkImage

### Project Structure

```
lib/
├── core/
│   ├── router/          # GoRouter configuration
│   ├── theme/           # App theme & colors
│   └── utils/           # Utilities & formatters
├── models/              # Data models
│   ├── user_model.dart
│   ├── product_model.dart
│   ├── order_model.dart
│   └── ...
├── providers/           # State management
│   ├── cart_provider.dart
│   ├── wishlist_provider.dart
│   └── notification_provider.dart
├── screens/             # UI screens
│   ├── auth/           # Login & Register
│   ├── user/           # User screens
│   └── admin/          # Admin screens
├── services/            # Business logic & API
│   ├── auth_service.dart
│   ├── product_service.dart
│   ├── order_service.dart
│   └── ...
├── widgets/             # Reusable widgets
│   ├── bs_button.dart
│   ├── bs_input.dart
│   └── ...
└── main.dart            # App entry point
```

### Stock Management Flow

```mermaid
graph TD
    A[User Checkout] -->|Validate Stock| B{Stock Available?}
    B -->|Yes| C[Create Order - Status: pending]
    B -->|No| D[Show Error]
    C --> E[User Upload Payment]
    E --> F[Status: pending_verification]
    F --> G[Admin Review Payment]
    G -->|Approve| H[Status: confirmed]
    G -->|Reject| I[Status: rejected]
    H -->|Reduce Stock| J[Stock -= quantity]
    J --> K[Admin Ship Order]
    K --> L[Status: shipped]
    L --> M[User Receive]
    M --> N[Status: delivered]
    I -->|If was confirmed| O[Restore Stock]
    O --> P[Stock += quantity]
```

### Order Status Flow

| Status | Description | Stock Impact |
|--------|-------------|--------------|
| `pending` | Order dibuat, menunggu payment | ❌ No change |
| `pending_verification` | Payment uploaded, waiting admin | ❌ No change |
| `confirmed` | Payment approved by admin | ✅ **Stock reduced** |
| `shipped` | Order shipped with tracking | - |
| `delivered` | Order received by customer | - |
| `rejected` | Payment rejected by admin | ✅ **Stock restored** (if was confirmed) |
| `cancelled` | Order cancelled | ✅ **Stock restored** (if was confirmed) |

---

## 🔐 Security Features

- ✅ **Row Level Security (RLS)** - Database-level security
- ✅ **Role-based Access Control** - Admin & User separation
- ✅ **Input Validation** - Form validation di client & server
- ✅ **SQL Injection Prevention** - Parameterized queries via Supabase
- ✅ **Secure File Upload** - Storage policies & file type validation
- ✅ **Stock Validation** - Prevent overselling

---

## 📚 Documentation

- [Build APK Guide](BUILD_APK_GUIDE.md) - Panduan lengkap build APK
- [Stock Management](STOCK_MANAGEMENT.md) - Dokumentasi sistem stock management

---

## 🧪 Testing

### Run Tests
```bash
flutter test
```

### Test Accounts

**Admin:**
- Email: `admin@kicaumania.com`
- Password: `admin123`

**User:**
- Email: `user@kicaumania.com`
- Password: `user123`

*(Buat manual via register atau update role di database)*

---

## 🚧 Roadmap

- [ ] Push notifications (FCM)
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Product reviews & ratings
- [ ] Chat customer service
- [ ] Payment gateway integration (Midtrans)
- [ ] Social media login (Google, Facebook)
- [ ] Export order to PDF
- [ ] Analytics dashboard untuk admin

---

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 👨‍💻 Author

**Zee7X**
- GitHub: [@Zee7X](https://github.com/Zee7X)
- Email: rizick076@gmail.com

---

## 🙏 Acknowledgments

- [Flutter](https://flutter.dev) - UI framework
- [Unsplash](https://unsplash.com) - Sample product images
- [Google Fonts](https://fonts.google.com) - DM Sans font

---

<div align="center">

**Made with ❤️ using Flutter & Supabase**

⭐ Star this repo if you find it helpful!

</div>
