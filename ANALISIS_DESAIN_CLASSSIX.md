# Analisis dan Desain Berorientasi Objek: Aplikasi Kuis "ClassSix"

Bab ini menyajikan studi kasus analisis dan desain berorientasi objek menggunakan diagram UML untuk aplikasi kuis "ClassSix". Proses ini mencakup beberapa tahapan utama untuk memodelkan fungsionalitas sistem:

1.  **Use Case Diagram**: Menggambarkan interaksi antara pengguna dan sistem.
2.  **Activity Diagram**: Menjelaskan alur kerja dari setiap proses bisnis.
3.  **Sequence Diagram**: Merinci urutan interaksi antar objek dalam sistem.

---

## A. Use Case Diagram

Use Case diagram digunakan untuk memvisualisasikan fungsionalitas sistem dari sudut pandang pengguna.

Berdasarkan struktur proyek `classsix`, terdapat dua aktor utama:
*   **Guru**: Bertindak sebagai administrator yang mengelola konten pembelajaran.
*   **Siswa**: Pengguna yang mengikuti kuis dan melihat hasil.

### Skenario Use Case

**1. Skenario Guru**

Seorang `Guru` memiliki wewenang untuk mengelola materi kuis. Alurnya dimulai dari `Login` ke sistem. Setelah berhasil masuk, `Guru` dapat `Mengelola Mata Pelajaran`, yang mencakup aktivitas `Membuat Kuis` baru untuk setiap mata pelajaran, dan `Menambah Pertanyaan` ke dalam kuis tersebut. `Guru` juga dapat memantau kemajuan `Siswa` dengan `Melihat Hasil Siswa`.

**2. Skenario Siswa**

Seorang `Siswa` memulai dengan melakukan `Registrasi` untuk membuat akun baru, kemudian `Login`. Setelah masuk, `Siswa` dapat `Melihat Mata Pelajaran` yang tersedia, memilih salah satu, dan `Mengerjakan Kuis`. Setelah kuis selesai, sistem akan menampilkan `Melihat Hasil Kuis` secara langsung.

### Representasi Use Case

Berikut adalah deskripsi naratif dari Use Case utama pada sistem:

| No. | Use Case | Aktor | Skenario |
| :-- | :--- | :--- | :--- |
| 1 | **Mengelola Konten** | Guru | Proses di mana Guru masuk ke sistem untuk membuat, mengubah, atau menghapus mata pelajaran, kuis, dan bank soal. |
| 2 | **Mengerjakan Kuis** | Siswa | Proses di mana Siswa memilih mata pelajaran, mengerjakan serangkaian pertanyaan, dan mengirimkan jawaban untuk dinilai. |
| 3 | **Registrasi & Login** | Guru, Siswa | Proses otentikasi bagi kedua aktor untuk masuk ke dalam sistem sesuai dengan peran mereka. |

---

## B. Activity Diagram

Activity diagram memberikan gambaran visual mengenai alur kerja (workflow) dari sebuah aktivitas dalam sistem.

### 1. Aktivitas Guru: Membuat Kuis Baru

Diagram ini menjelaskan langkah-langkah yang dilakukan `Guru` untuk menambahkan kuis baru:

1.  **Mulai**: `Guru` membuka aplikasi.
2.  **Login**: Sistem menampilkan halaman login.
3.  **Validasi**: Sistem memverifikasi kredensial. Jika gagal, kembali ke halaman login.
4.  **Masuk ke Beranda Guru**: Jika berhasil, `Guru` diarahkan ke halaman utama.
5.  **Pilih Mata Pelajaran**: `Guru` memilih atau membuat mata pelajaran baru.
6.  **Buat Kuis**: `Guru` menekan tombol untuk membuat kuis baru, mengisi judul dan deskripsi.
7.  **Tambah Pertanyaan**: `Guru` menambahkan pertanyaan beserta opsi jawaban dan kunci jawaban.
8.  **Simpan Kuis**: `Guru` menyimpan kuis yang telah dibuat.
9.  **Selesai**: Alur kerja selesai.

### 2. Aktivitas Siswa: Mengerjakan Kuis

Diagram ini menggambarkan alur kerja `Siswa` saat mengerjakan kuis:

1.  **Mulai**: `Siswa` membuka aplikasi.
2.  **Login**: Sistem menampilkan halaman login/registrasi.
3.  **Validasi**: Sistem memverifikasi kredensial.
4.  **Masuk ke Beranda Siswa**: Jika berhasil, `Siswa` diarahkan ke beranda.
5.  **Pilih Mata Pelajaran**: `Siswa` memilih mata pelajaran yang ingin dikerjakan.
6.  **Mulai Kuis**: `Siswa` memulai sesi kuis.
7.  **Jawab Pertanyaan**: `Siswa` menjawab setiap pertanyaan yang ditampilkan.
8.  **Kirim Jawaban**: Setelah semua pertanyaan dijawab, `Siswa` mengirimkan kuis.
9.  **Lihat Hasil**: Sistem menghitung skor dan menampilkan layar hasil.
10. **Selesai**: Alur kerja selesai.

---

## C. Sequence Diagram

Sequence diagram berfokus pada urutan pesan (interaksi) yang terjadi antar objek dari waktu ke waktu.

### 1. Sequence Diagram: Login Pengguna

Diagram ini menunjukkan interaksi saat pengguna (Guru/Siswa) melakukan login.

*   **Objek**: `LoginScreen`, `AuthService`, `FirebaseAuth`.
*   **Alur**:
    1.  Pengguna memasukkan email dan password di `LoginScreen`.
    2.  `LoginScreen` memanggil fungsi `signIn()` pada `AuthService` sambil mengirimkan kredensial.
    3.  `AuthService` meneruskan permintaan ke `FirebaseAuth` untuk verifikasi.
    4.  `FirebaseAuth` mengembalikan hasil otentikasi (berhasil/gagal).
    5.  `AuthService` memberikan respons kembali ke `LoginScreen`, yang kemudian mengarahkan pengguna ke halaman beranda yang sesuai.

### 2. Sequence Diagram: Siswa Mengerjakan Kuis

Diagram ini merinci proses saat siswa mengerjakan kuis.

*   **Objek**: `QuizScreen`, `FirestoreService`, `Database`.
*   **Alur**:
    1.  `Siswa` menekan tombol "Mulai Kuis" pada `QuizScreen`.
    2.  `QuizScreen` memanggil fungsi `getQuestions()` dari `FirestoreService`, dengan menyertakan ID kuis.
    3.  `FirestoreService` membuat kueri ke `Database` (Firestore) untuk mengambil data pertanyaan.
    4.  `Database` mengembalikan daftar pertanyaan.
    5.  `FirestoreService` mem-parsing data tersebut menjadi `QuestionModel` dan mengirimkannya ke `QuizScreen`.
    6.  `QuizScreen` menampilkan pertanyaan satu per satu.
    7.  Setelah selesai, `Siswa` menekan "Kirim", dan `QuizScreen` mengirimkan jawaban ke `FirestoreService` untuk disimpan.
    8.  `FirestoreService` menyimpan hasil ke `Database` dan mengembalikan ID hasil.
    9.  `QuizScreen` mengarahkan ke `ResultScreen`.
