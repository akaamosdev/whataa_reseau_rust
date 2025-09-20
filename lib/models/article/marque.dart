class Marque {
   String? id;
   String? compagny_id;
   String? code;
   String? name;
   int? synchronise;

   Marque({required this.id,required this.compagny_id, required this.code, required this.name, required this.synchronise});

   Map<String,dynamic> toMap(){
    return {
      'id':id,'compagny_id':compagny_id,'code':code,'name':name,'synchronise':synchronise
    };
   }
  
}