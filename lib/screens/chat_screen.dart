import 'package:flutter/material.dart';

class ChatScreen extends StatefulWidget {
  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  // Culori din design-data.json
  final Color primary = Color(0xFF4F46E5);
  final Color primaryDark = Color(0xFF4338CA);
  final Color primaryLight = Color(0xFF6366F1);
  final Color secondary = Color(0xFF7C3AED);
  final Color secondaryDark = Color(0xFF6D28D9);
  final Color secondaryLight = Color(0xFF8B5CF6);
  final Color backgroundPrimary = Color(0xFFFFFFFF);
  final Color backgroundSecondary = Color(0xFFF9FAFB);
  final Color backgroundTertiary = Color(0xFFF3F4F6);
  final Color textPrimary = Color(0xFF1F2937);
  final Color textSecondary = Color(0xFF6B7280);
  final Color textTertiary = Color(0xFF9CA3AF);
  final Color textWhite = Color(0xFFFFFFFF);
  final Color success = Color(0xFF10B981);
  final Color warning = Color(0xFFF59E0B);
  final Color error = Color(0xFFEF4444);
  final Color info = Color(0xFF3B82F6);

  int _selectedCategory = 0; // 0 = De cumpărat, 1 = De vândut

  // Date demo pentru conversații - De cumpărat
  List<Map<String, dynamic>> conversationsBuy = [
    {
      "name": "Alex",
      "status": "Inactiv",
      "lastMessage": "Honor V5, sigilat, 512GB gol...",
      "date": "15.09",
      "phone": "Da. 0769203300",
      "avatar": "📱",
      "isRead": true,
    },
    {
      "name": "Marian",
      "status": "Inactiv", 
      "lastMessage": "HUAWEI FreeBuds 6 (NOI)",
      "date": "28.07",
      "avatar": "🎧",
      "isRead": true,
    },
    {
      "name": "razvanmoc73",
      "status": "Inactiv",
      "lastMessage": "Cu plăcere.",
      "date": "27.07", 
      "avatar": "🎧",
      "isRead": true,
    },
    {
      "name": "ovidiudruta",
      "status": "Inactiv",
      "lastMessage": "Huawei Freebuds 6 black, s...",
      "date": "06.07",
      "avatar": "🎧",
      "isRead": true,
    },
  ];

  // Date demo pentru conversații - De vândut
  List<Map<String, dynamic>> conversationsSell = [
    {
      "name": "Maria",
      "status": "Activ",
      "lastMessage": "Interesat de iPhone-ul tău. Prețul final?",
      "date": "12.09",
      "phone": "Da. 0723456789",
      "avatar": "👩",
      "isRead": true,
    },
    {
      "name": "Andrei",
      "status": "Inactiv",
      "lastMessage": "Când pot să vin să văd mașina?",
      "date": "10.09",
      "avatar": "👨",
      "isRead": true,
    },
    {
      "name": "Elena",
      "status": "Activ",
      "lastMessage": "Îți dau 8000 RON pentru laptop.",
      "date": "08.09",
      "avatar": "👩‍💼",
      "isRead": false,
    },
    {
      "name": "Cristian",
      "status": "Inactiv",
      "lastMessage": "Apartamentul mai este disponibil?",
      "date": "05.09",
      "avatar": "👨‍💼",
      "isRead": true,
    },
    {
      "name": "Ana",
      "status": "Activ",
      "lastMessage": "Pot să negociez prețul pentru bicicletă?",
      "date": "03.09",
      "avatar": "🚴‍♀️",
      "isRead": false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundSecondary,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(),
            
            // Selector categorii
            _buildCategorySelector(),
            
            // Conținut principal
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Secțiunea NECITITE
                    _buildUnreadSection(),
                    
                    SizedBox(height: 24),
                    
                    // Secțiunea CITITE
                    _buildReadSection(),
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
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryLight, secondary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.3),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Chat',
            style: TextStyle(
              color: textWhite,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.bookmark_outline, color: textWhite, size: 24),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(Icons.delete_outline, color: textWhite, size: 24),
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySelector() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildCategoryButton('De cumpărat', 0),
          ),
          SizedBox(width: 12),
          Expanded(
            child: _buildCategoryButton('De vândut', 1),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryButton(String title, int index) {
    bool isSelected = _selectedCategory == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategory = index;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? textWhite : textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildUnreadSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NECITITE',
            style: TextStyle(
              color: textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 16),
          // Banner "Ești la zi!"
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: backgroundPrimary,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.celebration,
                      color: Colors.yellow,
                      size: 24,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Ești la zi!',
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                // Confetti decorative
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildConfetti(Colors.yellow),
                    _buildConfetti(Colors.blue),
                    _buildConfetti(Colors.green),
                    _buildConfetti(Colors.pink),
                    _buildConfetti(Colors.orange),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfetti(Color color) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }

  Widget _buildReadSection() {
    // Selectează conversațiile în funcție de tab-ul activ
    List<Map<String, dynamic>> currentConversations = _selectedCategory == 0 
        ? conversationsBuy 
        : conversationsSell;
    
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CITITE',
            style: TextStyle(
              color: textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.2,
            ),
          ),
          SizedBox(height: 16),
          // Lista conversațiilor
          ...currentConversations.map((conversation) => _buildConversationItem(conversation)).toList(),
        ],
      ),
    );
  }

  Widget _buildConversationItem(Map<String, dynamic> conversation) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: backgroundPrimary,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: backgroundTertiary,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Center(
              child: Text(
                conversation['avatar'],
                style: TextStyle(fontSize: 24),
              ),
            ),
          ),
          
          SizedBox(width: 12),
          
          // Conținut conversație
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      conversation['name'],
                      style: TextStyle(
                        color: textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 8),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: conversation['status'] == 'Activ' ? success.withOpacity(0.1) : backgroundTertiary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        conversation['status'],
                        style: TextStyle(
                          color: conversation['status'] == 'Activ' ? success : textPrimary,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  conversation['lastMessage'],
                  style: TextStyle(
                    color: textSecondary,
                    fontSize: 14,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (conversation['phone'] != null) ...[
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.check_circle, color: primary, size: 16),
                      SizedBox(width: 4),
                      Text(
                        conversation['phone'],
                        style: TextStyle(
                          color: textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          
          // Partea dreaptă
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                conversation['date'],
                style: TextStyle(
                  color: textSecondary,
                  fontSize: 12,
                ),
              ),
              SizedBox(height: 8),
              Icon(
                Icons.bookmark_outline,
                color: textSecondary,
                size: 20,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
