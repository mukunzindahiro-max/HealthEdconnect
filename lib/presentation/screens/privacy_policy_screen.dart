import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => Navigator.pop(context),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.arrow_back_ios_new,
                        color: Color(0xFF3568FF),
                        size: 18,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Text(
                      'Privacy Policy',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF3568FF),
                      ),
                    ),
                  ),
                  const SizedBox(width: 30),
                ],
              ),
              const SizedBox(height: 20),
              const Text(
                'Last Update: 25/03/2026',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF8FA9FF),
                ),
              ),
              const SizedBox(height: 18),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'HealthEdConnect ("we", "our", or "us") is a health education platform that connects patients with care providers through curated health content including articles, videos, and infographics. This Privacy Policy explains how we collect, use, store, and protect your personal information when you use our mobile application.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: Color(0xFF666C7A),
                        ),
                      ),
                      SizedBox(height: 28),
                      _SectionHeading(text: 'Information We Collect'),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 1,
                        text:
                            'Account Information: When you create an account, we collect your name, email address, and role (patient or care provider). Care providers may also provide a specialization, phone number, and date of birth.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 2,
                        text:
                            'Authentication Data: We use Firebase Authentication to manage sign-in via email/password or Google Sign-In. Passwords are handled securely by Firebase and are never stored directly by our application.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 3,
                        text:
                            'User-Generated Content: Care providers who create health content (articles, videos, or infographics) have their author name, specialization, and uploaded media stored in our database and cloud storage.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 4,
                        text:
                            'Device Data: We store your bookmarked content preferences locally on your device using shared preferences. This data is not transmitted to our servers.',
                      ),
                      SizedBox(height: 28),
                      _SectionHeading(text: 'How We Use Your Information'),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 1,
                        text:
                            'To provide and personalize the HealthEdConnect experience, including displaying trending, recommended, and latest health education content tailored to your interests.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 2,
                        text:
                            'To authenticate your identity, manage your account, and enable role-based features such as content creation for care providers.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 3,
                        text:
                            'To facilitate communication between patients and care providers through the platform, and to display provider profiles to patients seeking health education resources.',
                      ),
                      SizedBox(height: 28),
                      _SectionHeading(text: 'Data Storage & Security'),
                      SizedBox(height: 18),
                      Text(
                        'Your data is stored securely using Google Firebase services, including Cloud Firestore for user profiles and content, and Firebase Storage for uploaded images and videos. We implement industry-standard security measures to protect your personal information from unauthorized access, alteration, or disclosure. Your personal health information is encrypted and never shared with third parties without your explicit consent.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: Color(0xFF666C7A),
                        ),
                      ),
                      SizedBox(height: 28),
                      _SectionHeading(text: 'Third-Party Services'),
                      SizedBox(height: 18),
                      Text(
                        'HealthEdConnect integrates the following third-party services to deliver its functionality. Each service has its own privacy policy governing the use of your information:',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: Color(0xFF666C7A),
                        ),
                      ),
                      SizedBox(height: 12),
                      _NumberedPolicyItem(
                        index: 1,
                        text:
                            'Google Firebase (Authentication, Cloud Firestore, Cloud Storage) — for account management, data storage, and media hosting.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 2,
                        text:
                            'Google Sign-In — for convenient account creation and login for patients.',
                      ),
                      SizedBox(height: 28),
                      _SectionHeading(text: 'Your Rights'),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 1,
                        text:
                            'You may access, update, or correct your personal information at any time through your profile settings within the app.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 2,
                        text:
                            'You may delete your account at any time. Upon deletion, your personal data and any content you have created will be permanently removed from our systems.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 3,
                        text:
                            'You may withdraw consent for data processing at any time by contacting us or deleting your account. This will not affect the lawfulness of processing carried out prior to withdrawal.',
                      ),
                      SizedBox(height: 28),
                      _SectionHeading(text: 'Terms & Conditions'),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 1,
                        text:
                            'By using HealthEdConnect, you agree to use the platform solely for accessing and sharing legitimate health education content. You must not upload misleading, harmful, or false medical information.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 2,
                        text:
                            'Content published by care providers is for educational purposes only and does not constitute medical advice, diagnosis, or treatment. Users should consult a qualified healthcare professional for medical concerns.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 3,
                        text:
                            'You are responsible for maintaining the confidentiality of your account credentials. Any activity that occurs under your account is your responsibility.',
                      ),
                      SizedBox(height: 18),
                      _NumberedPolicyItem(
                        index: 4,
                        text:
                            'We reserve the right to remove content or suspend accounts that violate these terms, including content that is offensive, infringes on intellectual property rights, or poses a risk to user safety.',
                      ),
                      SizedBox(height: 28),
                      _SectionHeading(text: 'Contact Us'),
                      SizedBox(height: 18),
                      Text(
                        'If you have any questions or concerns about this Privacy Policy or our data practices, please contact us through the Help & Support section within the app.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.45,
                          color: Color(0xFF666C7A),
                        ),
                      ),
                      SizedBox(height: 32),
                    ],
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

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: Color(0xFF3568FF),
      ),
    );
  }
}

class _NumberedPolicyItem extends StatelessWidget {
  const _NumberedPolicyItem({
    required this.index,
    required this.text,
  });

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 18,
          child: Text(
            '$index.',
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF666C7A),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              height: 1.45,
              color: Color(0xFF666C7A),
            ),
          ),
        ),
      ],
    );
  }
}
