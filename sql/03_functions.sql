USE CommunityCare;
GO

-- 三、功能需求 SQL 语句（严格对应报告"相关功能说明"14 条）
-- ============================================================

-- 3.1 客户档案管理：新增、修改、删除、查询客户信息
INSERT INTO Customer(e_id, e_name, e_tel, address, medical_history, contact_name, contact_tel, input_date)
VALUES('C0000001', N'张建国', '13800138000', N'幸福小区3栋101', N'高血压', N'张小敏', '13900139000', GETDATE());
UPDATE Customer SET e_tel = '13800138001', medical_history = N'高血压、糖尿病' WHERE e_id = 'C0000001';
SELECT * FROM Customer WHERE e_name LIKE N'%张%';
-- DELETE FROM Customer WHERE e_id = 'C0000001';

-- 3.2 员工信息管理：员工信息的增加、删除、修改与查询
INSERT INTO Staff(worker_id, worker_name, worker_tel, qualification, specialty, available_time, accept_status)
VALUES('W00001', N'李医生', '13700137000', N'执业医师', N'康复理疗', N'上午', N'可接单');
UPDATE Staff SET accept_status = N'忙碌' WHERE worker_id = 'W00001';
SELECT * FROM Staff WHERE qualification LIKE N'%医师%';
-- DELETE FROM Staff WHERE worker_id = 'W00001';

-- 3.3 上门预约管理：预约登记、状态变更、取消预约、预约查询
INSERT INTO Appointment(res_id, e_id, res_time, service_addr, demand, res_status, submit_time)
VALUES('R000000001', 'C0000001', '2026-12-12 09:00:00', N'幸福小区3栋101', N'血压测量', N'已预约', GETDATE());
UPDATE Appointment SET res_status = N'已取消' WHERE res_id = 'R000000001';
SELECT * FROM Appointment WHERE e_id = 'C0000001';

-- 3.4 派单管理：分配医生、改派、按医生或预约单查询派单
INSERT INTO Distribute(assign_id, res_id, worker_id, assign_time, receive_status, remark)
VALUES('A000000001', 'R000000001', 'W00001', GETDATE(), N'已接单', '');
UPDATE Distribute SET worker_id = 'W00002', remark = N'原医生临时请假，改派' WHERE assign_id = 'A000000001';
SELECT * FROM Distribute WHERE worker_id = 'W00001';
SELECT * FROM Distribute WHERE res_id = 'R000000001';

-- 3.5 打卡签到管理：登记出发、到达、离开时间及定位，服务时长统计
INSERT INTO CheckIn(check_id, assign_id, worker_id, start_time, arrive_time, leave_time, location)
VALUES('K000000001', 'A000000001', 'W00001',
       '2026-12-12 08:30:00', '2026-12-12 09:05:00', '2026-12-12 10:00:00', N'幸福小区3栋101');
SELECT check_id, worker_id, DATEDIFF(MINUTE, arrive_time, leave_time) AS service_minutes
FROM CheckIn WHERE assign_id = 'A000000001';

-- 3.6 上门诊疗管理：录入体征数据、医嘱、现场处置，按客户或时间查询历史诊疗
INSERT INTO Treatment(treat_id, assign_id, e_id, worker_id, vital_sign, doctor_advice, dispose_rec, record_time)
VALUES('T000000000001', 'A000000001', 'C0000001', 'W00001',
       N'血压135/85', N'低盐饮食，按时服药', N'现场测量血压并记录', GETDATE());
SELECT * FROM Treatment WHERE e_id = 'C0000001';
SELECT * FROM Treatment WHERE record_time >= '2026-12-01' AND record_time < '2027-01-01';

-- 3.7 康养套餐管理：套餐的增加、修改、删除与查询
INSERT INTO HealthPackage(pkg_id, pkg_name, price, duration, suitable_ill, pkg_explain)
VALUES('P00001', N'居家康复套餐', 398.00, 90, N'中风后遗症', N'含康复理疗与关节训练');
UPDATE HealthPackage SET price = 428.00 WHERE pkg_id = 'P00001';
SELECT * FROM HealthPackage WHERE suitable_ill LIKE N'%中风%';
-- DELETE FROM HealthPackage WHERE pkg_id = 'P00001';

-- 3.8 回访管理：记录随访康复情况、客户评价、回访时间，按诊疗记录查询
INSERT INTO FollowVisit(visit_id, treat_id, e_id, recovery, evaluate, visit_time)
VALUES('V000000000001', 'T000000000001', 'C0000001', N'康复良好', N'满意', GETDATE());
SELECT * FROM FollowVisit WHERE treat_id = 'T000000000001';

-- 3.9 医疗设备管理：设备台账、领用归还、检修记录、检修提醒
INSERT INTO MedicalEquip(equip_id, equip_name, place, equip_status, worker_id,
                         borrow_time, return_time, maintain_rec, next_maintain)
