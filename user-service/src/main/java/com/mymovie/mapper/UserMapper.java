package com.mymovie.mapper;

import com.mymovie.entity.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

@Mapper
public interface UserMapper {
    User selectById(Long id);
    User selectByUsername(String username);
    User selectByPhone(String phone);
    User selectFirstByRole(@Param("role") String role);
    int selectMaxNumericUsername();
    int insert(User user);
    int updateProfile(User user);
    int updateRoleAndPassword(@Param("username") String username,
                              @Param("role") String role,
                              @Param("password") String password);

    List<Map<String, Object>> selectNicknamesByIds(@Param("ids") List<Long> ids);

    List<User> selectPage(@Param("offset") int offset,
                          @Param("limit") int limit,
                          @Param("keyword") String keyword);

    long count(@Param("keyword") String keyword);

    int updateRoleById(@Param("id") Long id, @Param("role") String role);

    int updatePasswordById(@Param("id") Long id, @Param("password") String password);

    int deleteById(@Param("id") Long id);
}

