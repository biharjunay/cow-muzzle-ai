import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() => runApp(const MuzzleApp());

class MuzzleApp extends StatelessWidget {
  const MuzzleApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Muzzle ID', debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF245C45), surface: const Color(0xFFF7F8F4)), scaffoldBackgroundColor: const Color(0xFFF7F8F4)),
    home: const Shell(),
  );
}

class Cow { Cow(this.id, this.name, this.breed); final String id, name, breed; }

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override State<Shell> createState() => _ShellState();
}
class _ShellState extends State<Shell> {
  int tab=0;
  final cows=<Cow>[Cow('COW-001','Mawar','Friesian'),Cow('COW-002','Melati','Simental')];
  Future<void> addCow() async {
    final id=TextEditingController(), name=TextEditingController(), breed=TextEditingController();
    final key=GlobalKey<FormState>();
    final ok=await showDialog<bool>(context:context,builder:(ctx)=>AlertDialog(
      title:const Text('Register cow'),
      content:Form(key:key,child:Column(mainAxisSize:MainAxisSize.min,children:[
        TextFormField(controller:id,decoration:const InputDecoration(labelText:'Cow ID'),validator:(v)=>v==null||v.trim().isEmpty?'Required':null),
        TextFormField(controller:name,decoration:const InputDecoration(labelText:'Name'),validator:(v)=>v==null||v.trim().isEmpty?'Required':null),
        TextFormField(controller:breed,decoration:const InputDecoration(labelText:'Breed (optional)')),
      ])),
      actions:[TextButton(onPressed:()=>Navigator.pop(ctx,false),child:const Text('Cancel')),FilledButton(onPressed:(){if(key.currentState!.validate())Navigator.pop(ctx,true);},child:const Text('Save'))],
    ));
    if(ok==true&&mounted){setState(() { cows.add(Cow(id.text.trim(),name.text.trim(),breed.text.trim().isEmpty?'Not specified':breed.text.trim())); tab=2; });}
    id.dispose();name.dispose();breed.dispose();
  }
  @override Widget build(BuildContext context)=>Scaffold(
    body:SafeArea(child:IndexedStack(index:tab,children:[
      Dashboard(count:cows.length,identify:()=>setState(()=>tab=1),add:addCow),
      const IdentifyScreen(),
      HerdScreen(cows:cows,add:addCow),
    ])),
    bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(v)=>setState(()=>tab=v),destinations:const[
      NavigationDestination(icon:Icon(Icons.home_outlined),selectedIcon:Icon(Icons.home),label:'Home'),
      NavigationDestination(icon:Icon(Icons.center_focus_weak),selectedIcon:Icon(Icons.center_focus_strong),label:'Identify'),
      NavigationDestination(icon:Icon(Icons.pets_outlined),selectedIcon:Icon(Icons.pets),label:'My cows'),
    ]),
  );
}

