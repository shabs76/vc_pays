import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:walls_schedules_pay/src/destination_control.dart';
import 'package:walls_schedules_pay/src/dialogs/deposits_mode_selector.dart';
import 'package:walls_schedules_pay/src/dialogs/payment_mode_selector.dart';
import 'package:walls_schedules_pay/src/riverpod/user_data_pods.dart';
import 'package:walls_schedules_pay/src/screens/cash_disbursement/cashier_disbursement.dart';
import 'package:walls_schedules_pay/src/screens/collection_payments/maka_collection_payments.dart';
import 'package:walls_schedules_pay/src/screens/deposits/deposits_screen.dart';
import 'package:walls_schedules_pay/src/screens/make_payments/make_payment_screen.dart';
import 'package:walls_schedules_pay/src/screens/profile/profile_screen.dart';
import 'package:walls_schedules_pay/src/riverpod/payment_list_provider.dart';

class DestinationModule {
  final int index;
  final String label;
  final IconData icon;
  DestinationModule({
    required this.icon,
    required this.index,
    required this.label,
  });
}

List<DestinationModule> navItems = <DestinationModule>[
  DestinationModule(icon: Symbols.dashboard_rounded, index: 0, label: "Dash"),
  DestinationModule(
    icon: Symbols.person_apron_rounded,
    index: 1,
    label: "Emps",
  ),
  DestinationModule(icon: Symbols.money_bag_rounded, index: 2, label: "Coll"),
  DestinationModule(icon: Symbols.receipt_rounded, index: 3, label: "List"),
  DestinationModule(
    icon: Symbols.receipt_long_rounded,
    index: 4,
    label: "States",
  ),
];

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with TickerProviderStateMixin<MainScreen> {
  int _selectedIndex = 0;
  // deals with the stack page navigation
  late AnimationController _hide;
  late List<int> _selectedIndexes;
  @override
  void initState() {
    super.initState();
    _hide = AnimationController(vsync: this, duration: kThemeAnimationDuration);
    _selectedIndexes = [0];
  }

  @override
  void dispose() {
    _hide.dispose();
    super.dispose();
    _selectedIndexes = [0];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndexes.add(index);
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(UserDataPods.userDataProvider);
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainer,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  InkWell(
                    onTap:
                        () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => ProfileScreen(),
                          ),
                        ),
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Center(
                        child: Text(
                          "${user?.fname.substring(0, 1).toUpperCase() ?? 'U'}${user?.lname.substring(0, 1).toUpperCase() ?? 'U'}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome back,",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        user?.fname ?? 'User',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  _buildActionButton(
                    context: context,
                    icon: Symbols.point_of_sale_rounded,
                    onTap: () {
                      openPaymentModeSelector(context, onModeSelected: (mode) async {
                        if (mode == PaymentMode.individual) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => MakePaymentScreen(),
                            ),
                          );
                        } else if(mode == PaymentMode.collector) {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => MakaCollectionPayments(),
                            ),
                          );
                          if (result == true) {
                            ref.read(paymentListRefreshProvider.notifier).state++;
                          }
                        }
                      });
                    },
                    isPrimary: true,
                  ),
                  const SizedBox(width: 8),
                  _buildActionButton(
                    context: context,
                    icon: Symbols.account_balance_rounded,
                    onTap: () {
                      openDepositModeSelector(context, onModeSelected: (mode) async{
                        if (mode == DepositMode.mainvault) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => DepositsScreen(),
                            ),
                          );
                        } else if(mode == DepositMode.cashier) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CashierDisbursement(),
                            ),
                          );
                        }
                      });
                    },
                    isPrimary: false,
                  ),
                ],
              ),
            ),
            Expanded(
              child: PopScope(
                onPopInvokedWithResult: (bool didPop, _) {
                  if (_selectedIndex != 0) {
                    setState(() {
                      _selectedIndex =
                          _selectedIndexes[_selectedIndexes.length - 2];
                      _selectedIndexes.removeLast();
                    });
                  }
                },
                child: IndexedStack(
                  sizing: StackFit.expand,
                  index: _selectedIndex,
                  children:
                      navItems.map((DestinationModule destination) {
                        final Widget view = KeyedSubtree(
                          // key: _destinationKeys[destination.index],
                          child: DestinationControl(
                            takenPageIndex: destination.index,
                            onNavigation: () {
                              _hide.forward();
                            },
                          ),
                        );
                        return view;
                      }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Material(
        color: Theme.of(context).colorScheme.surface,
        child: Padding(
          padding:
              Platform.isIOS
                  ? const EdgeInsets.only(
                    left: 15.0,
                    right: 15.0,
                    top: 0.0,
                    bottom: 23.0,
                  )
                  : const EdgeInsets.only(
                    left: 10.0,
                    right: 10.0,
                    top: 0.0,
                    bottom: 10.0,
                  ),
          child: Container(
            height: 60,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14214489),
                  blurRadius: 12,
                  spreadRadius: 0,
                  offset: Offset(0, 3),
                ),
              ],
              borderRadius: BorderRadius.circular(30),
              color: Theme.of(context).colorScheme.surfaceContainer,
            ),
            child: Row(
              children:
                  navItems
                          .map(
                            (item) => Expanded(
                              child: InkWell(
                                splashColor: Colors.transparent,
                                highlightColor: Colors.transparent,
                                onTap: () {
                                  _onItemTapped(item.index);
                                },
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Icon(
                                      item.icon,
                                      size: 24,
                                      color:
                                          item.index == _selectedIndex
                                              ? Theme.of(
                                                context,
                                              ).colorScheme.primary
                                              : Theme.of(
                                                context,
                                              ).colorScheme.onSurface,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      item.label,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color:
                                            item.index == _selectedIndex
                                                ? Theme.of(
                                                  context,
                                                ).colorScheme.primary
                                                : Theme.of(
                                                  context,
                                                ).colorScheme.onSurface,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                          .toList()
                      as List<Widget>,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
    required bool isPrimary,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isPrimary ? Colors.black : Colors.grey[100],
          shape: BoxShape.circle,
          border: isPrimary ? null : Border.all(color: Colors.grey[200]!),
        ),
        child: Icon(
          icon,
          size: 20,
          color: isPrimary ? Colors.white : Colors.black87,
        ),
      ),
    );
  }
}
