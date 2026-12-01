import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/user.dart';

import 'pages/home_page.dart';

void main() {
  // wrap the entire main app in our ChangeNotifierProvider (from provider library)
  // to provide access to our stateful User instance in any widget lower down in the tree
  
  // to clarify: this REPLACES the need for e.g. context/user_notifier.dart completely
  // and generates those notifiers internally, on the fly, and type-inferred
  runApp(
    ChangeNotifierProvider(
      // this is a valid way to create a type-inferred, 'gossip-enabled' instance of data with this library,
      // but I'm creating User('Jane', 'Doe') here using this method just to have some intiial data (like I had before).
      create: (context) => User('Jane', 'Doe'),  // param 1: add instance to context & infer type for notifier
      child: const MainApp(),
    ),
  );
  // basically, I just wrapped the entire app in a context provider for User without having to write a notifier
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: HomePage(),
        ),
      ),
    );
  }
}
