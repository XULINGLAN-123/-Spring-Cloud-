package com.mymovie.service;

import com.mymovie.entity.Movie;
import com.mymovie.client.InteractionClient;
import com.mymovie.mapper.MovieMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;

@Service
@RequiredArgsConstructor
public class MovieService {

    private final MovieMapper movieMapper;
    private final InteractionClient interactionClient;

    public Movie getById(Long id) {
        Movie movie = movieMapper.selectById(id);
        if (movie != null) {
            movie.setGenres(parseGenres(movie.getGenresText()));
            try {
                var res = interactionClient.getRatingStats(id);
                if (res != null && res.getCode() == 200 && res.getData() != null) {
                    Object avg = res.getData().get("avgRating");
                    Object cnt = res.getData().get("ratingCount");
                    movie.setAvgRating(avg instanceof Number ? ((Number) avg).doubleValue() : null);
                    movie.setRatingCount(cnt instanceof Number ? ((Number) cnt).intValue() : 0);
                }
            } catch (Exception ignored) {
            }
        }
        return movie;
    }

    public List<Movie> getPage(int page, int size, String keyword, String genre, String order) {
        int offset = (page - 1) * size;
        String ord = (order == null) ? "DESC" : order.trim().toUpperCase();
        if (!"ASC".equals(ord) && !"DESC".equals(ord)) ord = "DESC";
        List<Movie> movies = movieMapper.selectPage(offset, size, keyword, genre, ord);
        for (Movie m : movies) {
            m.setGenres(parseGenres(m.getGenresText()));
        }
        return movies;
    }

    public long count(String keyword, String genre) {
        return movieMapper.count(keyword, genre);
    }

    public List<Movie> getByIds(List<Long> ids) {
        if (ids == null || ids.isEmpty()) return List.of();
        List<Movie> movies = movieMapper.selectByIds(ids);
        for (Movie m : movies) m.setGenres(parseGenres(m.getGenresText()));
        return movies;
    }

    public static List<String> parseGenres(String genresText) {
        if (genresText == null) return Collections.emptyList();
        String normalized = genresText.replace('，', ',').trim();
        if (normalized.isEmpty()) return Collections.emptyList();
        String[] parts = normalized.split(",");
        List<String> out = new ArrayList<>();
        for (String p : parts) {
            if (p == null) continue;
            String s = p.trim();
            if (s.isEmpty()) continue;
            if (!out.contains(s)) out.add(s);
        }
        return out;
    }

    public static String serializeGenres(List<String> genres) {
        if (genres == null || genres.isEmpty()) return null;
        List<String> cleaned = new ArrayList<>();
        for (String g : genres) {
            if (g == null) continue;
            String s = g.replace('，', ',').trim();
            if (s.isEmpty()) continue;
            if (!cleaned.contains(s)) cleaned.add(s);
        }
        return cleaned.isEmpty() ? null : String.join(",", cleaned);
    }

    public Movie create(Movie movie, List<String> genres) {
        if (movie == null || movie.getTitle() == null || movie.getTitle().trim().isEmpty()) {
            throw new RuntimeException("标题不能为空");
        }
        movie.setTitle(movie.getTitle().trim());
        movie.setGenresText(serializeGenres(genres));
        movieMapper.insert(movie);
        Movie saved = movieMapper.selectById(movie.getId());
        if (saved != null) saved.setGenres(parseGenres(saved.getGenresText()));
        return saved;
    }

    public Movie update(Movie movie, List<String> genres) {
        if (movie == null || movie.getId() == null) throw new RuntimeException("电影ID不能为空");
        if (movie.getTitle() == null || movie.getTitle().trim().isEmpty()) {
            throw new RuntimeException("标题不能为空");
        }
        movie.setTitle(movie.getTitle().trim());
        movie.setGenresText(serializeGenres(genres));
        movieMapper.update(movie);
        Movie saved = movieMapper.selectById(movie.getId());
        if (saved != null) saved.setGenres(parseGenres(saved.getGenresText()));
        return saved;
    }

    public void delete(Long id) {
        int rows = movieMapper.deleteById(id);
        if (rows <= 0) throw new RuntimeException("电影不存在");
    }
}

