// ================= GAME PUZZLE: SUM10 & SLIDING =================

// Layar: 0 = menu, 1 = bermain, 2 = high score
int layar = 0;
int game = 0;     // 0 = Sum10, 1 = Sliding Puzzle
int level = 0;    // 0 = Easy, 1 = Normal, 2 = Hard
int n = 3;        // jumlah kotak per sisi

String[] namaGame  = { "Sum10", "Sliding Puzzle" };
String[] namaLevel = { "Easy 3x3", "Normal 4x4", "Hard 5x5" };
int[] targetSum10  = { 3, 5, 8 };

int[][] papan;
int langkah, terkumpul, skor;
int[][] papanAwal;                  // untuk tombol Ulang pada Sum10
IntList jalurB = new IntList();     // baris kotak yang ditarik
IntList jalurK = new IntList();     // kolom kotak yang ditarik

boolean berjalan, menang, rekorBaru;
int waktuMulai, detik;

int[] highScore = new int[6];   // 2 game x 3 level
PImage foto;
String lokasiFoto = null;

// Posisi papan
int papanX = 60, papanY = 180, papanUkuran = 480;

void setup() {
  size(600, 760);
  textAlign(CENTER, CENTER);
  bacaHighScore();
}

void draw() {
  background(game == 0 && layar == 1 ? color(155, 90, 55) : color(35, 40, 70));
  papanY = (game == 0) ? 210 : 180;
  cekFotoBaru();

  if (layar == 0) gambarMenu();
  else if (layar == 1) gambarPermainan();
  else gambarHighScore();
}

// ================= TAMPILAN =================

void tombol(String label, int x, int y, int w, int h, int warna) {
  noStroke();
  fill(warna);
  if (diArea(x, y, w, h)) fill(lerpColor(warna, color(255), 0.2));
  rect(x, y, w, h, 14);
  fill(255);
  textSize(20);
  text(label, x + w/2, y + h/2 - 2);
}

boolean diArea(int x, int y, int w, int h) {
  return mouseX > x && mouseX < x + w && mouseY > y && mouseY < y + h;
}

void tulis(String isi, int x, int y, int ukuran, int warna) {
  fill(warna);
  textSize(ukuran);
  text(isi, x, y);
}

void gambarMenu() {
  tulis("PUZZLE GAME", 300, 90, 48, color(255, 210, 80));

  tulis("1. Pilih Puzzle", 300, 180, 22, color(255));
  for (int i = 0; i < 2; i++) {
    int warna = (game == i) ? color(240, 140, 40) : color(80, 90, 130);
    tombol(namaGame[i], 60 + i*250, 205, 230, 70, warna);
  }

  tulis("2. Pilih Level", 300, 320, 22, color(255));
  for (int i = 0; i < 3; i++) {
    int warna = (level == i) ? color(240, 140, 40) : color(80, 90, 130);
    tombol(namaLevel[i], 60 + i*165, 345, 150, 60, warna);
  }

  String petunjuk = "Tarik kotak yang bersebelahan sampai berjumlah 10";
  if (game == 1) petunjuk = "Geser kotak sampai urut. Bisa memakai foto sendiri!";
  tulis(petunjuk, 300, 450, 18, color(190, 200, 230));

  tombol("MULAI BERMAIN", 150, 500, 300, 70, color(40, 170, 100));
  tombol("HIGH SCORE", 150, 590, 300, 60, color(70, 110, 210));
}

