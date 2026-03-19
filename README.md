# MyMovie 电影推荐系统

基于 Spring Boot + MyBatis + Vue 3 的电影推荐系统，支持用户登录注册、电影浏览、评分与基于协同过滤的个性化推荐。

## 技术栈

### 后端
- Spring Boot 3.2
- MyBatis
- MySQL 8
- Spring Security + JWT
- Lombok

### 前端
- Vue 3
- Vite 5
- Vue Router 4
- Pinia
- Axios

## 功能特性

1. **用户登录注册** - JWT 鉴权
2. **电影列表展示** - 分页、按名称/类型搜索
3. **电影详情页** - 查看详情、评分
4. **协同过滤推荐** - 基于用户评分的个性化推荐
5. **冷启动处理** - 新用户推荐热门电影

## 数据库设计

- `user` - 用户表
- `movie` - 电影表（id、标题、导演、主演、简介、海报URL、上映年份、地区、片长、上映日期）
- `genre` - 电影类型表
- `movie_genre` - 电影-类型关联表
- `rating` - 用户评分表（user_id、movie_id、评分、评分时间）
- `watch_status` - 用户观影状态表（user_id、movie_id、是否看过）

## 快速开始

### 方式一：Docker 一键运行（推荐）

确保已安装 [Docker](https://www.docker.com/) 和 [Docker Compose](https://docs.docker.com/compose/install/)。

```bash
# 在项目根目录执行
docker compose up -d --build

# 首次构建可能需要 5–10 分钟，完成后访问：
# 前端：http://localhost
# API 网关：http://localhost:8081

# 测试账号：0001(alice) / 0002(bob) / 0003(charlie)，密码均为 123456
# 超级管理员：0000，密码 123456
```

说明：
- **超级管理员自动初始化**：user-service 启动时若检测不到 `SUPER_ADMIN` 账号，会自动创建（默认用户名 `0000`，密码若未配置则随机生成并打印到日志）。
- 如需固定初始密码，可在 `docker-compose.yml` 中为 user-service 注入 `BOOTSTRAP_SUPER_ADMIN_PASSWORD`。

停止服务：
```bash
docker compose down
```

---

### 方式二：本地开发环境

需先启动 Nacos、MySQL，再依次启动各微服务（gateway、user-service、movie-service、interaction-service、recommend-service、admin-service），最后启动前端。建议使用 Docker Compose 一键运行。

## 项目结构（微服务架构）

```
MyMovie/
├── gateway/                 # API 网关（8081）
├── user-service/            # 用户服务（8082）
├── movie-service/            # 电影服务（8083）
├── interaction-service/     # 互动服务（8084）
├── recommend-service/       # 推荐服务（8085）
├── admin-service/           # 管理端服务（8086）
├── mymovie-common/          # 公共 DTO、工具
├── mymovie-auth/            # JWT 认证组件
├── mymovie-api/             # Feign 客户端接口
├── frontend/                # Vue 3 前端
├── sql/                     # 建表与示例数据
└── nacos/                   # Nacos 配置
```

## 架构说明（建议先读）

详见 `docs/ARCHITECTURE.md`（目录职责表、整体设计/调用链、优点总结）。

## 推荐算法说明

采用 **基于用户的协同过滤**：

1. **用户相似度**：使用皮尔逊相关系数计算用户间评分相似度
2. **推荐生成**：选取 Top-K 相似用户，聚合他们高评分且当前用户未看过的电影
3. **冷启动**：当用户评分数量 < 3 时，推荐热门电影（按评分人数和均分排序）

核心逻辑位于 `recommend-service/RecommendService.java`。

## API 接口

| 方法 | 路径 | 说明 |
|-----|------|------|
| POST | /api/auth/register | 注册 |
| POST | /api/auth/login | 登录 |
| GET | /api/movies | 电影列表（分页、搜索） |
| GET | /api/movies/:id | 电影详情 |
| GET | /api/genres | 类型列表 |
| GET | /api/recommend | 推荐列表（需登录获得个性化推荐） |
| POST | /api/ratings | 提交评分（需登录） |
| GET | /api/ratings/my | 我的评分（需登录） |

## 构建部署

### 后端打包
```bash
mvn clean package -DskipTests
# 各服务 jar 位于各模块 target/ 目录
```

### 前端打包
```bash
cd frontend
npm run build
# 将 dist 目录部署到 Nginx 或其他静态服务器
```

## License

MIT
