import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/widget/widget_updater.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CompanySelectionDialog {
  static Future<CompanyItem?> show({
    required BuildContext context,
    required List<CompanyItem> companyList,
    required CompanyItem? selectedCompany,
  }) {
    final updateWidget = UpdateWidget();

    return showDialog<CompanyItem>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              'Select Company',
              style: GoogleFonts.roboto(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            content: SizedBox(
              width: double.maxFinite,
              height: 180,
              child: ListenableBuilder(
                listenable: updateWidget,
                builder: (context, _) {
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: companyList.length,
                    itemBuilder: (context, index) {
                      final item = companyList[index];
                      final isSelected = selectedCompany?.cid == item.cid;

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 10,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            Navigator.pop(dialogContext, item);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 18,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryAppColor
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(16),
                              border: isSelected
                                  ? null
                                  : Border.all(color: Colors.grey.shade400),
                            ),
                            child: Text(
                              item.company,
                              style: GoogleFonts.roboto(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
