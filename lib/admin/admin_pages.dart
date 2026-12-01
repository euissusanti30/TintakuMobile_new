import 'package:flutter/material.dart';
import '../core/tintaku_ui.dart';
import '../admin/admin_store.dart';

class AdminWelcomePage extends StatelessWidget {
  const AdminWelcomePage({super.key});
  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:TintaColors.navy,
    body:Stack(children:[
      Positioned(right:-85,top:-95,child:Container(width:280,height:280,decoration:BoxDecoration(shape:BoxShape.circle,color:Colors.white.withValues(alpha:.06)))),
      Positioned(left:-100,bottom:-110,child:Container(width:330,height:330,decoration:BoxDecoration(shape:BoxShape.circle,color:TintaColors.royal.withValues(alpha:.28)))),
      SafeArea(child:Center(child:Padding(padding:const EdgeInsets.all(28),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        Container(width:112,height:112,padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(30)),child:Image.asset('assets/img/logo_tintaku.png',fit:BoxFit.contain)),
        const SizedBox(height:22),
        const Text('TintaKu',style:TextStyle(color:Colors.white,fontSize:32,fontWeight:FontWeight.w900)),
        const Text('ADMIN PANEL',style:TextStyle(color:TintaColors.sky,fontSize:12,fontWeight:FontWeight.w800,letterSpacing:2)),
        const SizedBox(height:10),
        const Text('Kelola toko dengan mudah',style:TextStyle(color:Colors.white70,fontSize:13)),
        const SizedBox(height:34),
        SizedBox(width:210,child:ElevatedButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const AdminLoginPage())),style:ElevatedButton.styleFrom(backgroundColor:Colors.white,foregroundColor:TintaColors.navy),child:const Text('Masuk Admin'))),
        const SizedBox(height:12),
        TextButton(onPressed:()=>Navigator.maybePop(context),child:const Text('Kembali',style:TextStyle(color:Colors.white70,fontSize:11))),
      ])))),
    ]),
  );
}

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});
  @override
  State<AdminLoginPage> createState()=>_AdminLoginPageState();
}
class _AdminLoginPageState extends State<AdminLoginPage>{
  final email=TextEditingController(text:'admin@tintaku.com');
  final password=TextEditingController(text:'admin123');
  bool obscure=true;
  @override
  void dispose(){email.dispose();password.dispose();super.dispose();}
  void _login(){
    if(email.text.trim()=='admin@tintaku.com'&&password.text=='admin123'){
      Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const AdminShell()));
    }else{
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Email atau password Admin salah. Gunakan akun demo yang tersedia.')));
    }
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:TintaColors.canvas,
    body:SafeArea(child:Center(child:SingleChildScrollView(padding:const EdgeInsets.all(22),child:Column(children:[
      Align(alignment:Alignment.centerLeft,child:IconButton(onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const AdminWelcomePage())),icon:const Icon(Icons.arrow_back_rounded))),
      const SizedBox(height:14),
      Container(width:82,height:82,padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(24),border:Border.all(color:TintaColors.line)),child:Image.asset('assets/img/logo_tintaku.png')),
      const SizedBox(height:18),
      const Text('Login Admin',style:TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:TintaColors.ink)),
      const SizedBox(height:5),
      const Text('Masuk untuk mengakses dashboard toko',style:TextStyle(color:TintaColors.muted,fontSize:11)),
      const SizedBox(height:25),
      TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
        TintaField(label:'Email Admin',hint:'admin@tintaku.com',controller:email,icon:Icons.mail_outline_rounded),
        TintaField(label:'Password',hint:'Masukkan password',controller:password,icon:Icons.lock_outline_rounded,obscure:obscure,suffix:IconButton(onPressed:()=>setState(()=>obscure=!obscure),icon:Icon(obscure?Icons.visibility_outlined:Icons.visibility_off_outlined))),
        const SizedBox(height:7),
        TintaButton(label:'Login',icon:Icons.login_rounded,onPressed:_login),
        const SizedBox(height:14),
        const Text('Akun demo lokal',textAlign:TextAlign.center,style:TextStyle(fontSize:10,color:TintaColors.muted,fontWeight:FontWeight.w700)),
        const SizedBox(height:4),
        const Text('admin@tintaku.com  •  admin123',textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:TintaColors.blue,fontWeight:FontWeight.w800)),
      ])),
    ])))),
  );
}

