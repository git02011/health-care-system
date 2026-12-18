USE CommunityCare;
GO

-- 二、数据库安全性 —— 各角色数据库视图（严格对应报告"数据库安全性"章节）
-- ============================================================

-- 2.1 系统管理员：可查询全部基础表（管理员直接对基础表授权，无需裁剪视图）
GO
CREATE VIEW v_admin_customer AS
SELECT e_id, e_name, e_tel, address, medical_history, contact_name, contact_tel, input_date
FROM Customer;

-- 2.2 部门经理：客户、员工、预约、派单、打卡、诊疗、套餐、回访、收费、收支、设备、耗材查询视图
--     （不含任何用户密码、系统配置信息）
GO
CREATE VIEW v_manager_service AS
SELECT a.res_id, a.res_time, a.service_addr, a.demand, a.res_status, a.submit_time,
       c.e_id, c.e_name, c.e_tel, c.address,
       d.assign_id, d.assign_time, d.receive_status,
       s.worker_id, s.worker_name, s.qualification, s.specialty,
       ck.check_id, ck.start_time, ck.arrive_time, ck.leave_time, ck.location,
       t.treat_id, t.vital_sign, t.doctor_advice, t.dispose_rec, t.record_time,
       f.visit_id, f.recovery, f.evaluate, f.visit_time
FROM Appointment a
JOIN Customer c         ON a.e_id = c.e_id
LEFT JOIN Distribute d  ON a.res_id = d.res_id
LEFT JOIN Staff s       ON d.worker_id = s.worker_id
LEFT JOIN CheckIn ck    ON d.assign_id = ck.assign_id
LEFT JOIN Treatment t   ON d.assign_id = t.assign_id
LEFT JOIN FollowVisit f ON t.treat_id = f.treat_id;

GO
CREATE VIEW v_manager_package AS
SELECT pkg_id, pkg_name, price, duration, suitable_ill, pkg_explain
FROM HealthPackage;

GO
CREATE VIEW v_manager_finance AS
SELECT fo.fee_id, fo.order_id, fo.pkg_fee, fo.mat_fee, fo.total_fee, fo.pay_time, fo.pay_status,
       c.e_id, c.e_name
FROM FeeOrder fo
JOIN Appointment a ON fo.order_id = a.res_id
JOIN Customer c    ON a.e_id = c.e_id;

GO
CREATE VIEW v_manager_cash AS
SELECT cash_id, cash_type, item, amount, happen_time, note
FROM CashFlow;

GO
CREATE VIEW v_manager_equip AS
SELECT me.equip_id, me.equip_name, me.place, me.equip_status, me.worker_id,
       me.borrow_time, me.return_time, me.maintain_rec, me.next_maintain,
       s.worker_name
FROM MedicalEquip me
LEFT JOIN Staff s ON me.worker_id = s.worker_id;

GO
CREATE VIEW v_manager_consumable AS
SELECT mat_id, mat_name, mat_type, unit_price, stock, warn_line, remark
FROM Consumable;

-- 2.3 医生（护理员）：客户档案、派单记录、打卡记录、诊疗记录、本人回访、物料申领、设备领用
--     不可见：收费金额、日常收支、其他员工档案、系统用户
GO
CREATE VIEW v_doctor_service AS
SELECT d.worker_id, d.assign_id, d.assign_time, d.receive_status, d.remark,
       a.res_id, a.res_time, a.service_addr, a.demand,
       c.e_id, c.e_name, c.address, c.medical_history, c.contact_name, c.contact_tel,
       ck.check_id, ck.start_time, ck.arrive_time, ck.leave_time, ck.location,
       t.treat_id, t.vital_sign, t.doctor_advice, t.dispose_rec, t.record_time,
       f.visit_id, f.recovery, f.evaluate, f.visit_time
