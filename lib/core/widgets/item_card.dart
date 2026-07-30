import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/item_model.dart';
import 'status_badge.dart';

class ItemCard extends StatelessWidget {
  final ItemModel item;
  final VoidCallback onTap;

  const ItemCard({super.key, required this.item, required this.onTap});

  Future<void> _launchWhatsApp() async {
    final url = Uri.parse("https://wa.me/${item.contactNumber}");
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Could not launch WhatsApp');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16.r),
      ),
      margin: EdgeInsets.only(bottom: 12.h),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Padding(
          padding: EdgeInsets.all(12.w),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Image with Hero Animation
              Hero(
                tag: 'image_${item.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16.r),
                  child: item.imageUrl != null && item.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: item.imageUrl!,
                          width: 90.w,
                          height: 90.w,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 90.w,
                            height: 90.w,
                            color: Theme.of(context).disabledColor.withOpacity(0.1),
                            child: const Center(child: CircularProgressIndicator()),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 90.w,
                            height: 90.w,
                            color: Theme.of(context).disabledColor.withOpacity(0.1),
                            child: const Icon(Icons.image_not_supported),
                          ),
                        )
                      : Container(
                          width: 90.w,
                          height: 90.w,
                          color: Theme.of(context).disabledColor.withOpacity(0.1),
                          child: const Icon(Icons.image_not_supported),
                        ),
                ),
              ),
              SizedBox(width: 16.w),
              // Right: Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusBadge(status: item.status),
                        if (item.status != ItemStatus.returned)
                          InkWell(
                            onTap: _launchWhatsApp,
                            child: Icon(
                              Icons.wechat_rounded, // Stand-in for WhatsApp
                              color: const Color(0xFF25D366),
                              size: 24.sp,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: 16.sp,
                          ),
                    ),
                    SizedBox(height: 4.h),
                    Row(
                      children: [
                        Icon(Icons.location_on, size: 14.sp, color: Colors.grey),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: Text(
                            '${item.location} • ${DateFormat('MMM d, yyyy').format(item.dateReported)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Colors.grey,
                                  fontSize: 12.sp,
                                ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      item.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 13.sp,
                            height: 1.3,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
