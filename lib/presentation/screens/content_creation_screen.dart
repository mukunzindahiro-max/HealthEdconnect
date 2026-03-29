import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/content_provider.dart';
import '../../providers/notification_provider.dart';
import '../../services/ai_service.dart';

const _blue = Color(0xFF4A6CF7);

const _categories = [
  'Health & Wellness',
  'Nutrition',
  'Mental Health',
  'Fitness & Exercise',
  'Chronic Disease',
  'Preventive Care',
  'Women\'s Health',
  'Children\'s Health',
];

class ContentCreationScreen extends ConsumerStatefulWidget {
  final String authorId;
  final String authorName;
  final String? authorSpecialization;
  final String? authorProfileImageUrl;

  const ContentCreationScreen({
    super.key,
    required this.authorId,
    required this.authorName,
    this.authorSpecialization,
    this.authorProfileImageUrl,
  });

  @override
  ConsumerState<ContentCreationScreen> createState() =>
      _ContentCreationScreenState();
}

class _ContentCreationScreenState extends ConsumerState<ContentCreationScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                const Text('HealthConnect',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(30),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: _blue,
                borderRadius: BorderRadius.circular(30),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
              labelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              unselectedLabelStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              dividerHeight: 0,
              indicatorSize: TabBarIndicatorSize.tab,
              tabs: const [
                Tab(text: 'Article'),
                Tab(text: 'Video'),
                Tab(text: 'Infographics'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _ContentForm(
                  type: 'article',
                  authorId: widget.authorId,
                  authorName: widget.authorName,
                  authorSpecialization: widget.authorSpecialization,
                  authorProfileImageUrl: widget.authorProfileImageUrl,
                ),
                _ContentForm(
                  type: 'video',
                  authorId: widget.authorId,
                  authorName: widget.authorName,
                  authorSpecialization: widget.authorSpecialization,
                  authorProfileImageUrl: widget.authorProfileImageUrl,
                ),
                _ContentForm(
                  type: 'infographic',
                  authorId: widget.authorId,
                  authorName: widget.authorName,
                  authorSpecialization: widget.authorSpecialization,
                  authorProfileImageUrl: widget.authorProfileImageUrl,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContentForm extends ConsumerStatefulWidget {
  final String type;
  final String authorId;
  final String authorName;
  final String? authorSpecialization;
  final String? authorProfileImageUrl;

  const _ContentForm({
    required this.type,
    required this.authorId,
    required this.authorName,
    this.authorSpecialization,
    this.authorProfileImageUrl,
  });

  @override
  ConsumerState<_ContentForm> createState() => _ContentFormState();
}

class _ContentFormState extends ConsumerState<_ContentForm>
    with AutomaticKeepAliveClientMixin {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  String? _selectedCategory;
  Uint8List? _imageBytes;
  String? _imageName;
  Uint8List? _videoBytes;
  String? _videoName;
  bool _isLoading = false;
  bool _isGenerating = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70, maxWidth: 800);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName = picked.name;
      });
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final picked = await picker.pickVideo(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _videoBytes = bytes;
        _videoName = picked.name;
      });
    }
  }

  Future<void> _generateWithAI() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title first')),
      );
      return;
    }

    setState(() => _isGenerating = true);
    try {
      final content = await AiService.generateContent(
        title: title,
        category: _selectedCategory ?? 'Health & Wellness',
        type: widget.type,
      );
      if (!mounted) return;
      setState(() {
        _bodyController.text = content;
        _isGenerating = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isGenerating = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('AI generation failed: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final body = _bodyController.text.trim();

    if (title.isEmpty || body.isEmpty || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill in all fields')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(contentRepositoryProvider);
      final newPostId = await repo.createPost(
        title: title,
        category: _selectedCategory!,
        body: body,
        type: widget.type,
        authorId: widget.authorId,
        authorName: widget.authorName,
        authorSpecialization: widget.authorSpecialization,
        authorProfileImageUrl: widget.authorProfileImageUrl,
        imageBytes: _imageBytes,
        imageName: _imageName,
        videoBytes: _videoBytes,
        videoName: _videoName,
      );

      final notifRepo = ref.read(notificationRepositoryProvider);
      notifRepo.notifyBookmarkUsers(
        authorId: widget.authorId,
        authorName: widget.authorName,
        authorProfileImageUrl: widget.authorProfileImageUrl,
        postId: newPostId,
        postTitle: title,
      );

      if (!mounted) return;
      _titleController.clear();
      _bodyController.clear();
      setState(() {
        _selectedCategory = null;
        _imageBytes = null;
        _imageName = null;
        _videoBytes = null;
        _videoName = null;
        _isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Content submitted for review!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit: $e'), backgroundColor: Colors.red),
      );
    }
  }

  String get _typeLabel {
    switch (widget.type) {
      case 'video':
        return 'Video';
      case 'infographic':
        return 'Infographic';
      default:
        return 'Article';
    }
  }

  String get _description {
    switch (widget.type) {
      case 'video':
        return 'Share educational health videos with the community. Upload helpful video content to educate patients. All content will be reviewed before publication.';
      case 'infographic':
        return 'Create visual health infographics for easy understanding. Upload informative graphics to help patients learn. All content will be reviewed before publication.';
      default:
        return 'Share valuable health knowledge with the community. Submit articles to educate users. All content will be reviewed before publication.';
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth > 600 ? 540.0 : double.infinity;
        return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
      child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxW),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Icon(
              widget.type == 'video'
                  ? Icons.videocam_outlined
                  : widget.type == 'infographic'
                      ? Icons.image_outlined
                      : Icons.article_outlined,
              size: 80,
              color: _blue.withValues(alpha: 0.3),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Create Health $_typeLabel',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            _description,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.5),
          ),
          const SizedBox(height: 24),
          _buildTextField(_titleController, 'Title . . .', maxLines: 1),
          const SizedBox(height: 14),
          _buildCategoryDropdown(),
          const SizedBox(height: 14),
          _buildBodyFieldWithAI(),
          const SizedBox(height: 16),
          _buildAttachButtons(),
          const SizedBox(height: 24),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : _submit,
              icon: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.check_circle_outline, size: 18),
              label: Text(_isLoading ? 'Submitting...' : 'Submit for review'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
      ),
      ),
    );
      },
    );
  }

  Widget _buildBodyFieldWithAI() {
    return Stack(
      children: [
        TextField(
          controller: _bodyController,
          maxLines: 6,
          decoration: InputDecoration(
            hintText: 'Write your content here . . .',
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            contentPadding: const EdgeInsets.fromLTRB(16, 14, 16, 44),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: _blue, width: 1.5),
            ),
          ),
        ),
        Positioned(
          right: 8,
          bottom: 8,
          child: GestureDetector(
            onTap: _isGenerating ? null : _generateWithAI,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4A6CF7), Color(0xFF7C3AED)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4A6CF7).withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isGenerating)
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  else
                    const Icon(Icons.auto_awesome, color: Colors.white, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    _isGenerating ? 'Generating...' : 'AI Generate',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField(TextEditingController controller, String hint,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _blue, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownMenu<String>(
      initialSelection: _selectedCategory,
      hintText: 'Select Category . . .',
      expandedInsets: EdgeInsets.zero,
      onSelected: (v) => setState(() => _selectedCategory = v),
      textStyle: const TextStyle(fontSize: 14),
      inputDecorationTheme: InputDecorationTheme(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _blue, width: 1.5),
        ),
      ),
      dropdownMenuEntries: _categories
          .map((c) => DropdownMenuEntry<String>(value: c, label: c))
          .toList(),
    );
  }

  Widget _buildAttachButtons() {
    return Column(
      children: [
        _buildAttachRow(
          icon: Icons.camera_alt_outlined,
          label: _imageName ?? 'Attach Image',
          hasFile: _imageBytes != null,
          onTap: _pickImage,
          onClear: () => setState(() {
            _imageBytes = null;
            _imageName = null;
          }),
        ),
        if (widget.type == 'video') ...[
          const SizedBox(height: 10),
          _buildAttachRow(
            icon: Icons.videocam_outlined,
            label: _videoName ?? 'Attach Video',
            hasFile: _videoBytes != null,
            onTap: _pickVideo,
            onClear: () => setState(() {
              _videoBytes = null;
              _videoName = null;
            }),
          ),
        ],
      ],
    );
  }

  Widget _buildAttachRow({
    required IconData icon,
    required String label,
    required bool hasFile,
    required VoidCallback onTap,
    required VoidCallback onClear,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          border: Border.all(color: hasFile ? _blue : Colors.grey.shade300),
          borderRadius: BorderRadius.circular(10),
          color: hasFile ? _blue.withValues(alpha: 0.05) : null,
        ),
        child: Row(
          children: [
            Icon(icon, color: hasFile ? _blue : Colors.grey.shade500, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: hasFile ? _blue : Colors.grey.shade500,
                ),
              ),
            ),
            if (hasFile)
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close, size: 18, color: Colors.grey.shade500),
              ),
          ],
        ),
      ),
    );
  }
}
