import 'package:flutter/painting.dart';

/// A bundled picture for a category + which part of the (portrait) photo
/// stays visible inside the wide tile (-1 = top, 0 = middle, 1 = bottom).
class CategoryArt {
  const CategoryArt(this.asset, this.alignment);
  final String asset;
  final Alignment alignment;
}

const _dir = 'assets/categories/';

const _rules = <(List<String>, CategoryArt)>[
  (['historical'], CategoryArt('${_dir}historical_fiction.jpg', Alignment(0, -0.16))),
  (['mystery', 'thriller', 'crime', 'detective'], CategoryArt('${_dir}mystery.jpg', Alignment(0, 0.1))),
  (['adventure'], CategoryArt('${_dir}adventure.jpg', Alignment(0, -0.16))),
  (['science fiction', 'sci-fi', 'scifi', 'sci fi'], CategoryArt('${_dir}science_fiction.jpg', Alignment(0, 0))),
  (['fantasy'], CategoryArt('${_dir}fantasy.jpg', Alignment(0, 0.04))),
  (['horror', 'scary'], CategoryArt('${_dir}horror.jpg', Alignment(0, -0.4))),
  (['poetry', 'poem', 'verse'], CategoryArt('${_dir}poetry.jpg', Alignment(0, -0.1))),
  (['self help', 'self-help', 'selfhelp', 'personal development'], CategoryArt('${_dir}self_help.jpg', Alignment(0, -0.24))),
  (['meditation', 'mindful', 'wellness', 'spiritual'], CategoryArt('${_dir}meditation.jpg', Alignment(0, 0.1))),
  (['biograph', 'memoir'], CategoryArt('${_dir}biography.jpg', Alignment(0, 0))),
];

/// Matching is by keyword, so it still works if the backend names differ a
/// little (e.g. "Sci-Fi", "Self-Help"). Returns null if nothing fits -> the
/// tile falls back to its gradient.
CategoryArt? categoryArtFor(String name) {
  final n = name.toLowerCase().trim();
  for (final (keys, art) in _rules) {
    for (final k in keys) {
      if (n.contains(k)) return art;
    }
  }
  return null;
}