class AdminShell extends StatefulWidget {
  const AdminShell({super.key});
  @override
  State<AdminShell> createState()=>_AdminShellState();
}
class _AdminShellState extends State<AdminShell>{
  int index=0;
  final pages=const [AdminDashboardPage(),AdminProductsPage(),AdminOrdersPage(),AdminCustomersPage(),AdminReportsPage()];
  final titles=['Dashboard','Produk','Pesanan','Pelanggan','Laporan'];
  final icons=[Icons.dashboard_rounded,Icons.inventory_2_rounded,Icons.receipt_long_rounded,Icons.people_alt_rounded,Icons.bar_chart_rounded];
  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:TintaColors.canvas,
    appBar:AppBar(
      automaticallyImplyLeading:false,
      title:Row(children:[
        Image.asset('assets/img/logo_tintaku.png',width:32,height:34),
        const SizedBox(width:8),
        Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          const Text('TintaKu Admin',style:TextStyle(fontSize:15,fontWeight:FontWeight.w900,color:TintaColors.navy)),
          Text(titles[index],style:const TextStyle(fontSize:9,color:TintaColors.muted)),
        ]),
      ]),
      actions:[
        IconButton(onPressed:()=>ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Tidak ada notifikasi baru.'))),icon:const Icon(Icons.notifications_none_rounded,color:TintaColors.navy)),
        PopupMenuButton<String>(onSelected:(v){if(v=='logout')Navigator.maybePop(context);},itemBuilder:(_)=>const [PopupMenuItem(value:'logout',child:Text('Keluar Admin'))]),
      ],
    ),
    body:IndexedStack(index:index,children:pages),
    bottomNavigationBar:Container(
      decoration:const BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:TintaColors.line))),
      child:SafeArea(top:false,child:SizedBox(height:66,child:Row(children:List.generate(titles.length,(i)=>Expanded(child:InkWell(onTap:()=>setState(()=>index=i),child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
        AnimatedContainer(duration:const Duration(milliseconds:180),width:42,height:30,decoration:BoxDecoration(color:index==i?TintaColors.pale:Colors.transparent,borderRadius:BorderRadius.circular(10)),child:Icon(icons[i],color:index==i?TintaColors.blue:TintaColors.muted,size:20)),
        const SizedBox(height:3),
        Text(titles[i],style:TextStyle(fontSize:9,fontWeight:index==i?FontWeight.w800:FontWeight.w500,color:index==i?TintaColors.blue:TintaColors.muted)),
      ]))))))),
    ),
  );
}

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});
  @override
  Widget build(BuildContext context)=>AnimatedBuilder(animation:AdminStore.instance,builder:(context,_){
    final store=AdminStore.instance;
    return ListView(padding:const EdgeInsets.fromLTRB(18,6,18,24),children:[
      TintaHero(eyebrow:'Ringkasan toko',title:'Selamat Datang, Admin 👋',subtitle:'Pantau aktivitas dan performa TintaKu hari ini.',trailing:const Icon(Icons.storefront_rounded,color:Colors.white,size:44)),
      const SizedBox(height:18),
      GridView.count(shrinkWrap:true,physics:const NeverScrollableScrollPhysics(),crossAxisCount:2,crossAxisSpacing:10,mainAxisSpacing:10,childAspectRatio:1.55,children:[
        _stat('Total Produk','${store.products.length}',Icons.inventory_2_rounded,const Color(0xFF2878E8)),
        _stat('Total Pesanan','${store.totalOrders}',Icons.receipt_long_rounded,const Color(0xFFE15F87)),
        _stat('Pelanggan','${store.customers.length}',Icons.people_alt_rounded,const Color(0xFF299AC3)),
        _stat('Pendapatan',tintaRupiah(store.totalRevenue),Icons.payments_rounded,const Color(0xFF16A477)),
      ]),
      const SizedBox(height:20),
      Row(children:[const Expanded(child:TintaSectionTitle('Grafik Penjualan')),Container(padding:const EdgeInsets.symmetric(horizontal:10,vertical:5),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(9),border:Border.all(color:TintaColors.line)),child:const Text('7 Hari',style:TextStyle(fontSize:10,fontWeight:FontWeight.w700)))]),
      TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Tren transaksi mingguan',style:TextStyle(color:TintaColors.muted,fontSize:10)),
        const SizedBox(height:18),
        SizedBox(height:142,child:Row(crossAxisAlignment:CrossAxisAlignment.end,mainAxisAlignment:MainAxisAlignment.spaceAround,children:List.generate(7,(i){
          final values=[.35,.55,.42,.72,.94,.65,.82];final labels=['Sen','Sel','Rab','Kam','Jum','Sab','Min'];
          return Column(mainAxisAlignment:MainAxisAlignment.end,children:[
            Container(width:22,height:105*values[i],decoration:BoxDecoration(gradient:const LinearGradient(colors:[TintaColors.royal,TintaColors.blue],begin:Alignment.topCenter,end:Alignment.bottomCenter),borderRadius:const BorderRadius.vertical(top:Radius.circular(7)))),
            const SizedBox(height:7),Text(labels[i],style:const TextStyle(fontSize:9,color:TintaColors.muted)),
          ]);
        }))),
      ])),
      const SizedBox(height:18),
      const TintaSectionTitle('Aktivitas Terbaru'),
      ...store.orders.take(3).map((o)=>_recentOrder(context,o)),
    ]);
  });
  Widget _stat(String title,String value,IconData icon,Color color)=>TintaCard(padding:const EdgeInsets.all(13),child:Row(children:[
    Container(width:38,height:38,decoration:BoxDecoration(color:color.withValues(alpha:.12),borderRadius:BorderRadius.circular(12)),child:Icon(icon,color:color,size:20)),
    const SizedBox(width:9),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(title,style:const TextStyle(fontSize:9,color:TintaColors.muted)),const SizedBox(height:3),Text(value,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:14,fontWeight:FontWeight.w900,color:TintaColors.ink))])),
  ]));
  Widget _recentOrder(BuildContext context,Map<String,dynamic> o)=>TintaCard(margin:const EdgeInsets.only(bottom:8),padding:const EdgeInsets.all(12),child:Row(children:[
    const Icon(Icons.receipt_long_outlined,color:TintaColors.blue),const SizedBox(width:10),
    Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(o['id'],style:const TextStyle(fontWeight:FontWeight.w800,fontSize:11)),Text(o['customer'],style:const TextStyle(fontSize:10,color:TintaColors.muted))])),
    Text(tintaRupiah(o['total']),style:const TextStyle(color:TintaColors.blue,fontWeight:FontWeight.w800,fontSize:11)),
  ]));
}

