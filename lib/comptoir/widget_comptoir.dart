
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:whataa/views/ticket/ticket.dart';

Widget showTicket(BuildContext context, Function ticket,Function setTicket){
  return Center(
                child: SizedBox(
                  width: MediaQuery.of(context).size.width / 3,
                  height: MediaQuery.of(context).size.width / 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 3,
                        height: MediaQuery.of(context).size.width / 2.2,
                        child: PdfPreview(
                          build:
                              (format) => ticket(),
                        ),
                      ),
                      const SizedBox(height: 10),
                      GestureDetector(
                        onTap: setTicket(),
                        child: MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            width: 120,
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.close, color: Colors.white),
                                Text(
                                  'Fermer',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
}