void gambarPermainan() {
  if (berjalan) detik = (millis() - waktuMulai) / 1000;

  tombol("Menu", 30, 25, 100, 45, color(80, 90, 130));
  tombol("Ulang", 470, 25, 100, 45, color(210, 80, 70));
  tulis(namaGame[game], 300, 38, 28, color(255, 210, 80));
  tulis(namaLevel[level], 300, 68, 16, color(190, 200, 230));

  kotakInfo("WAKTU", formatWaktu(detik), 60);
  kotakInfo("LANGKAH", str(langkah), 225);
  kotakInfo("HIGH SCORE", str(highScore[game*3 + level]), 390);

  if (game == 0) {
    tulis("Terkumpul angka 10 :  " + terkumpul + " / " + targetSum10[level], 300, 162, 18, color(255));
    gambarHitungan();
  } else {
    tulis("Klik kotak di samping ruang kosong", 300, 162, 18, color(255));
  }

  gambarPapan();

  if (game == 0) {
    if (!menang && !adaLangkah()) {
      tulis("Tidak ada langkah lagi. Tekan Ulang!", 300, 725, 20, color(255, 230, 0));
    } else {
      tulis("Tahan mouse, tarik ke kotak sebelahnya, lalu lepas.", 300, 725, 18, color(255));
    }
  } else {
    tombol("Upload Foto", 60, 680, 170, 55, color(70, 110, 210));
    tombol("Pakai Angka", 370, 680, 170, 55, color(80, 90, 130));
    if (foto != null) image(foto, 265, 672, 70, 70);   // contoh gambar asli
  }

  if (menang) gambarMenang();
}

void kotakInfo(String judul, String isi, int x) {
  fill(55, 65, 105);
  rect(x, 90, 150, 55, 12);
  tulis(judul, x + 75, 103, 13, color(170, 180, 220));
  tulis(isi, x + 75, 126, 22, color(255));
}

void gambarPapan() {
  int sel = papanUkuran / n;

  for (int b = 0; b < n; b++) {
    for (int k = 0; k < n; k++) {
      int x = papanX + k*sel;
      int y = papanY + b*sel;
      int angka = papan[b][k];

      if (game == 0 && angka == 0) continue;   // Sum10: tempat kosong

      fill(50, 56, 90);
      if (game == 1) rect(x + 2, y + 2, sel - 4, sel - 4, 12);

      // Sliding: kotak kosong tampil hanya setelah menang
      if (angka == 0 && !(menang && game == 1 && foto != null)) continue;

      if (game == 1 && foto != null) {
        int asli = (angka == 0) ? n*n - 1 : angka - 1;
        int potong = foto.width / n;
        int sx = (asli % n) * potong;
        int sy = (asli / n) * potong;
        image(foto, x + 2, y + 2, sel - 4, sel - 4, sx, sy, sx + potong, sy + potong);
        if (!menang) {
          fill(0, 150);
          rect(x + 6, y + 6, 28, 22, 6);
          tulis(str(angka), x + 20, y + 16, 14, color(255));
        }
      } else {
        fill(game == 0 ? warnaAngka(angka) : color(45, 95, 200));
        rect(x + 5, y + 5, sel - 10, sel - 10, 14);
        tulis(str(angka), x + sel/2, y + sel/2 - 3, sel/3, color(255));
      }

      // Tanda kotak yang sedang ditarik
      if (dipilih(b, k)) {
        noFill();
        stroke(255);
        strokeWeight(5);
        rect(x + 4, y + 4, sel - 8, sel - 8, 14);
        noStroke();
      }
    }
  }
  if (game == 0) gambarPanah();
}

// Segitiga kecil yang menunjukkan arah tarikan
void gambarPanah() {
  int sel = papanUkuran / n;
  for (int i = 1; i < jalurB.size(); i++) {
    int dk = jalurK.get(i) - jalurK.get(i-1);
    int db = jalurB.get(i) - jalurB.get(i-1);
    pushMatrix();
    translate(papanX + (jalurK.get(i-1) + 0.5 + dk*0.5) * sel,
              papanY + (jalurB.get(i-1) + 0.5 + db*0.5) * sel);
    rotate(atan2(db, dk));
    fill(255);
    triangle(-8, -12, -8, 12, 10, 0);
    popMatrix();
  }
}

// Menampilkan contoh: 7+3=10
void gambarHitungan() {
  if (jalurB.size() == 0) return;
  String teks = "";
  for (int i = 0; i < jalurB.size(); i++) {
    if (i > 0) teks += "+";
    teks += papan[jalurB.get(i)][jalurK.get(i)];
  }
  int total = jumlahJalur();
  int warna = color(255);
  if (total == 10) warna = color(90, 255, 90);
  if (total > 10) warna = color(255, 80, 80);
  tulis(teks + "=" + total, 300, 190, 28, warna);
}

