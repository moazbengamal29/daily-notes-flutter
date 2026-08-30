import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final service = FirestoreService();
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  bool saving = false;

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  void message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> addNote() async {
    final title = titleController.text.trim();
    final content = contentController.text.trim();
    if (title.isEmpty || content.isEmpty) {
      message('من فضلك اكتب عنوان ومحتوى الملاحظة.');
      return;
    }
    setState(() => saving = true);
    try {
      await service.addNote(title: title, content: content);
      titleController.clear();
      contentController.clear();
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) message('حدث خطأ أثناء حفظ الملاحظة.');
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> deleteNote(String id) async {
    try {
      await service.deleteNote(id);
    } catch (_) {
      if (mounted) message('حدث خطأ أثناء حذف الملاحظة.');
    }
  }

  void openAddNote() {
    titleController.clear();
    contentController.clear();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('إضافة ملاحظة',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(controller: titleController,
              decoration: const InputDecoration(
                labelText: 'العنوان', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: contentController, maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'المحتوى', border: OutlineInputBorder())),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity,
              child: FilledButton(
                onPressed: saving ? null : addNote,
                child: saving
                    ? const SizedBox(height: 20, width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('حفظ الملاحظة'),
              )),
          ],
        ),
      ),
    );
  }

  String dateText(Timestamp? timestamp) {
    if (timestamp == null) return 'جارٍ الحفظ...';
    final d = timestamp.toDate();
    return '${d.day}/${d.month}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Notes')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddNote,
        icon: const Icon(Icons.add),
        label: const Text('ملاحظة جديدة'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.getNotes(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('حدث خطأ أثناء تحميل الملاحظات.'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return const Center(child: Text('لا توجد ملاحظات بعد.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, index) {
              final doc = docs[index];
              final data = doc.data();
              return Card(
                child: ListTile(
                  title: Text(data['title'] ?? '',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(dateText(data['createdAt'] as Timestamp?)),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => deleteNote(doc.id),
                  ),
                  onTap: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text(data['title'] ?? ''),
                      content: Text(data['content'] ?? ''),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('إغلاق'),
                        )
                      ],
                    ),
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
