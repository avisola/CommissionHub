import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../../theme/app_theme.dart';
import '../../services/app_data_service.dart';

class FaceVerificationModal extends StatefulWidget {
  final AppDataService dataService;

  const FaceVerificationModal({
    super.key,
    required this.dataService,
  });

  @override
  State<FaceVerificationModal> createState() => _FaceVerificationModalState();
}

class _FaceVerificationModalState extends State<FaceVerificationModal> {
  int _step = 0;
  bool _isScanning = false;
  bool _isSuccess = false;

  final List<String> _instructions = [
    'Position your face inside the frame',
    'Blink slowly to verify liveness',
    'Turn your head slightly to the right',
    'Analyzing facial biometrics...',
  ];

  void _startVerification() {
    setState(() {
      _isScanning = true;
      _step = 0;
    });

    Timer.periodic(const Duration(milliseconds: 1400), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_step < _instructions.length - 1) {
        setState(() {
          _step++;
        });
      } else {
        timer.cancel();
        setState(() {
          _isScanning = false;
          _isSuccess = true;
        });
        widget.dataService.completeFaceVerification();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.blueSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.verified_user,
                  color: AppTheme.primaryBlue,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Live Face Verification',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    Text(
                      'Mandatory check to prevent fraud & bots',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMedium,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Biometric Frame Viewport
          Container(
            height: 260,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Simulated camera background
                Opacity(
                  opacity: 0.35,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.network(
                      widget.dataService.currentUser.avatarUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                ),

                // Oval face outline guide
                Container(
                  width: 160,
                  height: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    border: Border.all(
                      color: _isSuccess
                          ? AppTheme.escrowGreen
                          : (_isScanning ? AppTheme.primaryBlue : Colors.white.withValues(alpha: 0.6)),
                      width: 3,
                    ),
                  ),
                ),

                // Scanning animation line or success icon
                if (_isScanning)
                  const CircularProgressIndicator(
                    color: AppTheme.primaryBlue,
                    strokeWidth: 2,
                  ),

                if (_isSuccess)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(
                      color: AppTheme.escrowGreen,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 44,
                    ),
                  ),

                // Live status instruction pill
                Positioned(
                  bottom: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isSuccess
                          ? 'Biometric Match Confirmed! 🛡️'
                          : (_isScanning
                              ? _instructions[_step]
                              : 'Ready for Live Liveness Check'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Security note
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.blueSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.blueBorder.withValues(alpha: 0.5)),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: AppTheme.primaryBlue, size: 20),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'CommissionHub requires unblurred real faces to protect client funds and provider escrow payments.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: AppTheme.textMedium,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Action Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: _isSuccess ? AppTheme.escrowGreen : AppTheme.primaryBlue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
              ),
              onPressed: _isScanning
                  ? null
                  : (_isSuccess ? () => Navigator.pop(context) : _startVerification),
              child: Text(
                _isSuccess
                    ? 'Done (Verified Badge Awarded)'
                    : (_isScanning ? 'Verifying...' : 'Start Face Scan'),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
