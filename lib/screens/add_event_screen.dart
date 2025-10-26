import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:my_event_planner/services/file_storage_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/event_provider.dart';
import '../models/event_model.dart';
import '../widgets/video_preview_widget.dart';

class AddEventScreen extends StatefulWidget {
  final Event? event;

  const AddEventScreen({super.key, this.event});

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  Uint8List? _webImageBytes;
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _videoUrlController = TextEditingController();

  final FileStorageService _fileStorageService = FileStorageService();

  String _selectedCategory = 'Seminar';
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String? _imagePath;
  String? _tempImagePath;
  bool _isSaving = false;

  final List<String> _categories = ['Seminar', 'Umum', 'Tugas Kampus'];

  @override
  void initState() {
    super.initState();
    if (widget.event != null) {
      final e = widget.event!;
      _titleController.text = e.title;
      _descriptionController.text = e.description;
      _videoUrlController.text = e.videoUrl ?? '';
      _selectedCategory = e.category;
      _selectedDate = e.date;
      _selectedTime = e.time;
      _imagePath = e.imagePath;

      if (kIsWeb &&
          _imagePath != null &&
          _imagePath!.startsWith('data:image')) {
        try {
          final base64String = _imagePath!.split(',')[1];
          _webImageBytes = base64Decode(base64String);
        } catch (_) {}
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF7E57C2)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF7E57C2)),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  Future<void> _pickImage() async {
    final ImageSource? source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Pilih Sumber Gambar',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: Color(0xFF7E57C2)),
                title: const Text('Ambil dari Kamera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading:
                    const Icon(Icons.photo_library, color: Color(0xFFBA68C8)),
                title: const Text('Pilih dari Galeri'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );

    if (source == null) return;

    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          _webImageBytes = bytes;
          _tempImagePath = 'new_image';
        });
      } else {
        setState(() {
          _tempImagePath = pickedFile.path;
          _webImageBytes = null;
        });
      }
    }
  }

  Future<void> _saveEvent() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      String? finalImagePath = _imagePath;

      if (_tempImagePath != null) {
        if (kIsWeb && _webImageBytes != null) {
          final base64String = base64Encode(_webImageBytes!);
          finalImagePath = 'data:image/jpeg;base64,$base64String';
        } else if (!kIsWeb) {
          finalImagePath = await _fileStorageService.saveImage(_tempImagePath!);
        }
      }

      final event = Event(
        id: widget.event?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text,
        category: _selectedCategory,
        date: _selectedDate,
        time: _selectedTime,
        description: _descriptionController.text,
        imagePath: finalImagePath,
        videoUrl:
            _videoUrlController.text.isEmpty ? null : _videoUrlController.text,
      );

      final provider = Provider.of<EventProvider>(context, listen: false);
      widget.event == null
          ? await provider.addEvent(event)
          : await provider.updateEvent(event);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.event == null
                ? 'Event berhasil ditambahkan!'
                : 'Event berhasil diperbarui!'),
            backgroundColor: const Color(0xFF7E57C2),
          ),
        );
      }

      Navigator.pop(context);
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F2FB),
      appBar: AppBar(
        title: Text(widget.event == null ? 'Tambah Event' : 'Edit Event'),
        backgroundColor: const Color(0xFF7E57C2),
        centerTitle: true,
        elevation: 4,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  _buildTextField(
                    controller: _titleController,
                    label: 'Judul Event',
                    icon: Icons.title,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    decoration: _inputDecoration('Kategori', Icons.category),
                    items: _categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedCategory = v!),
                  ),
                  const SizedBox(height: 16),
                  _buildPicker(
                    label: 'Tanggal',
                    value: DateFormat('dd MMMM yyyy').format(_selectedDate),
                    icon: Icons.calendar_today,
                    onTap: _pickDate,
                  ),
                  const SizedBox(height: 16),
                  _buildPicker(
                    label: 'Waktu',
                    value:
                        '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}',
                    icon: Icons.access_time,
                    onTap: _pickTime,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _descriptionController,
                    label: 'Deskripsi',
                    icon: Icons.description,
                    maxLines: 4,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _pickImage,
                    icon: const Icon(Icons.add_a_photo),
                    label: Text(
                      _imagePath == null && _tempImagePath == null
                          ? 'Tambah Gambar'
                          : 'Ganti Gambar',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFBA68C8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                  if (_webImageBytes != null || _imagePath != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _buildImagePreview(),
                      ),
                    ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _videoUrlController,
                    label: 'URL Video (opsional)',
                    icon: Icons.video_library,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _isSaving ? null : _saveEvent,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7E57C2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: _isSaving
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'SIMPAN EVENT',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF7E57C2)),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      decoration: _inputDecoration(label, icon),
      validator: (v) => v == null || v.isEmpty ? 'Harus diisi' : null,
    );
  }

  Widget _buildPicker({
    required String label,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: _inputDecoration(label, icon),
        child: Text(value),
      ),
    );
  }

  Widget _buildImagePreview() {
    if (kIsWeb) {
      if (_webImageBytes != null) {
        return Image.memory(_webImageBytes!, height: 200, fit: BoxFit.cover);
      } else if (_imagePath != null && _imagePath!.startsWith('data:image')) {
        final base64String = _imagePath!.split(',')[1];
        final bytes = base64Decode(base64String);
        return Image.memory(bytes, height: 200, fit: BoxFit.cover);
      }
    } else {
      final path = _tempImagePath ?? _imagePath;
      if (path != null) {
        return Image.file(File(path), height: 200, fit: BoxFit.cover);
      }
    }
    return Container(
      height: 200,
      color: Colors.purple[50],
      child: const Icon(Icons.image, size: 50, color: Colors.purple),
    );
  }
}
