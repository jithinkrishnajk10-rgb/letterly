
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'firebase_options.dart';
import 'create_letter_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Print Firebase configuration details
  debugPrint('========== FIREBASE DETAILS ==========');
  debugPrint('Project ID: ${Firebase.app().options.projectId}');
  debugPrint('App ID: ${Firebase.app().options.appId}');
  debugPrint('Platform: ${kIsWeb ? "WEB" : "ANDROID"}');

  try {
    // Activate App Check according to platform
    if (kIsWeb) {
      debugPrint('Activating Web App Check...');

      await FirebaseAppCheck.instance.activate(
        providerWeb: WebDebugProvider(),
      );
    } else {
      debugPrint('Activating Android App Check...');

      await FirebaseAppCheck.instance.activate(
        providerAndroid: const AndroidDebugProvider(),
      );
    }

    debugPrint('App Check activated successfully.');

    // Enable automatic token refresh
    await FirebaseAppCheck.instance.setTokenAutoRefreshEnabled(true);

    debugPrint('App Check auto refresh enabled.');

    // Test App Check token generation
    debugPrint('Testing App Check token...');

    final token = await FirebaseAppCheck.instance.getToken(true);

    if (token != null && token.isNotEmpty) {
      debugPrint('APP CHECK TOKEN FETCH: SUCCESS');
    } else {
      debugPrint('APP CHECK TOKEN FETCH: NULL');
    }

  } catch (e, stackTrace) {
    debugPrint('========== APP CHECK ERROR ==========');
    debugPrint('APP CHECK TOKEN FETCH: FAILED');
    debugPrint('ERROR: $e');
    debugPrint('ERROR TYPE: ${e.runtimeType}');
    debugPrint('STACK TRACE: $stackTrace');
    debugPrint('=====================================');
  }

  debugPrint('Firebase initialization completed.');

  runApp(const LetterlyaApp());
}

class LetterlyaApp extends StatelessWidget {
  const LetterlyaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'LETTERLY',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F8FC),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3457D5),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color primaryColor = Color(0xFF3457D5);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF7F8FC),
        elevation: 0,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/logo.png',
              height: 38,
              width: 38,
              fit: BoxFit.contain,
            ),
            const SizedBox(width: 10),
            const Text(
              'LETTERLY',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                fontSize: 20,
                color: primaryColor,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.account_circle_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;

          // Responsive maximum content width
          final contentWidth = screenWidth > 1100
              ? 1000.0
              : screenWidth > 700
              ? 750.0
              : screenWidth;

          final horizontalPadding =
          screenWidth < 400 ? 16.0 : 24.0;

          return SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: contentWidth,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 25,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello there!',
                        style: TextStyle(
                          fontSize: screenWidth < 400 ? 25 : 30,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      const Text(
                        'Create professional college letters in seconds.',
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // Main Banner
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(
                          screenWidth < 400 ? 20 : 30,
                        ),
                        decoration: BoxDecoration(
                          color: primaryColor,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.auto_awesome,
                              color: Colors.white,
                              size: 38,
                            ),

                            const SizedBox(height: 18),

                            Text(
                              'Your Letters,\nPerfectly Written.',
                              style: TextStyle(
                                fontSize:
                                screenWidth < 400 ? 25 : 32,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 12),

                            const Text(
                              'Turn your simple ideas into professional letters with AI.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 15,
                              ),
                            ),

                            const SizedBox(height: 25),

                            // Create Letter Button
                            SizedBox(
                              width: screenWidth < 600
                                  ? double.infinity
                                  : 260,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      const CreateLetterScreen(),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.add),
                                label: const Text(
                                  'Create New Letter',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: primaryColor,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 17,
                                    horizontal: 20,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 35),

                      const Text(
                        'What can LETTERLY do?',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Responsive feature cards
                      if (screenWidth >= 700)
                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: featureCard(
                                Icons.auto_awesome,
                                'AI Letter Generation',
                                'Generate professional letters using simple keywords.',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: featureCard(
                                Icons.edit_note,
                                'Easy Editing',
                                'Edit and customize your generated letters.',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: featureCard(
                                Icons.picture_as_pdf,
                                'PDF Download',
                                'Download letters with the official college letterhead.',
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            featureCard(
                              Icons.auto_awesome,
                              'AI Letter Generation',
                              'Generate professional letters using simple keywords.',
                            ),
                            featureCard(
                              Icons.edit_note,
                              'Easy Editing',
                              'Edit and customize your generated letters.',
                            ),
                            featureCard(
                              Icons.picture_as_pdf,
                              'PDF Download',
                              'Download letters with the official college letterhead.',
                            ),
                          ],
                        ),

                      const SizedBox(height: 35),

                      const Center(
                        child: Text(
                          'LETTERLY • Smart Letter Generator',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget featureCard(
      IconData icon,
      String title,
      String description,
      ) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 5,
          ),
          leading: CircleAvatar(
            backgroundColor: const Color(0xFFE9EDFF),
            child: Icon(
              icon,
              color: primaryColor,
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          subtitle: Text(
            description,
            style: const TextStyle(fontSize: 12),
          ),
        ),
      ),
    );
  }
}
