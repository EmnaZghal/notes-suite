import 'package:flutter/material.dart';

class NoteMenuDrawer extends StatelessWidget {
  final VoidCallback onGoInternal;
  final VoidCallback onGoPublic;
  final VoidCallback onGoShared;

  const NoteMenuDrawer({
    super.key,
    required this.onGoInternal,
    required this.onGoPublic,
    required this.onGoShared,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              margin: EdgeInsets.zero,
              child: Align(
                alignment: Alignment.bottomLeft,
                child: Text(
                  "Notes — Menu",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.folder),
              title: const Text("My Notes"),
              subtitle: const Text("Show all my notes"),
              onTap: () {
                Navigator.pop(context);
                onGoInternal();
              },
            ),
            ListTile(
              leading: const Icon(Icons.public),
              title: const Text("Public Notes"),
              subtitle: const Text("Search public notes"),
              onTap: () {
                Navigator.pop(context);
   
                Navigator.pushNamed(context, '/public-notes');

              },
            ),
            ListTile(
              leading: const Icon(Icons.group),
              title: const Text("Shared with Me"),
              subtitle: const Text("Notes SHARED"),
              onTap: () {
                Navigator.pop(context);
                onGoShared();
              },
            ),
          ],
        ),
      ),
    );
  }
}