class AdminProductsPage extends StatefulWidget {
  const AdminProductsPage({super.key});
  @override
  State<AdminProductsPage> createState()=>_AdminProductsPageState();
}
class _AdminProductsPageState extends State<AdminProductsPage>{
  String query='';String brand='Semua';
  @override
  Widget build(BuildContext context)=>AnimatedBuilder(animation:AdminStore.instance,builder:(context,_){
    final products=AdminStore.instance.products.where((p)=>(brand=='Semua'||p['brand']==brand)&&('${p['name']} ${p['brand']}'.toLowerCase().contains(query.toLowerCase()))).toList();
    return Column(children:[
      Padding(padding:const EdgeInsets.fromLTRB(18,6,18,10),child:Column(children:[
        TextField(onChanged:(v)=>setState(()=>query=v),decoration:const InputDecoration(hintText:'Cari produk...',prefixIcon:Icon(Icons.search_rounded,color:TintaColors.blue))),
        const SizedBox(height:10),
        SizedBox(height:38,child:ListView(scrollDirection:Axis.horizontal,children:['Semua','Canon','Epson','HP'].map((b)=>Padding(padding:const EdgeInsets.only(right:7),child:ChoiceChip(label:Text(b),selected:brand==b,onSelected:(_)=>setState(()=>brand=b),selectedColor:TintaColors.blue,labelStyle:TextStyle(color:brand==b?Colors.white:TintaColors.ink,fontSize:10,fontWeight:FontWeight.w700),backgroundColor:Colors.white,side:const BorderSide(color:TintaColors.line)))).toList())),
      ])),
      Expanded(child:products.isEmpty?tintaEmpty(Icons.inventory_2_outlined,'Produk tidak ditemukan','Coba kata kunci lainnya.') : ListView.separated(padding:const EdgeInsets.fromLTRB(18,4,18,20),itemCount:products.length,separatorBuilder:(_,__)=>const SizedBox(height:9),itemBuilder:(context,i){
        final p=products[i];
        return TintaCard(padding:const EdgeInsets.all(11),child:Row(children:[
          Container(width:68,height:76,padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(12)),child:Image.asset(p['image'],fit:BoxFit.contain,errorBuilder:(_,__,___)=>const Icon(Icons.inventory_2_outlined,color:TintaColors.blue))),
          const SizedBox(width:11),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(p['name'],maxLines:2,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w800)),
            const SizedBox(height:4),Text('${p['brand']} • Stok: ${p['stock']}',style:const TextStyle(fontSize:9,color:TintaColors.muted)),
            const SizedBox(height:5),Text(tintaRupiah(p['price']),style:const TextStyle(color:TintaColors.blue,fontSize:12,fontWeight:FontWeight.w900)),
          ])),
          Column(children:[
            Switch(value:p['active'],activeColor:TintaColors.blue,onChanged:(v)=>AdminStore.instance.toggleProduct(p['id'],v)),
            PopupMenuButton<String>(onSelected:(v){if(v=='edit')Navigator.push(context,MaterialPageRoute(builder:(_)=>AdminProductFormPage(product:Map<String,dynamic>.from(p))));if(v=='delete')AdminStore.instance.deleteProduct(p['id']);},itemBuilder:(_)=>const [PopupMenuItem(value:'edit',child:Text('Ubah')),PopupMenuItem(value:'delete',child:Text('Hapus'))]),
          ]),
        ]));
      })),
      Padding(padding:const EdgeInsets.fromLTRB(18,4,18,14),child:SizedBox(width:double.infinity,child:TintaButton(label:'Tambah Produk',icon:Icons.add_rounded,onPressed:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AdminProductFormPage()))))),
    ]);
  });
}

