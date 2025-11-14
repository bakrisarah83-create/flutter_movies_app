class Movie {
  final int id;
  final String title;
  final String year;
  final String description;
  final String coverImage;
  final String backgroundImage;
  final double rating;
  final List<String> genres;
  final List<String> screenshots;
  final List<Cast> cast;
  final String trailerUrl;
  final int runtime;
  final int likeCount;

  Movie({
    required this.id,
    required this.title,
    required this.year,
    required this.description,
    required this.coverImage,
    required this.backgroundImage,
    required this.rating,
    required this.genres,
    required this.screenshots,
    required this.cast,
    required this.trailerUrl,
    required this.runtime,
    required this.likeCount,
  });

  factory Movie.fromJson(Map<String, dynamic> json) {
    return Movie(
      id: json['id'],
      title: json['title'] ?? '',
      year: json['year']?.toString() ?? '',
      description: json['description_full'] ?? '',
      coverImage: json['medium_cover_image'] ?? '',
      backgroundImage: json['background_image'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      genres: List<String>.from(json['genres'] ?? []),
      screenshots: [
        if (json['large_screenshot_image1'] != null) json['large_screenshot_image1'],
        if (json['large_screenshot_image2'] != null) json['large_screenshot_image2'],
        if (json['large_screenshot_image3'] != null) json['large_screenshot_image3'],
      ],
      trailerUrl: json['yt_trailer_code'] != null
          ? 'https://www.youtube.com/watch?v=${json['yt_trailer_code']}'
          : '',
      cast: (json['cast'] as List<dynamic>? ?? [])
          .map((e) => Cast.fromJson(e))
          .toList(),
      runtime: json['runtime'] ?? 0,
      likeCount: json['like_count'] ?? 0,
    );
  }


  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'year': year,
      'description_full': description,
      'medium_cover_image': coverImage,
      'background_image': backgroundImage,
      'rating': rating,
      'genres': genres,
      'large_screenshot_image1': screenshots.isNotEmpty ? screenshots[0] : null,
      'large_screenshot_image2': screenshots.length > 1 ? screenshots[1] : null,
      'large_screenshot_image3': screenshots.length > 2 ? screenshots[2] : null,
      'yt_trailer_code': trailerUrl.isNotEmpty ? trailerUrl.split('v=').last : '',
      'cast': cast.map((e) => e.toJson()).toList(),
      'runtime': runtime,
      'like_count': likeCount,
    };
  }
}

class Cast {
  final String name;
  final String character;
  final String imageUrl;

  Cast({
    required this.name,
    required this.character,
    required this.imageUrl,
  });

  factory Cast.fromJson(Map<String, dynamic> json) {
    return Cast(
      name: json['name'] ?? '',
      character: json['character_name'] ?? '',
      imageUrl: json['url_small_image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'character_name': character,
      'url_small_image': imageUrl,
    };
  }
}
