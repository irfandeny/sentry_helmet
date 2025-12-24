import 'package:flutter/material.dart';
import '../controllers/emergency_controller.dart';

class EmergencyPage extends StatefulWidget {
  const EmergencyPage({Key? key}) : super(key: key);

  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage> {
  final EmergencyController _controller = EmergencyController();

  @override
  void initState() {
    super.initState();
    _controller.init(setState);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF211C26),
      appBar: AppBar(
        backgroundColor: const Color(0xFF211C26),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Emergency Contacts'),
        titleTextStyle: const TextStyle(color: Colors.white, fontSize: 20),
      ),
      body: _controller.isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFE74C3C)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _controller.contacts.length,
              itemBuilder: (context, index) {
                final c = _controller.contacts[index];
                return _ContactCard(
                  name: c.contactName,
                  phone: c.phoneNumber,
                  isMe: c.isPrimary,
                  onCall: () => _controller.callContact(c.phoneNumber),
                  onDelete: () => _controller.deleteContact(c.id),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFE74C3C),
        icon: const Icon(Icons.add),
        label: const Text('Add Contact'),
        onPressed: () => _showAddContactDialog(context),
      ),
    );
  }

  void _showAddContactDialog(BuildContext context) {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final relationshipCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2D2536),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.person_add_alt_1,
                        color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Add Emergency Contact',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Name
                _LabeledInput(
                  icon: Icons.person,
                  hint: 'Name *',
                  controller: nameCtrl,
                ),
                const SizedBox(height: 12),

                // Phone
                _LabeledInput(
                  icon: Icons.phone,
                  hint: 'Phone Number *',
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),

                // Relationship
                _LabeledInput(
                  icon: Icons.groups,
                  hint: 'Relationship (Optional)',
                  controller: relationshipCtrl,
                ),

                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      child: const Text(
                        'Cancel',
                        style: TextStyle(color: Colors.white70),
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE74C3C),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text('Add Contact'),
                      onPressed: () async {
                        if (nameCtrl.text.isEmpty ||
                            phoneCtrl.text.isEmpty) {
                          return;
                        }
                        await _controller.addContact(
                          name: nameCtrl.text,
                          phone: phoneCtrl.text,
                          relationship: relationshipCtrl.text.isEmpty
                              ? null
                              : relationshipCtrl.text,
                          isPrimary: false,
                        );
                        // ignore: use_build_context_synchronously
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Card satu kontak (UI list)
class _ContactCard extends StatelessWidget {
  final String name;
  final String phone;
  final bool isMe;
  final VoidCallback onCall;
  final VoidCallback onDelete;

  const _ContactCard({
    Key? key,
    required this.name,
    required this.phone,
    required this.isMe,
    required this.onCall,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2536),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: const Color(0xFFE74C3C),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '-',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  phone,
                  style: const TextStyle(color: Colors.white70),
                ),
                if (isMe)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.red[200],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'aku',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.call, color: Colors.green),
            onPressed: onCall,
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

/// Input field dengan ikon & border merah (untuk dialog)
class _LabeledInput extends StatelessWidget {
  final IconData icon;
  final String hint;
  final TextEditingController controller;
  final TextInputType? keyboardType;

  const _LabeledInput({
    Key? key,
    required this.icon,
    required this.hint,
    required this.controller,
    this.keyboardType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE74C3C)),
        color: const Color(0xFF2D2536),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFFE74C3C), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white60),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