class AdminProductFormPage extends StatefulWidget {
  final Map<String,dynamic>? product;
  const AdminProductFormPage({super.key,this.product});
  @override
  State<AdminProductFormPage> createState()=>_AdminProductFormPageState();
}
class _AdminProductFormPageState extends State<AdminProductFormPage>{
  late final TextEditingController name,price,stock;
  late String brand,image;
  final imageOptions={
    'Canon Black':'assets/img/canon_hitam.png.jpeg','Canon Color':'assets/img/canon_magenta.png.jpeg',
    'Epson Black':'assets/img/epson_hitam.png.jpeg','Epson Cyan':'assets/img/epson_cyan.png.jpeg','Epson Magenta':'assets/img/epson_magenta.png.jpeg',
    'HP Black':'assets/img/hp_hitam.png.jpeg','HP Yellow':'assets/img/hp_yellow.png.jpeg',
  };
  @override
  void initState(){super.initState();final p=widget.product??{};name=TextEditingController(text:p['name']??'');price=TextEditingController(text:p['price']?.toString()??'');stock=TextEditingController(text:p['stock']?.toString()??'');brand=p['brand']??'Canon';image=p['image']??imageOptions.values.first;}
  @override
  void dispose(){name.dispose();price.dispose();stock.dispose();super.dispose();}
  void save(){
    final n=name.text.trim(),v=int.tryParse(price.text.trim()),s=int.tryParse(stock.text.trim());
    if(n.isEmpty||v==null||v<=0||s==null||s<0){ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Isi nama, harga positif, dan stok valid.')));return;}
    AdminStore.instance.saveProduct({'name':n,'brand':brand,'price':v,'stock':s,'image':image,'active':s>0},id:widget.product?['id']);
    Navigator.pop(context);
  }
  @override
  Widget build(BuildContext context)=>TintaPage(title:widget.product==null?'Tambah Produk':'Ubah Produk',subtitle:'Lengkapi informasi katalog toko',child:ListView(padding:const EdgeInsets.fromLTRB(18,8,18,26),children:[
    TintaCard(child:Column(children:[
      Container(width:130,height:132,padding:const EdgeInsets.all(10),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(18)),child:Image.asset(image,fit:BoxFit.contain)),
      const SizedBox(height:16),
      TintaField(label:'Nama Produk',hint:'Contoh: Canon GI-790 Black',controller:name,icon:Icons.inventory_2_outlined),
      const Align(alignment:Alignment.centerLeft,child:Text('Merek',style:TextStyle(fontWeight:FontWeight.w800,fontSize:12))),
      const SizedBox(height:7),
      DropdownButtonFormField<String>(value:brand,items:['Canon','Epson','HP','Brother'].map((b)=>DropdownMenuItem(value:b,child:Text(b))).toList(),onChanged:(v)=>setState(()=>brand=v??brand)),
      const SizedBox(height:14),
      const Align(alignment:Alignment.centerLeft,child:Text('Foto Produk',style:TextStyle(fontWeight:FontWeight.w800,fontSize:12))),
      const SizedBox(height:7),
      DropdownButtonFormField<String>(value:imageOptions.values.contains(image)?image:imageOptions.values.first,items:imageOptions.entries.map((e)=>DropdownMenuItem(value:e.value,child:Text(e.key))).toList(),onChanged:(v)=>setState(()=>image=v??image)),
      const SizedBox(height:14),
      TintaField(label:'Harga (Rupiah)',hint:'160000',controller:price,icon:Icons.payments_outlined,keyboardType:TextInputType.number),
      TintaField(label:'Stok',hint:'50',controller:stock,icon:Icons.warehouse_outlined,keyboardType:TextInputType.number),
      SizedBox(width:double.infinity,child:TintaButton(label:'Simpan Produk',icon:Icons.check_rounded,onPressed:save)),
    ])),
  ]));
}

