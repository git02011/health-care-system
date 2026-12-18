# 社区康养服务系统 · 数据库课程设计

数据库课程设计项目：社区康养服务系统（居家养老上门服务场景）。

## 小组成员与分工

| 成员 | GitHub 用户名 | 负责文件 | 内容 |
| --- | --- | --- | --- |
| 组长 | （待填写） | `sql/01_schema.sql`、`README.md`、`.gitignore` | 建库 + 13 张建表语句 |
| 组员 A | （待填写） | `sql/02_views.sql` | 13 个安全性角色视图 |
| 组员 B | （待填写） | `sql/03_functions.sql` | 14 条功能需求 SQL |

## 文件执行顺序

1. `sql/01_schema.sql` —— 先建库建表（其他文件依赖表结构）
2. `sql/02_views.sql` —— 再建视图
3. `sql/03_functions.sql` —— 最后执行功能演示语句

在本地 MySQL 8.0 中依次执行：

```bash
mysql -u root -p < sql/01_schema.sql
mysql -u root -p < sql/02_views.sql
mysql -u root -p < sql/03_functions.sql
```

## 注意事项

- Git 同步的是 SQL 脚本，不会自动同步正在运行的数据库；拉取新脚本后需自己在本地数据库执行。
- 不要提交密码、令牌、真实个人数据。
- 切换分支、拉取更新前先用 `git status` 确认工作区干净。
