# Use Case Aplikasi ClassSix

Dokumen ini menjelaskan fungsionalitas dan alur interaksi pengguna (use case) dalam aplikasi ClassSix untuk peran **Guru** dan **Siswa**.

---

## 1. Aktor

*   **Siswa**: Pengguna yang terdaftar dengan peran sebagai siswa.
*   **Guru**: Pengguna yang terdaftar dengan peran sebagai guru/pengajar.

---

## 2. Use Case Autentikasi & Profil

### 2.1. Registrasi
*   **Aktor**: Pengguna Baru (belum memiliki akun).
*   **Deskripsi**: Pengguna baru mengisi formulir pendaftaran dengan nama, email, password, serta memilih peran (Guru/Siswa) dan gender. Setelah berhasil, akun akan dibuat dan pengguna dapat melakukan login.

### 2.2. Login
*   **Aktor**: Siswa, Guru.
*   **Deskripsi**: Pengguna (Siswa/Guru) memasukkan email dan password untuk masuk ke dalam sistem. Setelah berhasil, pengguna akan diarahkan ke halaman utama sesuai dengan perannya.

### 2.3. Logout
*   **Aktor**: Siswa, Guru.
*   **Deskripsi**: Pengguna dapat keluar dari akunnya. Sistem akan menampilkan dialog konfirmasi sebelum proses logout dijalankan. Setelah berhasil, pengguna akan diarahkan kembali ke halaman Login.

### 2.4. Melihat Profil
*   **Aktor**: Siswa, Guru.
*   **Deskripsi**: Pengguna dapat melihat halaman profil yang berisi informasi akun seperti nama, avatar (berdasarkan gender), email, dan peran (Guru atau Siswa).

### 2.5. Mengedit Profil
*   **Aktor**: Siswa, Guru.
*   **Deskripsi**: Pengguna dapat mengubah informasi profil mereka, yaitu nama dan gender. Perubahan akan disimpan ke database dan tampilan profil akan diperbarui secara otomatis. Email dan peran tidak dapat diubah.

---

## 3. Use Case Spesifik Siswa

### 3.1. Mengerjakan Kuis
*   **Aktor**: Siswa.
*   **Deskripsi**: Siswa dapat memilih kuis dari daftar, lalu menjawab serangkaian pertanyaan satu per satu hingga selesai.

### 3.2. Melihat Hasil Kuis
*   **Aktor**: Siswa.
*   **Deskripsi**: Segera setelah menyelesaikan kuis, siswa akan melihat layar hasil yang menampilkan skor, jumlah jawaban benar, jumlah jawaban salah, dan total soal.

### 3.3. Melihat Statistik Belajar
*   **Aktor**: Siswa.
*   **Deskripsi**: Di halaman profil, siswa dapat melihat rekapitulasi statistik dari semua kuis yang pernah dikerjakan, meliputi:
    *   Jumlah kuis yang telah diselesaikan.
    *   Total jawaban benar.
    *   Rata-rata skor dari semua kuis.
    *   Total soal yang telah dikerjakan.

---

## 4. Use Case Spesifik Guru (Manajemen Konten)

### 4.1. Mengelola Mata Pelajaran (CRUD)
*   **Aktor**: Guru.
*   **Deskripsi**: Guru dapat membuat, melihat, memperbarui, dan menghapus mata pelajaran.
    *   **Create**: Guru menambahkan mata pelajaran baru dengan memberikan nama.
    *   **Read**: Guru melihat daftar semua mata pelajaran yang telah dibuat.
    *   **Update**: Guru dapat mengubah nama dari mata pelajaran yang sudah ada.
    *   **Delete**: Guru dapat menghapus mata pelajaran. Tindakan ini akan membuat semua kuis di dalamnya tidak dapat diakses lagi.

### 4.2. Mengelola Kuis (CRUD)
*   **Aktor**: Guru.
*   **Deskripsi**: Di dalam sebuah mata pelajaran, guru dapat membuat dan melihat daftar kuis.
    *   **Create**: Guru menambahkan kuis baru dengan memberikan judul dan deskripsi.
    *   **Read**: Guru melihat daftar kuis yang ada di dalam suatu mata pelajaran.

### 4.3. Mengelola Pertanyaan (CRUD)
*   **Aktor**: Guru.
*   **Deskripsi**: Di dalam sebuah kuis, guru dapat menambahkan dan memperbarui pertanyaan.
    *   **Create**: Guru menambahkan pertanyaan baru beserta beberapa pilihan jawaban dan menentukan satu jawaban yang benar.
    *   **Update**: Guru dapat mengubah isi pertanyaan, pilihan jawaban, atau kunci jawaban yang benar dari soal yang sudah ada.

---

## 5. Use Case Spesifik Guru (Pemantauan Siswa)

### 5.1. Melihat Daftar Siswa
*   **Aktor**: Guru.
*   **Deskripsi**: Guru dapat melihat daftar semua siswa yang terdaftar di dalam sistem, lengkap dengan nama dan email mereka.

### 5.2. Melihat Detail dan Riwayat Kuis Siswa
*   **Aktor**: Guru.
*   **Deskripsi**: Dengan memilih salah satu siswa dari daftar, guru dapat melihat halaman detail siswa tersebut. Halaman ini menampilkan informasi profil siswa dan daftar riwayat pengerjaan kuis oleh siswa, termasuk judul kuis, tanggal pengerjaan, dan skor yang didapat.
