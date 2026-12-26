
import 'package:face_punch/core/database/repositories/employee_repository.dart';
import 'package:face_punch/core/models/employee_model.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/widget/toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AddEmployeeDialog extends StatefulWidget {
  final String companyId;

  const AddEmployeeDialog({
    super.key,
    required this.companyId,
  });

  @override
  State<AddEmployeeDialog> createState() => _AddEmployeeDialogState();
}

class _AddEmployeeDialogState extends State<AddEmployeeDialog> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final deptController = TextEditingController();
  final desigController = TextEditingController();

  bool isLoading = false;

  Future<void> _saveEmployee() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      isLoading = true;
    });

    try {
      final employee = EmployeeModel(
        companyId: widget.companyId,
        name: nameController.text.trim(),
        mobile: mobileController.text.trim(),
        department: deptController.text.trim().isEmpty
            ? 'General'
            : deptController.text.trim(),
        designation: desigController.text.trim().isEmpty
            ? 'Staff'
            : desigController.text.trim(),
      );

      // Insert employee and automatically generate EMP ID
      final employeeId =
      await EmployeeRepository.insertEmployee(employee);

      if (!mounted) return;

      Toast.show(
        message: "Employee added successfully! ID: EMP$employeeId",
        type: ToastType.success,
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      Toast.show(
        message: "Failed to add employee: $e",
        type: ToastType.error,
      );
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    deptController.dispose();
    desigController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      backgroundColor: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Add New Employee",
                    style: GoogleFonts.montserrat(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xff115E59),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              _buildInput(
                controller: nameController,
                label: "Employee Name *",
                hint: "Full Name",
                icon: Icons.person_outline_rounded,
                validator: (val) =>
                val == null || val.trim().isEmpty
                    ? "Name is required"
                    : null,
              ),

              const SizedBox(height: 12),

              _buildInput(
                controller: mobileController,
                label: "Mobile Number *",
                hint: "10-digit Mobile",
                icon: Icons.phone_android_rounded,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                validator: (val) =>
                val == null || val.trim().length != 10
                    ? "Enter 10-digit mobile"
                    : null,
              ),

              const SizedBox(height: 12),

              _buildInput(
                controller: deptController,
                label: "Department",
                hint: "e.g. Sales, IT, Ops",
                icon: Icons.business_outlined,
              ),

              const SizedBox(height: 12),

              _buildInput(
                controller: desigController,
                label: "Designation",
                hint: "e.g. Manager, Executive",
                icon: Icons.work_outline_rounded,
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _saveEmployee,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryButtonColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Text(
                    "Save Employee",
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: GoogleFonts.montserrat(
        fontSize: 13,
        color: const Color(0xff1E293B),
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(
          icon,
          size: 18,
          color: const Color(0xff0D9488),
        ),
        filled: true,
        fillColor: const Color(0xffF8FAFC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: primaryButtonColor,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
