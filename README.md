# 📱 Öğrenci Bütçe Yöneticisi

Öğrencilerin gelir ve giderlerini kolayca takip etmelerine, aylık bütçe limitleri belirlemelerine ve harcamalarını kategorilere göre analiz etmelerine yardımcı olan Flutter tabanlı mobil uygulamadır.

---

## ✨ Özellikler

### 🔐 Kullanıcı Yönetimi
- Kayıt olma ve giriş yapma
- SHA-256 ile şifre koruması
- Otomatik oturum hatırlama

### 💰 Gelir/Gider Takibi
- Gelir ve gider ekleme, düzenleme, silme
- Kategoriye göre sınıflandırma
- Tarih seçici ile geçmişe dönük kayıt
- Aya göre filtreleme ve listeleme

### 📊 Bütçe Yönetimi
- Aylık bütçe limiti belirleme
- Gerçek zamanlı harcama takibi ve ilerleme çubuğu
- **%80** ve **%100** eşiklerinde otomatik uyarı sistemi

### 📈 Aylık Raporlama
- Toplam gelir, gider ve net bakiye özeti
- Kategori bazlı gider dağılımı (yüzdelik grafikler)
- Kategori bazlı gelir dağılımı
- İşlem sayısı istatistikleri

---

## 🛠️ Teknolojiler

| Teknoloji | Kullanım |
|-----------|----------|
| **Flutter** | Mobil uygulama framework'ü |
| **Dart** | Programlama dili |
| **SQLite (sqflite)** | Yerel veritabanı |
| **SharedPreferences** | Oturum yönetimi |
| **Material 3** | Modern UI tasarım sistemi |
| **Google Fonts (Inter)** | Tipografi |

---

## 📂 Proje Yapısı

```
ogrenci_butce/
├── lib/
│   ├── main.dart                  # Uygulama giriş noktası + navigasyon
│   ├── config/
│   │   └── theme.dart             # Renk paleti, kategori ayarları, Material 3 tema
│   ├── db/
│   │   └── database_helper.dart   # SQLite veritabanı yönetimi
│   ├── models/
│   │   ├── user.dart              # Kullanıcı modeli
│   │   ├── transaction.dart       # İşlem modeli (gelir/gider)
│   │   └── budget.dart            # Bütçe modeli
│   ├── services/
│   │   ├── auth_service.dart      # Kimlik doğrulama servisi
│   │   ├── transaction_service.dart # İşlem CRUD servisi
│   │   ├── budget_service.dart    # Bütçe yönetim servisi
│   │   └── report_service.dart    # Aylık rapor servisi
│   └── screens/
│       ├── splash_screen.dart     # Açılış ekranı
│       ├── login_screen.dart      # Giriş ekranı
│       ├── register_screen.dart   # Kayıt ekranı
│       ├── dashboard_screen.dart  # Ana sayfa (özet)
│       ├── transaction_list_screen.dart # İşlem listesi
│       ├── add_transaction_screen.dart  # İşlem ekleme/düzenleme
│       ├── budget_screen.dart     # Bütçe ayarları
│       ├── report_screen.dart     # Aylık rapor
│       └── profile_screen.dart    # Profil ve çıkış
└── pubspec.yaml
```

---

## 🗄️ Veritabanı Şeması

```sql
-- Kullanıcılar
CREATE TABLE users (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    name          TEXT NOT NULL,
    email         TEXT NOT NULL UNIQUE,
    password_hash TEXT NOT NULL,
    created_at    TEXT DEFAULT (datetime('now','localtime'))
);

-- İşlemler (Gelir/Gider)
CREATE TABLE transactions (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id     INTEGER NOT NULL,
    type        TEXT NOT NULL CHECK(type IN ('income', 'expense')),
    category    TEXT NOT NULL,
    amount      REAL NOT NULL,
    description TEXT DEFAULT '',
    date        TEXT NOT NULL,
    created_at  TEXT DEFAULT (datetime('now','localtime')),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- Aylık Bütçeler
CREATE TABLE budgets (
    id          INTEGER PRIMARY KEY AUTOINCREMENT,
    user_id     INTEGER NOT NULL,
    month       INTEGER NOT NULL,
    year        INTEGER NOT NULL,
    total_limit REAL NOT NULL,
    created_at  TEXT DEFAULT (datetime('now','localtime')),
    UNIQUE(user_id, month, year),
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
```

---

## 📋 Kategoriler

| Gider Kategorileri | Gelir Kategorileri |
|---|---|
| 🍽️ Yemek | 🎓 Burs |
| 🚌 Ulaşım | 💼 Maaş |
| 📚 Eğitim | 👨‍👩‍👧 Aile Desteği |
| 🎬 Eğlence | 📦 Diğer |
| 🏥 Sağlık | |
| 👔 Giyim | |
| 🏠 Kira | |
| 🧾 Faturalar | |
| 📦 Diğer | |

---

## 🚀 Kurulum ve Çalıştırma

### Gereksinimler
- Flutter SDK (3.10+)
- Android Studio veya VS Code
- Android cihaz veya emülatör

### Adımlar

```bash
# 1. Projeyi klonlayın
git clone <repo-url>
cd ogrenci_butce

# 2. Bağımlılıkları yükleyin
flutter pub get

# 3. Uygulamayı çalıştırın
flutter run

# 4. APK oluşturmak için
flutter build apk --release
```

APK dosyası: `build/app/outputs/flutter-apk/app-release.apk`

---

## 📱 Uygulama Ekranları

| Ekran | Açıklama |
|-------|----------|
| **Splash** | Animasyonlu açılış, otomatik oturum kontrolü |
| **Giriş / Kayıt** | Gradient arka plan, form doğrulama |
| **Ana Sayfa** | Net bakiye kartı, bütçe ilerleme barı, son işlemler |
| **İşlemler** | Ay navigasyonu, gelir/gider filtreleri, kaydırarak silme |
| **İşlem Ekle** | Tür seçimi, kategori chip'leri, tarih seçici |
| **Bütçe** | Limit ayarlama, harcama durumu, uyarı sistemi |
| **Rapor** | Gelir/gider özeti, kategori dağılım barları |
| **Profil** | Kullanıcı bilgileri, uygulama hakkında, çıkış |

---

## 👨‍💻 Geliştirici

Mobil Programlama Dersi — Hafta 2 Projesi
