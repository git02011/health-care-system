-- ============================================================
-- 社区康养服务系统 —— 数据库 SQL 语句
-- 严格依据《社区康养系统实验报告.docx》数据模型设计编写
-- 表名、字段名、数据类型、长度、非空约束、主键、外键均与文档一致
-- MySQL 8.0 / utf8mb4
-- ============================================================

DROP DATABASE IF EXISTS CommunityCare;
CREATE DATABASE CommunityCare DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE CommunityCare;

-- ============================================================
-- 一、数据模型设计 —— 建表语句（共 13 张表）
-- ============================================================

-- 1. 客户信息表 Customer
CREATE TABLE Customer (
    e_id            VARCHAR(8)   NOT NULL COMMENT '客户编号',
    e_name          VARCHAR(10)  NOT NULL COMMENT '客户姓名',
    e_tel           VARCHAR(12)  NOT NULL COMMENT '联系电话',
    address         VARCHAR(50)  NOT NULL COMMENT '居住地址',
    medical_history VARCHAR(100)          COMMENT '基础病史',
    contact_name    VARCHAR(10)           COMMENT '紧急联系人',
    contact_tel     VARCHAR(12)           COMMENT '紧急联系人电话',
    input_date      DATETIME              COMMENT '信息录入时间',
    PRIMARY KEY (e_id)
) COMMENT='客户信息表';

-- 2. 员工信息表 Staff
CREATE TABLE Staff (
    worker_id     VARCHAR(6)  NOT NULL COMMENT '员工编号',
    worker_name   VARCHAR(10) NOT NULL COMMENT '员工姓名',
    worker_tel    VARCHAR(12)          COMMENT '联系方式',
    qualification VARCHAR(40)          COMMENT '医生资质',
    specialty     VARCHAR(40)          COMMENT '擅长方向',
    available_time VARCHAR(30)         COMMENT '可上门时段',
    accept_status VARCHAR(4)           COMMENT '接单状态',
    PRIMARY KEY (worker_id)
) COMMENT='员工信息表';

-- 3. 康养套餐表 HealthPackage（无外键，先建供后续引用）
CREATE TABLE HealthPackage (
    pkg_id      VARCHAR(6)    NOT NULL COMMENT '套餐编号',
    pkg_name    VARCHAR(20)   NOT NULL COMMENT '套餐项目名称',
    price       DECIMAL(8,2)  NOT NULL COMMENT '套餐价格',
    duration    INT                    COMMENT '服务时长',
    suitable_ill VARCHAR(50)           COMMENT '适用病症',
    pkg_explain VARCHAR(100)           COMMENT '套餐说明',
    PRIMARY KEY (pkg_id)
) COMMENT='康养套餐表';

-- 4. 药材耗材领用表 Consumable（无外键，先建供后续引用）
CREATE TABLE Consumable (
    mat_id     VARCHAR(8)    NOT NULL COMMENT '物料编号',
    mat_name   VARCHAR(20)   NOT NULL COMMENT '物料名称',
    mat_type   VARCHAR(10)            COMMENT '物料类型',
    unit_price DECIMAL(7,2)  NOT NULL COMMENT '单价',
    stock      INT           NOT NULL COMMENT '当前库存',
    warn_line  INT                    COMMENT '库存预警阈值',
    remark     VARCHAR(100)           COMMENT '备注',
    PRIMARY KEY (mat_id)
) COMMENT='药材耗材领用表';

-- 5. 日常收支表 CashFlow
CREATE TABLE CashFlow (
    cash_id     VARCHAR(10)   NOT NULL COMMENT '收支流水编号',
    cash_type   VARCHAR(6)    NOT NULL COMMENT '收支类型',
    item        VARCHAR(40)   NOT NULL COMMENT '收支项目',
    amount      DECIMAL(9,2)  NOT NULL COMMENT '金额',
    happen_time DATETIME      NOT NULL COMMENT '发生时间',
    note        VARCHAR(100)           COMMENT '备注说明',
    PRIMARY KEY (cash_id)
) COMMENT='日常收支表';

-- 6. 上门预约表 Appointment
CREATE TABLE Appointment (
    res_id       VARCHAR(10)  NOT NULL COMMENT '预约单号',
    e_id         VARCHAR(8)   NOT NULL COMMENT '客户编号',
    res_time     DATETIME     NOT NULL COMMENT '预约上门时间',
    service_addr VARCHAR(50)           COMMENT '上门地址',
    demand       VARCHAR(100)          COMMENT '服务需求描述',
    res_status   VARCHAR(4)            COMMENT '预约状态',
    submit_time  DATETIME              COMMENT '提交预约时间',
    PRIMARY KEY (res_id),
    FOREIGN KEY (e_id) REFERENCES Customer(e_id)
) COMMENT='上门预约表';

-- 7. 派单记录表 Distribute
CREATE TABLE Distribute (
    assign_id     VARCHAR(10) NOT NULL COMMENT '派单编号',
    res_id        VARCHAR(12) NOT NULL COMMENT '预约单号',
    worker_id     VARCHAR(6)  NOT NULL COMMENT '分配医生编号',
    assign_time   DATETIME    NOT NULL COMMENT '派单时间',
    receive_status VARCHAR(4)          COMMENT '接单状态',
    remark        VARCHAR(80)          COMMENT '改派备注',
    PRIMARY KEY (assign_id),
    FOREIGN KEY (res_id) REFERENCES Appointment(res_id),
    FOREIGN KEY (worker_id) REFERENCES Staff(worker_id)
) COMMENT='派单记录表';

