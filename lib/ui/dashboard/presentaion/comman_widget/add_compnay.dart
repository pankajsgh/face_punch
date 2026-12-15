
import 'package:face_punch/core/database/database_config.dart';
import 'package:face_punch/core/database/database_tables.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

class AddCompanyDialog extends StatefulWidget {
  const AddCompanyDialog({super.key});

  @override
  State<AddCompanyDialog> createState() => _AddCompanyDialogState();
}

class _AddCompanyDialogState extends State<AddCompanyDialog> {
  final TextEditingController companyController =
  TextEditingController();

  bool isSaving = false;

  @override
  void dispose() {
    companyController.dispose();
    super.dispose();
  }

  Future<void> saveCompany(String name) async {
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter company name')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final db = await DatabaseConfig.database;


      print("this is good");
      print(GlobalVars.userId);

      // Get logged-in admin
      final users = await db.query(
        DatabaseTables.users,
        columns: ['id'],
        where: 'id = ?',
        whereArgs: [GlobalVars.userId],
        limit: 1,
      );

      if (users.isEmpty) {
        throw Exception('Admin not found');
      }

      final userId = users.first['id'] as int;

      // Check duplicate company for this admin
      final existing = await db.query(
        DatabaseTables.companies,
        columns: ['id'],
        where: 'user_id = ? AND LOWER(company_name) = LOWER(?)',
        whereArgs: [userId, name],
        limit: 1,
      );

      if (existing.isNotEmpty) {
        throw Exception('Company already exists');
      }

      // Generate company ID
      final count = Sqflite.firstIntValue(
        await db.rawQuery(
          'SELECT COUNT(*) FROM ${DatabaseTables.companies}',
        ),
      ) ?? 0;

      final companyId =
          'COMP${(count + 1).toString().padLeft(3, '0')}';

      // Insert company
      await db.insert(
        DatabaseTables.companies,
        {
          'company_id': companyId,
          'user_id': userId,
          'company_name': name,
          'status': 'Active',
        },
        conflictAlgorithm: ConflictAlgorithm.abort,
      );

      if (!mounted) return;

      Navigator.pop(context, true);

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString().replaceFirst('Exception: ', '')}')),
      );
    } finally {
      if (mounted) {
        setState(() => isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Company'),
      content: TextField(
        controller: companyController,
        autofocus: true,
        enabled: !isSaving,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(
          hintText: 'Enter company name',
          prefixIcon: Icon(Icons.business_outlined),
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving
              ? null
              : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: isSaving
              ? null
              : () => saveCompany(companyController.text.trim()),
          child: isSaving
              ? const SizedBox(
            height: 18,
            width: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('Save'),
        ),
      ],
    );
  }
}
