import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_overlay_window/flutter_overlay_window.dart'; // Overlay tool

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // 1. Initialize Firebase first
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyC6bv4LL7W82IXcopcsTK8901GAp6EOSHQ',
      appId: '1:556220239330:android:311606c4953e4fcc06fdbb',
      messagingSenderId: '556220239330',
      projectId: 'sahayak-8d7e6',
    ),
  );
  
  runApp(const SahayakApp());
}

// 2. This is the background entry point that Android looks for
@pragma("vm:entry-point")
void overlayMain() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FloatingTrueButton(),
    ),
  );
}

class SahayakApp extends StatelessWidget {
  const SahayakApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OnboardingScreen(),
    );
  }
}

// --- SCREEN 1: CHOOSE YOUR ROLE ---
class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'How will you use Sahayak?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const UserDashboardScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 25),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('I Need Help', style: TextStyle(fontSize: 24, color: Colors.white)),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HelperDashboardScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  padding: const EdgeInsets.symmetric(vertical: 25),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text('I Help Others', style: TextStyle(fontSize: 24, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- SCREEN 2: ELDERLY DASHBOARD ---
class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({Key? key}) : super(key: key);

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  bool isOverlayActive = false;

  void sendHelpRequest() async {
    try {
      await FirebaseFirestore.instance.collection('alerts').doc('grandpa_status').set({
        'needsHelp': true,
        'timestamp': FieldValue.serverTimestamp(),
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🚨 Help signal sent to your Helper!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  // Turns the Floating Button Overlay On or Off
  void toggleFloatingButton() async {
    if (isOverlayActive) {
      await FlutterOverlayWindow.closeOverlay();
      setState(() => isOverlayActive = false);
    } else {
      // Request permission from the user if they haven't allowed it yet
      final bool status = await FlutterOverlayWindow.isPermissionGranted();
      if (!status) {
        await FlutterOverlayWindow.requestPermission();
      } else {
        await FlutterOverlayWindow.showOverlay(
          enableDrag: true, // This allows the button to be dragged anywhere!
          flag: OverlayFlag.defaultFlag,
          alignment: OverlayAlignment.centerRight,
          height: 100,
          width: 100,
        );
        setState(() => isOverlayActive = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Sahayak Help'), backgroundColor: Colors.green, foregroundColor: Colors.white),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Toggle switch layout for the floating button
              Card(
                color: Colors.grey.shade50,
                child: SwitchListTile(
                  title: const Text('Show Floating Help Button', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  subtitle: const Text('Keeps an emergency trigger visible on home screen and over other apps'),
                  value: isOverlayActive,
                  activeColor: Colors.green,
                  onChanged: (val) => toggleFloatingButton(),
                ),
              ),
              const SizedBox(height: 40),
              Center(
                child: InkWell(
                  onTap: sendHelpRequest,
                  child: Container(
                    height: 180,
                    width: 180,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))],
                    ),
                    child: const Center(
                      child: Text('GET HELP\nNOW', textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- SCREEN 4: THE FLOATING OVERLAY BUTTON WIDGET ---
class FloatingTrueButton extends StatelessWidget {
  const FloatingTrueButton({Key? key}) : super(key: key);

  void triggerFirebaseEmergency() async {
    // This runs in a background isolate, direct instance update
    await FirebaseFirestore.instance.collection('alerts').doc('grandpa_status').set({
      'needsHelp': true,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: triggerFirebaseEmergency, // Instantly fires emergency on press!
        child: Container(
          decoration: BoxDecoration(
            color: Colors.red.shade700,
            shape: BoxShape.circle,
            boxShadow: const [BoxShadow(color: Colors.black45, blurRadius: 5, spreadRadius: 1)],
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: const Center(
            child: Icon(Icons.emergency, color: Colors.white, size: 35),
          ),
        ),
      ),
    );
  }
}

// --- SCREEN 3: HELPER DASHBOARD ---
class HelperDashboardScreen extends StatelessWidget {
  const HelperDashboardScreen({Key? key}) : super(key: key);

  void resolveHelpRequest(BuildContext context) async {
    await FirebaseFirestore.instance.collection('alerts').doc('grandpa_status').set({
      'needsHelp': false,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Helper Dashboard'), backgroundColor: Colors.blue, foregroundColor: Colors.white),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Live Requests Log', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              StreamBuilder<DocumentSnapshot>(
                stream: FirebaseFirestore.instance.collection('alerts').doc('grandpa_status').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || !snapshot.data!.exists) {
                    return const Center(child: Text('No active emergency requests. Everything is safe.'));
                  }
                  var data = snapshot.data!.data() as Map<String, dynamic>;
                  bool isEmergency = data['needsHelp'] ?? false;

                  if (!isEmergency) {
                    return Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(15), border: Border.all(color: Colors.green.shade200)),
                      child: Row(children: const [Icon(Icons.check_circle, color: Colors.green, size: 30), SizedBox(width: 15), Text('Grandpa is doing fine right now.', style: TextStyle(fontSize: 16))]),
                    );
                  }

                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(color: Colors.red.shade50, border: Border.all(color: Colors.red.shade300, width: 2), borderRadius: BorderRadius.circular(15)),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded, size: 40, color: Colors.red),
                            const SizedBox(width: 15),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [Text('Grandpa Needs Help!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)), SizedBox(height: 4), Text('EMERGENCY LIVE SIGNAL', style: TextStyle(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.bold))])),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () => resolveHelpRequest(context),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 15), minimumSize: const Size.fromHeight(50), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          child: const Text('ACCEPT & CLEAR REQUEST', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}