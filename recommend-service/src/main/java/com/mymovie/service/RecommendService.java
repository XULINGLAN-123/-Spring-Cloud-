package com.mymovie.service;

import com.mymovie.dto.MovieBriefDto;
import com.mymovie.client.InteractionClient;
import com.mymovie.client.MovieClient;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class RecommendService {

    private final InteractionClient interactionClient;
    private final MovieClient movieClient;

    private static final int TOP_SIMILAR_USERS = 20;
    private static final int RECOMMEND_COUNT = 10;
    private static final int COLD_START_RECOMMEND_COUNT = 15;
    private static final int COLD_START_THRESHOLD = 3;

    public List<Long> getRecommendMovieIds(Long userId) {
        List<Map<String, Object>> allRatings = fetchRatingMatrix();
        if (allRatings.isEmpty() || userId == null) {
            return getPopularMovieIds(COLD_START_RECOMMEND_COUNT);
        }

        Map<Long, Map<Long, Double>> userMovieRatings = buildUserMovieMatrix(allRatings);
        Set<Long> userRatedMovieIds = userMovieRatings.getOrDefault(userId, Collections.emptyMap()).keySet();

        if (userRatedMovieIds.size() < COLD_START_THRESHOLD) {
            List<Long> popular = getPopularMovieIds(COLD_START_RECOMMEND_COUNT * 2);
            return popular.stream()
                    .filter(id -> !userRatedMovieIds.contains(id))
                    .limit(COLD_START_RECOMMEND_COUNT)
                    .collect(Collectors.toList());
        }

        List<SimilarityScore> similarUsers = computeSimilarUsers(userId, userMovieRatings);
        if (similarUsers.isEmpty()) {
            return getPopularMovieIds(RECOMMEND_COUNT);
        }

        Map<Long, Double> candidateScores = new HashMap<>();
        for (SimilarityScore ss : similarUsers) {
            Map<Long, Double> neighborRatings = userMovieRatings.get(ss.userId);
            if (neighborRatings == null) continue;
            for (Map.Entry<Long, Double> e : neighborRatings.entrySet()) {
                Long movieId = e.getKey();
                if (userRatedMovieIds.contains(movieId)) continue;
                double weightedScore = ss.similarity * e.getValue();
                candidateScores.merge(movieId, weightedScore, Double::sum);
            }
        }

        return candidateScores.entrySet().stream()
                .sorted(Map.Entry.<Long, Double>comparingByValue().reversed())
                .limit(RECOMMEND_COUNT)
                .map(Map.Entry::getKey)
                .collect(Collectors.toList());
    }

    public List<MovieBriefDto> getRecommendMovies(Long userId) {
        List<Long> ids = getRecommendMovieIds(userId);
        if (ids.isEmpty()) return Collections.emptyList();
        return fetchMoviesByIds(ids);
    }

    public List<Long> getPopularMovieIds(int limit) {
        try {
            var res = interactionClient.popularMovieIds(limit);
            if (res != null && res.getCode() == 200 && res.getData() != null) return res.getData();
        } catch (Exception ignored) {}
        return Collections.emptyList();
    }

    private List<Map<String, Object>> fetchRatingMatrix() {
        try {
            var res = interactionClient.ratingMatrix();
            if (res != null && res.getCode() == 200 && res.getData() != null) return res.getData();
        } catch (Exception ignored) {
        }
        return Collections.emptyList();
    }

    private List<MovieBriefDto> fetchMoviesByIds(List<Long> ids) {
        if (ids == null || ids.isEmpty()) return Collections.emptyList();
        String csv = ids.stream().map(String::valueOf).collect(Collectors.joining(","));
        try {
            var res = movieClient.byIds(csv);
            if (res != null && res.getCode() == 200 && res.getData() != null) return res.getData();
        } catch (Exception ignored) {
        }
        return Collections.emptyList();
    }

    private Map<Long, Map<Long, Double>> buildUserMovieMatrix(List<Map<String, Object>> rows) {
        Map<Long, Map<Long, Double>> result = new HashMap<>();
        for (Map<String, Object> row : rows) {
            Long uid = ((Number) row.get("userId")).longValue();
            Long mid = ((Number) row.get("movieId")).longValue();
            Object r = row.get("rating");
            double rating = r instanceof Number ? ((Number) r).doubleValue() : Double.parseDouble(r.toString());
            result.computeIfAbsent(uid, k -> new HashMap<>()).put(mid, rating);
        }
        return result;
    }

    private List<SimilarityScore> computeSimilarUsers(Long targetUserId,
                                                      Map<Long, Map<Long, Double>> userMovieRatings) {
        Map<Long, Double> targetRatings = userMovieRatings.get(targetUserId);
        if (targetRatings == null || targetRatings.size() < 2) return Collections.emptyList();

        List<SimilarityScore> scores = new ArrayList<>();
        for (Long otherUserId : userMovieRatings.keySet()) {
            if (otherUserId.equals(targetUserId)) continue;
            Map<Long, Double> otherRatings = userMovieRatings.get(otherUserId);
            double sim = pearsonCorrelation(targetRatings, otherRatings);
            if (sim > 0) {
                scores.add(new SimilarityScore(otherUserId, sim));
            }
        }
        return scores.stream()
                .sorted(Comparator.comparingDouble(SimilarityScore::similarity).reversed())
                .limit(TOP_SIMILAR_USERS)
                .collect(Collectors.toList());
    }

    private double pearsonCorrelation(Map<Long, Double> u1, Map<Long, Double> u2) {
        List<Long> common = u1.keySet().stream().filter(u2::containsKey).collect(Collectors.toList());
        if (common.size() < 2) return 0;

        double sum1 = 0, sum2 = 0;
        for (Long m : common) {
            sum1 += u1.get(m);
            sum2 += u2.get(m);
        }
        double mean1 = sum1 / common.size();
        double mean2 = sum2 / common.size();

        double numerator = 0, denom1 = 0, denom2 = 0;
        for (Long m : common) {
            double d1 = u1.get(m) - mean1;
            double d2 = u2.get(m) - mean2;
            numerator += d1 * d2;
            denom1 += d1 * d1;
            denom2 += d2 * d2;
        }
        double denom = Math.sqrt(denom1 * denom2);
        return denom < 1e-9 ? 0 : numerator / denom;
    }

    private record SimilarityScore(long userId, double similarity) {}
}

