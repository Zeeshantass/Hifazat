import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hifazat/core/strings.dart';
import 'package:hifazat/core/theme.dart';
import 'package:hifazat/data/models/geocoding_result.dart';
import 'package:hifazat/domain/providers.dart';

class LocationSearchScreen extends ConsumerStatefulWidget {
  const LocationSearchScreen({super.key});

  @override
  ConsumerState<LocationSearchScreen> createState() =>
      _LocationSearchScreenState();
}

class _LocationSearchScreenState extends ConsumerState<LocationSearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(geocodingProvider.notifier).search(value);
    });
  }

  void _select(GeocodingResult result) {
    ref.read(pinnedLocationProvider.notifier).set(result.toPinnedLocation());
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final geoState = ref.watch(geocodingProvider);
    final textDir = s.isUrdu ? TextDirection.rtl : TextDirection.ltr;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.searchCity, textDirection: textDir),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: TextField(
              controller: _controller,
              autofocus: true,
              textDirection: TextDirection.ltr,
              onChanged: _onChanged,
              style: const TextStyle(color: Colors.white, fontSize: 16),
              decoration: InputDecoration(
                hintText: s.searchHint,
                hintStyle: const TextStyle(color: Colors.white60),
                prefixIcon:
                    const Icon(Icons.search, color: Colors.white70),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: Colors.white70),
                        onPressed: () {
                          _controller.clear();
                          ref.read(geocodingProvider.notifier).clear();
                        },
                      )
                    : null,
                enabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white38),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
      body: _buildBody(geoState, s),
    );
  }

  Widget _buildBody(GeocodingState state, AppStrings s) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_outlined, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(s.networkError,
                style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (state.results.isEmpty && _controller.text.trim().length >= 2) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.search_off, size: 56, color: Colors.grey),
            const SizedBox(height: 12),
            Text(s.noResults, style: const TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (state.results.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.location_city,
                  size: 72, color: HifazatTheme.primary),
              const SizedBox(height: 16),
              Text(
                s.searchHint,
                style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 15),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      itemCount: state.results.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, indent: 56),
      itemBuilder: (context, i) {
        final r = state.results[i];
        return ListTile(
          leading: const Icon(Icons.location_on_outlined,
              color: HifazatTheme.primary),
          title: Text(r.displayLine1,
              style: const TextStyle(fontWeight: FontWeight.w500)),
          subtitle: r.displayLine2.isNotEmpty ? Text(r.displayLine2) : null,
          onTap: () => _select(r),
        );
      },
    );
  }
}
