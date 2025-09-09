import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/texts.dart';
import '../../../../utils/utils.dart'; // For toast messages
import 'custom_widgets/back_button.dart'; // Adjust the import path as needed
import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../controllers/auth_controller.dart';
import '../../../../utils/colors.dart';
import '../../../../utils/texts.dart';
import 'custom_widgets/back_button.dart';

class AllergyHistoryScreen extends StatefulWidget {
  const AllergyHistoryScreen({super.key});

  @override
  State<AllergyHistoryScreen> createState() => _AllergyHistoryScreenState();
}

class _AllergyHistoryScreenState extends State<AllergyHistoryScreen> {
  final AuthController authController = Get.find<AuthController>();
  final RxMap<String, bool> selectedAllergies = <String, bool>{}.obs;
  late SharedPreferences prefs;
  bool isInitialized = false;

  @override
  void initState() {
    super.initState();
    // Initialize after the first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
    });
  }

  Future<void> _initializeData() async {
    // Initialize SharedPreferences
    prefs = await SharedPreferences.getInstance();

    // Fetch allergy history from backend
    await authController.consentSetting();

    // Load previously selected allergies from SharedPreferences
    await _loadSelectedAllergies();

    // Initialize allergies
    _initializeAllergies();

    // Update UI after initialization
    setState(() {
      isInitialized = true;
    });
  }

  Future<void> _loadSelectedAllergies() async {
    // Load selected allergies from SharedPreferences
    String? storedAllergies = prefs.getString('selected_allergies');
    if (storedAllergies != null) {
      List<dynamic> selectedAllergiesList = jsonDecode(storedAllergies);
      // Update selectedAllergies reactively
      selectedAllergies.assignAll({
        for (String allergy in authController.allergicHistory)
          allergy: selectedAllergiesList.contains(allergy)
      });
    }
  }

  void _initializeAllergies() {
    // Initialize all allergies to false if not already present
    for (String allergy in authController.allergicHistory) {
      selectedAllergies.putIfAbsent(allergy, () => false);
    }
  }

  Future<void> _saveSelectedAllergies(List<String> selectedAllergiesList) async {
    // Save selected allergies to SharedPreferences
    await prefs.setString('selected_allergies', jsonEncode(selectedAllergiesList));
  }

  void _showUpdateNotification() {
    // Show a snackbar to notify the user that data has been updated
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Allergy history updated successfully!',
          style: inter500(Colors.white, 16.sp),
        ),
        backgroundColor: const Color(0xFF9F8CFF),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFD9D9D9),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          physics: const AlwaysScrollableScrollPhysics(),
          child: Center(
            child: Container(
              width: 350.w,
              padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomBackButton(
                    icon: CupertinoIcons.back,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    "Enter your allergy history details",
                    style: poppins700(Colors.black, 18.sp),
                  ),
                  SizedBox(height: 5.h),
                  Text(
                    "Please tick the following allergies that you have",
                    style: inter500(Colors.black54, 14.sp),
                  ),
                  SizedBox(height: 20.h),
                  !isInitialized
                      ? const Center(child: CircularProgressIndicator())
                      : Obx(
                        () => authController.loading.value
                        ? const Center(child: CircularProgressIndicator())
                        : authController.allergicHistory.isEmpty
                        ? Text(
                      "No allergies recorded.",
                      style: inter500(Colors.grey, 14.sp),
                    )
                        : Column(
                      children: authController.allergicHistory.map((allergy) {
                        return GestureDetector(
                          onTap: () {
                            // Update reactively
                            selectedAllergies[allergy] =
                            !(selectedAllergies[allergy] ?? false);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: selectedAllergies[allergy] == true
                                  ? const Color(0xFFF3E8FF)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(10.r),
                              border: Border.all(
                                color: selectedAllergies[allergy] == true
                                    ? const Color(0xFF9F8CFF)
                                    : Colors.grey.shade300,
                                width: 2,
                              ),
                            ),
                            padding: EdgeInsets.symmetric(
                                horizontal: 12.w, vertical: 8.h),
                            margin: EdgeInsets.symmetric(vertical: 5.h),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: Colors.purple.shade100,
                                  child: const Icon(
                                    Icons.health_and_safety,
                                    color: Color(0xFF9F8CFF),
                                  ),
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    allergy,
                                    style: inter500(Colors.black, 16.sp),
                                  ),
                                ),
                                Container(
                                  height: 24.h,
                                  width: 24.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: selectedAllergies[allergy] == true
                                        ? const Color(0xFF9F8CFF)
                                        : Colors.transparent,
                                    border: selectedAllergies[allergy] == true
                                        ? null
                                        : Border.all(color: Colors.grey.shade400),
                                  ),
                                  child: selectedAllergies[allergy] == true
                                      ? const Icon(Icons.check,
                                      color: Colors.white, size: 18)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: 30.h),
                  !isInitialized
                      ? const SizedBox.shrink()
                      : Obx(
                        () => authController.loading.value
                        ? const Center(child: CircularProgressIndicator())
                        : GestureDetector(
                      onTap: () async {
                        final selectedAllergiesList = selectedAllergies.entries
                            .where((entry) => entry.value == true)
                            .map((entry) => entry.key)
                            .toList();
                        final formattedString = jsonEncode(selectedAllergiesList);
                        final formattedAllergiesList = selectedAllergiesList
                            .map((allergy) => {
                          "date": DateTime.now().toString(),
                          "allergic_history": allergy,
                          "is_added": true,
                        })
                            .toList();
                        final formattedStringList =
                        jsonEncode(formattedAllergiesList);

                        try {
                          // Save selected allergies to SharedPreferences
                          await _saveSelectedAllergies(selectedAllergiesList);

                          // Update backend
                          await authController.updateAllergyHistory(
                            history: formattedString,
                            updateHistory: formattedStringList,
                          );

                          // Show notification
                          _showUpdateNotification();

                          // Navigate back
                          Navigator.pop(context);
                        } catch (error) {
                          // Show error notification
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Failed to update allergy history: $error',
                                style: inter500(Colors.white, 16.sp),
                              ),
                              backgroundColor: Colors.red,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      },
                      child: Container(
                        width: double.infinity,
                        height: 50.h,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10.r),
                          color: const Color(0xFF9F8CFF),
                        ),
                        child: Center(
                          child: Text(
                            'Confirm',
                            style: inter600(Colors.white, 16.sp),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
// class AllergyHistoryScreen extends StatefulWidget {
//   const AllergyHistoryScreen({super.key});
//
//   @override
//   State<AllergyHistoryScreen> createState() => _AllergyHistoryScreenState();
// }
//
// class _AllergyHistoryScreenState extends State<AllergyHistoryScreen> {
//   final AuthController authController = Get.find<AuthController>();
//   final RxMap<String, bool> selectedAllergies = <String, bool>{}.obs;
//
//   @override
//   void initState() {
//     super.initState();
//     // Fetch allergy history when the page is initialized
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       authController.consentSetting().then((_) {
//         // Initialize selectedAllergies with existing allergies
//         for (var allergy in authController.allergicHistory) {
//           selectedAllergies[allergy] = false;
//         }
//       });
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFD9D9D9),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: EdgeInsets.symmetric(vertical: 20.h),
//           physics: const AlwaysScrollableScrollPhysics(),
//           child: Center(
//             child: Container(
//               width: 350.w,
//               padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 20.w),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20.r),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Obx(
//                     () => Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     GestureDetector(
//                       onTap: () => Get.back(),
//                       child: const Icon(Icons.arrow_back, size: 28),
//                     ),
//                     SizedBox(height: 10.h),
//                     Text(
//                       "Enter your allergy history details",
//                       style: poppins700(Colors.black, 18.sp),
//                     ),
//                     SizedBox(height: 5.h),
//                     Text(
//                       "Please tick the following allergies that you have",
//                       style: inter500(Colors.black54, 14.sp),
//                     ),
//                     SizedBox(height: 20.h),
//                     authController.loading.value
//                         ? const Center(child: CircularProgressIndicator())
//                         : authController.allergicHistory.isEmpty
//                         ? Text(
//                       "No allergies recorded.",
//                       style: inter500(Colors.grey, 14.sp),
//                     )
//                         : Column(
//                       children: authController.allergicHistory.map((allergy) {
//                         // Initialize the allergy in selectedAllergies map if not present
//                         if (!selectedAllergies.containsKey(allergy)) {
//                           selectedAllergies[allergy] = false;
//                         }
//                         return GestureDetector(
//                           onTap: () {
//                             selectedAllergies[allergy] = !(selectedAllergies[allergy] ?? false);
//                           },
//                           child: Container(
//                             decoration: BoxDecoration(
//                               color: selectedAllergies[allergy] == true
//                                   ? const Color(0xFFF3E8FF)
//                                   : Colors.white,
//                               borderRadius: BorderRadius.circular(10.r),
//                               border: Border.all(
//                                 color: selectedAllergies[allergy] == true
//                                     ? const Color(0xFF9F8CFF)
//                                     : Colors.grey.shade300,
//                                 width: 2,
//                               ),
//                             ),
//                             padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
//                             margin: EdgeInsets.symmetric(vertical: 5.h),
//                             child: Row(
//                               children: [
//                                 CircleAvatar(
//                                   backgroundColor: Colors.purple.shade100,
//                                   child: const Icon(
//                                     Icons.health_and_safety,
//                                     color: Color(0xFF9F8CFF),
//                                   ),
//                                 ),
//                                 SizedBox(width: 10.w),
//                                 Expanded(
//                                   child: Text(
//                                     allergy,
//                                     style: inter500(Colors.black, 16.sp),
//                                   ),
//                                 ),
//                                 Container(
//                                   height: 24.h,
//                                   width: 24.w,
//                                   decoration: BoxDecoration(
//                                     shape: BoxShape.circle,
//                                     color: selectedAllergies[allergy] == true
//                                         ? const Color(0xFF9F8CFF)
//                                         : Colors.transparent,
//                                     border: selectedAllergies[allergy] == true
//                                         ? null
//                                         : Border.all(color: Colors.grey.shade400),
//                                   ),
//                                   child: selectedAllergies[allergy] == true
//                                       ? const Icon(Icons.check, color: Colors.white, size: 18)
//                                       : null,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         );
//                       }).toList(),
//                     ),
//                     SizedBox(height: 30.h),
//                     authController.loading.value
//                         ? const Center(child: CircularProgressIndicator())
//                         : GestureDetector(
//                       onTap: () {
//                         final selectedAllergiesList = selectedAllergies.entries
//                             .where((entry) => entry.value == true)
//                             .map((entry) => entry.key)
//                             .toList();
//                         final formattedString = jsonEncode(selectedAllergiesList);
//                         final formattedAllergiesList = selectedAllergiesList
//                             .map((allergy) => {
//                           "date": DateTime.now().toString(),
//                           "allergic_history": allergy,
//                           "is_added": true,
//                         })
//                             .toList();
//                         final formattedStringList = jsonEncode(formattedAllergiesList);
//
//                         if (selectedAllergiesList.isNotEmpty) {
//                           authController
//                               .updateAllergyHistory(
//                             history: formattedString,
//                             updateHistory: formattedStringList,
//                           )
//                               .then((_) {
//                             Utils.toastMessageCenter("Allergy history updated successfully");
//                             Navigator.pop(context);
//                           }).catchError((error) {
//                             Utils.toastMessageCenter("Failed to update allergy history: $error");
//                           });
//                         } else {
//                           Navigator.pop(context);
//                         }
//                       },
//                       child: Container(
//                         width: double.infinity,
//                         height: 50.h,
//                         decoration: BoxDecoration(
//                           borderRadius: BorderRadius.circular(10.r),
//                           color: const Color(0xFF9F8CFF),
//                         ),
//                         child: Center(
//                           child: Text(
//                             'Confirm',
//                             style: inter600(Colors.white, 16.sp),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }