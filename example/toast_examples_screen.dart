// ignore_for_file: avoid_print
//
// Reference/demo screen for AppToastsUtils — not part of the app. It lives
// outside lib/ (and isn't exported from any core barrel) specifically so it
// can't be pulled into app code by accident; wire it up manually behind a
// dev-only route if you want to browse it.
import 'package:flutter/material.dart';

import 'package:flutter_template/core/utils/utils_exports.dart';

class ToastExamplesScreen extends StatelessWidget {
  const ToastExamplesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Toast Examples')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ============================================================
            // BASIC TOASTS
            // ============================================================
            const Text(
              'Basic Toasts:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showSuccess(context, 'Success message!'),
              child: const Text('Success Toast'),
            ),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showError(context, 'Error message!'),
              child: const Text('Error Toast'),
            ),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showWarning(context, 'Warning message!'),
              child: const Text('Warning Toast'),
            ),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showInfo(context, 'Info message!'),
              child: const Text('Info Toast'),
            ),

            const Divider(height: 32),

            // ============================================================
            // TOP POSITION
            // ============================================================
            const Text(
              'Top Position:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showSuccessTop(context, 'Success from top!'),
              child: const Text('Success Top'),
            ),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showErrorTop(context, 'Error from top!'),
              child: const Text('Error Top'),
            ),

            const Divider(height: 32),

            // ============================================================
            // BOTTOM POSITION
            // ============================================================
            const Text(
              'Bottom Position:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () => AppToastsUtils.showSuccessBottom(
                context,
                'Success from bottom!',
              ),
              child: const Text('Success Bottom'),
            ),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showErrorBottom(context, 'Error from bottom!'),
              child: const Text('Error Bottom'),
            ),

            const Divider(height: 32),

            // ============================================================
            // CORNER POSITIONS
            // ============================================================
            const Text(
              'Corner Positions:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showSuccessTopLeft(context, 'Top Left!'),
              child: const Text('Top Left'),
            ),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showSuccessTopRight(context, 'Top Right!'),
              child: const Text('Top Right'),
            ),

            ElevatedButton(
              onPressed: () =>
                  AppToastsUtils.showSuccessBottomLeft(context, 'Bottom Left!'),
              child: const Text('Bottom Left'),
            ),

            ElevatedButton(
              onPressed: () => AppToastsUtils.showSuccessBottomRight(
                context,
                'Bottom Right!',
              ),
              child: const Text('Bottom Right'),
            ),

            const Divider(height: 32),

            // ============================================================
            // CENTER POSITION
            // ============================================================
            const Text(
              'Center Position:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () => AppToastsUtils.showCenter(
                context,
                'Center toast!',
                type: ToastType.success,
              ),
              child: const Text('Center Toast'),
            ),

            const Divider(height: 32),

            // ============================================================
            // SPECIAL TOASTS
            // ============================================================
            const Text(
              'Special Toasts:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () {
                AppToastsUtils.showLoading(context, 'Loading data...');
                Future.delayed(const Duration(seconds: 3), () {
                  AppToastsUtils.dismissCurrent();
                  AppToastsUtils.showSuccess(context, 'Data loaded!');
                });
              },
              child: const Text('Loading Toast'),
            ),

            ElevatedButton(
              onPressed: () => AppToastsUtils.showWithAction(
                context,
                message: 'Item deleted',
                actionText: 'UNDO',
                onActionPressed: () {
                  AppToastsUtils.showSuccess(context, 'Undo successful!');
                },
              ),
              child: const Text('Toast with Action'),
            ),

            ElevatedButton(
              onPressed: () => AppToastsUtils.showPersistent(
                context,
                'This toast stays until dismissed',
                type: ToastType.warning,
              ),
              child: const Text('Persistent Toast'),
            ),

            ElevatedButton(
              onPressed: () => AppToastsUtils.showLong(
                context,
                'Long duration toast (5 seconds)',
                type: ToastType.info,
              ),
              child: const Text('Long Toast'),
            ),

            ElevatedButton(
              onPressed: () => AppToastsUtils.showShort(
                context,
                'Quick!',
                type: ToastType.info,
              ),
              child: const Text('Short Toast'),
            ),

            const Divider(height: 32),

            // ============================================================
            // CUSTOM TOAST
            // ============================================================
            const Text(
              'Custom Toast:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: () => AppToastsUtils.show(
                context,
                message: 'Fully customized toast!',
                title: 'Custom',
                backgroundColor: Colors.purple,
                icon: Icons.star,
                iconColor: Colors.amber,
                position: ToastPosition.bottom,
                duration: const Duration(seconds: 4),
                onTap: () {
                  print('Toast tapped!');
                },
              ),
              child: const Text('Custom Toast'),
            ),
          ],
        ),
      ),
    );
  }
}
