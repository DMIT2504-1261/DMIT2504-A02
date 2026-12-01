import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user.dart';

// Extend ConsumerWidget to get access to the provider ref
class FirstNamePage extends ConsumerWidget {
  const FirstNamePage({super.key});

  // Update build to include additional ref param
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use the ref to listen to changes to our user state
    final user = ref.watch(userProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('First Name Page'),
      ),
      body: Center(
        child: Column(
          children: <Widget>[
            const SizedBox(
              height: 24.0,
            ),
            // Replaced ListenableBuilder, no longer necessary
            Text('User name: ${user.firstName} ${user.lastName}'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // Update our user state
        onPressed: () {
          user.firstName = 'UpdateFirstName';
        },
        child: const Icon(Icons.update),
      ),
    );
  }
}
