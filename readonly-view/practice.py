# /// script
# requires-python = ">=3.11"
# dependencies = ["psycopg[binary]>=3.2"]
# ///
"""읽기 전용 뷰 실습. 두 계정으로 번갈아 접속해서 되는 것과 안 되는 것을 확인한다.

실행: uv run practice.py
"""
import psycopg

DSN = "host=localhost port=55432 dbname=tqmes user={user} password={password}"
ACCOUNTS = {
    "mz_reader": "reader_pw",  # 메가존: 읽기 전용 계정
    "mes_admin": "admin_pw",   # MES 업체: 운영 DB 주인
}


def connect(user):
    return psycopg.connect(DSN.format(user=user, password=ACCOUNTS[user]), autocommit=True)


def run(conn, sql):
    """쿼리를 실행하고 결과 또는 오류를 출력한다."""
    user = conn.info.user
    print(f"\n[{user}] {' '.join(sql.split())}")
    try:
        cur = conn.execute(sql)
    except psycopg.Error as e:
        print(f"  ✗ 거부됨: {e.diag.message_primary}")
        return
    if cur.description is None:
        print(f"  ✓ 성공 ({cur.statusmessage})")
        return
    print("  ✓ " + " | ".join(c.name for c in cur.description))
    for row in cur.fetchall():
        print("    " + " | ".join(str(v) for v in row))


def title(text):
    print(f"\n{'─' * 70}\n{text}\n{'─' * 70}")


def main():
    reader = connect("mz_reader")
    admin = connect("mes_admin")

    title("1. 뷰 조회: 열어 준 뷰는 일반 테이블처럼 SELECT 할 수 있다")
    run(reader, "SELECT * FROM ext.v_work_order ORDER BY wo_no LIMIT 3")
    run(reader, "SELECT * FROM ext.v_inspection_result WHERE judge = 'NG' ORDER BY id LIMIT 3")

    title("2. 뷰끼리 JOIN: 필요한 모양으로 가공해서 가져올 수 있다")
    run(reader, """
        SELECT w.prod_date, w.spec, s.lot_no, s.inspected_cnt, s.ng_cnt, s.ng_rate_pct
        FROM ext.v_lot_defect_summary AS s
        JOIN ext.v_lot AS l USING (lot_no)
        JOIN ext.v_work_order AS w USING (wo_no)
        ORDER BY s.ng_rate_pct DESC LIMIT 5
    """)

    title("3. 운영 테이블 직접 조회: 뷰 뒤의 원본은 보이지 않는다")
    run(reader, "SELECT * FROM mes.quality_history LIMIT 1")
    run(reader, "SELECT worker_name, phone FROM mes.worker")

    title("4. 뷰에 없는 컬럼: 빼 둔 컬럼(단가)은 가져올 방법이 없다")
    run(reader, "SELECT wo_no, unit_price FROM ext.v_work_order")

    title("5. 쓰기 시도: INSERT / UPDATE / DELETE 모두 거부된다")
    run(reader, """
        INSERT INTO ext.v_inspection_result (lot_no, inspect_seq, judge, worker_id, inspected_at)
        VALUES ('L261201-1-1', 999, 'OK', 'W001', now())
    """)
    run(reader, "UPDATE ext.v_inspection_result SET judge = 'OK' WHERE judge = 'NG'")
    run(reader, "DELETE FROM ext.v_inspection_result")
    run(reader, "CREATE TABLE ext.my_table (x int)")

    title("6. 실시간 반영: 뷰는 복사본이 아니라서 원본이 바뀌면 바로 보인다")
    count_sql = "SELECT count(*) AS cnt FROM ext.v_inspection_result WHERE lot_no = 'L261201-1-1'"
    run(reader, count_sql)
    run(admin, """
        INSERT INTO mes.quality_history (lot_no, process, inspect_seq, judge, worker_id, inspected_at)
        VALUES ('L261201-1-1', '외관검사', 999, 'OK', 'W001', now())
    """)
    run(reader, count_sql)

    title("7. 원본 구조 변경: 원본 컬럼 이름이 바뀌어도 뷰의 컬럼 이름은 그대로다")
    run(admin, "ALTER TABLE mes.lot RENAME COLUMN qty TO lot_qty")
    run(reader, "SELECT lot_no, qty FROM ext.v_lot ORDER BY lot_no LIMIT 2")

    # 다시 실행해도 같은 결과가 나오도록 6, 7에서 바꾼 것을 되돌린다
    title("정리: 실습 중 바꾼 것을 되돌린다")
    run(admin, "ALTER TABLE mes.lot RENAME COLUMN lot_qty TO qty")
    run(admin, "DELETE FROM mes.quality_history WHERE inspect_seq = 999")


if __name__ == "__main__":
    main()