class Dashboard extends StatelessWidget {
  const Dashboard({super.key,required this.count,required this.identify,required this.add});
  final int count;final VoidCallback identify,add;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    Row(children:[Container(width:46,height:46,decoration:BoxDecoration(color:const Color(0xFFE3EEE7),borderRadius:BorderRadius.circular(15)),child:const Icon(Icons.fingerprint,color:Color(0xFF245C45),size:27)),const SizedBox(width:12),const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('MUZZLE ID',style:TextStyle(fontSize:11,letterSpacing:1.8,color:Color(0xFF658071),fontWeight:FontWeight.w800)),Text('Your cattle, identified.',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800))])),const Icon(Icons.more_horiz)]),
    const SizedBox(height:24),
    Container(padding:const EdgeInsets.all(22),decoration:BoxDecoration(borderRadius:BorderRadius.circular(26),gradient:const LinearGradient(colors:[Color(0xFF245C45),Color(0xFF39775A)],begin:Alignment.topLeft,end:Alignment.bottomRight)),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
      const Text('OFFLINE BIOMETRIC SYSTEM',style:TextStyle(color:Color(0xFFC9E1D0),fontSize:10,fontWeight:FontWeight.w800,letterSpacing:1.4)),
      const SizedBox(height:18),const Text('Every cow has\na unique identity.',style:TextStyle(color:Colors.white,fontSize:28,height:1.12,fontWeight:FontWeight.w800)),
      const SizedBox(height:10),const Text('Recognize cattle through their natural muzzle patterns — directly on your phone.',style:TextStyle(color:Colors.white70,height:1.45)),
      const SizedBox(height:20),FilledButton.icon(onPressed:identify,style:FilledButton.styleFrom(backgroundColor:Colors.white,foregroundColor:const Color(0xFF245C45)),icon:const Icon(Icons.center_focus_strong),label:const Text('Identify a cow')),
    ])),
    const SizedBox(height:24),const Text('Herd overview',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800)),const SizedBox(height:12),
    Row(children:[Expanded(child:_Stat(value:'$count',label:'Registered',icon:Icons.pets)),const SizedBox(width:10),const Expanded(child:_Stat(value:'0',label:'AI enrolled',icon:Icons.fingerprint)),const SizedBox(width:10),const Expanded(child:_Stat(value:'Offline',label:'Processing',icon:Icons.wifi_off))]),
    const SizedBox(height:24),Row(mainAxisAlignment:MainAxisAlignment.spaceBetween,children:[const Text('Quick actions',style:TextStyle(fontSize:19,fontWeight:FontWeight.w800)),TextButton(onPressed:add,child:const Text('Add cow'))]),
    Row(children:[Expanded(child:_Action(icon:Icons.add_a_photo_outlined,title:'Enroll cow',subtitle:'Create a profile',onTap:add)),const SizedBox(width:12),Expanded(child:_Action(icon:Icons.manage_search,title:'Find cow',subtitle:'Scan a muzzle',onTap:identify))]),
    const SizedBox(height:22),const _Info(text:'The interface is ready, but the trained AI models are not connected yet. The next step is training and installing the muzzle recognition model.'),
  ]);
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value,required this.label,required this.icon});
  final String value,label;final IconData icon;
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(12),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(17),border:Border.all(color:const Color(0xFFE8ECE7))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:const Color(0xFF39775A)),const SizedBox(height:10),Text(value,style:const TextStyle(fontWeight:FontWeight.w800,fontSize:17)),Text(label,style:const TextStyle(color:Colors.black54,fontSize:10))]));
}
class _Action extends StatelessWidget {
  const _Action({required this.icon,required this.title,required this.subtitle,required this.onTap});
  final IconData icon;final String title,subtitle;final VoidCallback onTap;
  @override Widget build(BuildContext context)=>InkWell(onTap:onTap,borderRadius:BorderRadius.circular(18),child:Ink(padding:const EdgeInsets.all(16),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18),border:Border.all(color:const Color(0xFFE8ECE7))),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Icon(icon,color:const Color(0xFF245C45)),const SizedBox(height:12),Text(title,style:const TextStyle(fontWeight:FontWeight.w800)),const SizedBox(height:4),Text(subtitle,style:const TextStyle(color:Colors.black54,fontSize:11))])));
}

