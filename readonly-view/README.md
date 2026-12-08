# 읽기 전용 뷰 실습

MES 업체가 "읽기 전용 뷰로 열어 준다"는 것이 실제로 어떤 모습인지 PostgreSQL로 직접 확인하는 실습입니다.
테이블과 데이터는 모두 지어낸 것이고, 실제 TQ-MES 구조와는 관계가 없습니다.

## 구성

DB 하나(`tqmes`) 안에 스키마 두 개와 계정 두 개가 있습니다.

| 계정 | 역할 | `mes` 스키마 (운영 테이블) | `ext` 스키마 (공개용 뷰) |
|---|---|---|---|
| `mes_admin` / `admin_pw` | MES 업체 | 읽기·쓰기 | 주인 |
| `mz_reader` / `reader_pw` | 메가존 | 권한 없음 | SELECT만 |

| 뷰 | 원본 | 가린 것 |
|---|---|---|
| `ext.v_work_order` | `mes.work_order` + `mes.item` | 단가 |
| `ext.v_lot` | `mes.lot` + `mes.work_order` | - |
| `ext.v_inspection_result` | `mes.quality_history` | 치수검사 행, 작업자 이름·연락처 |
| `ext.v_lot_defect_summary` | `mes.quality_history` 집계 | 개별 검사 행 |

| 파일 | 내용 |
|---|---|
| `sql/01_schema.sql` | 운영 테이블 생성 |
| `sql/02_seed.sql` | 가짜 데이터 (작업지시 6, LOT 12, 검사 840건) |
| `sql/03_views_and_roles.sql` | **뷰, 읽기 전용 계정, 권한 부여. 이 실습의 핵심** |
| `practice.py` | 두 계정으로 번갈아 쿼리하며 되는 것과 안 되는 것을 출력 |

## 실행

Rancher Desktop(도커)이 켜져 있어야 합니다.

```bash
docker compose up -d --wait     # DB 생성 (sql/ 폴더가 순서대로 실행됨)
uv run practice.py              # 실습 7단계 실행
```

`practice.py`가 확인하는 것:

1. 열어 준 뷰는 일반 테이블처럼 조회된다
2. 뷰끼리 JOIN해서 원하는 모양으로 가져올 수 있다
3. 운영 테이블은 직접 조회할 수 없다 (`permission denied for schema mes`)
4. 뷰에서 빼 둔 컬럼은 가져올 수 없다
5. INSERT / UPDATE / DELETE / CREATE는 모두 거부된다
6. 원본에 행이 추가되면 뷰에 바로 보인다 (뷰는 복사본이 아님)
7. 원본 컬럼 이름이 바뀌어도 뷰의 컬럼 이름은 그대로다

## 직접 쿼리해 보기

```bash
# 메가존 계정으로 접속
docker compose exec db psql -U mz_reader -d tqmes

# MES 업체 계정으로 접속
docker compose exec db psql -U mes_admin -d tqmes
```

psql 안에서 써 볼 만한 것:

```sql
\dv ext.*                              -- 뷰 목록
\d+ ext.v_inspection_result            -- 뷰 정의(저장된 SELECT) 보기
\dp ext.*                              -- 누가 어떤 권한을 가졌는지
SELECT * FROM ext.v_lot_defect_summary ORDER BY ng_rate_pct DESC;
```

DBeaver 등으로 붙을 때는 `localhost:55432`, DB `tqmes`를 씁니다.

## 해 볼 만한 것

- `mes_admin`으로 `GRANT SELECT ON mes.worker TO mz_reader;`를 실행하면 여전히 조회가 안 됩니다. 스키마 사용 권한(`GRANT USAGE ON SCHEMA mes`)이 따로 필요하기 때문입니다.
- `mes_admin`으로 `GRANT INSERT ON ext.v_inspection_result TO mz_reader;`를 주면 뷰를 통해 원본에 행이 들어갑니다. PostgreSQL에서 단순한 뷰는 수정이 가능하고, "읽기 전용"은 권한으로 만든다는 것을 확인할 수 있습니다. 반면 `v_lot_defect_summary`는 GROUP BY 때문에 권한을 줘도 수정할 수 없습니다.
- `EXPLAIN SELECT * FROM ext.v_lot_defect_summary;`를 보면 뷰를 조회할 때마다 원본 테이블을 읽는 것이 보입니다. 뷰가 무거우면 운영 DB에 부하가 가는 이유입니다.

## 정리

```bash
docker compose down        # 컨테이너만 내림 (데이터 유지)
docker compose down -v     # 데이터까지 삭제. sql/을 고친 뒤에는 이걸로 지우고 다시 up
```