class AdminOrdersPage extends StatefulWidget {
  const AdminOrdersPage({super.key});
  @override
  State<AdminOrdersPage> createState()=>_AdminOrdersPageState();
}
class _AdminOrdersPageState extends State<AdminOrdersPage>{
  String filter='Semua';
  final filters=['Semua','Diproses','Dikirim','Selesai'];
  @override
  Widget build(BuildContext context)=>AnimatedBuilder(animation:AdminStore.instance,builder:(context,_){
    final all=AdminStore.instance.orders;
    final list=filter=='Semua'?all:all.where((o)=>o['status'].toString().toLowerCase().contains(filter.toLowerCase())).toList();
    return Column(children:[
      SizedBox(height:48,child:ListView(scrollDirection:Axis.horizontal,padding:const EdgeInsets.symmetric(horizontal:18),children:filters.map((f)=>Padding(padding:const EdgeInsets.only(right:8),child:ChoiceChip(label:Text(f),selected:filter==f,onSelected:(_)=>setState(()=>filter=f),selectedColor:TintaColors.blue,labelStyle:TextStyle(color:filter==f?Colors.white:TintaColors.ink,fontSize:10,fontWeight:FontWeight.w700),backgroundColor:Colors.white,side:const BorderSide(color:TintaColors.line)))).toList())),
      Expanded(child:list.isEmpty?tintaEmpty(Icons.receipt_long_outlined,'Belum ada pesanan','Pesanan baru pelanggan akan muncul di sini.') : ListView.separated(padding:const EdgeInsets.fromLTRB(18,8,18,22),itemCount:list.length,separatorBuilder:(_,__)=>const SizedBox(height:10),itemBuilder:(context,i){
        final o=list[i];
        return InkWell(onTap:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>AdminOrderDetailPage(order:o))),borderRadius:BorderRadius.circular(18),child:TintaCard(padding:const EdgeInsets.all(12),child:Row(children:[
          Container(width:60,height:64,padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(11)),child:Image.asset(o['image'],fit:BoxFit.contain)),
          const SizedBox(width:11),
          Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            Text(o['id'],style:const TextStyle(fontSize:10,fontWeight:FontWeight.w900)),
            const SizedBox(height:3),Text(o['product'],maxLines:1,overflow:TextOverflow.ellipsis,style:const TextStyle(fontSize:11,fontWeight:FontWeight.w700)),
            Text('${o['date']} • ${o['customer']}',style:const TextStyle(fontSize:9,color:TintaColors.muted)),
            const SizedBox(height:5),Text(tintaRupiah(o['total']),style:const TextStyle(color:TintaColors.blue,fontSize:11,fontWeight:FontWeight.w900)),
          ])),
          const SizedBox(width:6),TintaStatus(o['status'],color:_statusColor(o['status'])),
        ])));
      })),
    ]);
  });
}

Color _statusColor(String status)=>status=='Selesai'?TintaColors.green:status=='Dikirim'?TintaColors.blue:status=='Menunggu Pembayaran'?const Color(0xFFE08B29):const Color(0xFF6D78A0);

