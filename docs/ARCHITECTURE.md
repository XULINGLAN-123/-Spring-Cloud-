# MyMovie 项目架构说明

本文档用于说明 MyMovie 的目录结构、各模块职责、整体设计与该设计的优点，便于论文/报告/答辩材料直接引用。

## 目录结构与职责（顶层）

| 文件夹 | 作用/职责 | 关键内容（示例） | 主要依赖/被谁调用 |
|---|---|---|---|
| `.idea/` | IDE（IntelliJ）工程配置 | JetBrains 工程文件 | 仅开发环境使用 |
| `gateway/` | **API 网关**：统一入口、路由转发（常见还包含统一鉴权/跨域等） | Spring Cloud Gateway；从 Nacos 拉取路由配置 `mymovie-gateway.yml`；端口 `8081` | 前端统一访问 `/api/**` → 网关 → 各微服务 |
| `user-service/` | **用户域服务**：注册/登录、用户信息、管理员初始化等 | `AuthController`、`UserController`、`SuperAdminInitializer`、`SecurityConfig`、MyBatis Mapper | 网关路由 `/api/auth/**,/api/users/**`；管理端可能通过内部接口调用 |
| `movie-service/` | **电影域服务**：电影列表/详情/类型等 | 电影相关 Controller/Service；内部管理接口 | 网关路由 `/api/movies/**,/api/genres`；推荐/管理会依赖它的电影数据 |
| `interaction-service/` | **互动域服务**：评分、影评、观影状态、统计等 | `RatingController`/`ReviewController`/`WatchStatusController`；MyBatis Mapper | 网关路由 `/api/ratings/**,/api/reviews,/api/watchStatus,/api/interactions/**`；推荐依赖评分数据 |
| `recommend-service/` | **推荐域服务**：协同过滤推荐、冷启动热门推荐 | `RecommendService`、`RecommendController` | 网关路由 `/api/recommend`；依赖互动/电影服务的数据 |
| `admin-service/` | **管理端后端**：管理员对用户/电影等的管理 API | `AdminUserController`、`AdminMovieController`、`SecurityConfig` | 网关路由 `/api/admin/**`；通常会聚合调用用户/电影的内部管理接口 |
| `mymovie-common/` | **公共库**：DTO、通用工具（跨服务共享） | `dto/*`、`util/*` | 被各微服务依赖（编译期共享模型） |
| `mymovie-auth/` | **认证组件库**：JWT 工具/过滤器/自动装配（复用同一套鉴权） | `JwtUtil`、`JwtAuthFilter`、`AuthAutoConfiguration`、`JwtProperties` | 被需要鉴权的服务引入；JWT 配置由 Nacos 下发 |
| `mymovie-api/` | **服务间调用契约**：Feign Client 接口（或类似“客户端 SDK”） | `*Client.java` | 被需要跨服务调用的服务依赖，减少手写 HTTP 与契约漂移 |
| `frontend/` | **Vue3 前端**：用户端 + 管理端界面 | `src/router`（路由守卫）、`src/api`（Axios 封装）、`src/views`（页面） | `baseURL: /api` 通过网关访问后端；JWT 存储在 `localStorage` |
| `sql/` | 数据库初始化与示例数据 | 建表脚本、导入脚本、样例推荐测试脚本、数据文件 | `docker-compose.yml` 里 MySQL 初始化时自动执行 |
| `nacos/` | **配置中心内容**：发布到 Nacos 的全局/网关配置 | `application.yml`（如 JWT 配置）、`mymovie-gateway.yml`（路由表） | `nacos-init` 容器启动后发布；各服务启动时从 Nacos 拉取 |

## 整体架构与设计（微服务）

### 关键组件

- **前端（Vue 3）**：页面渲染、路由与鉴权拦截（`router.beforeEach`），通过 `/api` 调后端。
- **网关（Spring Cloud Gateway）**：对外唯一后端入口；根据路径把请求转发到对应服务；服务地址通过 **Nacos 服务发现 + 负载均衡** 获取。
- **微服务集群**：按业务域拆分（用户、电影、互动、推荐、管理），服务间通过数据库与（可能的）Feign/HTTP 调用协作。
- **配置中心/注册中心（Nacos）**：统一配置（如 JWT secret/过期时间）、服务注册发现、网关路由集中维护。

### 典型调用链（示例）

- **电影列表**
  - 浏览器 → `GET /api/movies?...`
  - 网关按 `mymovie-gateway.yml` 路由 → `movie-service`
  - `movie-service` 访问其数据库 schema → 返回列表

- **个性化推荐**
  - 浏览器（携带 `Authorization: Bearer <token>`）→ `GET /api/recommend`
  - 网关路由 → `recommend-service`
  - `recommend-service` 获取用户评分/行为数据（来自互动服务或其数据视图）与电影信息（来自电影服务）→ 计算推荐 → 返回结果
  - **冷启动**：当用户评分不足时，返回热门电影（按评分人数与均分等规则）

## 优点

- **职责边界清晰**：用户、电影、互动、推荐、管理相互隔离，降低耦合，便于维护与分工协作。
- **独立扩容/独立部署**：热点服务（如推荐、电影列表）可以单独水平扩容；Docker Compose 能快速拉起全套依赖，环境一致性更好。
- **统一入口与统一路由**：前端只需对接网关 `/api`；后端服务迁移/扩容对前端透明；路由集中在 Nacos 配置中维护。
- **配置集中化**：JWT 等关键配置统一下发，减少多处重复配置引发的不一致问题。
- **共享库降低重复与契约漂移**：`mymovie-common` 统一 DTO，`mymovie-auth` 统一鉴权实现，`mymovie-api` 固化跨服务调用契约，提升协作效率与一致性。

