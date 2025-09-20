class Unite {
   String? id;
   String? code;
   String? compagny_id;
   String? name;
   int? synchronise;

   Unite({required this.id, required this.compagny_id, required this.code, required this.name, required this.synchronise});

   Map<String,dynamic> toMap(){
    return {
      'id':id,'compagny_id':compagny_id,'code':code,'name':name,'synchronise':synchronise
    };
   }
  
}