class AdminOrderDetailPage extends StatefulWidget {
  final Map<String,dynamic> order;
  const AdminOrderDetailPage({super.key,required this.order});
  @override
  State<AdminOrderDetailPage> createState()=>_AdminOrderDetailPageState();
}
class _AdminOrderDetailPageState extends State<AdminOrderDetailPage> {
  @override
  Widget build(BuildContext context)=>AnimatedBuilder(
    animation:AdminStore.instance,
    builder:(context,_)=>TintaPage(
      title:'Detail Pesanan',
      subtitle:widget.order['id'],
      child:ListView(padding:const EdgeInsets.fromLTRB(18,6,18,25),children:[
        TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
          Row(children:[const Expanded(child:Text('Status Pesanan',style:TextStyle(fontWeight:FontWeight.w800))),TintaStatus(widget.order['status'],color:_statusColor(widget.order['status']))]),
          const SizedBox(height:12),
          Text(widget.order['customer'],style:const TextStyle(fontSize:15,fontWeight:FontWeight.w900)),
          Text('${widget.order['date']} • ${widget.order['address']}',style:const TextStyle(fontSize:10,color:TintaColors.muted)),
        ])),
        const SizedBox(height:14),
        const TintaSectionTitle('Produk Dipesan'),
        TintaCard(child:Row(children:[
          Container(width:76,height:82,padding:const EdgeInsets.all(5),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(12)),child:Image.asset(widget.order['image'],fit:BoxFit.contain)),
          const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(widget.order['product'],style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),Text('Jumlah: ${widget.order['qty']}',style:const TextStyle(color:TintaColors.muted,fontSize:10)),Text(tintaRupiah(widget.order['total']),style:const TextStyle(color:TintaColors.blue,fontWeight:FontWeight.w900))])),
        ])),
        const SizedBox(height:14),
        const TintaSectionTitle('Informasi Pembayaran'),
        TintaCard(child:Column(children:[
          _pair('Metode Pembayaran',widget.order['payment']),
          _pair('Total Tagihan',tintaRupiah(widget.order['total']),bold:true),
        ])),
        const SizedBox(height:14),
        const TintaSectionTitle('Perbarui Status Pesanan'),
        TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
          for(final status in ['Menunggu Pembayaran','Diproses','Dikirim','Selesai'])
            RadioListTile<String>(
              contentPadding:EdgeInsets.zero,
              value:status,
              groupValue:widget.order['status'],
              onChanged:(v){if(v!=null)AdminStore.instance.updateOrderStatus(widget.order['id'],v);},
              title:Text(status,style:const TextStyle(fontSize:12,fontWeight:FontWeight.w700)),
            ),
          const SizedBox(height:6),
          const Text('Perubahan status disimpan selama aplikasi berjalan (mode lokal).',style:TextStyle(fontSize:10,color:TintaColors.muted)),
        ])),
      ]),
    ),
  );
  Widget _pair(String l,String v,{bool bold=false})=>Padding(padding:const EdgeInsets.symmetric(vertical:5),child:Row(children:[Expanded(child:Text(l,style:const TextStyle(fontSize:11,color:TintaColors.muted))),Text(v,style:TextStyle(fontSize:11,fontWeight:bold?FontWeight.w900:FontWeight.w700,color:bold?TintaColors.blue:TintaColors.ink))]));
}

