import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';

class UserProfileScreen extends StatefulWidget {
  @override
  _UserProfileScreenState createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  Map<String, dynamic>? designData;
  
  // Culori din design-data.json
  late Color primary;
  late Color primaryDark;
  late Color primaryLight;
  late Color secondary;
  late Color secondaryDark;
  late Color secondaryLight;
  late Color backgroundPrimary;
  late Color backgroundSecondary;
  late Color backgroundTertiary;
  late Color textPrimary;
  late Color textSecondary;
  late Color textTertiary;
  late Color textWhite;
  
  int publishedCount = 0;
  int pendingCount = 0;
  int dueCount = 0;
  int deactivatedCount = 0;

  @override
  void initState() {
    super.initState();
    _loadDesignData();
  }
  
  Future<void> _loadDesignData() async {
    final String response = await rootBundle.loadString('design-data.json');
    final data = await json.decode(response);
    setState(() {
      designData = data;
      _initializeColors();
    });
  }
  
  void _initializeColors() {
    if (designData != null) {
      final colorScheme = designData!['color_scheme'];
      primary = Color(int.parse(colorScheme['primary']['main'].replaceAll('#', '0xFF')));
      primaryDark = Color(int.parse(colorScheme['primary']['dark'].replaceAll('#', '0xFF')));
      primaryLight = Color(int.parse(colorScheme['primary']['light'].replaceAll('#', '0xFF')));
      secondary = Color(int.parse(colorScheme['secondary']['main'].replaceAll('#', '0xFF')));
      secondaryDark = Color(int.parse(colorScheme['secondary']['dark'].replaceAll('#', '0xFF')));
      secondaryLight = Color(int.parse(colorScheme['secondary']['light'].replaceAll('#', '0xFF')));
      backgroundPrimary = Color(int.parse(colorScheme['background']['primary'].replaceAll('#', '0xFF')));
      backgroundSecondary = Color(int.parse(colorScheme['background']['secondary'].replaceAll('#', '0xFF')));
      backgroundTertiary = Color(int.parse(colorScheme['background']['tertiary'].replaceAll('#', '0xFF')));
      textPrimary = Color(int.parse(colorScheme['text']['primary'].replaceAll('#', '0xFF')));
      textSecondary = Color(int.parse(colorScheme['text']['secondary'].replaceAll('#', '0xFF')));
      textTertiary = Color(int.parse(colorScheme['text']['tertiary'].replaceAll('#', '0xFF')));
      textWhite = Color(int.parse(colorScheme['text']['white'].replaceAll('#', '0xFF')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (designData == null) {
      return Scaffold(
        backgroundColor: Colors.grey[900],
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }
    
    return Scaffold(
      backgroundColor: backgroundSecondary,
      body: SafeArea(
        child: SingleChildScrollView(
            child: Column(
            children: [
              // Header cu butonul EDITEAZĂ
              _buildHeader(),
              
              SizedBox(height: 20),
              
              // Informații utilizator cu avatar și butoane
              _buildUserInfoSection(),
              
              SizedBox(height: 20),
              
              // Secțiunea "Anunțurile tale"
              _buildMyAdsSection(),
              
              SizedBox(height: 20),
              
              // Secțiunea "Livrare"
              _buildDeliverySection(),
              
              SizedBox(height: 20),
              
              // Secțiunea "Vânzări"
              _buildSalesSection(),
              
              SizedBox(height: 20),
              
              // Secțiunea "Chat"
              _buildChatSection(),
              
              SizedBox(height: 20),
              
              // Secțiunea "Plăți"
              _buildPaymentsSection(),
              
              SizedBox(height: 20),
              
              // Secțiunea "Ratinguri"
              _buildRatingsSection(),
              
              SizedBox(height: 20),
              
              // Secțiunea "Setări și altele"
              _buildSettingsSection(),
              
              SizedBox(height: 20),
              
              // Butonul de ieșire
              _buildLogoutButton(),
              
              SizedBox(height: 100), // Spațiu pentru bottom navigation
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 240,
      child: Stack(
        children: [
          // Cercul mare teal din colțul dreapta sus
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryLight, secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.7), width: 5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 16,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
            ),
          ),
          // Gradient header bar
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryLight, secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
          // Butonul EDITEAZĂ
          Positioned(
            top: 20,
            right: 20,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: primary.withOpacity(0.3),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                'EDITEAZĂ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserInfoSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // Avatar și informații utilizator
          Row(
            children: [
              // Avatar
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withOpacity(0.6), width: 2),
                  gradient: LinearGradient(
                    colors: [primary, secondary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                  size: 40,
                ),
              ),
              
              SizedBox(width: 16),
              
              // Informații utilizator
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Salut, Florin!',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'ID: 6826615',
                      style: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          'Sold cont: 0.00 EGLD',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.info_outline,
                          color: Colors.white,
                          size: 16,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          SizedBox(height: 20),
          
          // Butoanele de acțiune
          _buildActionButtons(),
        ],
      ),
    );
  }
  
  Widget _buildActionButtons() {
    return Column(
      children: [
        // Butonul "Publică un anunț"
        Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [primary, secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: primary.withOpacity(0.3), blurRadius: 10, offset: Offset(0,4)),
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 16),
                child: Icon(Icons.add_circle_outline, color: Colors.white, size: 24),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Publică un anunț',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: 16),
                child: Icon(Icons.arrow_forward, color: Colors.white, size: 24),
              ),
            ],
          ),
        ),
        
        SizedBox(height: 12),
        
        // Butonul "Cumpără un pachet"
        Container(
          width: double.infinity,
          height: 50,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [secondary, primaryLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(color: secondary.withOpacity(0.3), blurRadius: 10, offset: Offset(0,4)),
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: EdgeInsets.only(left: 16),
                child: Icon(Icons.workspace_premium_outlined, color: Colors.white, size: 24),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    'Cumpără un pachet',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(right: 16),
                child: Icon(Icons.arrow_forward, color: Colors.white, size: 24),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMyAdsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Anunțurile tale',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                if (publishedCount > 0) ...[
                  _buildMenuItem('Anunțuri publicate', publishedCount.toString(), Icons.arrow_forward_ios),
                  Divider(color: Colors.grey[300], height: 1),
                ],
                if (pendingCount > 0) ...[
                  _buildMenuItem('Anunțuri în așteptare', pendingCount.toString(), Icons.arrow_forward_ios),
                  Divider(color: Colors.grey[300], height: 1),
                ],
                if (dueCount > 0) ...[
                  _buildMenuItem('De plătit', dueCount.toString(), Icons.arrow_forward_ios),
                  Divider(color: Colors.grey[300], height: 1),
                ],
                if (deactivatedCount > 0)
                  _buildMenuItem('Anunțuri dezactivate', deactivatedCount.toString(), Icons.arrow_forward_ios),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDeliverySection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Livrare',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: _buildMenuItem('Achiziții', null, Icons.arrow_forward_ios),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSalesSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Vânzări',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: _buildMenuItem('Sesizări și retururi', null, Icons.arrow_forward_ios),
          ),
        ],
      ),
    );
  }
  
  Widget _buildChatSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chat',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildMenuItem('Conversații active', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Coșul de gunoi', null, Icons.arrow_forward_ios),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildPaymentsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Plăți',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildMenuItem('Soldul tău', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Istoricul plăților', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Facturi', null, Icons.arrow_forward_ios),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildRatingsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Ratinguri',
                style: TextStyle(
                  color: textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(width: 8),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'NOU',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildMenuItem('Vânzători de evaluat', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Ratinguri acordate', null, Icons.arrow_forward_ios),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMenuItem(String title, String? badge, IconData trailingIcon) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: textPrimary,
          fontSize: 16,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge != null) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, secondary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 8),
          ],
          Icon(
            trailingIcon,
            color: textSecondary,
            size: 16,
          ),
        ],
      ),
      onTap: () {},
    );
  }

  Widget _buildSettingsSection() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Setări și altele',
            style: TextStyle(
              color: textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                _buildMenuItem('Setări', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Ajutor', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Termeni și condiții', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Politica de confidențialitate', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Politica privind modulele cookie și tehnologii similare', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Setări module cookie', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Informații Ordin 225/2023', null, Icons.arrow_forward_ios),
                Divider(color: Colors.grey[300], height: 1),
                _buildMenuItem('Despre aplicație', null, Icons.arrow_forward_ios),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLogoutButton() {
    return Center(
      child: TextButton(
        onPressed: () {
          // Logica de deconectare
        },
        child: Text(
          'Ieși din cont',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }

}
