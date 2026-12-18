-- ============================================================
-- 社区康养服务系统 —— 数据库 SQL 语句
-- 严格依据《社区康养系统实验报告.docx》数据模型设计编写
-- 表名、字段名、数据类型、长度、非空约束、主键、外键均与文档一致
-- Microsoft SQL Server 2016+ / SSMS 18（中文统一用 NVARCHAR 存储）
-- ============================================================

USE master;
GO
IF DB_ID('CommunityCare') IS NOT NULL DROP DATABASE CommunityCare;
GO
CREATE DATABASE CommunityCare;
GO
USE CommunityCare;
GO

-- ============================================================
-- 一、数据模型设计 —— 建表语句（共 13 张表）
-- ============================================================

-- 1. 客户信息表 Customer
CREATE TABLE Customer (
    e_id            NVARCHAR(8)   NOT NULL, -- 客户编号
    e_name          NVARCHAR(10)  NOT NULL, -- 客户姓名
    e_tel           NVARCHAR(12)  NOT NULL, -- 联系电话
    address         NVARCHAR(50)  NOT NULL, -- 居住地址
    medical_history NVARCHAR(100), -- 基础病史
    contact_name    NVARCHAR(10), -- 紧急联系人
    contact_tel     NVARCHAR(12), -- 紧急联系人电话
    input_date      DATETIME, -- 信息录入时间
    PRIMARY KEY (e_id)
);
GO

-- 2. 员工信息表 Staff
CREATE TABLE Staff (
    worker_id     NVARCHAR(6)  NOT NULL, -- 员工编号
    worker_name   NVARCHAR(10) NOT NULL, -- 员工姓名
    worker_tel    NVARCHAR(12), -- 联系方式
    qualification NVARCHAR(40), -- 医生资质
    specialty     NVARCHAR(40), -- 擅长方向
    available_time NVARCHAR(30), -- 可上门时段
    accept_status NVARCHAR(4), -- 接单状态
    PRIMARY KEY (worker_id)
);
GO

-- 3. 康养套餐表 HealthPackage（无外键，先建供后续引用）
CREATE TABLE HealthPackage (
    pkg_id      NVARCHAR(6)    NOT NULL, -- 套餐编号
    pkg_name    NVARCHAR(20)   NOT NULL, -- 套餐项目名称
    price       DECIMAL(8,2)  NOT NULL, -- 套餐价格
    duration    INT, -- 服务时长
    suitable_ill NVARCHAR(50), -- 适用病症
    pkg_explain NVARCHAR(100), -- 套餐说明
    PRIMARY KEY (pkg_id)
);
GO

-- 4. 药材耗材领用表 Consumable（无外键，先建供后续引用）
CREATE TABLE Consumable (
    mat_id     NVARCHAR(8)    NOT NULL, -- 物料编号
    mat_name   NVARCHAR(20)   NOT NULL, -- 物料名称
    mat_type   NVARCHAR(10), -- 物料类型
    unit_price DECIMAL(7,2)  NOT NULL, -- 单价
    stock      INT           NOT NULL, -- 当前库存
    warn_line  INT, -- 库存预警阈值
    remark     NVARCHAR(100), -- 备注
    PRIMARY KEY (mat_id)
);
GO

-- 5. 日常收支表 CashFlow
CREATE TABLE CashFlow (
    cash_id     NVARCHAR(10)   NOT NULL, -- 收支流水编号
    cash_type   NVARCHAR(6)    NOT NULL, -- 收支类型
    item        NVARCHAR(40)   NOT NULL, -- 收支项目
    amount      DECIMAL(9,2)  NOT NULL, -- 金额
    happen_time DATETIME      NOT NULL, -- 发生时间
    note        NVARCHAR(100), -- 备注说明
    PRIMARY KEY (cash_id)
);
GO

-- 6. 上门预约表 Appointment
CREATE TABLE Appointment (
    res_id       NVARCHAR(10)  NOT NULL, -- 预约单号
    e_id         NVARCHAR(8)   NOT NULL, -- 客户编号
    res_time     DATETIME     NOT NULL, -- 预约上门时间
    service_addr NVARCHAR(50), -- 上门地址
    demand       NVARCHAR(100), -- 服务需求描述
    res_status   NVARCHAR(4), -- 预约状态
    submit_time  DATETIME, -- 提交预约时间
    PRIMARY KEY (res_id),
    FOREIGN KEY (e_id) REFERENCES Customer(e_id)
);
GO

-- 7. 派单记录表 Distribute
CREATE TABLE Distribute (
    assign_id     NVARCHAR(10) NOT NULL, -- 派单编号
    res_id        NVARCHAR(10) NOT NULL, -- 预约单号
    worker_id     NVARCHAR(6)  NOT NULL, -- 分配医生编号
    assign_time   DATETIME    NOT NULL, -- 派单时间
    receive_status NVARCHAR(4), -- 接单状态
    remark        NVARCHAR(80), -- 改派备注
    PRIMARY KEY (assign_id),
    FOREIGN KEY (res_id) REFERENCES Appointment(res_id),
    FOREIGN KEY (worker_id) REFERENCES Staff(worker_id)
);
GO

