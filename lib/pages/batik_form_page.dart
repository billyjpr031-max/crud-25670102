import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../app_session.dart';
import '../batik_colors.dart';
import '../database/batik_store.dart';
import '../models/batik.dart';
import '../widgets/batik_image.dart';

class BatikFormPage extends StatefulWidget {
  final Batik? batik;

  const BatikFormPage({super.key, this.batik});

  @override
  State<BatikFormPage> createState() => _BatikFormPageState();
}

class _BatikFormPageState extends State<BatikFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _origin = TextEditingController();
  final _technique = TextEditingController();
  final _fabric = TextEditingController();
  final _price = TextEditingController();
  final _description = TextEditingController();
  final _philosophy = TextEditingController();

  String _image = '';
  Uint8List? _imageBytes;
  bool _saving = false;
  bool _picking = false;

  bool get _editing => widget.batik != null;

  @override
  void initState() {
    super.initState();
    final batik = widget.batik;
    if (batik != null) {
      _name.text = batik.name;
      _origin.text = batik.origin;
      _technique.text = batik.technique;
      _fabric.text = batik.fabric;
      _price.text = batik.pricePerMeter.toString();
      _description.text = batik.description;
      _philosophy.text = batik.philosophy;
      _image = batik.image;
      _imageBytes = batik.imageBytes;
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _name, _origin, _technique, _fabric,
      _price, _description, _philosophy,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Batik _formData() => Batik(
    id: widget.batik?.id ?? 0,
    name: _name.text.trim(),
    origin: _origin.text.trim(),
    technique: _technique.text.trim(),
    fabric: _fabric.text.trim(),
    pricePerMeter: int.tryParse(_price.text.trim()) ?? 0,
    description: _description.text.trim(),
    philosophy: _philosophy.text.trim(),
    image: _image,
    imageBytes: _imageBytes,
  );

  Future<void> _pickImage() async {
    setState(() => _picking = true);
    try {
      final photo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1000,
        maxHeight: 1000,
        imageQuality: 80,
      );
      if (photo == null || !mounted) return;
      final bytes = await photo.readAsBytes();
      if (!mounted) return;
      if (bytes.length > 1024 * 1024) {
        _message('Foto terlalu besar. Pilih foto yang lebih kecil.');
        return;
      }
      setState(() {
        _image = '';
        _imageBytes = bytes;
      });
    } catch (_) {
      if (mounted) _message('Foto tidak dapat dipilih.');
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _save() async {
    if (_saving || _picking || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final data = _formData();
      if (_editing) {
        await BatikStore.update(data);
      } else {
        await BatikStore.add(data);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (_) {
      if (mounted) _message('Data gagal disimpan. Silakan coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    String? hint,
    int lines = 1,
    bool number = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: lines,
        textCapitalization: number ? TextCapitalization.none : TextCapitalization.sentences,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        inputFormatters: number ? [FilteringTextInputFormatter.digitsOnly] : null,
        enabled: !_saving,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          alignLabelWithHint: lines > 1,
          prefixIcon: Icon(icon, color: BatikColors.brown),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) return '$label wajib diisi';
          if (number && (int.tryParse(value.trim()) ?? 0) <= 0) {
            return 'Harga harus lebih dari 0';
          }
          return null;
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!AppSession.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Akses Ditolak')),
        body: const Center(child: Text('Halaman ini hanya untuk admin.')),
      );
    }
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_editing ? 'Edit Data Batik' : 'Tambah Data Batik'),
          backgroundColor: BatikColors.darkBrown,
          foregroundColor: Colors.white,
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Foto motif',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BatikImage(
                    batik: _formData(),
                    width: double.infinity,
                    height: 150,
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _saving || _picking ? null : _pickImage,
                        icon: const Icon(Icons.photo_library_outlined),
                        label: Text(_picking ? 'Memilih...' : 'Pilih foto'),
                      ),
                    ),
                    if (_image.isNotEmpty || _imageBytes != null)
                      IconButton(
                        tooltip: 'Hapus foto',
                        onPressed: _saving || _picking ? null : () {
                          setState(() {
                            _image = '';
                            _imageBytes = null;
                          });
                        },
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _field(_name, 'Nama batik', Icons.local_florist_outlined),
                _field(_origin, 'Daerah asal', Icons.place_outlined),
                _field(_technique, 'Teknik pembuatan', Icons.brush_outlined,
                    hint: 'Contoh: Tulis, cap, atau kombinasi'),
                _field(_fabric, 'Jenis kain', Icons.checkroom,
                    hint: 'Contoh: Katun primisima'),
                _field(_price, 'Harga per meter (Rp)', Icons.payments_outlined,
                    hint: 'Contoh: 85000', number: true),
                _field(_description, 'Deskripsi motif', Icons.notes, lines: 3),
                _field(_philosophy, 'Filosofi dan makna', Icons.auto_stories_outlined,
                    lines: 3),
                const SizedBox(height: 10),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _saving || _picking ? null : _save,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(_saving ? 'Menyimpan...' : 'Simpan data'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: BatikColors.brown,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
