import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:face_punch/core/database/repositories/employee_repository.dart';
import 'package:face_punch/core/models/employee_model.dart';
import 'package:face_punch/core/network/api_provider.dart';
import 'package:face_punch/core/routes/routes.dart';
import 'package:face_punch/core/session/session_manager.dart';
import 'package:face_punch/core/theme/colors.dart';
import 'package:face_punch/core/ulitls/debouncer.dart';
import 'package:face_punch/core/ulitls/utility.dart';
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/core/widget/widget_updater.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:face_punch/ui/admin/model/model_employee.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'update_staff_photo.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});

  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen>  with SingleTickerProviderStateMixin {

  late TabController _tabController;
  String searchQuery = "";
  ModelEmployee? unEnrolledEmployee;
  ModelEmployee? enrolledEmployee;
  UpdateWidget stateUpdateWidget = UpdateWidget();
  TextEditingController searchController = TextEditingController();
  final ScrollController _controller1 = ScrollController();
  final ScrollController _controller2 = ScrollController();
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    getEmployeeData();
    _tabController = TabController(length: 2, vsync: this);
    _controller1.addListener(() {
      if (_controller1.position.pixels ==
          _controller1.position.maxScrollExtent) {

        if(unEnrolledEmployee!=null && unEnrolledEmployee!.employeeList.isNotEmpty)
          {
            isLoading = true;
            stateUpdateWidget.update();
            getEmployeeUnEnrolledData(isStart: false);
          }

      }
    });

    _controller2.addListener(() {
      if (_controller2.position.pixels ==
          _controller2.position.maxScrollExtent) {

        if(enrolledEmployee!=null && enrolledEmployee!.employeeList.isNotEmpty)
          {
            isLoading = true;
            stateUpdateWidget.update();
            // getEmployeeEnrolledData(isStart: false);
          }
      }
    });

  }

  Future<void> getEmployeeData() async {
    unEnrolledEmployee = null;
    enrolledEmployee = null;
    stateUpdateWidget.enableLoader();
    getEmployeeUnEnrolledData();
  }


  Future<void> getEmployeeUnEnrolledData({bool isStart=true}) async {

    // bool isConnected = await hasInternet();

    Map<String, dynamic> requestBody = {};
    requestBody['uid'] = GlobalVars.userId;
    requestBody['cid'] = GlobalVars.company.cid;
    requestBody['status'] = "Not-Enrolled";
    requestBody['search'] = searchController.text;

    if(isStart)
    {
      requestBody['limit'] = "0";}
    else {
      requestBody['limit'] = unEnrolledEmployee==null? "0": unEnrolledEmployee!.employeeList.length;
    }

    if(isStart)
    {
      if(unEnrolledEmployee!=null){
        unEnrolledEmployee = null;
      }
    }
    if(isStart)
    {

      List<EmployeeModel> data = await EmployeeRepository.getAllEmployees(companyId: GlobalVars.company.cid);
      List<EmployeeModel> enrolled = [];
      List<EmployeeModel> unEnrolled = [];
      for(var x  in data)
        {
          if(x.photoValue ==null || x.photoValue!.isEmpty)
            {
              unEnrolled.add(x);
            } else {
            enrolled.add(x);
          }
        }

      unEnrolledEmployee = ModelEmployee(code: 202, error: true, nums: '', totalData: '', msg: '', employeeList: unEnrolled);
      enrolledEmployee = ModelEmployee(code: 202, error: true, nums: '', totalData: '', msg: '', employeeList: enrolled);

    }

    isLoading = false;
    stateUpdateWidget.disableLoader();

  }


  Widget settingItem({
    required String icon,
    required String title,
    required String value,
    required Function() onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              // Icon(icon, size: 28),
              Image.asset(icon, width: 32,),

              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    SizedBox(height: 4),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 16)
            ],
          ),
        ),
      ),
    );
  }

  Future<CompanyItem?> showCompanySelectDialog(BuildContext context, List<CompanyItem> companyList) {

    UpdateWidget updateWidget = UpdateWidget();
    CompanyItem? company = GlobalVars.company;

    return showDialog<CompanyItem>(
      context: context,
      barrierDismissible: false, // Outside tap dismiss
      builder: (context) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            backgroundColor: Colors.white,
            insetPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              "Select Company",
              style: GoogleFonts.roboto(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),

            // ******** CONTENT ********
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
                      bool isSelected = company == item;

                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            vertical: 12, horizontal: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () {
                            company = item;
                            GlobalVars.company = item;
                            updateWidget.update();
                            setState(() {

                            });

                            // Delay for animation effect
                            Future.delayed(const Duration(milliseconds: 200), () {
                              Navigator.pop(context, item);
                              getEmployeeData();
                            });
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: isSelected
                                  ? primaryAppColor
                                  : Colors.grey.shade100,
                              border: isSelected
                                  ? null
                                  : Border.all(color: Colors.grey.shade400),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 18),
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



  void openSettingsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, controller) {
            return Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(32),
                  topRight: Radius.circular(32),
                ),
              ),
              child: Column(
                children: [
                  // Drag Handle
                  SizedBox(height: 12),
                  Container(
                    height: 5,
                    width: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  SizedBox(height: 16),

                  // Title
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Text(
                          "Setting",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        )
                      ],
                    ),
                  ),
                  SizedBox(height: 10),

                  Expanded(
                    child: ListView(
                      controller: controller,
                      children: [

                        /// COMPANY
                        settingItem(
                          icon: "assets/icons/icon_company.png",
                          title: "Company",
                          value: GlobalVars.company.company,
                          onTap: () {
                            Navigator.pop(context);
                            showCompanySelectDialog(context, GlobalVars.companyList );
                            // Navigator.pop(context, true);
                          },
                        ),

                        /// FACE CHECK
                        settingItem(
                          icon: "assets/icons/icon_face_detect.png",
                          title: "Face Detection Check",
                          value: "Normal",
                          onTap: () {},
                        ),

                        SizedBox(height: 10,),
                        /// LOGOUT BUTTON
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          child: InkWell(
                            onTap: () async {
                              await SessionManager.removeLogin();
                              Navigator.pop(context);
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                Routes.login,
                                    (Route<dynamic> route) => false,
                              );
                            },
                            child: Container(
                              padding: EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Image.asset("assets/icons/icon_logout.png", width: 22,),
                                  SizedBox(width: 12),
                                  Text(
                                    "Logout",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 30),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }


  /// Helper Widget for Setting Rows
  Widget buildSettingsTile({required String title, required String value, required bool isApply}) {
    return Column(
      children: [
        ListTile(
          onTap: (){
            if(isApply) {
              Navigator.pop(context);
              Navigator.pop(context, true);
            }
          },
          contentPadding: EdgeInsets.zero,
          title: Text(
            title,
            style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: GoogleFonts.roboto(color: Colors.grey[600], fontSize: 14),
              ),
              SizedBox(width: 8),
              Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
        Divider(height: 1),
      ],
    );
  }


  Future<void> deletePhoto(String empId) async {
    // bool isConnected = await hasInternet();

    stateUpdateWidget.enableLoader();
    stateUpdateWidget.update();

    Map<String, dynamic> requestBody = {};
    requestBody['emp_id'] = empId;
    requestBody['uid'] = GlobalVars.userId;
    // var data = await ApiProvider.createRequestDeletePhoto(requestBody);
    stateUpdateWidget.disableLoader();
    return;

  }

  Widget buildPhoto(String path, {double size = 80}) {
    if (path.isEmpty) {
      return CircleAvatar(
        radius: size / 2,
        backgroundColor: const Color(0xFFE0F2F1),
        child: Icon(Icons.person, color: primaryAppColor, size: size * .55),
      );
    }

    final isNetwork =
        path.startsWith('http://') || path.startsWith('https://');

    return ClipOval(
      child: InkWell(
        onTap: () => showImageZoomQtr(context: context, url: path),
        child: isNetwork
            ? CachedNetworkImage(
          imageUrl: path,
          height: size,
          width: size,
          fit: BoxFit.cover,
          errorWidget: (_, __, ___) => Icon(
            Icons.person,
            color: primaryAppColor,
            size: size * .4,
          ),
        )
            : Image.file(
          File(path),
          height: size,
          width: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            Icons.person,
            color: primaryAppColor,
            size: size * .4,
          ),
        ),
      ),
    );
  }

  Future showProfileBottomSheet(BuildContext context, EmployeeModel emp ) async {
    bool apply = false;
    bool isRemoved = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
          
                /// Close Button Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    InkWell(
                        onTap: (){
                          Navigator.pop(context);
                        },
                        child: Icon(Icons.close, color: Colors.grey[700])),
                  ],
                ),
          
                /// Profile Image
                ListenableBuilder(listenable: stateUpdateWidget,
                    builder: (context, _){
                  return !isRemoved?
                    CircleAvatar(
                      radius: 45,
                      child: buildPhoto(emp.photo?? '')
                      // Replace with NetworkImage if needed
                    ):SizedBox();
                    }),
          
                SizedBox(height: 12),
          
                /// Name + ID
                Text(
                  "${emp.name} (${emp.emplCode})",
                  style: GoogleFonts.roboto(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
          
                SizedBox(height: 4),
          
                /// Role
                Text(
                  "${emp.designation}",
                  style: GoogleFonts.roboto(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: primaryAppColor,
                  ),
                ),
          
                SizedBox(height: 25),
          
                /// Buttons Row
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          // side: BorderSide(color: Colors.red),
                          backgroundColor: Colors.red.shade100,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14), // 👈 round corners
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () async {
                         await deletePhoto(emp.id.toString());
                          isRemoved = true;
                          Navigator.pop(context);
                          getEmployeeData();
                        },
                        child: Text(
                          "Delete photo",
                          style: GoogleFonts.roboto(color: Colors.red, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                    SizedBox(width: 15),
                    Expanded(
                      child: ElevatedButton(
          
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12), // 👈 round corners
                          ),
                          padding: EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                           apply = true;
                          Navigator.pop(context);
                        },
                        child: Text(
                          "Retake Photo",
                          style: GoogleFonts.roboto(color: Colors.white, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ),
                  ],
                ),
          
                SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );

    return apply;
  }


  Widget _buildEmployeeImage(String? photo) {
    const double imageSize = 48;

    Widget placeholder() {
      return Container(
        height: imageSize,
        width: imageSize,
        color: Colors.grey.shade400,
        alignment: Alignment.center,
        child: const Icon(
          Icons.person,
          color: Colors.white,
          size: 25,
        ),
      );
    }


    if (photo == null || photo.trim().isEmpty) {
      return placeholder();
    }

    final bool isLocalImage =
        photo.startsWith('/') || GlobalVars.isOffline;

    if (isLocalImage) {
      return Image.file(
        File(photo),
        height: imageSize,
        width: imageSize,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return placeholder();
        },
      );
    }

    return CachedNetworkImage(
      imageUrl: photo,
      height: imageSize,
      width: imageSize,
      fit: BoxFit.cover,
      placeholder: (context, url) => placeholder(),
      errorWidget: (context, url, error) => placeholder(),
    );
  }

  Widget employeeListView(int cont, List<EmployeeModel> filtered, ScrollController controller) {

    return ListView.builder(
      controller: controller,
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        EmployeeModel emp = filtered[index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Material(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: ListTile(
                dense: true,
                visualDensity: const VisualDensity(
                  horizontal: 0,
                  vertical: -2,
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 0,
                ),
                minVerticalPadding: 2,

                onTap: () async {
                  if (cont == 2) {
                    final isApply = await showProfileBottomSheet(context, emp);

                    if (!isApply) return;
                  }

                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ConfigureStaffScreen(
                        staffName: emp.name,
                        staffId: emp.id.toString(),
                        staffType: emp.designation,
                        staffCode: emp.emplCode?? '',
                      ),
                    ),
                  );

                  getEmployeeData();
                },

                leading: InkWell(
                  onTap: () {
                    if (emp.photo!.isNotEmpty) {
                      showImageZoom(context: context, url: emp.photo!);
                    }
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: _buildEmployeeImage(emp.photo),
                  ),
                ),

                title: Text(
                  emp.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.roboto(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    emp.designation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.roboto(
                      fontSize: 11,
                      color: primaryAppColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                trailing: const Icon(
                  Icons.arrow_forward_ios,
                  size: 13,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leadingWidth: 40,
        centerTitle: false,
        title: Text(GlobalVars.company.company, style: GoogleFonts.roboto(fontSize: 18),),
        actions: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
                onTap: (){
                  getEmployeeData();
                },
                child: Icon(Icons.refresh)),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: (){
                openSettingsSheet(context);
              },
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Icon(Icons.settings),
              ),
            ),
          ),

        ],
        bottom: TabBar(
          controller: _tabController,
          indicator: BoxDecoration(
            color: primaryAppColor,
            borderRadius: BorderRadius.circular(12),
          ),
          
          labelColor: Colors.white,
          unselectedLabelColor: Colors.black,
          labelStyle: TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500),
          indicatorPadding: EdgeInsets.all(5),
          tabs: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Tab(text: "Not Enrolled"),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30.0),
              child: Tab(text: "Enrolled"),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          // 🔍 SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SizedBox(
              height: 48,
              child: TextField(
                onChanged: (value){
                  Debouncer().run(getEmployeeData);
                },
                controller: searchController,

                decoration: InputDecoration(
                  hintText: "Search by staff name...",
                  hintStyle: GoogleFonts.roboto(color: Colors.grey),
                  fillColor:Colors.grey.shade100,
                  filled: true,
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade100),   // Unfocused border
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: Icon(Icons.search, color: primaryAppColor,),
                  border: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ),

          // 📌 TAB CONTENT
          ListenableBuilder(listenable: stateUpdateWidget,
              builder: (context,_){
            return stateUpdateWidget.isLoading? CircularProgressIndicator(): Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  if(unEnrolledEmployee!=null && unEnrolledEmployee!.employeeList.isNotEmpty)
                    employeeListView(1, unEnrolledEmployee!.employeeList, _controller1)
                  else Center(child: Text("No data"),
                  ),
                  if(enrolledEmployee!=null && enrolledEmployee!.employeeList.isNotEmpty)
                    employeeListView(2, enrolledEmployee!.employeeList, _controller2)
                  else Center(child: Text("No data")
                  )
                ],
              ),
            ) ;
              }),
          ListenableBuilder(listenable: stateUpdateWidget,
              builder: (context,_){
                return isLoading? Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(),
                ):SizedBox();
              })

        ],
      ),

      // Bottom Navbar
    );
  }
}

