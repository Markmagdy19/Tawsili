import"package:flutter/material.dart";
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tawsilii/presentation/School_bus/suscription_code_notifier.dart';


class SubscriptionCodeState {
  final bool isLoading;
  final bool isSuccess;
  final String? error;

  SubscriptionCodeState({this.isLoading = false, this.isSuccess = false, this.error});

  SubscriptionCodeState copyWith({
    bool? isLoading,
    bool? isSuccess,
    String? error,
  }) {
    return SubscriptionCodeState(
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      error: error,
    );
  }
}











class SubscriptionCodeScreen extends ConsumerWidget {
  final _codeController = TextEditingController();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(subscriptionCodeProvider);

    return Scaffold(
      appBar: AppBar(title: Text("Enter Subscription Code")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _codeController,
              decoration: InputDecoration(labelText: "Subscription Code"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                ref.read(subscriptionCodeProvider.notifier).onSubmit(_codeController.text, context);

              },
              child: state.isLoading ? CircularProgressIndicator() : Text("Submit"),
            ),
            if (state.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text(state.error!, style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ),
    );
  }
}
