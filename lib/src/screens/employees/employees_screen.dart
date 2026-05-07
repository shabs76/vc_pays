import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/error_widget.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/constants/image_assets.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';
import 'package:walls_schedules_pay/src/screens/employees/financials/employee_finacials.dart';
import 'package:walls_schedules_pay/src/screens/employees/subs/send_individual_text_bottom_sheet.dart';
import 'package:walls_schedules_pay/src/tools/formarters.dart';

class EmployeesScreen extends ConsumerStatefulWidget {
  const EmployeesScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _EmployeesScreenState();
}

class _EmployeesScreenState extends ConsumerState<EmployeesScreen> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late Future<FinanceEmployeePaginatedModule> _employeesFuture;
  
  Future<FinanceEmployeePaginatedModule> _loadEmployees({
    int page = 1,
    int limit = 20,
    String? searchQuery,
  }) {
    return FinanceApi.getEmployeesForFinance(
      page: page,
      limit: limit,
      query: searchQuery ?? "",
    );
  }

  bool _hasCallSupport = false;
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(scheme: 'tel', path: "+$phoneNumber");
    await launchUrl(launchUri);
  }

  @override
  void initState() {
    super.initState();
    _employeesFuture = _loadEmployees();
    canLaunchUrl(Uri(scheme: 'tel', path: '123')).then((bool result) {
      setState(() {
        _hasCallSupport = result;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = Theme.of(context).colorScheme.surface;

    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainer,
                ),
                child: GenTextInput(
                  hint: "Search employee...",
                  controller: _controller,
                  focus: _focusNode,
                  onChange: (String val) {
                    setState(() {
                      _employeesFuture = _loadEmployees(searchQuery: val);
                    });
                  },
                  prefix: const Icon(Icons.search, color: Colors.grey),
                ),
              ),
              Expanded(
                child: FutureBuilder(
                  future: _employeesFuture,
                  builder: (context, snap) {
                    if (snap.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: LoadingAnimationWidget.dotsTriangle(
                          size: 40,
                          color: Colors.black,
                        ),
                      );
                    } else if (snap.hasError) {
                      return Center(
                        child: WallsErrorWidget(
                          errorMessage: snap.error.toString(),
                          retryWidget: const Text("Fetch again"),
                          onRetry: () => setState(() {
                            _employeesFuture = _loadEmployees();
                          }),
                        ),
                      );
                    } else if (!snap.hasData ||
                        snap.data == null ||
                        snap.data!.employees.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Symbols.person_apron_rounded,
                              size: 60,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "No employees found",
                              style: TextStyle(
                                color: Colors.grey[500],
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                    final List<FinanceEmployeeModels> employees =
                        snap.data!.employees;
                    return ListView.separated(
                      padding: const EdgeInsets.all(10),
                      itemBuilder: (context, index) {
                        return _buildEmployeeCard(employees[index]);
                      },
                      separatorBuilder: (context, _) => const SizedBox(height: 12),
                      itemCount: employees.length,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmployeeCard(FinanceEmployeeModels employee) {
    return InkWell(
      onTap: () => Navigator.of(context, rootNavigator: true).push(
        MaterialPageRoute(
          builder: (context) => EmployeeFinacials(
            employee: employee,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      ImageAssets.avatar,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(Icons.person, color: Colors.grey);
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${employee.fname.capitalize()} ${employee.lname.capitalize()}",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        employee.departmentName,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: employee.status.bgColor,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    employee.status.name,
                    style: TextStyle(
                      color: employee.status.fgColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Divider(height: 1, color: Colors.grey[100]),
            const SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.badge_outlined, size: 14, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        employee.idNumber,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _buildActionButton(
                  icon: Icons.call_rounded,
                  color: Colors.green,
                  onTap: () {
                    if (_hasCallSupport) {
                      _makePhoneCall(employee.phone);
                    } else {
                      openInformationPopup(
                        context,
                        message: "Sorry, your device does not support phone calls.",
                      );
                    }
                  },
                ),
                const SizedBox(width: 12),
                _buildActionButton(
                  icon: Icons.message_rounded,
                  color: Colors.blue,
                  onTap: () {
                    openSendMessageToIndividuals(
                      context: context,
                      phone: employee.phone,
                      name: "${employee.fname} ${employee.lname}",
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
