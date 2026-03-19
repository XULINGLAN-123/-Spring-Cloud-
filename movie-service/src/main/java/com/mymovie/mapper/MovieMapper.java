package com.mymovie.mapper;

import com.mymovie.entity.Movie;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

@Mapper
public interface MovieMapper {
    Movie selectById(Long id);

    List<Movie> selectPage(@Param("offset") int offset,
                           @Param("limit") int limit,
                           @Param("keyword") String keyword,
                           @Param("genre") String genre,
                           @Param("order") String order);

    long count(@Param("keyword") String keyword, @Param("genre") String genre);

    List<Movie> selectByIds(@Param("ids") List<Long> ids);

    List<Movie> selectPopularMovies(@Param("limit") int limit);

    int updatePosterUrl(@Param("id") Long id, @Param("posterUrl") String posterUrl);

    int insert(Movie movie);

    int update(Movie movie);

    int deleteById(@Param("id") Long id);

    /**
     * 仅用于聚合类型列表（方案B：类型存储在 movie.genres 文本字段中）
     */
    List<String> selectAllGenresText();
}

