import 'package:flutter/material.dart';
import 'package:healthconnect_front/app_menu.dart';


class MainScaffold extends StatelessWidget {
  final Widget body;
  

  const MainScaffold({
    super.key,
    required this.body,
 
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
      ),
      drawer: const AppMenu(), 
      body: body,
    );
  }
}
