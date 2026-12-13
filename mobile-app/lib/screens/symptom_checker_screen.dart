import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/life_line_logo.dart';
import 'search_doctors_screen.dart';

class SymptomCheckerScreen extends StatefulWidget {
  const SymptomCheckerScreen({super.key});

  @override
  State<SymptomCheckerScreen> createState() => _SymptomCheckerScreenState();
}

class _SymptomCheckerScreenState extends State<SymptomCheckerScreen> {
  final TextEditingController _customSymptomController = TextEditingController();
  final Set<String> _selectedSymptoms = {};
  String _selectedArea = 'Mirpur';
  bool _analyzing = false;
  Map<String, dynamic>? _predictionResult;

  final List<String> _areas = [
    'Mirpur',
    'Uttara',
    'Dhanmondi',
    'Mohammadpur',
    'Gulshan',
    'Banani',
  ];

  final List<({String category, List<String> items})> _commonSymptoms = [
    (
      category: 'Head & Brain',
      items: ['Headache', 'Dizziness', 'Memory problem', 'Migraine', 'Numbness', 'Fainting', 'Confusion'],
    ),
    (
      category: 'Heart & Chest',
      items: ['Chest pain', 'Shortness of breath', 'Heart palpitations', 'High blood pressure', 'Irregular heartbeat'],
    ),
    (
      category: 'Skin & Hair',
      items: ['Skin rash', 'Itching', 'Redness', 'Acne', 'Eczema', 'Hair loss', 'Hives'],
    ),
    (
      category: 'Eyes & Vision',
      items: ['Blurred vision', 'Eye pain', 'Double vision', 'Red eyes', 'Eye strain', 'Dry eyes'],
    ),
    (
      category: 'Ear, Nose & Throat',
      items: ['Ear pain', 'Sore throat', 'Nasal congestion', 'Hearing loss', 'Sinus pressure', 'Ringing in ears'],
    ),
    (
      category: 'Bones & Joints',
      items: ['Joint pain', 'Knee pain', 'Back pain', 'Shoulder stiffness', 'Bone ache', 'Ligament strain'],
    ),
    (
      category: 'Stomach & Digestion',
      items: ['Stomach pain', 'Acid reflux', 'Heartburn', 'Bloating', 'Constipation', 'Diarrhea', 'Nausea'],
    ),
    (
      category: 'Dental & Mouth',
      items: ['Tooth pain', 'Gum swelling', 'Bleeding gums', 'Tooth sensitivity', 'Jaw pain'],
    ),
    (
      category: 'Kidney & Urinary',
      items: ['Kidney stone', 'Painful urination', 'Frequent urination', 'Blood in urine', 'Burning urination'],
    ),
    (
      category: 'Mental Health & Mood',
      items: ['Severe anxiety', 'Depression', 'Insomnia', 'Mood swings', 'Panic attacks', 'Chronic stress'],
    ),
  ];

  @override
  void dispose() {
    _customSymptomController.dispose();
    super.dispose();
  }

  Future<void> _analyzeSymptoms() async {
    final list = _selectedSymptoms.toList();
    if (_customSymptomController.text.trim().isNotEmpty) {
      list.addAll(_customSymptomController.text.trim().split(RegExp(r'[,;]')).map((e) => e.trim()));
    }

    if (list.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or enter at least one symptom.')),
      );
      return;
    }

    setState(() {
      _analyzing = true;
      _predictionResult = null;
    });

    try {
      final res = await ApiService.predictSpecialization(list);
      if (mounted) {
        setState(() {
          _predictionResult = res;
          _analyzing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ML Error: $e')));
        setState(() => _analyzing = false);
      }
    }
  }

  void _findDoctors() {
    final specialty = _predictionResult?['predictedSpecialty'] ?? 'General Physician';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SearchDoctorsScreen(
          initialSpecialty: specialty,
          initialArea: _selectedArea,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LifeLineLogo(size: 24, showText: false),
            SizedBox(width: 8),
            Text('AI Symptom Recommendation'),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0077B6), Color(0xFF00A896)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0077B6).withValues(alpha: 0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  Icon(Icons.psychology_outlined, color: Colors.white, size: 36),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Trained ML Doctor Finder',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Select your symptoms below to get an AI recommendation for the appropriate medical specialist.',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Select Symptoms',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap multiple symptoms that apply to you:',
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 12),

            ..._commonSymptoms.map((group) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 6),
                    child: Text(
                      group.category,
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: Color(0xFF0077B6)),
                    ),
                  ),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: group.items.map((symptom) {
                      final selected = _selectedSymptoms.contains(symptom);
                      return FilterChip(
                        label: Text(symptom),
                        selected: selected,
                        selectedColor: const Color(0xFF0077B6).withValues(alpha: 0.2),
                        checkmarkColor: const Color(0xFF0077B6),
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _selectedSymptoms.add(symptom);
                            } else {
                              _selectedSymptoms.remove(symptom);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                ],
              );
            }),

            const SizedBox(height: 12),
            TextField(
              controller: _customSymptomController,
              decoration: const InputDecoration(
                labelText: 'Other Symptoms (comma separated)',
                hintText: 'e.g. fever, dizziness, rash',
                prefixIcon: Icon(Icons.edit_note),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: _analyzing
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      onPressed: _analyzeSymptoms,
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text(
                        'ANALYZE SYMPTOMS WITH ML',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        backgroundColor: const Color(0xFF0077B6),
                      ),
                    ),
            ),

            if (_predictionResult != null) ...[
              const SizedBox(height: 28),
              _buildPredictionCard(),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPredictionCard() {
    final specialty = _predictionResult!['predictedSpecialty'] ?? 'General Physician';
    final confidence = (_predictionResult!['confidence'] ?? 0.0) as num;
    final matched = (_predictionResult!['matchedSymptoms'] as List?)?.cast<String>() ?? [];
    final disclaimer = _predictionResult!['disclaimer'] ?? '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.teal.shade50.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.teal.shade200, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.teal,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.medical_information, color: Colors.white, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ML Recommended Specialty', style: TextStyle(fontSize: 12, color: Colors.black54)),
                    Text(
                      specialty,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.teal),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.teal.shade100,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(confidence * 100).toStringAsFixed(0)}% Match',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal, fontSize: 12),
                ),
              ),
            ],
          ),
          if (matched.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text('Matched Symptom Indicators:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: matched.map((m) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.teal.shade200),
                ),
                child: Text(m, style: const TextStyle(fontSize: 11, color: Colors.teal)),
              )).toList(),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 16, color: Colors.orange),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    disclaimer,
                    style: const TextStyle(fontSize: 11, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 12),

          const Text(
            'Select Preferred Area in Dhaka:',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _selectedArea,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.location_on_outlined, color: Color(0xFF0077B6)),
              contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
            items: _areas.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
            onChanged: (val) {
              if (val != null) setState(() => _selectedArea = val);
            },
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _findDoctors,
              icon: const Icon(Icons.search),
              label: Text('SHOW AVAILABLE $specialty.toUpperCase() IN $_selectedArea.toUpperCase()'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                backgroundColor: Colors.teal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
