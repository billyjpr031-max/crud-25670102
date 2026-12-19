import 'package:flutter/material.dart';
import '../app_session.dart';
import '../batik_colors.dart';
import '../database/batik_store.dart';
import '../models/batik.dart';
import '../widgets/batik_image.dart';
import 'batik_form_page.dart';

class ManageBatikPage extends StatefulWidget {
  const ManageBatikPage({super.key});

  @override
  State<ManageBatikPage> createState() => _ManageBatikPageState();
}

class _ManageBatikPageState extends State<ManageBatikPage> {
  bool _busy = false;

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _openForm([Batik? batik]) async {
    if (_busy) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => BatikFormPage(batik: batik)),
    );
    if (mounted && saved == true) {
      _message(batik == null ? 'Data batik berhasil ditambahkan.' : 'Data batik berhasil diperbarui.');
    }
  }

  Future<void> _delete(Batik batik) async {
    if (_busy) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus data batik?'),
        content: Text('Data ${batik.name} akan dihapus dari koleksi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    setState(() => _busy = true);
    try {
      await BatikStore.delete(batik.id);
      if (mounted) _message('Data batik berhasil dihapus.');
    } catch (_) {
      if (mounted) _message('Data gagal dihapus. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!AppSession.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Akses Ditolak')),
        body: const Center(child: Text('Halaman ini hanya untuk admin.')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Data Batik'),
        backgroundColor: BatikColors.darkBrown,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _busy ? null : () => _openForm(),
        backgroundColor: BatikColors.brown,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Batik'),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<Batik>>(
          valueListenable: batikNotifier,
          builder: (context, batiks, child) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Koleksi Motif Batik',
                        style: TextStyle(
                          color: BatikColors.darkBrown,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text('${batiks.length} motif tersimpan'),
                    ],
                  ),
                ),
                if (_busy) const LinearProgressIndicator(),
                Expanded(
                  child: batiks.isEmpty
                    ? const Center(child: Text('Belum ada data batik.'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                        itemCount: batiks.length,
                        itemBuilder: (context, index) {
                          final batik = batiks[batiks.length - index - 1];
                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: BatikImage(batik: batik, width: 82, height: 90),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(batik.name, style: const TextStyle(
                                          color: BatikColors.darkBrown,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        )),
                                        const SizedBox(height: 4),
                                        Text(batik.origin),
                                        Text(batik.priceText, style: const TextStyle(
                                          color: BatikColors.caramel,
                                          fontWeight: FontWeight.w600,
                                        )),
                                        Row(
                                          children: [
                                            IconButton(
                                              tooltip: 'Edit data',
                                              onPressed: _busy ? null : () => _openForm(batik),
                                              icon: const Icon(Icons.edit_outlined),
                                              color: BatikColors.brown,
                                            ),
                                            IconButton(
                                              tooltip: 'Hapus data',
                                              color: Colors.red.shade700,
                                              onPressed: _busy ? null : () => _delete(batik),
                                              icon: const Icon(Icons.delete_outline),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
