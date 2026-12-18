import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Plasma extends ConsumerStatefulWidget {
  const Plasma({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _PlasmaState();
}

final fakeData = [
  {'cutList': 'Cut List 1', 'programList': 'Program List 1'},
  {'cutList': 'Cut List 2', 'programList': 'Program List 2'},
  {'cutList': 'Cut List 3', 'programList': 'Program List 3'},
];

class _PlasmaState extends ConsumerState<Plasma> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cutting Center')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.3,
                child: Expanded(
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text('Cut List', style: TextStyle(fontSize: 21)),
                      ),
                      Expanded(
                        child: Center(child: Text('Your All Caught Up!')),
                      ),
                    ],
                  ),
                ),
              ),
              Text('Program List'),
            ],
          ),
        ),
      ),
    );
  }
}
