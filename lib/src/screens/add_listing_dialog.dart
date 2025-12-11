// lib/src/screens/add_listing_dialog.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddListingDialog extends StatefulWidget {
  const AddListingDialog({super.key});

  @override
  State<AddListingDialog> createState() => _AddListingDialogState();
}

class _AddListingDialogState extends State<AddListingDialog> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _vendorController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();

  bool _saving = false;

  @override
  void dispose() {
    _vendorController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _saveListing() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    var didSucceed = false;

    try {
      await FirebaseFirestore.instance.collection("listings").add({
        "vendorName": _vendorController.text.trim(),
        "pricePerKg": double.tryParse(_priceController.text.trim()) ?? 0,
        "stockKg": double.tryParse(_stockController.text.trim()) ?? 0,
        "lastUpdated": FieldValue.serverTimestamp(),
      });
      didSucceed = true;
    } catch (e) {
      // optional: show error toast/snackbar in UI if needed
      // print(e);
    } finally {
      // do not return inside finally — instead branch on mounted + result
      if (mounted) {
        setState(() => _saving = false);
        if (didSucceed) {
          Navigator.pop(context);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Listing"),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _vendorController,
              decoration: const InputDecoration(labelText: "Vendor name"),
              validator: (v) => v == null || v.isEmpty ? "Required" : null,
            ),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(labelText: "Price per kg (RM)"),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? "Required" : null,
            ),
            TextFormField(
              controller: _stockController,
              decoration: const InputDecoration(labelText: "Stock (kg)"),
              keyboardType: TextInputType.number,
              validator: (v) => v == null || v.isEmpty ? "Required" : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _saveListing,
          child: _saving
              ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text("Save"),
        ),
      ],
    );
  }
}