VALUES('E0000001', N'血压测量仪', N'康复室', N'在用', 'W00001',
       '2026-12-12 08:00:00', NULL, N'2026-11-01 校准', '2026-12-20 09:00:00');
SELECT * FROM MedicalEquip WHERE next_maintain <= DATEADD(DAY, 7, GETDATE());

-- 3.10 药材耗材库存管理：库存维护、库存预警查询、库存盘点
INSERT INTO Consumable(mat_id, mat_name, mat_type, unit_price, stock, warn_line, remark)
VALUES('M0000001', N'医用纱布', N'耗材', 5.50, 20, 10, N'外科耗材');
UPDATE Consumable SET stock = stock + 50 WHERE mat_id = 'M0000001';
SELECT * FROM Consumable WHERE stock <= warn_line;
SELECT mat_id, mat_name, stock, unit_price, stock * unit_price AS stock_amount FROM Consumable;

-- 3.11 物料领用管理：医生申领出库、领用查询与统计、联动更新库存
INSERT INTO ApplyDoctor(apply_id, mat_id, e_id, out_num, out_time, purpose)
VALUES('D000000001', 'M0000001', 'W00001', 5, GETDATE(), N'上门换药');
UPDATE Consumable SET stock = stock - 5 WHERE mat_id = 'M0000001';
SELECT * FROM ApplyDoctor WHERE e_id = 'W00001';
SELECT mat_id, SUM(out_num) AS total_out_num FROM ApplyDoctor GROUP BY mat_id;

-- 3.12 收费结算管理：生成收费单、登记支付、按支付状态统计
INSERT INTO FeeOrder(fee_id, order_id, pkg_fee, mat_fee, total_fee, pay_time, pay_status)
VALUES('F000000001', 'R000000001', 398.00, 27.50, 425.50, GETDATE(), N'已支付');
SELECT * FROM FeeOrder WHERE pay_status = N'已支付';
SELECT pay_status, COUNT(*) AS order_count, SUM(total_fee) AS total_amount
FROM FeeOrder GROUP BY pay_status;

-- 3.13 日常收支管理：记录收支流水、按类别时间查询统计、生成收支报表
INSERT INTO CashFlow(cash_id, cash_type, item, amount, happen_time, note)
VALUES('CASH000001', N'收入', N'套餐服务费', 425.50, GETDATE(), N'订单R000000001');
SELECT * FROM CashFlow WHERE happen_time >= '2026-12-01' AND happen_time < '2027-01-01';
SELECT cash_type, SUM(amount) AS total_amount FROM CashFlow GROUP BY cash_type;

-- 3.14 系统管理：用户权限、密码及基础数据维护（报告未设独立用户表，
--     权限与密码通过 SQL Server「登录名 + 数据库用户 + GRANT 授权」实现）
-- 说明：先在服务器级创建 LOGIN，再在当前库创建 USER 与之映射，最后授予视图权限。

-- 3.14.1 创建服务器登录名
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'manager')
    CREATE LOGIN manager WITH PASSWORD = 'Manager@123';
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'doctor')
    CREATE LOGIN doctor WITH PASSWORD = 'Doctor@123';
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'purchaser')
    CREATE LOGIN purchaser WITH PASSWORD = 'Purchaser@123';
GO
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'customer')
    CREATE LOGIN customer WITH PASSWORD = 'Customer@123';
GO

-- 3.14.2 创建数据库用户并映射到登录名
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'manager')
    CREATE USER manager FOR LOGIN manager;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'doctor')
    CREATE USER doctor FOR LOGIN doctor;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'purchaser')
    CREATE USER purchaser FOR LOGIN purchaser;
GO
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'customer')
    CREATE USER customer FOR LOGIN customer;
GO

-- 3.14.3 授权：部门经理（可读全部业务视图）
GRANT SELECT ON dbo.v_manager_service    TO manager;
GRANT SELECT ON dbo.v_manager_finance    TO manager;
GRANT SELECT ON dbo.v_manager_cash       TO manager;
GRANT SELECT ON dbo.v_manager_package    TO manager;
GRANT SELECT ON dbo.v_manager_equip      TO manager;
GRANT SELECT ON dbo.v_manager_consumable TO manager;
GO

-- 3.14.4 授权：医生（护理员）
GRANT SELECT, INSERT, UPDATE ON dbo.v_doctor_service  TO doctor;
GRANT SELECT, INSERT, UPDATE ON dbo.v_doctor_material TO doctor;
GO

-- 3.14.5 授权：采购员（后勤）
GRANT SELECT, INSERT, UPDATE ON dbo.v_purchaser_stock TO purchaser;
GRANT SELECT, INSERT, UPDATE ON dbo.v_purchaser_apply TO purchaser;
GO

-- 3.14.6 授权：客户及家属（仅可读自身视图）
GRANT SELECT ON dbo.v_customer_self TO customer;
GO

-- ============================================================