int warnaAngka(int a) {
  int[] warna = { #EC4899, #9333EA, #6D4AE8, #2563EB, #0EA5E9,
                  #0D9488, #22A84A, #D97706, #DC2626 };
  return warna[a - 1];
}

void gambarMenang() {
  fill(0, 190);
  rect(0, 0, width, height);
  tulis("KAMU MENANG!", 300, 250, 46, color(255, 210, 80));
  tulis("Skor: " + skor, 300, 320, 30, color(255));
  tulis("Waktu: " + formatWaktu(detik) + "   Langkah: " + langkah, 300, 360, 20, color(255));
  if (rekorBaru) tulis("HIGH SCORE BARU!", 300, 405, 24, color(100, 240, 140));
  tombol("Main Lagi", 150, 450, 300, 60, color(40, 170, 100));
  tombol("Menu", 150, 530, 300, 60, color(80, 90, 130));
}

void gambarHighScore() {
  tulis("HIGH SCORE", 300, 80, 42, color(255, 210, 80));
  int total = 0;

  for (int g = 0; g < 2; g++) {
    int y = 160 + g*200;
    tulis(namaGame[g], 300, y, 26, color(240, 140, 40));
    for (int l = 0; l < 3; l++) {
      tulis(namaLevel[l], 200, y + 45 + l*35, 20, color(255));
      tulis(str(highScore[g*3 + l]), 420, y + 45 + l*35, 20, color(255));
      total += highScore[g*3 + l];
    }
  }

  tulis("TOTAL HIGH SCORE: " + total, 300, 570, 28, color(100, 240, 140));
  tombol("Kembali", 200, 650, 200, 55, color(80, 90, 130));
}

// ================= LOGIKA PERMAINAN =================

void mulaiGame() {
  n = level + 3;
  papan = new int[n][n];
  langkah = terkumpul = skor = detik = 0;
  berjalan = menang = rekorBaru = false;
  jalurB.clear();
  jalurK.clear();

  if (game == 0) buatSum10();
  else acakSliding();
  layar = 1;
}

// Papan dibuat dengan menyisipkan kelompok berjumlah 10,
// sehingga papan pasti bisa diselesaikan
void buatSum10() {
  int jadi = 0;
  while (jadi < targetSum10[level]) {
    papan = new int[n][n];
    jadi = 0;
    for (int i = 0; i < 500 && jadi < targetSum10[level]; i++) {
      if (sisipkan()) jadi++;
    }
  }
  papanAwal = salin(papan);
}

boolean sisipkan() {
  int banyak = (random(1) < 0.35) ? 3 : 2;
  int a = int(random(1, 12 - banyak));
  int[] angka = { a, 10 - a, 0 };
  if (banyak == 3) {
    angka[1] = int(random(1, 10 - a));
    angka[2] = 10 - a - angka[1];
  }

  boolean mendatar = random(1) < 0.6;
  int kolom = int(random(n));
  if (mendatar && kolom + banyak > n) return false;

  // tinggi = posisi sisip dihitung dari bawah
  int tinggi = int(random(n));
  for (int i = 0; i < (mendatar ? banyak : 1); i++) {
    int isi = tinggiKolom(kolom + i);
    if (isi + (mendatar ? 1 : banyak) > n) return false;
    tinggi = min(tinggi, isi);
  }

  for (int i = 0; i < banyak; i++) {
    if (mendatar) sisipSatu(kolom + i, tinggi, angka[i]);
    else sisipSatu(kolom, tinggi + i, angka[i]);
  }
  return true;
}

int tinggiKolom(int k) {
  int t = 0;
  for (int b = 0; b < n; b++) if (papan[b][k] != 0) t++;
  return t;
}

void sisipSatu(int k, int tinggi, int angka) {
  int baris = n - 1 - tinggi;
  for (int b = 0; b < baris; b++) papan[b][k] = papan[b+1][k];  // geser ke atas
  papan[baris][k] = angka;
}

int[][] salin(int[][] asal) {
  int[][] hasil = new int[n][n];
  for (int b = 0; b < n; b++) arrayCopy(asal[b], hasil[b]);
  return hasil;
}

void ulangSum10() {
  papan = salin(papanAwal);
  langkah = terkumpul = detik = 0;
  berjalan = false;
  jalurB.clear();
  jalurK.clear();
}

// Mengecek apakah masih ada jalur berjumlah 10
boolean adaLangkah() {
  boolean[][] dipakai = new boolean[n][n];
  for (int b = 0; b < n; b++) {
    for (int k = 0; k < n; k++) {
      if (cari(b, k, 10, dipakai)) return true;
    }
  }
  return false;
}

boolean cari(int b, int k, int sisa, boolean[][] dipakai) {
  if (b < 0 || b >= n || k < 0 || k >= n) return false;
  if (dipakai[b][k] || papan[b][k] == 0 || papan[b][k] > sisa) return false;
  if (papan[b][k] == sisa) return true;

  dipakai[b][k] = true;
  int s = sisa - papan[b][k];
  boolean ketemu = cari(b+1, k, s, dipakai) || cari(b-1, k, s, dipakai)
                || cari(b, k+1, s, dipakai) || cari(b, k-1, s, dipakai);
  dipakai[b][k] = false;
  return ketemu;
}

boolean dipilih(int b, int k) {
  for (int i = 0; i < jalurB.size(); i++) {
    if (jalurB.get(i) == b && jalurK.get(i) == k) return true;
  }
  return false;
}

int jumlahJalur() {
  int total = 0;
  for (int i = 0; i < jalurB.size(); i++) total += papan[jalurB.get(i)][jalurK.get(i)];
  return total;
}

void tambahJalur(int b, int k) {
  if (papan[b][k] == 0) return;
  int akhir = jalurB.size() - 1;

  if (akhir >= 0) {
    // Mundur ke kotak sebelumnya = batalkan kotak terakhir
    if (akhir >= 1 && jalurB.get(akhir-1) == b && jalurK.get(akhir-1) == k) {
      jalurB.remove(akhir);
      jalurK.remove(akhir);
      return;
    }
    if (dipilih(b, k)) return;
    if (abs(b - jalurB.get(akhir)) + abs(k - jalurK.get(akhir)) != 1) return;
  }

  mulaiWaktu();
  jalurB.append(b);
  jalurK.append(k);
}

// Kotak di atas turun mengisi tempat kosong
void jatuhkanKotak() {
  for (int k = 0; k < n; k++) {
    int bawah = n - 1;
    for (int b = n - 1; b >= 0; b--) {
      if (papan[b][k] != 0) {
        papan[bawah][k] = papan[b][k];
        bawah--;
      }
    }
    for (int b = bawah; b >= 0; b--) papan[b][k] = 0;
  }
}

// Mengacak dengan gerakan asli supaya puzzle pasti bisa diselesaikan
void acakSliding() {
  for (int i = 0; i < n*n; i++) {
    papan[i / n][i % n] = (i + 1) % (n*n);
  }
  int kb = n - 1, kk = n - 1;   // posisi kosong
  int[][] arah = { {1, 0}, {-1, 0}, {0, 1}, {0, -1} };

  do {
    for (int i = 0; i < n*n*30; i++) {
      int[] a = arah[int(random(4))];
      int b = kb + a[0], k = kk + a[1];
      if (b >= 0 && b < n && k >= 0 && k < n) {
        papan[kb][kk] = papan[b][k];
        papan[b][k] = 0;
        kb = b;
        kk = k;
      }
    }
  } while (sudahUrut());
}

void geser(int b, int k) {
  int[][] arah = { {1, 0}, {-1, 0}, {0, 1}, {0, -1} };
  for (int[] a : arah) {
    int bb = b + a[0], kk = k + a[1];
    if (bb >= 0 && bb < n && kk >= 0 && kk < n && papan[bb][kk] == 0) {
      mulaiWaktu();
      papan[bb][kk] = papan[b][k];
      papan[b][k] = 0;
      langkah++;
      if (sudahUrut()) selesai();
      return;
    }
  }
}

boolean sudahUrut() {
  for (int i = 0; i < n*n; i++) {
    if (papan[i / n][i % n] != (i + 1) % (n*n)) return false;
  }
  return true;
}

void mulaiWaktu() {
  if (!berjalan) {
    berjalan = true;
    waktuMulai = millis();
  }
}

void selesai() {
  detik = (millis() - waktuMulai) / 1000;
  berjalan = false;
  menang = true;

  // Makin cepat dan sedikit langkah, skor makin tinggi
  int dasar = n * n * 100;
  skor = max(dasar, dasar * 5 - detik * 5 - langkah * 2);

  int i = game*3 + level;
  if (skor > highScore[i]) {
    highScore[i] = skor;
    rekorBaru = true;
    simpanHighScore();
  }
}

String formatWaktu(int d) {
  return nf(d / 60, 2) + ":" + nf(d % 60, 2);
}

// ================= KLIK MOUSE =================

void mousePressed() {
  if (layar == 0) {
    for (int i = 0; i < 2; i++) if (diArea(60 + i*250, 205, 230, 70)) game = i;
    for (int i = 0; i < 3; i++) if (diArea(60 + i*165, 345, 150, 60)) level = i;
    if (diArea(150, 500, 300, 70)) mulaiGame();
    else if (diArea(150, 590, 300, 60)) layar = 2;
  } else if (layar == 2) {
    if (diArea(200, 650, 200, 55)) layar = 0;
  } else if (menang) {
    if (diArea(150, 450, 300, 60)) mulaiGame();
    else if (diArea(150, 530, 300, 60)) layar = 0;
  } else if (diArea(30, 25, 100, 45)) {
    layar = 0;
  } else if (diArea(470, 25, 100, 45)) {
    if (game == 0) ulangSum10();
    else mulaiGame();
  } else if (game == 1 && diArea(60, 680, 170, 55)) {
    selectInput("Pilih foto (jpg/png):", "fotoDipilih");
  } else if (game == 1 && diArea(370, 680, 170, 55)) {
    foto = null;
  } else {
    klikPapan();
  }
}

void mouseDragged() {
  if (layar == 1 && game == 0 && !menang && jalurB.size() > 0) klikPapan();
}

// Saat mouse dilepas: jika jumlahnya 10, kotak hilang
void mouseReleased() {
  if (layar != 1 || game != 0 || jalurB.size() == 0) return;

  if (jumlahJalur() == 10) {
    for (int i = 0; i < jalurB.size(); i++) papan[jalurB.get(i)][jalurK.get(i)] = 0;
    jatuhkanKotak();
    langkah++;
    terkumpul++;
    if (terkumpul >= targetSum10[level]) selesai();
  }
  jalurB.clear();
  jalurK.clear();
}

void klikPapan() {
  int sel = papanUkuran / n;
  if (!diArea(papanX, papanY, sel*n, sel*n)) return;
  int k = (mouseX - papanX) / sel;
  int b = (mouseY - papanY) / sel;
  if (k >= n || b >= n) return;

  if (game == 1) {
    geser(b, k);
    return;
  }

  // Saat menarik, hanya bagian tengah kotak yang dihitung
  if (dist(mouseX, mouseY, papanX + (k + 0.5)*sel, papanY + (b + 0.5)*sel) < sel*0.45) {
    tambahJalur(b, k);
  }
}

// ================= FOTO =================

void fotoDipilih(File file) {
  if (file != null) lokasiFoto = file.getAbsolutePath();
}

void cekFotoBaru() {
  if (lokasiFoto == null) return;
  PImage asli = loadImage(lokasiFoto);
  lokasiFoto = null;
  if (asli == null || asli.width <= 0) return;

  // Potong bagian tengah menjadi persegi
  int s = min(asli.width, asli.height);
  foto = asli.get((asli.width - s)/2, (asli.height - s)/2, s, s);
  foto.resize(papanUkuran, papanUkuran);
  mulaiGame();
}

// ================= SIMPAN HIGH SCORE =================

void simpanHighScore() {
  String[] data = new String[6];
  for (int i = 0; i < 6; i++) data[i] = str(highScore[i]);
  saveStrings(sketchPath("highscore.txt"), data);
}

void bacaHighScore() {
  File f = new File(sketchPath("highscore.txt"));
  if (!f.exists()) return;
  String[] data = loadStrings(f.getAbsolutePath());
  for (int i = 0; i < min(6, data.length); i++) highScore[i] = int(data[i]);
}
