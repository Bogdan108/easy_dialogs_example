import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_easy_dialogs/flutter_easy_dialogs.dart';

void main() {
  runApp(MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: const HomePage(),
      builder: FlutterEasyDialogs.builder(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final Stream<String> _productStream;
  late final Stream<String> _notificationStream;
  StreamSubscription<String>? _productSubscription;
  StreamSubscription<String>? _notificationSubscription;

  @override
  void initState() {
    super.initState();

    // Stream emitting a new product every 3 seconds
    _productStream = Stream.periodic(
      const Duration(seconds: 3),
      (count) => 'Product #${count + 1} arrived!',
    );

    // Stream emitting a new notification every 2 seconds
    _notificationStream = Stream.periodic(
      const Duration(seconds: 2),
      (count) => 'Notification #${count + 1}',
    );

    // Listen for new products
    _productSubscription = _productStream.listen((product) {
      // Close all previously shown dialogs instantly
      FlutterEasyDialogs.hideWhere<EasyDialog>(
        (dialog) => true,
        instantly: true,
      );

      // Show new product dialog
      FlutterEasyDialogs.show(
        EasyDialog.positioned(
          id: EasyDialogPosition.bottom,
          position: EasyDialogPosition.center,
          decoration: const EasyDialogDecoration.combine([
            EasyDialogAnimation.blurBackground(),
          ]),
          autoHideDuration: null,
          content: AlertDialog(
            title: const Text('New Product'),
            content: Text(product),
            actions: [
              TextButton(
                onPressed:
                    () =>
                        FlutterEasyDialogs.hide(id: EasyDialogPosition.bottom),
                child: const Text('OK'),
              ),
            ],
          ),
        ),
      );
    });

    // Listen for new notification
    _notificationSubscription = _notificationStream.listen((notification) {
      FlutterEasyDialogs.show(
        EasyDialog.positioned(
          id: EasyDialogPosition.top,
          position: EasyDialogPosition.center,
          decoration: const EasyDialogDecoration.combine([
            EasyDialogAnimation.blurBackground(),
          ]),
          autoHideDuration: null,
          content: AlertDialog(
            title: const Text('New Notification'),
            content: Text(notification),
            actions: [
              TextButton(
                onPressed:
                    () => FlutterEasyDialogs.hide(id: EasyDialogPosition.top),
                child: const Text('OK'),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  void dispose() {
    _productSubscription?.cancel();
    _notificationSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: Text('Listening for streams...')),
    );
  }
}
