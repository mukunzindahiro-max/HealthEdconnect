import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  int _activeTab = 0; // 0 = FAQ, 1 = Contact Us
  int _activeFaqCategory = 0;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  static const _blue = Color(0xFF4A6CF7);
  static const _lightBlue = Color(0xFFEEF2FF);

  final List<String> _faqCategories = ['Popular Topic', 'General', 'Services'];

  final Map<String, List<Map<String, String>>> _faqData = {
    'Popular Topic': [
      {
        'question': 'What is HealthEd Connect?',
        'answer':
            'HealthEd Connect is a platform designed to bridge the gap between healthcare providers and patients through accessible health education content. Browse articles, tips, and resources curated by verified professionals.',
      },
      {
        'question': 'How do I find health articles?',
        'answer':
            'You can browse health articles from the home feed or use the search feature to find specific topics like nutrition, mental health, fitness, and more.',
      },
      {
        'question': 'Can I save articles for later?',
        'answer':
            'Yes! Tap the bookmark icon on any article to save it. Access all your saved articles anytime from the Bookmarks tab in the bottom navigation.',
      },
      {
        'question': 'How do I connect with a healthcare provider?',
        'answer':
            'Browse available providers in the app, view their profiles and specializations, and reach out directly through the in-app messaging feature.',
      },
      {
        'question': 'Is my health information private?',
        'answer':
            'Absolutely. We follow strict data privacy protocols. Your personal health information is encrypted and never shared with third parties without your explicit consent.',
      },
      {
        'question': 'Can I get notifications for new content?',
        'answer':
            'Yes, enable push notifications in your device settings to stay updated when new articles or health tips are published by providers you follow.',
      },
      {
        'question': 'How do I report inappropriate content?',
        'answer':
            'Tap the three-dot menu on any article or comment and select "Report." Our moderation team reviews all reports within 24 hours.',
      },
    ],
    'General': [
      {
        'question': 'How do I create an account?',
        'answer':
            'Tap Sign Up on the welcome screen, enter your email, and create a password. You can register as either a patient or a healthcare provider.',
      },
      {
        'question': 'How do I update my profile?',
        'answer':
            'Go to My Profile from the bottom navigation and tap Edit Profile to update your name, photo, bio, and other personal details.',
      },
      {
        'question': 'How do I reset my password?',
        'answer':
            'On the login screen, tap "Forgot Password" and enter your registered email. You\'ll receive a link to create a new password.',
      },
      {
        'question': 'Can I change my email address?',
        'answer':
            'Currently, email changes require contacting our support team. Go to Help > Contact Us > Customer Service to request an email update.',
      },
      {
        'question': 'How do I delete my account?',
        'answer':
            'Navigate to My Profile and tap "Delete Account." Please note this action is permanent and all your data will be removed.',
      },
    ],
    'Services': [
      {
        'question': 'Can healthcare providers post content?',
        'answer':
            'Yes, verified healthcare providers can create and publish educational health content including articles, tips, and wellness guides for patients.',
      },
      {
        'question': 'What types of content are available?',
        'answer':
            'The app offers articles, health tips, wellness guides, and educational resources covering topics like nutrition, mental health, chronic disease management, fitness, and preventive care.',
      },
      {
        'question': 'Is the app free to use?',
        'answer':
            'Yes, HealthEd Connect is completely free for patients. Healthcare providers also enjoy free access to all core features.',
      },
      {
        'question': 'How is content verified?',
        'answer':
            'All healthcare providers go through a verification process. Content is reviewed for accuracy and adherence to medical guidelines before being published.',
      },
      {
        'question': 'Can I request a specific health topic?',
        'answer':
            'Yes! Use the Contact Us section to send a suggestion, or reach out to providers directly to request content on topics that matter to you.',
      },
    ],
  };

  final List<Map<String, dynamic>> _contactItems = [
    {
      'icon': Icons.headset_mic_outlined,
      'label': 'Customer Service',
      'details': 'Available Mon–Fri, 8 AM – 6 PM (CAT)\nEmail: jmukunzindahiro@gmail.com\nPhone: +250 788 270 273',
      'action': 'mailto:jmukunzindahiro@gmail.com',
    },
    {
      'icon': Icons.language,
      'label': 'Website',
      'details': 'Visit us at\nwww.healthedconnect.com',
      'action': 'https://www.healthedconnect.com',
    },
    {
      'icon': Icons.phone_outlined,
      'label': 'Whatsapp',
      'details': 'Chat with us on WhatsApp\n+250 788 270 273',
      'action': 'https://wa.me/250788270273',
    },
    {
      'icon': Icons.facebook_outlined,
      'label': 'Facebook',
      'details': 'Follow us on Facebook\nfacebook.com/HealthEdConnect',
      'action': 'https://facebook.com/HealthEdConnect',
    },
    {
      'icon': Icons.camera_alt_outlined,
      'label': 'Instagram',
      'details': 'Follow us on Instagram\n@healthedconnect',
      'action': 'https://instagram.com/healthedconnect',
    },
  ];

  List<Map<String, String>> get _filteredFaqs {
    final categoryKey = _faqCategories[_activeFaqCategory];
    final faqs = _faqData[categoryKey] ?? [];
    if (_searchQuery.isEmpty) return faqs;
    return faqs
        .where((faq) =>
            faq['question']!.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            faq['answer']!.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: _activeTab == 0 ? _buildFaqBody() : _buildContactUsBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF5B7FFF), Color(0xFF4A6CF7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          child: Column(
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                  ),
                  const Expanded(
                    child: Text(
                      'Help Center',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'How Can We Help You?',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Search...',
                    hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
                    prefixIcon: Icon(Icons.search, color: Colors.grey.shade400),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _buildTabSelector(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTabSelector() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        children: [
          _buildTab('FAQ', 0),
          _buildTab('Contact Us', 1),
        ],
      ),
    );
  }

  Widget _buildTab(String label, int index) {
    final isActive = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: isActive ? _blue : Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFaqBody() {
    final faqs = _filteredFaqs;
    return Column(
      children: [
        const SizedBox(height: 14),
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _faqCategories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final isActive = _activeFaqCategory == index;
              return GestureDetector(
                onTap: () => setState(() => _activeFaqCategory = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  decoration: BoxDecoration(
                    color: isActive ? _blue : _lightBlue,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _faqCategories[index],
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isActive ? Colors.white : _blue,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: faqs.isEmpty
              ? Center(
                  child: Text(
                    'No results found',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  itemCount: faqs.length,
                  itemBuilder: (context, index) {
                    return _FaqTile(
                      question: faqs[index]['question']!,
                      answer: faqs[index]['answer']!,
                      initiallyExpanded: index == 0 && _searchQuery.isEmpty,
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildContactUsBody() {
    final filtered = _searchQuery.isEmpty
        ? _contactItems
        : _contactItems
            .where((item) =>
                (item['label'] as String).toLowerCase().contains(_searchQuery.toLowerCase()) ||
                (item['details'] as String).toLowerCase().contains(_searchQuery.toLowerCase()))
            .toList();

    return filtered.isEmpty
        ? Center(
            child: Text(
              'No results found',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 15),
            ),
          )
        : ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 4),
            itemBuilder: (context, index) {
              final item = filtered[index];
              return _ContactTile(
                icon: item['icon'] as IconData,
                label: item['label'] as String,
                details: item['details'] as String,
                actionUrl: item['action'] as String,
              );
            },
          );
  }
}

class _FaqTile extends StatefulWidget {
  final String question;
  final String answer;
  final bool initiallyExpanded;

  const _FaqTile({
    required this.question,
    required this.answer,
    this.initiallyExpanded = false,
  });

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      decoration: BoxDecoration(
        color: _expanded
            ? Theme.of(context).colorScheme.surfaceContainerLowest
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.question,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: const Color(0xFF4A6CF7),
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                widget.answer,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: Colors.grey.shade600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ContactTile extends StatefulWidget {
  final IconData icon;
  final String label;
  final String details;
  final String actionUrl;

  const _ContactTile({
    required this.icon,
    required this.label,
    required this.details,
    required this.actionUrl,
  });

  @override
  State<_ContactTile> createState() => _ContactTileState();
}

class _ContactTileState extends State<_ContactTile> {
  bool _expanded = false;

  Future<void> _launchAction() async {
    final uri = Uri.parse(widget.actionUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF4A6CF7);
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: blue.withValues(alpha: 0.3), width: 1.5),
                    ),
                    child: Icon(widget.icon, color: blue, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Icon(
                    _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: blue,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(74, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.details,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _launchAction,
                    child: const Text(
                      'Open',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: blue,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
