// Menampilkan informasi promo, tips, dan bantuan untuk pengguna.
import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';

class NotifikasiPage extends StatelessWidget {
  const NotifikasiPage({super.key});

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Notifikasi',
    subtitle: 'Informasi dan pembaruan TintaKu',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
      children: [
        // Banner ringkasan dengan gradasi sebagai pembuka halaman.
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [TintaColors.blue, TintaColors.navy],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: TintaColors.navy.withValues(alpha: .14),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kabar terbaru untukmu',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 7),
                    Text(
                      'Jangan lewatkan info produk, promo, dan bantuan dari TintaKu.',
                      style: TextStyle(
                        color: Color(0xFFDCEAFF),
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .14),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.notifications_active_rounded,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        // Judul daftar dan jumlah informasi yang ditampilkan.
        Row(
          children: [
            const Expanded(child: TintaSectionTitle('Terbaru')),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: TintaColors.pale,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '3 info',
                style: TextStyle(
                  color: TintaColors.blue,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Kartu notifikasi dibuat konsisten dengan ikon, waktu, dan isi.
        _tile(
          Icons.local_offer_rounded,
          'Promo spesial TintaKu',
          'Pantau halaman beranda untuk menemukan penawaran produk terbaru.',
          TintaColors.blue,
          'Hari ini',
        ),
        _tile(
          Icons.inventory_2_outlined,
          'Tips memilih tinta',
          'Pastikan kode tinta sesuai dengan merek dan tipe printer.',
          TintaColors.green,
          'Kemarin',
        ),
        _tile(
          Icons.support_agent_rounded,
          'Butuh bantuan?',
          'Admin TintaKu siap membantu pertanyaan seputar produk.',
          TintaColors.royal,
          '2 hari lalu',
        ),
        const SizedBox(height: 4),
        // Catatan transparan bahwa notifikasi masih berupa konten lokal.
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: TintaColors.pale,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: TintaColors.line),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: TintaColors.blue,
                size: 19,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Notifikasi ini merupakan contoh informasi lokal. Push notification belum diaktifkan.',
                  style: TextStyle(
                    fontSize: 10,
                    color: TintaColors.navy,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  // Kartu notifikasi dengan ikon berwarna dan label waktu yang mudah dibaca.
  Widget _tile(
    IconData icon,
    String title,
    String body,
    Color color,
    String time,
  ) => TintaCard(
    margin: const EdgeInsets.only(bottom: 11),
    padding: const EdgeInsets.all(15),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: color, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: TintaColors.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 10,
                  color: TintaColors.muted,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                time,
                style: TextStyle(
                  color: color,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
