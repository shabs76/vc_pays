import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:pinput/pinput.dart';
import 'package:walls_schedules_pay/src/api/collectors_api.dart';
import 'package:walls_schedules_pay/src/api/finance_api.dart';
import 'package:walls_schedules_pay/src/common_wdgets/inputs.dart';
import 'package:walls_schedules_pay/src/dialogs/information_popup.dart';
import 'package:walls_schedules_pay/src/models/collectors_modules.dart';
import 'package:walls_schedules_pay/src/models/finance_modules.dart';

class CashCollectorSetup extends ConsumerStatefulWidget {
  final String employeeId;
  const CashCollectorSetup({super.key, required this.employeeId});

  @override
  ConsumerState<CashCollectorSetup> createState() => _CashCollectorSetupState();
}

class _CashCollectorSetupState extends ConsumerState<CashCollectorSetup> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _pinController = TextEditingController();
  final FocusNode _pinFocusNode = FocusNode();

  int _currentStep = 0;
  FinanceEmployeeModels? _selectedEmployee;
  final List<FinanceEmployeeModels> _employees = [];
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  // Pagination
  int _currentPage = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _loadEmployees();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pinController.dispose();
    _pinFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _currentPage = 1;
        _employees.clear();
        _hasMore = true;
      });
      _loadEmployees();
    });
  }

  Future<void> _loadEmployees() async {
    if (!_hasMore) return;

    setState(() {
      if (_currentPage == 1) {
        _isLoading = true;
      } else {
        _isLoadingMore = true;
      }
      _errorMessage = null;
    });

    try {
      final result = await FinanceApi.getEmployeesForFinance(
        page: _currentPage,
        query: _searchController.text,
        limit: 20,
      );

      if (mounted) {
        setState(() {
          // Filter out the current employee (beneficiary)
          final newEmployees = result.employees
              .where((e) => e.employeeId != widget.employeeId)
              .toList();

          _employees.addAll(newEmployees);
          _hasMore = result.paginationInfo.hasNextPage;
          _currentPage++;
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
          _isLoading = false;
          _isLoadingMore = false;
        });
      }
    }
  }

  void _onEmployeeSelected(FinanceEmployeeModels employee) {
    setState(() {
      _selectedEmployee = employee;
      _currentStep = 1;
    });
  }

  Future<void> _submitAssignment() async {
    if (_pinController.text.length < 4) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final setupModel = CashCollectorSetupModel(
        collectorId: _selectedEmployee!.employeeId,
        beneficiaryId: widget.employeeId,
        beneficiaryPin: _pinController.text,
      );

      await CollectorsApi.assignCashCollectorApi(collectorSetup: setupModel);

      if (mounted) {
        openInformationPopup(
          context,
          title: "Success",
          message: "Cash collector assigned successfully.",
          icon: Symbols.check_circle,
          onButtonPressed: () {
            Navigator.of(context).pop(); // Close popup
            Navigator.of(context).pop(); // Close setup screen
          },
        );
      }
    } catch (e) {
      if (mounted) {
        openInformationPopup(
          context,
          title: "Error",
          message: e.toString(),
          icon: Symbols.error,
          onButtonPressed: () {
            // Navigator.of(context).pop();
          },
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Color backgroundColor = Theme.of(context).colorScheme.surface;

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        surfaceTintColor: Colors.transparent,
        title: Text(
          _currentStep == 0 ? 'Select Collector' : 'Authorize Collector',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () {
            if (_currentStep == 1) {
              setState(() {
                _currentStep = 0;
                _pinController.clear();
              });
            } else {
              Navigator.of(context).pop();
            }
          },
        ),
      ),
      body: SafeArea(
        child: _currentStep == 0
            ? _buildSelectionStep()
            : _buildAuthorizationStep(),
      ),
    );
  }

  Widget _buildSelectionStep() {
    return Column(
      children: [
        Container(
          padding:
              const EdgeInsets.only(left: 10, right: 10, top: 0, bottom: 10),
          margin: EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainer,
            boxShadow: [
              BoxShadow(
                color: Theme.of(context).colorScheme.shadow.withAlpha(25),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: WallsInputs.genTextInput(
            context: context,
            controller: _searchController,
            prefix: const Icon(Symbols.search_rounded, size: 20),
            hint: 'Search employees',
          ),
        ),
        if (_isLoading)
          Expanded(
            child: Center(
              child: LoadingAnimationWidget.dotsTriangle(
                size: 40,
                color: Colors.black,
              ),
            ),
          )
        else if (_errorMessage != null)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  Text(_errorMessage!),
                  TextButton(
                    onPressed: () {
                      _currentPage = 1;
                      _employees.clear();
                      _hasMore = true;
                      _loadEmployees();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (ScrollNotification scrollInfo) {
                if (!_isLoadingMore &&
                    _hasMore &&
                    scrollInfo.metrics.pixels ==
                        scrollInfo.metrics.maxScrollExtent) {
                  _loadEmployees();
                }
                return false;
              },
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                itemCount: _employees.length + (_isLoadingMore ? 1 : 0),
                separatorBuilder: (context, index) =>
                    const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index == _employees.length) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: LoadingAnimationWidget.dotsTriangle(
                          size: 30,
                          color: Colors.black,
                        ),
                      ),
                    );
                  }
                  final employee = _employees[index];
                  return _buildEmployeeCard(employee);
                },
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEmployeeCard(FinanceEmployeeModels employee) {
    return GestureDetector(
      onTap: () => _onEmployeeSelected(employee),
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
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.person, color: Colors.grey),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${employee.fname} ${employee.lname}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    employee.phone,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildAuthorizationStep() {
    final defaultPinTheme = PinTheme(
      width: 56,
      height: 56,
      textStyle: const TextStyle(
        fontSize: 22,
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(color: Colors.black, width: 1.5),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            constraints: BoxConstraints(minWidth: 220),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              children: [
                const Text(
                  'Selected Collector',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.person, size: 40, color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Text(
                  '${_selectedEmployee?.fname} ${_selectedEmployee?.lname}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedEmployee?.phone ?? '',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Text(
            'Enter your PIN to authorize',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'By entering your PIN, you authorize this person to collect cash on your behalf.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 32),
          Pinput(
            controller: _pinController,
            focusNode: _pinFocusNode,
            length: 6,
            defaultPinTheme: defaultPinTheme,
            focusedPinTheme: focusedPinTheme,
            obscureText: true,
            // onCompleted: (pin) => _submitAssignment(),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submitAssignment,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isSubmitting
                  ? LoadingAnimationWidget.dotsTriangle(
                      size: 24,
                      color: Theme.of(context).colorScheme.onPrimary,
                    )
                  : const Text(
                      'Authorize Collector',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}