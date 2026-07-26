import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../models/audit_manager.dart';

class AdminAuditPage extends StatefulWidget {
  const AdminAuditPage({super.key});

  @override
  State<AdminAuditPage> createState() => _AdminAuditPageState();
}

class _AdminAuditPageState extends State<AdminAuditPage> {
  List<Map<String, dynamic>> _entries = [];
  String _filter = '';

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    setState(() {
      _entries = AuditManager.entries;
    });
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _entries.where((e) {
      if (_filter.isEmpty) return true;
      final f = _filter.toLowerCase();
      return (e['action']?.toString().toLowerCase() ?? '').contains(f) || (e['targetType']?.toString().toLowerCase() ?? '').contains(f) || (e['details']?.toString().toLowerCase() ?? '').contains(f);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Audit Log', style: TextStyle(color: Colors.black)),
        iconTheme: const IconThemeData(color: Colors.black),
        actions: [
          IconButton(
            onPressed: () async {
              // Export as CSV to clipboard
              if (_entries.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No audit entries to export')));
                return;
              }
              final buffer = StringBuffer();
              buffer.writeln('id,timestamp,action,targetType,targetId,performedBy,details');
              for (final e in _entries) {
                String escape(String? s) {
                  final str = s?.replaceAll('"', '""') ?? '';
                  return '"$str"';
                }
                buffer.writeln([
                  escape(e['id']?.toString()),
                  escape(e['timestamp']?.toString()),
                  escape(e['action']?.toString()),
                  escape(e['targetType']?.toString()),
                  escape(e['targetId']?.toString()),
                  escape(e['performedBy']?.toString()),
                  escape(e['details']?.toString()),
                ].join(','));
              }

              await Clipboard.setData(ClipboardData(text: buffer.toString()));
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Audit log copied to clipboard')));
            },
            icon: const Icon(CupertinoIcons.share),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(hintText: 'Filter by action, type or details'),
                onChanged: (v) => setState(() => _filter = v),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: filtered.isEmpty
                    ? Center(child: Text('No audit entries', style: TextStyle(color: Colors.black.withValues(alpha: 0.6))))
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final e = filtered[index];
                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${e['action']?.toString().toUpperCase() ?? ''} ${e['targetType'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 6),
                                Text(e['details']?.toString() ?? ''),
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('By: ${e['performedBy'] ?? ''}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                    Text(e['timestamp']?.toString() ?? '', style: const TextStyle(fontSize: 12, color: Colors.black45)),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    await AuditManager.clear();
                    _reload();
                  },
                  child: const Text('Clear Audit Log'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
