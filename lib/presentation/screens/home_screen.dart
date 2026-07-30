import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../providers/item_provider.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/shimmer_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/item_model.dart';
import 'report_item_screen.dart';
import 'item_detail_screen.dart';
import '../../routes.dart';
import 'admin_dashboard_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _currentIndex = 0;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onBottomNavTapped(int index, bool isAdmin) {
    if (index == 0) return;
    
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ReportItemScreen()),
      );
    } else if (index == 2 && isAdmin) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminDashboardScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredItemsState = ref.watch(filteredItemsProvider);
    final currentFilter = ref.watch(filterProvider);
    final isAdminAsync = ref.watch(isAdminProvider);
    
    final bool isAdmin = isAdminAsync.value ?? false;

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: 'Search title or location...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (value) => ref.read(searchProvider.notifier).state = value,
              )
            : const Text('UniFind', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchController.clear();
                  ref.read(searchProvider.notifier).state = '';
                }
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await ref.read(authServiceProvider).signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Re-fetch items by invalidating the View Model Provider
          ref.invalidate(itemViewModelProvider);
        },
        child: Column(
          children: [
            // Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Row(
                children: ['All', 'Lost', 'Found', 'Returned'].map((filter) {
                  final isSelected = currentFilter == filter;
                  return Padding(
                    padding: EdgeInsets.only(right: 8.w),
                    child: FilterChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (selected) {
                        ref.read(filterProvider.notifier).state = filter;
                      },
                      selectedColor: Theme.of(context).primaryColor.withOpacity(0.2),
                      checkmarkColor: Theme.of(context).primaryColor,
                    ),
                  );
                }).toList(),
              ),
            ),
            
            // Counter Cards
            Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w, bottom: 8.h),
              child: filteredItemsState.when(
                data: (List<ItemModel> items) {
                  int lostCount = items.where((i) => i.status == ItemStatus.lost).length;
                  int foundCount = items.where((i) => i.status == ItemStatus.found).length;
                  
                  return Row(
                    children: [
                      Expanded(child: _buildCounterCard(context, 'Lost', lostCount, Colors.red)),
                      SizedBox(width: 12.0),
                      Expanded(child: _buildCounterCard(context, 'Found', foundCount, Colors.green)),
                    ],
                  );
                },
                loading: () => const SizedBox.shrink(),
                error: (Object error, StackTrace stackTrace) => const SizedBox.shrink(),
              ),
            ),

            // Item List
            Expanded(
              child: filteredItemsState.when(
                loading: () => ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  itemCount: 4, // Show 4 shimmer placeholders
                  itemBuilder: (_, __) => const ShimmerCard(),
                ),
                error: (error, stack) => Center(
                  child: Text('Error loading items: $error'),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return ListView(
                      children: [
                        SizedBox(height: 100.h),
                        EmptyState(
                          onButtonPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const ReportItemScreen()),
                            );
                          },
                        ),
                      ],
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];
                      // Fade Transition for list items
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: Duration(milliseconds: 300 + (index * 50).clamp(0, 500)),
                        curve: Curves.easeOut,
                        builder: (context, value, child) {
                          return Opacity(
                            opacity: value,
                            child: Transform.translate(
                              offset: Offset(0, 20 * (1 - value)),
                              child: child,
                            ),
                          );
                        },
                        child: ItemCard(
                          item: item,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ReportItemScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => _onBottomNavTapped(index, isAdmin),
        selectedItemColor: Theme.of(context).primaryColor,
        items: [
          const BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          const BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline), label: 'Report'),
          if (isAdmin)
            const BottomNavigationBarItem(icon: Icon(Icons.admin_panel_settings), label: 'Admin'),
        ],
      ),
    );
  }

  Widget _buildCounterCard(BuildContext context, String title, int count, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 16.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }
}