class EditDeviceNameScreen extends StatefulWidget {
  final String initialName;

  const EditDeviceNameScreen({
    super.key,
    required this.initialName,
  });

  @override
  State<EditDeviceNameScreen> createState() => _EditDeviceNameScreenState();
}

class _EditDeviceNameScreenState extends State<EditDeviceNameScreen> {
  late TextEditingController _controller;
  bool isChanged = false;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);

    _controller.addListener(() {
      setState(() {
        isChanged = _controller.text.trim() != widget.initialName.trim();
      });
    });
  }

  Future<void> saveDeviceName() async {
    setState(() => isSaving = true);

    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      isSaving = false;
    });

    Navigator.pop(context, _controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SizedBox(
        height: 260,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 30,),

              Row(
                children: [

                  Text(
                    "Edit Device Display Name",
                    style: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  Spacer(),

                  InkWell(
                      onTap: (){
                        Navigator.pop(context);
                      },
                      child: Icon(Icons.close, color: Colors.grey[700])),
                ],
              ),

              const SizedBox(height: 30),

              TextField(
                controller: _controller,

                decoration: InputDecoration(
                  label: Text("Device Display Name"),
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: isChanged && !isSaving ? saveDeviceName : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      :  Text(
                    "Save",
                    style: GoogleFonts.roboto(fontSize: 16, color:Colors.white),
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