FROM Distribute d
JOIN Appointment a  ON d.res_id = a.res_id
JOIN Customer c     ON a.e_id = c.e_id
LEFT JOIN CheckIn ck ON d.assign_id = ck.assign_id
LEFT JOIN Treatment t ON d.assign_id = t.assign_id
LEFT JOIN FollowVisit f ON t.treat_id = f.treat_id;

GO
CREATE VIEW v_doctor_material AS
SELECT ad.apply_id, ad.mat_id, cm.mat_name, cm.mat_type, cm.unit_price,
       ad.e_id AS worker_id, ad.out_num, ad.out_time, ad.purpose,
       me.equip_id, me.equip_name, me.borrow_time, me.return_time
FROM ApplyDoctor ad
JOIN Consumable cm ON ad.mat_id = cm.mat_id
LEFT JOIN MedicalEquip me ON ad.e_id = me.worker_id;

-- 2.4 采购员（后勤）：医疗设备、药材耗材库存、物料领用与申领记录
--     不可见：客户健康信息、诊疗记录、收费与收支
GO
CREATE VIEW v_purchaser_stock AS
SELECT mat_id, mat_name, mat_type, unit_price, stock, warn_line, remark,
       CASE WHEN stock <= warn_line THEN N'库存预警' ELSE N'库存正常' END AS stock_alert
FROM Consumable;

GO
CREATE VIEW v_purchaser_apply AS
SELECT ad.apply_id, ad.mat_id, cm.mat_name, cm.mat_type, ad.e_id AS worker_id,
       ad.out_num, ad.out_time, ad.purpose,
       me.equip_id, me.equip_name, me.equip_status, me.maintain_rec, me.next_maintain
FROM ApplyDoctor ad
JOIN Consumable cm ON ad.mat_id = cm.mat_id
LEFT JOIN MedicalEquip me ON ad.e_id = me.worker_id;

-- 2.5 客户（老人）及家属：本人预约状态、派单医生、诊疗记录、回访康复情况、本人收费账单
--     敏感字段处理：联系电话、居住地址部分掩码；不可见其他客户、员工档案、库存、收支、系统数据
GO
CREATE VIEW v_customer_self AS
SELECT c.e_id, c.e_name,
       CONCAT(LEFT(c.e_tel, 3), '****', RIGHT(c.e_tel, 4)) AS e_tel_mask,
       CONCAT(LEFT(c.address, 6), '***') AS address_mask,
       c.medical_history,
       c.contact_name,
       CONCAT(LEFT(c.contact_tel, 3), '****', RIGHT(c.contact_tel, 4)) AS contact_tel_mask,
       a.res_id, a.res_time, a.res_status,
       d.assign_id, d.assign_time,
       s.worker_name AS doctor_name,
       t.treat_id, t.vital_sign, t.doctor_advice, t.record_time,
       f.visit_id, f.recovery, f.evaluate, f.visit_time,
       fo.fee_id, fo.pkg_fee, fo.mat_fee, fo.total_fee, fo.pay_status
FROM Customer c
LEFT JOIN Appointment a  ON c.e_id = a.e_id
LEFT JOIN Distribute d   ON a.res_id = d.res_id
LEFT JOIN Staff s        ON d.worker_id = s.worker_id
LEFT JOIN Treatment t    ON d.assign_id = t.assign_id
LEFT JOIN FollowVisit f  ON t.treat_id = f.treat_id
LEFT JOIN FeeOrder fo    ON a.res_id = fo.order_id;

-- 2.6 供货商：与其相关的物料供货（出库）信息
--     报告数据模型中未设供货商信息表与付款表，本视图仅基于现有申领与耗材表反映物料出库流水
GO
CREATE VIEW v_supplier_material AS
SELECT ad.apply_id, ad.mat_id, cm.mat_name, cm.mat_type, cm.unit_price,
       ad.out_num, ad.out_time, ad.purpose
FROM ApplyDoctor ad
JOIN Consumable cm ON ad.mat_id = cm.mat_id;


-- ============================================================
GO
