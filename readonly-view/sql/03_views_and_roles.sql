-- 외부 공개용 뷰와 읽기 전용 계정. MES 업체가 "읽기 전용 뷰로 열어 준다"고 할 때 하는 작업이다.

-- 1) 외부에 보여 줄 것만 모아 두는 스키마
CREATE SCHEMA ext;

-- 작업지시 + 품목. 단가(unit_price)는 뺐다.
CREATE VIEW ext.v_work_order AS
SELECT w.wo_no, w.item_code, i.item_name, i.spec, w.plan_qty, w.prod_date, w.status
FROM mes.work_order AS w
JOIN mes.item AS i USING (item_code);

CREATE VIEW ext.v_lot AS
SELECT l.lot_no, l.wo_no, w.item_code, l.qty, l.created_at
FROM mes.lot AS l
JOIN mes.work_order AS w USING (wo_no);

-- 외관검사 행만 보여 준다. 작업자는 ID만 주고 이름·연락처는 주지 않는다.
CREATE VIEW ext.v_inspection_result AS
SELECT id, lot_no, inspect_seq, judge, defect_code, worker_id, inspected_at
FROM mes.quality_history
WHERE process = '외관검사';

-- 집계 뷰. GROUP BY가 들어가서 권한과 상관없이 원래 수정할 수 없다.
CREATE VIEW ext.v_lot_defect_summary AS
SELECT lot_no,
       count(*)                                  AS inspected_cnt,
       count(*) FILTER (WHERE judge = 'NG')      AS ng_cnt,
       round(100.0 * count(*) FILTER (WHERE judge = 'NG') / count(*), 2) AS ng_rate_pct
FROM mes.quality_history
WHERE process = '외관검사'
GROUP BY lot_no;

-- 2) 메가존용 읽기 전용 계정
CREATE ROLE mz_reader LOGIN PASSWORD 'reader_pw';

-- 3) 권한: ext 스키마의 뷰를 SELECT만 할 수 있다.
--    mes 스키마에는 아무 권한도 주지 않으므로 운영 테이블은 보이지 않는다.
--    뷰는 뷰 주인(mes_admin)의 권한으로 원본을 읽기 때문에 mz_reader에게 원본 권한이 없어도 조회된다.
GRANT CONNECT ON DATABASE tqmes TO mz_reader;
GRANT USAGE ON SCHEMA ext TO mz_reader;
GRANT SELECT ON ALL TABLES IN SCHEMA ext TO mz_reader;
