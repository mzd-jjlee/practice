-- 가짜 데이터. setseed로 매번 같은 값이 만들어진다.
SELECT setseed(0.42);

INSERT INTO mes.item VALUES
    ('FX-4010', 'Fixture', 'Ø4.0 x 10mm', 21000),
    ('FX-4511', 'Fixture', 'Ø4.5 x 11.5mm', 23000),
    ('FX-5008', 'Fixture', 'Ø5.0 x 8.5mm', 25000);

INSERT INTO mes.worker VALUES
    ('W001', '김검사', '010-1111-0001'),
    ('W002', '이검사', '010-1111-0002'),
    ('W003', '박검사', '010-1111-0003');

-- 작업지시 6건 (품목 3종 x 2일)
INSERT INTO mes.work_order
SELECT 'WO-2612' || lpad(d::text, 2, '0') || '-' || i,
       (ARRAY['FX-4010', 'FX-4511', 'FX-5008'])[i],
       200,
       DATE '2026-12-01' + (d - 1),
       CASE WHEN d = 1 THEN '완료' ELSE '진행' END
FROM generate_series(1, 2) AS d, generate_series(1, 3) AS i;

-- 작업지시마다 LOT 2개
INSERT INTO mes.lot
SELECT replace(wo_no, 'WO-', 'L') || '-' || n,
       wo_no,
       100,
       prod_date + TIME '08:00' + (n - 1) * INTERVAL '4 hours'
FROM mes.work_order, generate_series(1, 2) AS n;

-- LOT마다 치수검사 20건, 외관검사 50건
INSERT INTO mes.quality_history (lot_no, process, inspect_seq, judge, defect_code, worker_id, inspected_at)
SELECT l.lot_no,
       p.process,
       s,
       CASE WHEN r.v < p.ng_rate THEN 'NG' ELSE 'OK' END,
       CASE WHEN r.v < p.ng_rate
            THEN (ARRAY['D01', 'D02', 'D03', 'D04', 'D05', 'D06', 'D07', 'D08'])[1 + floor(r.v / p.ng_rate * 8)::int]
       END,
       (ARRAY['W001', 'W002', 'W003'])[1 + (s % 3)],
       l.created_at + p.start_after + s * INTERVAL '12 seconds'
FROM mes.lot AS l
CROSS JOIN (VALUES ('치수검사', 20, 0.02, INTERVAL '1 hour'),
                   ('외관검사', 50, 0.06, INTERVAL '2 hours')) AS p(process, cnt, ng_rate, start_after)
CROSS JOIN LATERAL generate_series(1, p.cnt) AS s
-- 행마다 난수를 새로 뽑도록 바깥 컬럼을 참조한다
CROSS JOIN LATERAL (SELECT random() AS v WHERE s > 0 AND l.lot_no <> p.process) AS r;
