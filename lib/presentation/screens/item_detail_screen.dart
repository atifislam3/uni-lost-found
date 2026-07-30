import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/item_model.dart';
import '../../core/widgets/status_badge.dart';
import '../../core/widgets/custom_button.dart';
import '../providers/item_provider.dart';

class ItemDetailScreen extends ConsumerWidget {
  final ItemModel item;

  const ItemDetailScreen({super.key, required this.item});

  // Helper to format the time passed since the item was reported
  String _timeAgo(DateTime d) {
    Duration diff = DateTime.now().difference(d);
    if (diff.inDays > 365) return "${(diff.inDays / 365).floor()}y ago";
    if (diff.inDays > 30) return "${(diff.inDays / 30).floor()}mo ago";
    if (diff.inDays > 7) return "${(diff.inDays / 7).floor()}w ago";
    if (diff.inDays > 0) return "${diff.inDays}d ago";
    if (diff.inHours > 0) return "${diff.inHours}h ago";
    if (diff.inMinutes > 0) return "${diff.inMinutes}m ago";
    return "just now";
  }

  // Launch WhatsApp directly with the contact number
  Future<void> _launchWhatsApp(BuildContext context, String number) async {
    final url = Uri.parse("https://wa.me/$number");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error: WhatsApp is not installed or could not be opened.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Delete Confirmation Dialog
  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item?'),
        content: const Text('Are you sure you want to delete this item? This action cannot be undone.'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx), 
            child: const Text('Cancel')
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final rtdb = ref.read(rtdbServiceProvider);
                await rtdb.deleteItem(item.id);
                
                // If there's an image, clean it up from Firebase Storage
                if (item.imageUrl != null && item.imageUrl!.isNotEmpty) {
                  final storage = ref.read(storageServiceProvider);
                  await storage.deleteImage(item.imageUrl!);
                }
                
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Item deleted successfully.'), backgroundColor: Colors.red),
                  );
                  Navigator.pop(context);
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Failed to delete: $e'), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Check if the current user is an admin
    final isAdminAsync = ref.watch(isAdminProvider);
    final bool isAdmin = isAdminAsync.value ?? false;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // 1. COLLAPSIBLE IMAGE HEADER
          SliverAppBar(
            expandedHeight: 320.h,
            pinned: true,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.5),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              Padding(
                padding: EdgeInsets.all(12.w),
                child: StatusBadge(status: item.status),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                onTap: () {
                  // Open full screen PhotoView on tap
                  if (item.imageUrl != null && item.imageUrl!.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          backgroundColor: Colors.black,
                          appBar: AppBar(
                            backgroundColor: Colors.black,
                            iconTheme: const IconThemeData(color: Colors.white),
                          ),
                          body: PhotoView(
                            imageProvider: CachedNetworkImageProvider(item.imageUrl!),
                            minScale: PhotoViewComputedScale.contained,
                            maxScale: PhotoViewComputedScale.covered * 2,
                          ),
                        ),
                      ),
                    );
                  }
                },
                child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl!,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Theme.of(context).cardColor,
                          child: const Center(child: CircularProgressIndicator()),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Theme.of(context).cardColor,
                          child: const Icon(Icons.image_not_supported, size: 50),
                        ),
                      )
                    : Container(
                        color: Theme.of(context).cardColor,
                        child: Icon(Icons.image_not_supported, size: 80.w, color: Theme.of(context).disabledColor),
                      ),
              ),
            ),
          ),
          
          // 2. CONTENT
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontSize: 24.sp,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  SizedBox(height: 12.h),
                  
                  // Status & Location Row
                  Row(
                    children: [
                      Container(
                        width: 10.w,
                        height: 10.w,
                        decoration: BoxDecoration(
                          color: item.status.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        item.status.label,
                        style: TextStyle(
                          color: item.status.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Icon(Icons.location_on, size: 16.sp, color: Colors.grey),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Text(
                          '${item.location} • ${_timeAgo(item.dateReported)}',
                          style: TextStyle(color: Colors.grey, fontSize: 14.sp),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 32.h),
                  
                  // Description Card
                  Text(
                    'Description',
                    style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(16.r),
                      border: Border.all(color: Theme.of(context).dividerColor),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    ),
                    child: Text(
                      item.description,
                      style: TextStyle(fontSize: 15.sp, height: 1.5),
                    ),
                  ),
                  
                  SizedBox(height: 40.h),
                  
                  // 3. ACTIONS
                  
                  // Primary Contact Button
                  if (item.status != ItemStatus.returned)
                    CustomButton(
                      text: 'Contact via WhatsApp',
                      onPressed: () => _launchWhatsApp(context, item.contactNumber),
                    ),
                  
                  // Admin / Owner Actions
                  if (isAdmin) ...[
                    SizedBox(height: 32.h),
                    const Divider(),
                    SizedBox(height: 20.h),
                    Text(
                      'Admin Actions',
                      style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold, color: Colors.grey),
                    ),
                    SizedBox(height: 16.h),
                    
                    if (!item.isApproved)
                      CustomButton(
                        text: 'Approve Post',
                        isSecondary: true,
                        onPressed: () async {
                          try {
                            final rtdb = ref.read(rtdbServiceProvider);
                            await rtdb.updateItem(item.id, {'isApproved': true});
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Post Approved!'), backgroundColor: Colors.green),
                              );
                              Navigator.pop(context); 
                            }
                          } catch(e) {
                            if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                            }
                          }
                        },
                      ),
                    if (!item.isApproved) SizedBox(height: 12.h),
                    
                    if (item.status != ItemStatus.returned)
                      CustomButton(
                        text: 'Mark as Returned',
                        isSecondary: true,
                        onPressed: () async {
                          try {
                            final rtdb = ref.read(rtdbServiceProvider);
                            await rtdb.updateItem(item.id, {'status': ItemStatus.returned.name});
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Marked as returned!'), backgroundColor: Colors.blue),
                              );
                              Navigator.pop(context);
                            }
                          } catch(e) {
                            if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
                            }
                          }
                        },
                      ),
                    if (item.status != ItemStatus.returned) SizedBox(height: 12.h),

                    OutlinedButton(
                      onPressed: () => _showDeleteDialog(context, ref),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.red, width: 1.5),
                        minimumSize: Size(double.infinity, 50.h),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                      ),
                      child: Text('Delete Item', style: TextStyle(color: Colors.red, fontSize: 16.sp, fontWeight: FontWeight.bold)),
                    ),
                  ],
                  
                  SizedBox(height: 60.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
