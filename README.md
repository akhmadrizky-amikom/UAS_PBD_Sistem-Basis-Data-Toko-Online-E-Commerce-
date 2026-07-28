## Kelompok

| Name                   | Student ID | Class |
| ---------------------- | ---------- | ----- |
| Akhmad Rizky Fadhillah | 24.11.6038 | IF-02 |
| Ditto Dwi Saputra      | 24.11.6026 | IF-02 |
| I Kadek Putra Nata     | 24.11.5989 | IF-02 |
| Muhammad Hanif Wibowo  | 24.11.6023 | IF-02 |


# Deskripsi Basis Data

Basis data **Toko Online** dibuat untuk mendukung proses pengelolaan transaksi penjualan secara lebih terstruktur dan efisien. Seluruh data yang berkaitan dengan pelanggan, produk, pesanan, hingga ulasan pelanggan disimpan dalam satu sistem sehingga proses pengolahan data menjadi lebih mudah, cepat, dan terorganisir.

Pada perancangan basis data ini terdapat beberapa tabel utama yang saling berhubungan. Tabel **pelanggan** digunakan untuk menyimpan informasi mengenai pelanggan yang melakukan transaksi, sedangkan tabel **produk** berisi data produk yang dijual, seperti nama produk, harga, kategori, dan stok barang. Selanjutnya, tabel **pesanan** digunakan untuk mencatat setiap transaksi yang dilakukan pelanggan, mulai dari tanggal pemesanan, status pesanan, hingga total harga yang harus dibayarkan. Selain itu, terdapat tabel **ulasan** yang berfungsi menyimpan penilaian dan komentar pelanggan terhadap produk yang telah dibeli.

Hubungan antar tabel dibangun menggunakan **foreign key** sehingga setiap data yang tersimpan tetap konsisten dan memiliki keterkaitan yang jelas. Sebagai contoh, satu pelanggan dapat memiliki beberapa pesanan maupun memberikan beberapa ulasan terhadap produk, sedangkan satu produk dapat menerima banyak ulasan dari pelanggan yang berbeda. Dengan adanya relasi tersebut, integritas data tetap terjaga dan risiko terjadinya data yang tidak sesuai dapat diminimalkan.

Untuk meningkatkan performa basis data, diterapkan beberapa **index**, khususnya pada kolom yang sering digunakan dalam proses pencarian maupun penyaringan data. Contohnya adalah *composite index* pada tabel **ulasan** yang menggunakan kombinasi **id_produk** dan **tanggal_ulasan**, serta *composite index* pada tabel **pesanan** yang menggunakan kombinasi **id_pelanggan** dan **tanggal_pesan**. Penerapan index ini membantu mempercepat proses eksekusi query, terutama ketika jumlah data yang tersimpan semakin banyak.

Secara keseluruhan, basis data yang dirancang telah menerapkan konsep relasi antar tabel dan prinsip normalisasi sehingga mampu mengurangi redundansi data serta menjaga konsistensi informasi. Dengan struktur tersebut, basis data diharapkan dapat mendukung operasional aplikasi toko online secara efektif dan menjadi fondasi yang baik untuk pengembangan sistem pada tahap berikutnya.
