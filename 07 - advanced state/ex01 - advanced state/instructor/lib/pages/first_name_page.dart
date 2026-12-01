import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/user.dart'; // I need to import the model in any widget file that handles its data
                              // so that I can pass the type

class FirstNamePage extends StatelessWidget {
  const FirstNamePage({super.key});

  @override
  Widget build(BuildContext context) {
    // I just wrap the element tree in a consumer widget
    // and return what I had before as the builder.
    // (context, user, child) are just positional parameters for the builder function,
    // where {user} is being delivered programmatically by the ChangeNotifierProvider on the other end (see: main.dart)
    return Consumer<User>(
      builder: (context, user, child) =>    
        Scaffold(
          appBar: AppBar(
            title: const Text('First Name Page'),
          ),
          body: Center(
            child: Column(
              children: <Widget>[
                SizedBox(
                  height: 24.0,
                ),
                // ListenableBuilder takes some ChangeNotifier instance, and automatically rebuilds/rerenders anytime instance's data changes
                ListenableBuilder(
                  listenable: user,  // the class instance that a) holds your data, b) is extended from ChangeNotifier, c) fires notifyListeners() in setters for data we care about re-rendering off of 
                  builder: (BuildContext context, Widget? child) => 
                    Text('User name: ${user.firstName} ${user.lastName}')
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            // Update our user firs name here
            onPressed: () => user.firstName = "John",
            child: const Icon(Icons.update),
          ),
        ),
    );
  }
}
