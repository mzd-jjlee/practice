-- 운영 테이블. MES 업체(mes_admin)만 읽고 쓴다.
-- 실제 TQ-MES 구조가 아니라 실습용으로 지어낸 것이다.
CREATE SCHEMA mes;

CREATE TABLE mes.item (
    item_code   text PRIMARY KEY,
    item_name   text NOT NULL,
    spec        text NOT NULL,
    unit_price  integer NOT NULL          -- 단가: 외부에 보여 주면 안 되는 컬럼
);

CREATE TABLE mes.worker (
    worker_id   text PRIMARY KEY,
    worker_name text NOT NULL,            -- 이름·연락처: 외부에 보여 주면 안 되는 컬럼
    phone       text NOT NULL
);

CREATE TABLE mes.work_order (
    wo_no       text PRIMARY KEY,
    item_code   text NOT NULL REFERENCES mes.item,
    plan_qty    integer NOT NULL,
    prod_date   date NOT NULL,
    status      text NOT NULL             -- 진행 / 완료
);

CREATE TABLE mes.lot (
    lot_no      text PRIMARY KEY,
    wo_no       text NOT NULL REFERENCES mes.work_order,
    qty         integer NOT NULL,
    created_at  timestamp NOT NULL
);

CREATE TABLE mes.quality_history (
    id            bigserial PRIMARY KEY,
    lot_no        text NOT NULL REFERENCES mes.lot,
    process       text NOT NULL,          -- 치수검사 / 외관검사
    inspect_seq   integer NOT NULL,       -- LOT 안에서의 검사 순번
    judge         text NOT NULL,          -- OK / NG
    defect_code   text,                   -- NG일 때만 값이 있음
    worker_id     text NOT NULL REFERENCES mes.worker,
    inspected_at  timestamp NOT NULL
);
