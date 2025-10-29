import 'package:flutter/material.dart';

void msgScafold(BuildContext context,String msg)async{
  ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content:  Text(msg)));
}

void navCustom(BuildContext context,page)async{
  Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => page));
}