-- 8. 打卡签到表 CheckIn
CREATE TABLE CheckIn (
    check_id   VARCHAR(10) NOT NULL COMMENT '打卡编号',
    assign_id  VARCHAR(10) NOT NULL COMMENT '派单编号',
    worker_id  VARCHAR(6)  NOT NULL COMMENT '上门医生编号',
    start_time DATETIME             COMMENT '出发时间',
    arrive_time DATETIME            COMMENT '到达时间',
    leave_time DATETIME             COMMENT '离开时间',
    location   VARCHAR(60)          COMMENT '定位信息',
    PRIMARY KEY (check_id),
    FOREIGN KEY (assign_id) REFERENCES Distribute(assign_id),
    FOREIGN KEY (worker_id) REFERENCES Staff(worker_id)
) COMMENT='打卡签到表';

-- 9. 上门诊疗记录表 Treatment
CREATE TABLE Treatment (
    treat_id     VARCHAR(12) NOT NULL COMMENT '诊疗记录编号',
    assign_id    VARCHAR(10) NOT NULL COMMENT '派单编号',
    e_id         VARCHAR(8)  NOT NULL COMMENT '客户编号',
    worker_id    VARCHAR(6)  NOT NULL COMMENT '接诊医生编号',
    vital_sign   VARCHAR(100)         COMMENT '体征数据',
    doctor_advice VARCHAR(100)        COMMENT '医嘱',
    dispose_rec  VARCHAR(120)         COMMENT '现场处置记录',
    record_time  DATETIME             COMMENT '记录时间',
    PRIMARY KEY (treat_id),
    FOREIGN KEY (assign_id) REFERENCES Distribute(assign_id),
    FOREIGN KEY (e_id) REFERENCES Customer(e_id),
    FOREIGN KEY (worker_id) REFERENCES Staff(worker_id)
) COMMENT='上门诊疗记录表';

-- 10. 回访记录表 FollowVisit
CREATE TABLE FollowVisit (
    visit_id   VARCHAR(12) NOT NULL COMMENT '回访编号',
    treat_id   VARCHAR(12) NOT NULL COMMENT '诊疗记录编号',
    e_id       VARCHAR(8)  NOT NULL COMMENT '客户编号',
    recovery   VARCHAR(100)         COMMENT '随访康复情况',
    evaluate   VARCHAR(50)          COMMENT '客户评价',
    visit_time DATETIME             COMMENT '回访时间',
    PRIMARY KEY (visit_id),
    FOREIGN KEY (treat_id) REFERENCES Treatment(treat_id),
    FOREIGN KEY (e_id) REFERENCES Customer(e_id)
) COMMENT='回访记录表';

-- 11. 医疗设备表 MedicalEquip
CREATE TABLE MedicalEquip (
    equip_id      VARCHAR(8)  NOT NULL COMMENT '设备编号',
    equip_name    VARCHAR(20) NOT NULL COMMENT '设备名称',
    place         VARCHAR(40)          COMMENT '存放位置',
    equip_status  VARCHAR(4)           COMMENT '设备状态',
    worker_id     VARCHAR(6)           COMMENT '领用人员编号',
    borrow_time   DATETIME             COMMENT '领用时间',
    return_time   DATETIME             COMMENT '归还时间',
    maintain_rec  VARCHAR(100)         COMMENT '检修记录',
    next_maintain DATETIME             COMMENT '计划下次检修时间',
    PRIMARY KEY (equip_id),
    FOREIGN KEY (worker_id) REFERENCES Staff(worker_id)
) COMMENT='医疗设备表';

-- 12. 申领医生编号 ApplyDoctor
--     说明：文档字段名为 e_id、注释为"申领医生编号"、长度 varchar(6)，
--           与员工编号 Staff.worker_id 对应，故外键指向 Staff(worker_id)。
CREATE TABLE ApplyDoctor (
    apply_id VARCHAR(10) NOT NULL COMMENT '申领编号',
    mat_id   VARCHAR(8)  NOT NULL COMMENT '物料编号',
    e_id     VARCHAR(6)  NOT NULL COMMENT '申领医生编号',
    out_num  INT         NOT NULL COMMENT '本次出库数量',
    out_time DATETIME    NOT NULL COMMENT '出库时间',
    purpose  VARCHAR(100)         COMMENT '使用用途',
    PRIMARY KEY (apply_id),
    FOREIGN KEY (mat_id) REFERENCES Consumable(mat_id),
    FOREIGN KEY (e_id) REFERENCES Staff(worker_id)
) COMMENT='申领医生编号';

-- 13. 上门订单收费表 FeeOrder
CREATE TABLE FeeOrder (
    fee_id     VARCHAR(10)   NOT NULL COMMENT '收费单号',
    order_id   VARCHAR(10)   NOT NULL COMMENT '预约单号',
    pkg_fee    DECIMAL(8,2)  NOT NULL COMMENT '套餐费用',
    mat_fee    DECIMAL(8,2)           COMMENT '耗材药材费用',
    total_fee  DECIMAL(9,2)  NOT NULL COMMENT '订单总金额',
    pay_time   DATETIME              COMMENT '支付时间',
    pay_status VARCHAR(10)           COMMENT '支付状态',
    PRIMARY KEY (fee_id),
    FOREIGN KEY (order_id) REFERENCES Appointment(res_id)
) COMMENT='上门订单收费表';


-- ============================================================
