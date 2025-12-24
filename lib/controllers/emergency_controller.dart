import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

class EmergencyContact {
  final String id;
  final String contactName;
  final String phoneNumber;
  final String? relationship;
  final bool isPrimary;

  EmergencyContact({
    required this.id,
    required this.contactName,
    required this.phoneNumber,
    this.relationship,
    required this.isPrimary,
  });

  factory EmergencyContact.fromMap(Map<String, dynamic> map) {
    return EmergencyContact(
      id: map['id'] as String,
      contactName: map['contact_name'] as String,
      phoneNumber: map['phone_number'] as String,
      relationship: map['relationship'] as String?,
      isPrimary: map['is_primary'] as bool? ?? false,
    );
  }
}

class EmergencyController {
  final supabase = Supabase.instance.client;
  late void Function(void Function()) _setState;

  List<EmergencyContact> contacts = [];
  bool isLoading = false;

  void init(void Function(void Function()) setState) {
    _setState = setState;
    fetchContacts();
  }

  Future<void> fetchContacts() async {
    _setState(() => isLoading = true);
    try {
      final userId = supabase.auth.currentUser!.id; // pastikan user sudah login
      final res = await supabase
          .from('emergency_contacts') // ganti kalau nama tabel beda
          .select()
          .eq('user_id', userId)
          .order('created_at');

      contacts = (res as List)
          .map((e) => EmergencyContact.fromMap(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('Error fetch contacts: $e');
    } finally {
      _setState(() => isLoading = false);
    }
  }

  Future<void> addContact({
    required String name,
    required String phone,
    String? relationship,
    bool isPrimary = false,
  }) async {
    try {
      final userId = supabase.auth.currentUser!.id;
      final res = await supabase.from('emergency_contacts').insert({
        'user_id': userId,
        'contact_name': name,
        'phone_number': phone,
        'relationship': relationship,
        'is_primary': isPrimary,
      }).select().single();

      contacts.add(EmergencyContact.fromMap(res));
      _setState(() {});
    } catch (e) {
      debugPrint('Error add contact: $e');
    }
  }

  Future<void> deleteContact(String id) async {
    try {
      await supabase
          .from('emergency_contacts')
          .delete()
          .eq('id', id);
      contacts.removeWhere((c) => c.id == id);
      _setState(() {});
    } catch (e) {
      debugPrint('Error delete contact: $e');
    }
  }

  Future<void> callContact(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
