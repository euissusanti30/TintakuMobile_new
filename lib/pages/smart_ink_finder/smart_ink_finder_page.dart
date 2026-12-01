import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';
import '../detail/detail_page.dart';

class SmartInkFinderPage extends StatefulWidget {
  const SmartInkFinderPage({super.key});
  @override
  State<SmartInkFinderPage> createState() => _SmartInkFinderPageState();
}

class _SmartInkFinderPageState extends State<SmartInkFinderPage> {
  String brand = 'Canon';
  String printer = 'G2010';
  bool searched = false;
  final Map<String,List<String>> printers = const {
    'Canon':['G2010','G3010','G4010','G1010'],
    'Epson':['L3210','L3250','L3110','L3150'],
    'HP':['Smart Tank 515','Smart Tank 520','Ink Tank 315'],
  };

  List<Map<String,String>> get recommended {
    if (brand == 'Canon') return [
      {'name':'Canon GI-790 Black','price':'Rp 160.000','image':'assets/img/canon_hitam.png.jpeg','desc':'Tinta Canon GI-790 untuk printer seri G yang kompatibel.'},
      {'name':'Canon GI-790 Color','price':'Rp 160.000','image':'assets/img/canon_magenta.png.jpeg','desc':'Tinta warna Canon GI-790 untuk printer seri G yang kompatibel.'},
    ];
    if (brand == 'Epson') return [
      {'name':'Epson 003 Black','price':'Rp 200.000','image':'assets/img/epson_hitam.png.jpeg','desc':'Tinta Epson 003 untuk printer EcoTank seri L yang kompatibel.'},
      {'name':'Epson 003 Cyan','price':'Rp 200.000','image':'assets/img/epson_cyan.png.jpeg','desc':'Tinta Epson 003 warna cyan untuk printer EcoTank seri L yang kompatibel.'},
    ];
    return [
      {'name':'HP GT53 Black','price':'Rp 220.000','image':'assets/img/hp_hitam.png.jpeg','desc':'Tinta HP GT53 untuk perangkat Smart Tank yang kompatibel.'},
      {'name':'HP GT52 Yellow','price':'Rp 220.000','image':'assets/img/hp_yellow.png.jpeg','desc':'Tinta HP GT52 warna yellow untuk perangkat Smart Tank yang kompatibel.'},
    ];
  }

  @override
  Widget build(BuildContext context) => TintaPage(
    title: 'Smart Ink Finder',
    subtitle: 'Cari tinta sesuai printer kamu',
    child: ListView(padding: const EdgeInsets.fromLTRB(20, 6, 20, 28), children: [
      TintaHero(eyebrow: 'Pencarian pintar', title: 'Jangan salah pilih tinta.', subtitle: 'Masukkan merek dan tipe printer untuk melihat rekomendasi tinta yang sesuai.', trailing: const Icon(Icons.manage_search_rounded, color: Colors.white, size: 56)),
      const SizedBox(height: 22),
      TintaCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('Pilih Merek Printer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 9),
        DropdownButtonFormField<String>(value: brand, decoration: const InputDecoration(prefixIcon: Icon(Icons.print_outlined)), items: printers.keys.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() { brand=v??brand; printer=printers[brand]!.first; searched=false; })),
        const SizedBox(height: 18),
        const Text('Pilih Tipe Printer', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        const SizedBox(height: 9),
        DropdownButtonFormField<String>(value: printer, decoration: const InputDecoration(prefixIcon: Icon(Icons.devices_outlined)), items: printers[brand]!.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() { printer=v??printer; searched=false; })),
        const SizedBox(height: 18),
        TintaButton(label: 'Cari Tinta Sekarang', icon: Icons.search_rounded, onPressed: () => setState(() => searched = true)),
      ])),
      const SizedBox(height: 14),
      TintaCard(color: TintaColors.pale, child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(Icons.info_outline_rounded, color: TintaColors.blue),
        SizedBox(width: 10),
        Expanded(child: Text('Periksa kembali kode printer dan kode tinta pada label perangkat. Rekomendasi di sini merupakan pencocokan data lokal.', style: TextStyle(fontSize: 11, color: TintaColors.navy, height: 1.45))),
      ])),
      if (searched) ...[
        const SizedBox(height: 22),
        TintaSectionTitle('Hasil untuk $brand $printer'),
        const SizedBox(height: 10),
        ...recommended.map((p) => TintaCard(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(12), child: Row(children: [
          Container(width: 86, height: 96, padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: TintaColors.canvas, borderRadius: BorderRadius.circular(15)), child: Image.asset(p['image']!, fit: BoxFit.contain, errorBuilder: (_,__,___) => const Icon(Icons.inventory_2_outlined, color: TintaColors.blue, size: 38))),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p['name']!, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
            const SizedBox(height: 5),
            Text(p['price']!, style: const TextStyle(color: TintaColors.blue, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const TintaStatus('Rekomendasi lokal'),
            const SizedBox(height: 8),
            TintaButton(label: 'Lihat Detail', compact: true, outlined: true, onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailPage(namaProduk: p['name']!, harga: p['price']!, gambar: p['image']!, deskripsi: p['desc']!)))),
          ])),
        ]))),
      ],
    ]),
  );
}
