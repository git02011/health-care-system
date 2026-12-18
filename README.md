# 社区康养服务系统 · 数据库课程设计

数据库课程设计项目：社区康养服务系统（居家养老上门服务场景）。

## 小组成员与分工

| 成员 | GitHub 用户名 | 负责文件 | 内容 |
| --- | --- | --- | --- |
| 组长 | git02011 | `sql/01_schema.sql`、`README.md`、`.gitignore` | 建库 + 13 张建表语句 |
| 组员 A | git02017 | `sql/02_views.sql` | 13 个安全性角色视图 |
| 组员 B | uu | `sql/03_functions.sql` | 14 条功能需求 SQL |

## 文件执行顺序

1. `sql/01_schema.sql` —— 先建库建表（其他文件依赖表结构）
2. `sql/02_views.sql` —— 再建视图
3. `sql/03_functions.sql` —— 最后执行功能演示语句

> 数据库环境：**Microsoft SQL Server（SSMS 18）**，脚本为 T-SQL 方言，中文统一用 `NVARCHAR` 存储。

在 SQL Server Management Studio 18 中依次打开并执行（每个文件执行完再执行下一个）：

1. `sql/01_schema.sql` —— 建库 + 13 张表（开头会删除同名旧库重建）
2. `sql/02_views.sql` —— 13 个安全性角色视图
3. `sql/03_functions.sql` —— 14 条功能演示语句 + 用户授权

也可在命令行用 sqlcmd 依次执行：

```bash
sqlcmd -S localhost -E -i sql\01_schema.sql
sqlcmd -S localhost -E -i sql\02_views.sql
sqlcmd -S localhost -E -i sql\03_functions.sql
```

## 注意事项

- Git 同步的是 SQL 脚本，不会自动同步正在运行的数据库；拉取新脚本后需自己在本地数据库执行。
- 登录名密码请在本地自行按 SQL Server 混合验证模式设置，脚本中的示例口令仅为占位。
- `sql/03_functions.sql` 末尾的 `CREATE LOGIN` / `GRANT` 需要 sysadmin 权限，若本机无权限可先注释掉该段，不影响建表和视图。
- 不要提交密码、令牌、真实个人数据。
- 切换分支、拉取更新前先用 `git status` 确认工作区干净。