class IdentifyScreen extends StatefulWidget { const IdentifyScreen({super.key}); @override State<IdentifyScreen> createState()=>_IdentifyScreenState(); }
class _IdentifyScreenState extends State<IdentifyScreen> {
  final picker=ImagePicker();XFile? photo;bool busy=false;
  Future<void> pick(ImageSource source)async{
    setState(()=>busy=true);
    try{final f=await picker.pickImage(source:source,imageQuality:92,maxWidth:1600);if(f!=null&&mounted)setState(()=>photo=f);}
    catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Could not open image: $e')));}
    finally{if(mounted)setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    const Text('Identify cow',style:TextStyle(fontSize:27,fontWeight:FontWeight.w800)),const SizedBox(height:6),const Text('Take a clear photo of the muzzle.',style:TextStyle(color:Colors.black54)),const SizedBox(height:22),
    Container(height:300,clipBehavior:Clip.antiAlias,decoration:BoxDecoration(color:const Color(0xFFE9EEE9),borderRadius:BorderRadius.circular(24)),child:photo==null?const Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(Icons.camera_alt_outlined,size:48,color:Color(0xFF47765D)),SizedBox(height:14),Text('Muzzle photo preview'),SizedBox(height:5),Text('Center the nose and keep it in focus',style:TextStyle(color:Colors.black54,fontSize:12))]):Stack(fit:StackFit.expand,children:[Image.file(File(photo!.path),fit:BoxFit.cover),Positioned(right:8,top:8,child:IconButton.filledTonal(onPressed:()=>setState(()=>photo=null),icon:const Icon(Icons.close)))])),
    const SizedBox(height:16),Row(children:[Expanded(child:OutlinedButton.icon(onPressed:busy?null:()=>pick(ImageSource.camera),icon:const Icon(Icons.camera_alt_outlined),label:const Text('Camera'))),const SizedBox(width:10),Expanded(child:OutlinedButton.icon(onPressed:busy?null:()=>pick(ImageSource.gallery),icon:const Icon(Icons.photo_library_outlined),label:const Text('Gallery')))]),
    const SizedBox(height:14),FilledButton.icon(onPressed:photo==null?null:()=>showDialog<void>(context:context,builder:(ctx)=>AlertDialog(title:const Text('AI model not installed'),content:const Text('Photo selection works, but recognition is disabled until the trained muzzle detector and embedding model are exported and integrated.'),actions:[FilledButton(onPressed:()=>Navigator.pop(ctx),child:const Text('OK'))])),icon:const Icon(Icons.fingerprint),label:const Text('Analyze muzzle'),style:FilledButton.styleFrom(padding:const EdgeInsets.symmetric(vertical:15))),
    const SizedBox(height:14),const _Info(text:'Camera and gallery selection are connected. Recognition will be activated after the trained models are added.'),
  ]);
}

class HerdScreen extends StatelessWidget {
  const HerdScreen({super.key,required this.cows,required this.add});final List<Cow> cows;final VoidCallback add;
  @override Widget build(BuildContext context)=>ListView(padding:const EdgeInsets.all(20),children:[
    Row(children:[const Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text('My cows',style:TextStyle(fontSize:27,fontWeight:FontWeight.w800)),Text('Your registered herd',style:TextStyle(color:Colors.black54))])),FilledButton.icon(onPressed:add,icon:const Icon(Icons.add),label:const Text('Add'))]),
    const SizedBox(height:20),...cows.map((cow)=>Container(margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:Colors.white,borderRadius:BorderRadius.circular(18)),child:Row(children:[const CircleAvatar(backgroundColor:Color(0xFFE5EFE8),child:Icon(Icons.pets,color:Color(0xFF245C45))),const SizedBox(width:12),Expanded(child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[Text(cow.name,style:const TextStyle(fontWeight:FontWeight.w800)),Text('${cow.id} • ${cow.breed}',style:const TextStyle(color:Colors.black54,fontSize:11))])),const Icon(Icons.chevron_right,color:Colors.black38)]))),
    const SizedBox(height:8),const _Info(text:'Prototype records are currently kept in memory. SQLite persistence and muzzle-template enrollment are the next step.'),
  ]);
}
class _Info extends StatelessWidget {
  const _Info({required this.text});final String text;
  @override Widget build(BuildContext context)=>Container(padding:const EdgeInsets.all(14),decoration:BoxDecoration(color:const Color(0xFFFFF3DE),borderRadius:BorderRadius.circular(16)),child:Row(crossAxisAlignment:CrossAxisAlignment.start,children:[const Icon(Icons.info_outline,color:Color(0xFF9A671D),size:19),const SizedBox(width:10),Expanded(child:Text(text,style:const TextStyle(color:Color(0xFF765522),height:1.45,fontSize:12)))]));
}
