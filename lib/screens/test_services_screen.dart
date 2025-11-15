import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/diary_provider.dart';
import '../config/constants.dart';

class TestServicesScreen extends StatefulWidget {
  const TestServicesScreen({super.key});

  @override
  State<TestServicesScreen> createState() => _TestServicesScreenState();
}

class _TestServicesScreenState extends State<TestServicesScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch entries on load
    Future.microtask(() {
      context.read<DiaryProvider>().fetchEntries();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Services'),
      ),
      body: Consumer<DiaryProvider>(
        builder: (context, diaryProvider, _) {
          if (diaryProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (diaryProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    diaryProvider.errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      diaryProvider.fetchEntries();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (diaryProvider.entries.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No entries yet',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Services are working! ✅',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(AppConstants.paddingMedium),
            itemCount: diaryProvider.entries.length,
            itemBuilder: (context, index) {
              final entry = diaryProvider.entries[index];
              return Card(
                margin: const EdgeInsets.only(
                  bottom: AppConstants.paddingMedium,
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundImage: NetworkImage(entry.imageUrl),
                  ),
                  title: Text(entry.note ?? 'No note'),
                  subtitle: Text(
                    '${entry.userDisplayName} • ${entry.entryDate.toString().split(' ')[0]}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}