-- 8. 打卡签到表 CheckIn
CREATE TABLE CheckIn (
    check_id   NVARCHAR(10) NOT NULL, -- 打卡编号
    assign_id  NVARCHAR(10) NOT NULL, -- 派单编号
    worker_id  NVARCHAR(6)  NOT NULL, -- 上门医生编号
    start_time DATETIME, -- 出发时间
    arrive_time DATETIME, -- 到达时间
    leave_time DATETIME, -- 离开时间
    location   NVARCHAR(60), -- 定位信息
    PRIMARY KEY (check_id),
    FOREIGN KEY (assign_id) REFERENCES Distribute(assign_id),
    FOREIGN KEY (worker_id) REFERENCES Staff(worker_id)
);
GO

-- 9. 上门诊疗记录表 Treatment
CREATE TABLE Treatment (
    treat_id     NVARCHAR(12) NOT NULL, -- 诊疗记录编号
    assign_id    NVARCHAR(10) NOT NULL, -- 派单编号
    e_id         NVARCHAR(8)  NOT NULL, -- 客户编号
    worker_id    NVARCHAR(6)  NOT NULL, -- 接诊医生编号
    vital_sign   NVARCHAR(100), -- 体征数据
    doctor_advice NVARCHAR(100), -- 医嘱
    dispose_rec  NVARCHAR(120), -- 现场处置记录
    record_time  DATETIME, -- 记录时间
    PRIMARY KEY (treat_id),
    FOREIGN KEY (assign_id) REFERENCES Distribute(assign_id),
    FOREIGN KEY (e_id) REFERENCES Customer(e_id),
    FOREIGN KEY (worker_id) REFERENCES Staff(worker_id)
);
GO

-- 10. 回访记录表 FollowVisit
CREATE TABLE FollowVisit (
    visit_id   NVARCHAR(12) NOT NULL, -- 回访编号
    treat_id   NVARCHAR(12) NOT NULL, -- 诊疗记录编号
    e_id       NVARCHAR(8)  NOT NULL, -- 客户编号
    recovery   NVARCHAR(100), -- 随访康复情况
    evaluate   NVARCHAR(50), -- 客户评价
    visit_time DATETIME, -- 回访时间
    PRIMARY KEY (visit_id),
    FOREIGN KEY (treat_id) REFERENCES Treatment(treat_id),
    FOREIGN KEY (e_id) REFERENCES Customer(e_id)
);
GO

-- 11. 医疗设备表 MedicalEquip
CREATE TABLE MedicalEquip (
    equip_id      NVARCHAR(8)  NOT NULL, -- 设备编号
    equip_name    NVARCHAR(20) NOT NULL, -- 设备名称
    place         NVARCHAR(40), -- 存放位置
    equip_status  NVARCHAR(4), -- 设备状态
    worker_id     NVARCHAR(6), -- 领用人员编号
    borrow_time   DATETIME, -- 领用时间
    return_time   DATETIME, -- 归还时间
    maintain_rec  NVARCHAR(100), -- 检修记录
    next_maintain DATETIME, -- 计划下次检修时间
    PRIMARY KEY (equip_id),
    FOREIGN KEY (worker_id) REFERENCES Staff(worker_id)
);
GO

-- 12. 申领医生编号 ApplyDoctor
--     说明：文档字段名为 e_id、注释为"申领医生编号"、长度 varchar(6)，
--           与员工编号 Staff.worker_id 对应，故外键指向 Staff(worker_id)。
CREATE TABLE ApplyDoctor (
    apply_id NVARCHAR(10) NOT NULL, -- 申领编号
    mat_id   NVARCHAR(8)  NOT NULL, -- 物料编号
    e_id     NVARCHAR(6)  NOT NULL, -- 申领医生编号
    out_num  INT         NOT NULL, -- 本次出库数量
    out_time DATETIME    NOT NULL, -- 出库时间
    purpose  NVARCHAR(100), -- 使用用途
    PRIMARY KEY (apply_id),
    FOREIGN KEY (mat_id) REFERENCES Consumable(mat_id),
    FOREIGN KEY (e_id) REFERENCES Staff(worker_id)
);
GO

-- 13. 上门订单收费表 FeeOrder
CREATE TABLE FeeOrder (
    fee_id     NVARCHAR(10)   NOT NULL, -- 收费单号
    order_id   NVARCHAR(10)   NOT NULL, -- 预约单号
    pkg_fee    DECIMAL(8,2)  NOT NULL, -- 套餐费用
    mat_fee    DECIMAL(8,2), -- 耗材药材费用
    total_fee  DECIMAL(9,2)  NOT NULL, -- 订单总金额
    pay_time   DATETIME, -- 支付时间
    pay_status NVARCHAR(10), -- 支付状态
    PRIMARY KEY (fee_id),
    FOREIGN KEY (order_id) REFERENCES Appointment(res_id)
);
GO


-- ============================================================
