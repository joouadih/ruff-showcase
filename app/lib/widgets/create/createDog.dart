import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ruff/colors.dart';
import 'package:ruff/controllers/auth_controller.dart';
import 'package:ruff/https/dogRequests.dart';
import 'package:ruff/widgets/utils/AttributeChip.dart';
import 'package:provider/provider.dart';
import 'package:ruff/services/image_classification_helper.dart';
import 'package:image/image.dart' as img;

class CreateDogPage extends StatefulWidget {
  const CreateDogPage({super.key});

  @override
  State<CreateDogPage> createState() => _CreateDogPageState();
}

class _CreateDogPageState extends State<CreateDogPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _raceController = TextEditingController();
  final TextEditingController _attributesController = TextEditingController();

  File? _profileImage;
  bool _loading = false;

  final ImagePicker _picker = ImagePicker();
  final classifier = ImageClassificationHelper();

  final List<String> _attributeChips = [];

  // NEW STATE
  bool _checkingDog = false;
  bool? _isDog;

  @override
  void initState() {
    super.initState();
    _attributesController.addListener(_onAttributeChanged);
    classifier.initHelper(); // init classifier once
  }

  @override
  void dispose() {
    _attributesController.removeListener(_onAttributeChanged);
    _nameController.dispose();
    _raceController.dispose();
    _attributesController.dispose();
    classifier.close();
    super.dispose();
  }

  void _onAttributeChanged() {
    final text = _attributesController.text;
    if (text.endsWith(' ')) {
      final attribute = text.trim();
      if (attribute.isNotEmpty) {
        setState(() {
          _attributeChips.add(attribute);
          _attributesController.clear();
        });
      }
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
    );
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
        _checkingDog = true;
        _isDog = null;
      });

      // Run inference
      final raw = await pickedFile.readAsBytes();
      final decoded = img.decodeImage(raw);
      if (decoded != null) {
        final result = await classifier.isDogImage(decoded);
        if (!mounted) return;

        setState(() {
          _checkingDog = false;
          _isDog = result;
        });

        if (!result) {
          _showNoDogDialog();
        }
      }
    }
  }

  void _showNoDogDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("No Dog Detected"),
        content: const Text("Please upload a picture of a dog."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> _submitDog() async {
    if (!_formKey.currentState!.validate() || _profileImage == null) return;

    final token = context.read<AuthController>().token;

    setState(() => _loading = true);

    final List<String> attributes = [];

    attributes.addAll(_attributeChips);

    try {
      final response = await DogRequest.createDog(
        name: _nameController.text,
        breed: _raceController.text.trim(),
        attributes: attributes,
        profileImage: _profileImage!,
        token: token!,
      );

      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dog created successfully!')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${response.body}')));
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _loading = false);
    }
  }

  void _removeChip(String value) {
    setState(() {
      _attributeChips.remove(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Profile Image Picker
              GestureDetector(
                onTap: _pickImage,
                child: _profileImage == null
                    ? Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: RuffColors.furnado,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.add_a_photo, size: 50),
                      )
                    : Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.file(
                              _profileImage!,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          // Blur overlay if checking
                          if (_checkingDog)
                            Positioned.fill(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(16),
                                child: BackdropFilter(
                                  filter: ImageFilter.blur(
                                    sigmaX: 4,
                                    sigmaY: 4,
                                  ),
                                  child: Container(color: Colors.black26),
                                ),
                              ),
                            ),
                          // Loading spinner in corner
                          if (_checkingDog)
                            Positioned(
                              top: 12,
                              right: 12,
                              child: SizedBox(
                                width: 28,
                                height: 28,
                                child: CircularProgressIndicator(
                                  color: RuffColors.muddyPaws,
                                  strokeWidth: 3,
                                ),
                              ),
                            ),
                          // Green check if dog detected
                          if (!_checkingDog && _isDog == true)
                            const Positioned(
                              top: 12,
                              right: 12,
                              child: Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 28,
                              ),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: 16),

              // Dog Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(),
                ),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Enter dog name' : null,
              ),
              const SizedBox(height: 16),

              // Race
              TextFormField(
                controller: _raceController,
                decoration: const InputDecoration(
                  labelText: 'Breed',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Attributes input
              TextFormField(
                controller: _attributesController,
                decoration: const InputDecoration(
                  labelText: 'Attributes',
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  // If last character is a space
                  if (val.endsWith(' ')) {
                    final attribute = val.trim();
                    if (attribute.isNotEmpty) {
                      setState(() {
                        _attributeChips.add(attribute); // add chip
                        _attributesController.clear(); // clear field
                      });
                    }
                  }
                },
              ),

              const SizedBox(height: 16),

              // Attribute chips preview
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  if (_raceController.text.isNotEmpty)
                    AttributeChip(
                      label: 'Race: ${_raceController.text.trim()}',
                    ),
                  ..._attributeChips
                      .map(
                        (e) => GestureDetector(
                          onTap: () => _removeChip(e),
                          child: AttributeChip(label: e),
                        ),
                      )
                      ,
                ],
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _loading ? null : _submitDog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: RuffColors.muddyPaws,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 85,
                    vertical: 12,
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: RuffColors.furnado,
                          strokeWidth: 2,
                        ),
                      )
                    : const Text(
                        'Create',
                        style: TextStyle(
                          color: RuffColors.furnado,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
