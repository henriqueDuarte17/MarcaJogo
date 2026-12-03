import 'package:flutter/material.dart';

/// Ecrã temporário para os ecrãs que ainda não estão feitos.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$title\n(em construção)', textAlign: TextAlign.center),
      ),
    );
  }
}
