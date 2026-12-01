import 'package:flutter/material.dart';
import '../../core/tintaku_ui.dart';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});
  @override
  State<ChatPage> createState()=>_ChatPageState();
}
class _ChatPageState extends State<ChatPage> {
  final controller=TextEditingController();
  final List<Map<String,String>> messages=[{'from':'store','text':'Halo! Selamat datang di TintaKu. Ada yang bisa kami bantu?'},{'from':'store','text':'Tanyakan kompatibilitas tinta, ketersediaan produk, atau pesanan kamu di sini.'}];
  @override
  void dispose(){controller.dispose();super.dispose();}
  void send(){
    final text=controller.text.trim();if(text.isEmpty)return;
    setState((){messages.add({'from':'user','text':text});controller.clear();});
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Pesan tersimpan di tampilan chat lokal. Admin belum terhubung secara online.')));
  }
  @override
  Widget build(BuildContext context)=>Scaffold(
    backgroundColor:TintaColors.canvas,
    appBar:AppBar(title:Row(children:[const CircleAvatar(backgroundColor:TintaColors.pale,child:Icon(Icons.support_agent_rounded,color:TintaColors.blue)),const SizedBox(width:10),const Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('Chat Admin',style:TextStyle(fontSize:15,fontWeight:FontWeight.w800)),Text('Admin TintaKu • Mode lokal',style:TextStyle(fontSize:10,color:TintaColors.muted))])]),),
    body:Column(children:[
      Container(margin:const EdgeInsets.fromLTRB(16,6,16,8),padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:TintaColors.pale,borderRadius:BorderRadius.circular(14)),child:const Row(children:[Icon(Icons.info_outline_rounded,color:TintaColors.blue,size:18),SizedBox(width:8),Expanded(child:Text('Percakapan disimpan sementara di perangkat ini.',style:TextStyle(fontSize:10,color:TintaColors.navy)))])),
      Expanded(child:ListView.builder(padding:const EdgeInsets.all(16),itemCount:messages.length,itemBuilder:(context,i){
        final mine=messages[i]['from']=='user';
        return Align(alignment:mine?Alignment.centerRight:Alignment.centerLeft,child:Container(margin:const EdgeInsets.only(bottom:12),padding:const EdgeInsets.symmetric(horizontal:14,vertical:12),constraints:BoxConstraints(maxWidth:MediaQuery.of(context).size.width*.78),decoration:BoxDecoration(color:mine?TintaColors.blue:Colors.white,borderRadius:BorderRadius.only(topLeft:const Radius.circular(17),topRight:const Radius.circular(17),bottomLeft:Radius.circular(mine?17:4),bottomRight:Radius.circular(mine?4:17)),border:mine?null:Border.all(color:TintaColors.line)),child:Text(messages[i]['text']!,style:TextStyle(color:mine?Colors.white:TintaColors.ink,fontSize:12,height:1.45))));
      })),
      SafeArea(top:false,child:Container(padding:const EdgeInsets.fromLTRB(14,10,14,12),decoration:const BoxDecoration(color:Colors.white,border:Border(top:BorderSide(color:TintaColors.line))),child:Row(children:[
        Expanded(child:TextField(controller:controller,onSubmitted:(_)=>send(),decoration:InputDecoration(hintText:'Ketik pesan...',filled:true,fillColor:TintaColors.canvas,contentPadding:const EdgeInsets.symmetric(horizontal:16,vertical:12),border:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none),enabledBorder:OutlineInputBorder(borderRadius:BorderRadius.circular(24),borderSide:BorderSide.none)))),
        const SizedBox(width:8),
        IconButton.filled(onPressed:send,style:IconButton.styleFrom(backgroundColor:TintaColors.blue),icon:const Icon(Icons.send_rounded,color:Colors.white)),
      ]))),
    ]),
  );
}
