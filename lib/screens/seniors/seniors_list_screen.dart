import 'package:flutter/material.dart';

import 'archived_seniors_screen.dart';
import '../../models/senior.dart';
import '../../services/firestore_service.dart';
import 'add_senior_screen.dart';

import 'senior_profile_screen.dart';

class SeniorsListScreen extends StatefulWidget {
  const SeniorsListScreen({super.key});

  @override
  State<SeniorsListScreen> createState() => _SeniorsListScreenState();
}

class _SeniorsListScreenState extends State<SeniorsListScreen> {
  final FirestoreService _service = FirestoreService();
  final TextEditingController _searchController = TextEditingController();

  late final Stream<List<Senior>> _seniorsStream;

  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _seniorsStream = _service.watchMySeniors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openAddSenior() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddSeniorScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F5),

      appBar: AppBar(
        title: const Text('My Seniors'),
        backgroundColor: const Color(0xFFF6F8F5),
        actions: [
          IconButton(
            tooltip: 'Archived Seniors',
            icon: const Icon(Icons.archive_outlined),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const ArchivedSeniorsScreen(),
                ),
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddSenior,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Senior'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Search senior profiles',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Senior>>(
              stream: _seniorsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Unable to load senior profiles:\n${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final seniors = snapshot.data!
                    .where(
                      (senior) =>
                          senior.name.toLowerCase().contains(_searchQuery),
                    )
                    .toList();

                if (seniors.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.elderly_outlined,
                          size: 64,
                          color: Color(0xFF0F766E),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty
                              ? 'No senior profiles yet'
                              : 'No matching seniors found',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isEmpty
                              ? 'Tap Add Senior to create your first profile.'
                              : 'Try searching with another name.',
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                  itemCount: seniors.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final senior = seniors[index];

                    return Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFD6EEE9),
                          child: Icon(Icons.person, color: Color(0xFF0F766E)),
                        ),
                        title: Text(
                          senior.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          senior.birthYear == null
                              ? 'Senior profile'
                              : 'Born in ${senior.birthYear}',
                        ),
                        trailing: const Icon(Icons.chevron_right),

                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  SeniorProfileScreen(senior: senior),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
