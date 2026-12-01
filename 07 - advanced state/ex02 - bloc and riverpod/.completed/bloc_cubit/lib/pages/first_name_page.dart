import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:week_08_state_test/state/user_cubit.dart';

import '../models/user.dart';

class FirstNamePage extends StatelessWidget {
  const FirstNamePage({super.key});

  @override
  Widget build(BuildContext context) {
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
            // Replaced ListenableBuilder with BlocBuilder
            BlocBuilder<UserCubit, UserState>(
              builder: (context, state) => Text(
                  'User name: ${state.user.firstName} ${state.user.lastName}'),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        // Access the user state to emit the appropriate event
        onPressed: () {
          User user = context.read<UserCubit>().state.user;
          user.firstName = 'UpdatedFirstName';
          context.read<UserCubit>().updatedUser(user);
        },
        child: const Icon(Icons.update),
      ),
    );
  }
}
