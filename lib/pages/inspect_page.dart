import 'package:flutter/material.dart';

class InspectPage extends StatelessWidget {
  const InspectPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inspect'),
        backgroundColor: Colors.blue[900],
      ),
      body: const Center(
        child: Text('Inspect Page Content'),
      ),
    );
  }
}
