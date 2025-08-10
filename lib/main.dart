import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:paper/bloc/item_bloc.dart';

import 'data/item_repository.dart';
import 'screens/bloc_home_page.dart';
import 'screens/getx_home_page.dart'; // Required for GetX

void main() {
  // Initialize your ItemRepository once (it's a singleton in this example)
  final itemRepository = ItemRepository();

  // Run the app based on which state management method you want to test
  runApp(MyApp(itemRepository: itemRepository));
}

class MyApp extends StatelessWidget {
  final ItemRepository itemRepository;

  const MyApp({super.key, required this.itemRepository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter State Management Performance Test',
      theme: ThemeData(primarySwatch: Colors.blue, visualDensity: VisualDensity.adaptivePlatformDensity),
      // -------------------------------------------------------------
      // --- UNCOMMENT ONE OF THE FOLLOWING 'home' PROPERTIES FOR TESTING ---
      // -------------------------------------------------------------

      // // --- 1. For BLOC Test: ---
      // home: BlocProvider(
      //   create: (context) => ItemBloc(itemRepository: itemRepository),
      //   child: const BlocHomePage(stateManagementMethod: 'BLOC'),
      // ),

      // --- 2. For GetX Test: ---
      home: GetMaterialApp(
        // Use GetMaterialApp for GetRX specific features like routes, dialogs
        title: 'Flutter State Management Performance Test (GetX)',
        theme: ThemeData(
          primarySwatch: Colors.green, // Differentiate GetX UI
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: GetXHomePage(stateManagementMethod: 'GETX', itemRepository: itemRepository),
      ),
    );
  }
}
