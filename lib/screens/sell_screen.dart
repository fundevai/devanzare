import 'package:flutter/material.dart';
import 'sell_screen_manual.dart';

class SellScreen extends StatefulWidget {
  final Function(int)? onTabChanged;
  final int? previousTabIndex;
  
  const SellScreen({Key? key, this.onTabChanged, this.previousTabIndex}) : super(key: key);

  @override
  _SellScreenState createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  // Culori pentru tema albă
  final Color primary = Color(0xFF4F46E5);
  final Color secondary = Color(0xFF7C3AED);
  final Color backgroundPrimary = Color(0xFFFFFFFF);
  final Color backgroundSecondary = Color(0xFFF9FAFB);
  final Color textPrimary = Color(0xFF1F2937);
  final Color textSecondary = Color(0xFF6B7280);
  final Color textTertiary = Color(0xFF9CA3AF);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Conținut principal
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Secțiunea Take photos
                    _buildTakePhotosSection(),
                    
                    SizedBox(height: 40),
                    
                    // Secțiunea Describe your product
                    _buildDescribeProductSection(),
                    
                    SizedBox(height: 40),
                    
                    // Link-ul pentru postare manuală
                    _buildManualPostLink(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: Icon(Icons.arrow_back, color: textPrimary, size: 28),
            onPressed: () {
              // Dacă e pe un route separat, face pop; altfel revine la tab-ul anterior
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
                return;
              }
              if (widget.onTabChanged != null && widget.previousTabIndex != null) {
                widget.onTabChanged!(widget.previousTabIndex!);
              } else if (widget.onTabChanged != null) {
                widget.onTabChanged!(0);
              }
            },
          ),
          Expanded(
            child: Center(
              child: Text(
                'Vinde un produs',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: 48), // Pentru a centra titlul
        ],
      ),
    );
  }

  Widget _buildTakePhotosSection() {
    return GestureDetector(
      onTap: () {
        // TODO: Implement photo taking functionality
      },
      child: Container(
        width: double.infinity,
        height: 120,
        decoration: BoxDecoration(
          color: Color(0xFFF3F4F6), // Gri deschis ca în imagine
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Color(0xFFE5E7EB)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt,
              color: textPrimary,
              size: 40,
            ),
            SizedBox(height: 12),
            Text(
              'Fă fotografii',
              style: TextStyle(
                color: textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescribeProductSection() {
    return Column(
      children: [
        Text(
          'Descrie produsul tău',
          style: TextStyle(
            color: textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: 20),
        GestureDetector(
          onTap: () {
            // TODO: Implement voice recording functionality
          },
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primary, secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: primary.withOpacity(0.3),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.mic,
              color: Colors.white,
              size: 40,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualPostLink() {
    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onTap: () {
          // Navighează către sell_screen_manual.dart
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => SellScreenManual(
                onTabChanged: widget.onTabChanged,
                previousTabIndex: widget.previousTabIndex,
              ),
            ),
          );
        },
        child: Text(
          'adaugă anunț manual',
          style: TextStyle(
            color: textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}