class AdminCustomersPage extends StatelessWidget {
  const AdminCustomersPage({super.key});
  @override
  Widget build(BuildContext context)=>AnimatedBuilder(animation:AdminStore.instance,builder:(context,_){
    final customers=AdminStore.instance.customers;
    return ListView(padding:const EdgeInsets.fromLTRB(18,6,18,24),children:[
      TintaHero(eyebrow:'Database pelanggan lokal',title:'Kenali pelanggan TintaKu',subtitle:'Daftar contoh pelanggan yang tersimpan di project mode lokal.',trailing:const Icon(Icons.groups_rounded,color:Colors.white,size:44)),
      const SizedBox(height:16),
      TintaCard(child:Row(children:[const Icon(Icons.people_alt_rounded,color:TintaColors.blue,size:26),const SizedBox(width:10),const Expanded(child:Text('Total Pelanggan',style:TextStyle(fontWeight:FontWeight.w700))),Text('${customers.length}',style:const TextStyle(fontSize:20,fontWeight:FontWeight.w900,color:TintaColors.blue))])),
      const SizedBox(height:14),
      ...customers.map((c)=>TintaCard(margin:const EdgeInsets.only(bottom:10),child:Row(children:[
        CircleAvatar(backgroundColor:TintaColors.pale,child:Text(c['name']!.isNotEmpty?c['name']![0].toUpperCase():'P',style:const TextStyle(color:TintaColors.blue,fontWeight:FontWeight.w900))),
        const SizedBox(width:12),
        Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(c['name']!,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:12)),Text(c['email']!,style:const TextStyle(fontSize:10,color:TintaColors.muted)),Text(c['phone']!,style:const TextStyle(fontSize:10,color:TintaColors.muted))])),
        const Icon(Icons.chevron_right_rounded,color:TintaColors.muted),
      ]))),
    ]);
  });
}

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});
  @override
  State<AdminReportsPage> createState()=>_AdminReportsPageState();
}
class _AdminReportsPageState extends State<AdminReportsPage>{
  String period='Bulanan';
  @override
  Widget build(BuildContext context)=>AnimatedBuilder(animation:AdminStore.instance,builder:(context,_){
    final store=AdminStore.instance;
    final data=period=='Harian'?[.25,.45,.32,.7,.54,.85,.66]:period=='Mingguan'?[.35,.55,.44,.78,.62,.9,.74]:[.3,.42,.58,.48,.72,.92];
    final labels=period=='Bulanan'?['Jun','Jul','Agu','Sep','Okt','Nov']:period=='Mingguan'?['Sen','Sel','Rab','Kam','Jum','Sab','Min']:['08','09','10','11','12','13','14'];
    return ListView(padding:const EdgeInsets.fromLTRB(18,6,18,24),children:[
      TintaHero(eyebrow:'Analitik bisnis',title:'Laporan Penjualan',subtitle:'Ringkasan pendapatan dan produk terlaris TintaKu.',trailing:const Icon(Icons.query_stats_rounded,color:Colors.white,size:46)),
      const SizedBox(height:16),
      Row(children:['Harian','Mingguan','Bulanan'].map((p)=>Expanded(child:Padding(padding:const EdgeInsets.only(right:6),child:ChoiceChip(label:Center(child:Text(p)),selected:period==p,onSelected:(_)=>setState(()=>period=p),selectedColor:TintaColors.blue,labelStyle:TextStyle(color:period==p?Colors.white:TintaColors.ink,fontSize:10,fontWeight:FontWeight.w700),backgroundColor:Colors.white,side:const BorderSide(color:TintaColors.line))))).toList()),
      const SizedBox(height:14),
      TintaCard(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
        const Text('Total Pendapatan',style:TextStyle(fontSize:11,color:TintaColors.muted)),
        const SizedBox(height:5),
        Text(tintaRupiah(store.totalRevenue),style:const TextStyle(fontSize:24,fontWeight:FontWeight.w900,color:TintaColors.navy)),
        const SizedBox(height:5),
        const TintaStatus('Data simulasi lokal',color:TintaColors.green),
        const SizedBox(height:20),
        SizedBox(height:150,child:Row(crossAxisAlignment:CrossAxisAlignment.end,mainAxisAlignment:MainAxisAlignment.spaceAround,children:List.generate(data.length,(i)=>Column(mainAxisAlignment:MainAxisAlignment.end,children:[
          Container(width:27,height:120*data[i],decoration:BoxDecoration(color:TintaColors.royal,borderRadius:const BorderRadius.vertical(top:Radius.circular(7)))),
          const SizedBox(height:7),Text(labels[i],style:const TextStyle(fontSize:9,color:TintaColors.muted)),
        ])))),
      ])),
      const SizedBox(height:18),
      const TintaSectionTitle('Produk Terlaris'),
      ...store.products.take(3).map((p)=>TintaCard(margin:const EdgeInsets.only(bottom:9),padding:const EdgeInsets.all(12),child:Row(children:[
        Container(width:48,height:52,padding:const EdgeInsets.all(4),decoration:BoxDecoration(color:TintaColors.canvas,borderRadius:BorderRadius.circular(10)),child:Image.asset(p['image'],fit:BoxFit.contain)),
        const SizedBox(width:10),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(p['name'],style:const TextStyle(fontWeight:FontWeight.w800,fontSize:11)),Text('${p['brand']} • Stok ${p['stock']}',style:const TextStyle(fontSize:9,color:TintaColors.muted))])),
        const Icon(Icons.emoji_events_rounded,color:Color(0xFFFFB323)),
      ]))),
    ]);
  });
}
