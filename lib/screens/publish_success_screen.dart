import 'package:flutter/material.dart';
import 'my_ads_screen.dart';

class PublishSuccessScreen extends StatefulWidget {
  final String? listingSlug;
  const PublishSuccessScreen({Key? key, this.listingSlug}) : super(key: key);

  @override
  State<PublishSuccessScreen> createState() => _PublishSuccessScreenState();
}

class _PublishSuccessScreenState extends State<PublishSuccessScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 2), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MyAdsScreen(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 72),
                SizedBox(height: 16),
                Text(
                  'Anunțul a fost publicat cu succes!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Te redirecționăm către pagina "Anunțurile mele"...',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[700]),
                ),
                SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(builder: (_) => MyAdsScreen()),
                      );
                    },
                    child: Text('Vezi anunțurile mele'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



