
import 'package:face_punch/core/vars/global_vars.dart';
import 'package:face_punch/ui/main/model/employee_photo_value_model.dart';
import 'package:flutter/material.dart';
import 'package:face_punch/ui/dashboard/presentaion/dashboard.dart';
import 'package:face_punch/ui/main/face_recognition/main_controller.dart';

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<MainDashboardScreen> {
  late final DashboardCompanyController companyController;

  @override
  void initState() {
    super.initState();

    companyController = DashboardCompanyController();
    companyController.getDashboardData();
  }

  @override
  void dispose() {
    companyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F8F8),

      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF134E4A),
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _openAdminDashboard,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF134E4A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Admin',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(
                        Icons.settings,
                        color: Colors.white,
                        size: 18,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: ListenableBuilder(
          listenable: companyController,
          builder: (context, child) {
            if (companyController.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF0F766E),
                ),
              );
            }

            if (companyController.errorMessage.isNotEmpty) {
              return _buildErrorView();
            }
            return _buildCompanySelection();
          },
        ),
      ),
    );
  }

  Future<void> _openAdminDashboard() async {


    if(GlobalVars.company.cid.isEmpty)
      {
        if(companyController.dashboardModel!=null && companyController.dashboardModel!.companyList.isNotEmpty)

          {
            GlobalVars.company = companyController.dashboardModel!.companyList.first;
          }
      }

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DashboardPage(),
      ),
    );

    if (!mounted) return;

    companyController.getDashboardData();
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(companyController.errorMessage),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              companyController.getDashboardData();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanySelection() {
    final companies = companyController.dashboardModel?.companyList ?? <CompanyItem>[];

    if (companies.isEmpty) {
      return const Center(
        child: Text('No companies available'),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Company',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF134E4A),
            ),
          ),
          const SizedBox(height: 16),

          Expanded(
            child: ListView.builder(
              itemCount: companies.length,
              itemBuilder: (context, index) {
                final company = companies[index];

                return Card(
                  color: Colors.white,
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.business,
                      color: Color(0xFF0F766E),
                    ),
                    title: Text(
                      company.company.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: const Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                    ),
                    onTap: () {
                      companyController.selectCompany(
                        company,
                        context,
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
