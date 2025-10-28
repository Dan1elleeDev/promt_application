// removed ImageFilter/BackdropFilter usage to avoid Impeller GLES blur crashes on some emulators
import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/generate_bloc.dart';
import '../services/mock_api.dart';

class ResultScreen extends StatelessWidget {
  final String prompt;

  const ResultScreen({super.key, required this.prompt});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocProvider(
      create: (_) => GenerateBloc(MockApi())..add(GenerateRequested(prompt)),
      child: Builder(
        builder: (context) {
          return Scaffold(
            body: Stack(
              children: [
                // Gradient background with subtle shapes (same as PromptScreen)
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0F1020), Color(0xFF2A254A)],
                    ),
                  ),
                ),
                Positioned(
                  top: -size.width * 0.25,
                  left: -size.width * 0.2,
                  child: Transform.rotate(
                    angle: -0.6,
                    child: Container(
                      width: size.width * 0.8,
                      height: size.width * 0.8,
                      decoration: BoxDecoration(
                        color: const Color.fromRGBO(103, 58, 183, 0.18),
                        borderRadius: BorderRadius.circular(40),
                      ),
                    ),
                  ),
                ),
                // Main content
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.arrow_back),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Result',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

                        // Image / result card
                        Expanded(child: _ResultCard(prompt: prompt)),

                        const SizedBox(height: 12),

                        // Scrollable prompt text shown above the action buttons
                        Container(
                          constraints: const BoxConstraints(maxHeight: 160),
                          decoration: BoxDecoration(
                            color: const Color.fromRGBO(255, 255, 255, 0.02),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color.fromRGBO(255, 255, 255, 0.04),
                            ),
                          ),
                          padding: const EdgeInsets.all(12),
                          child: Scrollbar(
                            thumbVisibility: true,
                            child: SingleChildScrollView(
                              child: Text(
                                prompt,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(color: Colors.white70),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  final bloc = BlocProvider.of<GenerateBloc>(
                                    context,
                                  );
                                  if (prompt.isEmpty) return;
                                  bloc.add(GenerateRequested(prompt));
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Try another'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(context).pop(),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: const Color.fromRGBO(
                                      255,
                                      255,
                                      255,
                                      0.12,
                                    ),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('New prompt'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ResultCard extends StatefulWidget {
  final String prompt;
  const _ResultCard({required this.prompt});

  @override
  State<_ResultCard> createState() => _ResultCardState();
}

class _ResultCardState extends State<_ResultCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;

  // lightweight embedded placeholder (1x1 PNG) used as a reliable fallback
  static const String _kPlaceholderBase64 =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR4nGNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=';

  // Simple URL health check with timeout to avoid unresolved ImageStreams.
  Future<bool> _checkUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 4);
      final request = await client
          .getUrl(uri)
          .timeout(const Duration(seconds: 4));
      final response = await request.close().timeout(
        const Duration(seconds: 4),
      );
      final ok = response.statusCode == 200;
      client.close(force: true);
      return ok;
    } catch (_) {
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<GenerateBloc, GenerateState>(
      builder: (context, state) {
        return FadeTransition(
          opacity: _anim.drive(CurveTween(curve: Curves.easeInOut)),
          child: _GlassCard(
            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  child: _buildForState(state, context),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildForState(GenerateState state, BuildContext context) {
    if (state is GenerateLoading || state is GenerateInitial) {
      return const SizedBox(
        key: ValueKey('loading'),
        height: 280,
        child: Center(child: CircularProgressIndicator(strokeWidth: 4.0)),
      );
    } else if (state is GenerateFailure) {
      return Column(
        key: const ValueKey('error'),
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(state.message, textAlign: TextAlign.center),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: () {
              final p = widget.prompt;
              if (p.isEmpty) return;
              BlocProvider.of<GenerateBloc>(context).add(GenerateRequested(p));
            },
            child: const Text('Retry'),
          ),
        ],
      );
    } else if (state is GenerateSuccess) {
      final imageRef = state.imageUrl;
      if (imageRef.startsWith('asset:')) {
        final assetPath = imageRef.replaceFirst('asset:', '');
        return Image.asset(
          assetPath,
          key: const ValueKey('asset'),
          fit: BoxFit.contain,
          height: 280,
          filterQuality: FilterQuality.low,
          errorBuilder: (context, error, stack) {
            // If asset can't be decoded (invalid image file), fall back to embedded placeholder
            final bytes = base64Decode(_kPlaceholderBase64);
            return Image.memory(
              bytes,
              key: const ValueKey('asset_fallback'),
              fit: BoxFit.contain,
              height: 280,
              filterQuality: FilterQuality.low,
            );
          },
        );
      }

      // Before showing network image, do a lightweight URL check with timeout.
      return FutureBuilder<bool>(
        future: _checkUrl(imageRef),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 280,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final ok = snap.data == true;
          if (!ok) {
            // fallback to embedded placeholder when URL is unreachable
            final bytes = base64Decode(_kPlaceholderBase64);
            return Image.memory(
              bytes,
              key: const ValueKey('fallback'),
              fit: BoxFit.contain,
              height: 280,
              filterQuality: FilterQuality.low,
            );
          }

          return Image.network(
            imageRef,
            key: const ValueKey('network'),
            fit: BoxFit.contain,
            height: 280,
            filterQuality: FilterQuality.low,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return const SizedBox(
                height: 280,
                child: Center(child: CircularProgressIndicator()),
              );
            },
            errorBuilder:
                (context, error, stack) => const Icon(
                  Icons.broken_image,
                  size: 84,
                  color: Colors.grey,
                ),
          );
        },
      );
    }

    return const SizedBox.shrink();
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    // Use a safe semi-transparent container instead of BackdropFilter blur to avoid GLES/Impeller crashes
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color.fromRGBO(255, 255, 255, 0.03),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color.fromRGBO(255, 255, 255, 0.05)),
        ),
        child: child,
      ),
    );
  }
}
