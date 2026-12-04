import 'package:material_ui/material_ui.dart';

class OnboardingSlideTemplate {
  final String stepLabel;
  final String badge;
  final String title;
  final String subtitle;
  final List<String> highlights;
  final IconData icon;
  final String? bannerAsset;

  const OnboardingSlideTemplate({
    required this.stepLabel,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.highlights,
    required this.icon,
    this.bannerAsset,
  });
}

class OnboardingTemplateScreen extends StatefulWidget {
  final List<OnboardingSlideTemplate> slides;
  final WidgetBuilder nextBuilder;
  final String skipLabel;
  final String nextLabel;
  final String finishLabel;
  final String? defaultBannerAsset;

  const OnboardingTemplateScreen({
    super.key,
    required this.slides,
    required this.nextBuilder,
    this.skipLabel = 'ကျော်မည်',
    this.nextLabel = 'ဆက်သွားမည်',
    this.finishLabel = 'ဆက်လုပ်မည်',
    this.defaultBannerAsset,
  });

  @override
  State<OnboardingTemplateScreen> createState() => _OnboardingTemplateScreenState();
}

class _OnboardingTemplateScreenState extends State<OnboardingTemplateScreen> {
  static const Color _bg = Color(0xFFFAFAFA);
  static const Color _surface = Color(0xFFFFFFFF);
  static const Color _ink = Color(0xFF121212);
  static const Color _secondary = Color(0xFF595959);
  static const Color _border = Color(0xFFE4E4E7);
  static const Color _softFill = Color(0xFFF4F4F5);

  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _finish() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => Localizations(
          locale: const Locale('en', 'US'),
          delegates: const <LocalizationsDelegate<dynamic>>[
            DefaultMaterialLocalizations.delegate,
            DefaultWidgetsLocalizations.delegate,
          ],
          child: Builder(builder: widget.nextBuilder),
        ),
      ),
    );
  }

  void _goNext() {
    if (_currentPage < widget.slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _goPrevious() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _buildTopBar(String stepLabel) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_currentPage > 0) ...[
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: _goPrevious,
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _border, width: 1),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.arrow_back_rounded,
                    size: 16,
                    color: _ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            DecoratedBox(
              decoration: BoxDecoration(
                color: _surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _border, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  stepLabel,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                    color: _ink,
                  ),
                ),
              ),
            ),
          ],
        ),
        TextButton(
          onPressed: _finish,
          style: TextButton.styleFrom(
            foregroundColor: _secondary,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          child: Text(
            widget.skipLabel,
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSlideBanner(OnboardingSlideTemplate slide) {
    final asset = slide.bannerAsset ?? widget.defaultBannerAsset;
    final hasAsset = asset != null && asset.trim().isNotEmpty;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: double.infinity,
        height: 128,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hasAsset)
              Image.asset(
                asset,
                fit: BoxFit.cover,
                cacheWidth: 900,
                errorBuilder: (_, __, ___) => Container(
                  color: _softFill,
                  alignment: Alignment.center,
                  child: Icon(slide.icon, size: 36, color: _ink),
                ),
              )
            else
              Container(
                color: _softFill,
                alignment: Alignment.center,
                child: Icon(slide.icon, size: 36, color: _ink),
              ),
            if (hasAsset) Container(color: Colors.black.withValues(alpha: 0.28)),
            Positioned(
              left: 12,
              bottom: 12,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border, width: 1),
                ),
                alignment: Alignment.center,
                child: Icon(slide.icon, size: 22, color: _ink),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHighlightChips(List<String> items) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: items
          .map(
            (label) => DecoratedBox(
              decoration: BoxDecoration(
                color: _softFill,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: _border, width: 1),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                child: Text(
                  label,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: _ink,
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _buildSlideCard(OnboardingSlideTemplate slide) {
    return Center(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: _border, width: 1),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildSlideBanner(slide),
              const SizedBox(height: 16),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: _softFill,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _border, width: 1),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  child: Text(
                    slide.badge,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.7,
                      color: _secondary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                slide.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.4,
                  color: _ink,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                slide.subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.5,
                  color: _secondary,
                ),
              ),
              if (slide.highlights.isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildHighlightChips(slide.highlights),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(
        widget.slides.length,
        (i) {
          final active = _currentPage == i;
          return GestureDetector(
            onTap: () => _pageController.animateToPage(
              i,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
            ),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: active ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: active ? _ink : _border,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentPage == widget.slides.length - 1;
    final currentSlide = widget.slides[_currentPage];

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildTopBar(currentSlide.stepLabel),
              const SizedBox(height: 12),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: widget.slides.length,
                  onPageChanged: (index) => setState(() => _currentPage = index),
                  itemBuilder: (_, index) => _buildSlideCard(widget.slides[index]),
                ),
              ),
              const SizedBox(height: 18),
              _buildProgressDots(),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: _goNext,
                  style: FilledButton.styleFrom(
                    backgroundColor: _ink,
                    foregroundColor: _surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        !isLastPage ? widget.nextLabel : widget.finishLabel,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        !isLastPage
                            ? Icons.arrow_forward_rounded
                            : Icons.play_arrow_rounded,
                        size: 18,
                      ),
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