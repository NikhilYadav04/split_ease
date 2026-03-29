import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/colors.dart';

void showErrorSnackbar(String message) {
  Get.snackbar(
    '',
    message,
    snackPosition: SnackPosition.BOTTOM,
    backgroundColor: SEColors.surfaceDeep,
    borderRadius: 12,
    margin: const EdgeInsets.all(16),
    duration: const Duration(seconds: 4),
    titleText: const SizedBox.shrink(),
    messageText: Text(
      message,
      style: const TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 14,
        color: SEColors.textPrimary,
      ),
    ),
    icon: const Icon(Icons.error_outline_rounded, color: SEColors.negative),
  );
}
