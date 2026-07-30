import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../core/widgets/item_card.dart';
import '../../core/widgets/shimmer_card.dart';
import '../../core/widgets/empty_state.dart';
import '../../data/models/item_model.dart';
import '../providers/item_provider.dart';
import 'item_detail_screen.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  String _filterStatus = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _approveItem(ItemModel item) async {
    try {
      final rtdb = ref.read(rtdbServiceProvider);
      await rtdb.updateItem(item.id, {'isApproved': true});
      // TODO: Trigger Firebase Cloud Function to send FCM notification to the owner here
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Item Approved!'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _deleteItem(ItemModel item) async {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item?'),
        content: const Text('This will permanently delete the item from the database.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final rtdb = ref.read(rtdbServiceProvider);
                await rtdb.deleteItem(item.id);
                // Clean up Firebase Storage
                if (item.imageUrl != null && item.imageUrl!.isNotEmpty) {
                  final storage = ref.read(storageServiceProvider);
                  await storage.deleteImage(item.imageUrl!);
                }
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Item Deleted'), backgroundColor: Colors.red),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Listen to real-time streams
    final pendingAsync = ref.watch(pendingItemsStreamProvider);
    final allAsync = ref.watch(allItemsStreamProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Pending Approvals'),
            Tab(text: 'All Items'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // =========================
          // TAB 1: PENDING APPROVALS
          // =========================
          pendingAsync.when(
            loading: () => ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: 4,
              itemBuilder: (_, __) => const ShimmerCard(),
            ),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (items) {
              if (items.isEmpty) {
                return EmptyState(
                  title: 'No pending items',
                  subtitle: 'You are all caught up!',
                  buttonText: 'Refresh',
                  icon: Icons.check_circle_outline,
                  onButtonPressed: () => ref.refresh(pendingItemsStreamProvider),
                );
              }
              return ListView.builder(
                padding: EdgeInsets.all(16.w),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Squeeze the card to fit action buttons
                      Expanded(
                        child: ItemCard(
                          item: item,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
                          ),
                        ),
                      ),
                      // Quick Actions Column
                      Padding(
                        padding: EdgeInsets.only(left: 8.w),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle),
                              child: IconButton(
                                icon: const Icon(Icons.check, color: Colors.green),
                                onPressed: () => _approveItem(item),
                              ),
                            ),
                            SizedBox(height: 8.h),
                            Container(
                              decoration: BoxDecoration(color: Colors.red.withOpacity(0.1), shape: BoxShape.circle),
                              child: IconButton(
                                icon: const Icon(Icons.close, color: Colors.red),
                                onPressed: () => _deleteItem(item),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  );
                },
              );
            },
          ),

          // =========================
          // TAB 2: ALL ITEMS
          // =========================
          Column(
            children: [
              // Search & Filter Row
              Container(
                padding: EdgeInsets.all(16.w),
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextField(
                        decoration: InputDecoration(
                          hintText: 'Search title...',
                          prefixIcon: const Icon(Icons.search),
                          filled: true,
                          fillColor: Theme.of(context).cardColor,
                          contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16.w),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r), borderSide: BorderSide.none),
                        ),
                        onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      flex: 1,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 8.w),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _filterStatus,
                            isExpanded: true,
                            items: ['All', 'Lost', 'Found', 'Returned']
                                .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                                .toList(),
                            onChanged: (val) => setState(() => _filterStatus = val!),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Stats Row
              allAsync.whenData((items) {
                final total = items.length;
                final pending = items.where((i) => !i.isApproved).length;
                final approved = items.where((i) => i.isApproved).length;
                final returned = items.where((i) => i.status == ItemStatus.returned).length;
                
                return Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat('Total', total, Colors.blue),
                      _stat('Pending', pending, Colors.orange),
                      _stat('Approved', approved, Colors.green),
                      _stat('Returned', returned, Colors.grey),
                    ],
                  ),
                );
              }).value ?? const SizedBox.shrink(),
              
              const Divider(),

              Expanded(
                child: allAsync.when(
                  loading: () => ListView.builder(
                    padding: EdgeInsets.all(16.w),
                    itemCount: 4,
                    itemBuilder: (_, __) => const ShimmerCard(),
                  ),
                  error: (e, _) => Center(child: Text('Error: $e')),
                  data: (items) {
                    // Local filtering
                    final filtered = items.where((item) {
                      if (_filterStatus != 'All' && item.status.name.toLowerCase() != _filterStatus.toLowerCase()) return false;
                      if (_searchQuery.isNotEmpty && !item.title.toLowerCase().contains(_searchQuery)) return false;
                      return true;
                    }).toList();

                    if (filtered.isEmpty) {
                      return EmptyState(
                        title: 'No items match',
                        subtitle: 'Try changing your filters.',
                        buttonText: 'Clear Filters',
                        onButtonPressed: () => setState(() { _searchQuery = ''; _filterStatus = 'All'; }),
                      );
                    }

                    return ListView.builder(
                      padding: EdgeInsets.all(16.w),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return InkWell(
                          onLongPress: () => _deleteItem(item), // Quick delete gesture
                          child: ItemCard(
                            item: item,
                            onTap: () => Navigator.push(
                              context, 
                              MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item))
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, int count, Color color) {
    return Column(
      children: [
        Text(count.toString(), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20.sp, color: color)),
        Text(label, style: TextStyle(color: Colors.grey, fontSize: 12.sp)),
      ],
    );
  }
}
