import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/catalog_repository.dart';
import '../domain/comic.dart';
import 'comic_mapper.dart';

class AniListRemoteDataSource {
  static final _endpoint = Uri.parse('https://graphql.anilist.co');

  Future<({List<Comic> comics, bool hasNext})> fetchPage(int page) async {
    final response = await http
        .post(
          _endpoint,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'query': r'query($page:Int){ Page(page:$page,perPage:50){ '
                r'pageInfo{hasNextPage} '
                r'media(type:MANGA,sort:POPULARITY_DESC,isAdult:false){ '
                'id title{romaji english} coverImage{large} averageScore '
                'genres description(asHtml:false) chapters status '
                'startDate{year} '
                'recommendations(perPage:8,sort:RATING_DESC){ '
                'nodes{ mediaRecommendation{ id } } } } } }',
            'variables': {'page': page},
          }),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode == 429) {
      throw const CatalogSyncException(
        'Demasiadas consultas, espera un minuto e inténtalo otra vez',
      );
    }
    if (response.statusCode != 200) {
      throw CatalogSyncException('El servidor respondió ${response.statusCode}');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    if (body['errors'] != null) {
      throw const CatalogSyncException('La API devolvió un error');
    }

    final pageData = body['data']['Page'] as Map<String, dynamic>;
    final media = pageData['media'] as List<dynamic>;
    return (
      comics: media
          .map((m) => ComicMapper.fromAniList(m as Map<String, dynamic>))
          .toList(),
      hasNext: pageData['pageInfo']['hasNextPage'] as bool? ?? false,
    );
  }
}
