import "package:easy_localization/easy_localization.dart";
import "package:flutter/material.dart";

import "../../resources/color_manager.dart";
import "../../resources/routes_manager.dart";
import "../complaint.dart";
import "../complaint_forms_support_history.dart";

class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pushNamed(context, Routes.HomeRoute);
          },
        ),
        title: Text(
          'Support'.tr(),
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontFamily: 'poppins',
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        // AppBar background also white for consistency
        elevation: 0, // No shadow for the app bar
      ),

      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 60.0, bottom: 24.0),
              child: Row(
                children: [
                  Center(
                    child: Text(
                      'How_can_i_help_you'.tr(),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: ColorManager.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _buildHistoryListItem(
              context,
              iconWidget: Image.asset(
                'assets/images/png/Group 625772.png',
                width: 26.84,
                height: 42.0,
                color: Colors.black,
              ),
              normalText: 'Support'.tr(),
              boldText: 'History'.tr(),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => const ComplaintFormSupportScreenHistory(),
                  ),
                );
              },
            ),
            Divider(
              height: 23,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
            _buildHistoryListItem(
              context,
              iconWidget: Image.asset(
                'assets/images/png/brand-hipchat.png',
                width: 26.84,
                height: 42.0,
                color: Colors.black,
              ),
              boldText: 'Complaint_Support'.tr(),
              normalText: 'Customer'.tr(),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ComplaintSupportScreen(),
                  ),
                );
                print('Subscription History tapped');
              },
            ),
            Divider(
              height: 23.5,
              thickness: 1,
              indent: 20,
              endIndent: 20,
              color: ColorManager.divider,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryListItem(
    BuildContext context, {
    required Widget iconWidget,
    required String boldText,
    required String normalText,
    required VoidCallback onTap,
  }) {
    final TextStyle? baseStyle = Theme.of(context).textTheme.titleMedium;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.0),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.0),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: iconWidget,
            ),
            const SizedBox(width: 0.0),
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      normalText,
                      style: baseStyle?.copyWith(fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      boldText,
                      style: baseStyle?.copyWith(fontWeight: FontWeight.bold),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios,
              size: 16.0,
              color: Colors.black,
            ),
          ],
        ),
      ),
    );
  }
}
