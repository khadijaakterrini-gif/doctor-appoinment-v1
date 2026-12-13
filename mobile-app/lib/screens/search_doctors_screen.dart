import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import 'doctor_detail_screen.dart';

class SearchDoctorsScreen extends StatefulWidget {
  final String? initialQuery;
  final String? initialSpecialty;
  final String? initialArea;
  const SearchDoctorsScreen({
    super.key,
    this.initialQuery,
    this.initialSpecialty,
    this.initialArea,
  });

  @override
  State<SearchDoctorsScreen> createState() => _SearchDoctorsScreenState();
}

class _SearchDoctorsScreenState extends State<SearchDoctorsScreen> {
  final _searchController = TextEditingController();

  final List<String> _specialties = [
    'General Physician',
    'Medicine Specialist',
    'Cardiologist',
    'Neurologist',
    'Dermatologist',
    'Ophthalmologist',
    'ENT Specialist',
    'Orthopedic Specialist',
    'Gynecologist',
    'Pediatrician',
    'Dentist',
    'Psychiatrist',
    'Gastroenterologist',
    'Urologist',
  ];

  final List<String> _areas = [
    'Mirpur',
    'Uttara',
    'Dhanmondi',
    'Mohammadpur',
    'Gulshan',
    'Banani',
  ];

  String? _selectedSpecialty;
  String? _selectedArea;

  List<Doctor>? _doctors;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery ?? '';
    _selectedSpecialty = widget.initialSpecialty;
    _selectedArea = widget.initialArea;
    _search();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final results = await ApiService.searchDoctors(
        query: _searchController.text,
        specialty: _selectedSpecialty,
        area: _selectedArea,
      );
      if (mounted) {
        setState(() {
          _doctors = results;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Find a Doctor')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by doctor name or keyword...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _search();
                            },
                          ),
                  ),
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _search(),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: _selectedArea,
                        decoration: const InputDecoration(
                          hintText: 'All Areas',
                          prefixIcon: Icon(Icons.location_on_outlined, color: Color(0xFF0077B6)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('All Areas')),
                          ..._areas.map((a) => DropdownMenuItem<String?>(value: a, child: Text(a))),
                        ],
                        onChanged: (val) {
                          setState(() => _selectedArea = val);
                          _search();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String?>(
                        initialValue: _selectedSpecialty,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          hintText: 'All Specializations',
                          prefixIcon: Icon(Icons.medical_services_outlined, color: Color(0xFF00A896)),
                          contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                        ),
                        items: [
                          const DropdownMenuItem<String?>(value: null, child: Text('All Specializations')),
                          ..._specialties.map((s) => DropdownMenuItem<String?>(value: s, child: Text(s))),
                        ],
                        onChanged: (val) {
                          setState(() => _selectedSpecialty = val);
                          _search();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                _filterChip(null, 'All Specializations'),
                ..._specialties.map((s) => _filterChip(s, s)),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: _buildResults(),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String? value, String label) {
    final selected = _selectedSpecialty == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(fontSize: 12, color: selected ? Colors.white : Colors.black87)),
        selected: selected,
        onSelected: (_) {
          setState(() => _selectedSpecialty = value);
          _search();
        },
        selectedColor: const Color(0xFF0077B6),
        backgroundColor: Colors.grey.shade100,
      ),
    );
  }

  Widget _buildResults() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return Center(child: Text(_error!));
    if (_doctors == null || _doctors!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_outlined, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            const Text('No matching doctors found', style: TextStyle(color: Colors.black54, fontSize: 16)),
            const SizedBox(height: 4),
            const Text('Try changing your area or specialization filter', style: TextStyle(color: Colors.black38, fontSize: 12)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: _doctors!.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final doctor = _doctors![index];
        return _buildDoctorCard(context, doctor);
      },
    );
  }

  Widget _buildDoctorCard(BuildContext context, Doctor doctor) {
    final hospitalName = doctor.hospital ?? doctor.location ?? 'Clinic / Practice';
    final areaName = doctor.area ?? 'Dhaka';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DoctorDetailScreen(doctorId: doctor.userId)),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: const Color(0xFF0077B6).withValues(alpha: 0.1),
                    child: const Icon(Icons.person, color: Color(0xFF0077B6), size: 32),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Dr. ${doctor.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        const SizedBox(height: 2),
                        Text(
                          doctor.specialty ?? 'General Physician',
                          style: const TextStyle(color: Color(0xFF00A896), fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.local_hospital_outlined, size: 14, color: Colors.black54),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                hospitalName,
                                style: const TextStyle(color: Colors.black54, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF0077B6)),
                            const SizedBox(width: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0077B6).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                areaName,
                                style: const TextStyle(color: Color(0xFF0077B6), fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (doctor.consultationFee != null)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '৳${doctor.consultationFee!.toStringAsFixed(0)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0077B6), fontSize: 16),
                        ),
                        const Text('Fee', style: TextStyle(color: Colors.black38, fontSize: 11)),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.orange, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        doctor.rating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(${doctor.reviewCount} reviews)',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
                      ),
                    ],
                  ),
                  Text(
                    '${doctor.timeSlots.length} Available Slot(s)',
                    style: const TextStyle(fontSize: 12, color: Colors.teal, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
