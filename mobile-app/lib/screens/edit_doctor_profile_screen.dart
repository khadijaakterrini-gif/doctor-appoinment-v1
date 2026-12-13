import 'package:flutter/material.dart';
import '../services/api_service.dart';

class EditDoctorProfileScreen extends StatefulWidget {
  final Map<String, dynamic> profile;
  const EditDoctorProfileScreen({super.key, required this.profile});

  @override
  State<EditDoctorProfileScreen> createState() => _EditDoctorProfileScreenState();
}

class _EditDoctorProfileScreenState extends State<EditDoctorProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _specialty;
  late final TextEditingController _phone;
  late final TextEditingController _licenseNumber;
  late final TextEditingController _experienceYears;
  late final TextEditingController _bio;
  late final TextEditingController _consultationFee;
  late final TextEditingController _location;
  late final TextEditingController _hospital;
  late final TextEditingController _area;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.profile;
    _name = TextEditingController(text: p['name'] ?? '');
    _specialty = TextEditingController(text: p['specialty'] ?? '');
    _phone = TextEditingController(text: p['phone'] ?? '');
    _licenseNumber = TextEditingController(text: p['licenseNumber'] ?? '');
    _experienceYears = TextEditingController(text: p['experienceYears']?.toString() ?? '');
    _bio = TextEditingController(text: p['bio'] ?? '');
    _consultationFee = TextEditingController(text: p['consultationFee']?.toString() ?? '');
    _location = TextEditingController(text: p['location'] ?? '');
    _hospital = TextEditingController(text: p['hospital'] ?? '');
    _area = TextEditingController(text: p['area'] ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _specialty.dispose();
    _phone.dispose();
    _licenseNumber.dispose();
    _experienceYears.dispose();
    _bio.dispose();
    _consultationFee.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ApiService.updateDoctorProfile({
        'name': _name.text,
        'specialty': _specialty.text,
        'phone': _phone.text,
        'licenseNumber': _licenseNumber.text,
        'experienceYears': int.tryParse(_experienceYears.text),
        'bio': _bio.text,
        'consultationFee': double.tryParse(_consultationFee.text),
        'location': _location.text,
        'hospital': _hospital.text,
        'area': _area.text,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
                validator: (v) => v!.isEmpty ? 'Name is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _specialty,
                decoration: const InputDecoration(
                  labelText: 'Specialty',
                  prefixIcon: Icon(Icons.local_hospital_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phone,
                decoration: const InputDecoration(labelText: 'Phone', prefixIcon: Icon(Icons.phone_outlined)),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _licenseNumber,
                decoration: const InputDecoration(
                  labelText: 'License Number',
                  prefixIcon: Icon(Icons.badge_outlined),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _experienceYears,
                decoration: const InputDecoration(
                  labelText: 'Years of Experience',
                  prefixIcon: Icon(Icons.work_outline),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _consultationFee,
                decoration: const InputDecoration(
                  labelText: 'Consultation Fee',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _bio,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Bio',
                  hintText: 'Tell patients about your experience and expertise...',
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _location,
                decoration: const InputDecoration(
                  labelText: 'Clinic / Practice Location',
                  hintText: 'e.g. Dhaka, Bangladesh',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: _saving
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                        onPressed: _save,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                        child: const Text('Save Changes', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
