"""OpenAlex のスナップショット（四半期ごと）から、使う列と行だけを Parquet に取り出す。

配布元は S3 に、実体（works・institutions など）ごとの Parquet と、その一覧（manifest.json）を置いている。
works は全部で 700 GB を超えるので、ダウンロードせずに必要な列だけを読み、日本の機関の著者がいる論文などだけを残す。
1 ファイルずつ data/openalex/<スナップショットの日付>/<実体>/ に書くので、途中で止まっても続きから始められる。

出力（data/openalex/current/ はスナップショットの日付のフォルダを指す）:
- topics/ institutions/ awards/ works/: 取り出した行
- files.json: スナップショットのファイルの一覧

出典: OpenAlex snapshot https://openalex.s3.amazonaws.com/browse.html （CC0 1.0）
"""

import json
import logging
import os
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import duckdb

from shared.fetch import fetch

logger = logging.getLogger("pipelines")

BASE = "https://openalex.s3.amazonaws.com"
USER_AGENT = "dataset-openalex (+https://github.com/queria-io/dataset-openalex)"
OUTPUT_DIR = Path("data/openalex")
# 待ち時間のほとんどは通信なので、CPU の数より多く同時に読む
WORKERS = 16
THREADS = 32
ATTEMPTS = 5

# 実体 → 1 つのファイルを読む SQL。人の名前と要旨は取り出さない。
# データの登録（type が dataset）は論文でなく、1 つの研究所の実験の記録だけで 1,400 万件を超えるので除く
QUERIES = {
    "topics": "select * exclude (siblings) from read_parquet('{url}')",
    "institutions": """
        select id, ror, display_name, display_name_alternatives, display_name_acronyms, type, country_code, geo, ids,
            homepage_url, lineage, status, works_count, cited_by_count, summary_stats, topics, counts_by_year
        from read_parquet('{url}')
    """,
    "awards": """
        select id, display_name, funder, funder_award_id, funder_scheme, funding_type, amount, currency,
            start_date, end_date, start_year, end_year, institution_awarded, primary_topic.id as topic_id,
            landing_page_url, provenance, funded_outputs, funded_outputs_count
        from read_parquet('{url}')
        where list_contains(list_transform(institution_awarded, lambda i: i.country_code), 'JP')
            or funder.id in (select id from funders where country_code = 'JP')
    """,
    "works": """
        select id, doi, display_name, type, language, publication_date, publication_year, primary_topic.id as topic_id,
            primary_location.source.display_name as source_name, primary_location.source.issn_l as issn_l,
            primary_location.source.type as source_type, open_access.oa_status as oa_status, cited_by_count, is_retracted,
            list_transform(authorships, lambda a: list_transform(a.institutions, lambda i: i.id)) as author_institution_ids
        from read_parquet('{url}')
        where not is_xpac and type <> 'dataset' and list_contains(flatten(list_transform(authorships, lambda a: a.countries)), 'JP')
    """,
}


def manifest(entity: str) -> dict:
    return json.loads(fetch(f"{BASE}/data/parquet/{entity}/manifest.json", user_agent=USER_AGENT))


def https_url(url: str) -> str:
    return url.replace("s3://openalex", BASE)


def connect() -> duckdb.DuckDBPyConnection:
    con = duckdb.connect(config={"custom_user_agent": USER_AGENT})
    con.execute("install httpfs; load httpfs")
    con.execute("set enable_progress_bar = false; set http_timeout = 120; set preserve_insertion_order = false")
    con.execute(f"set threads = {THREADS}")
    if proxy := os.environ.get("HTTPS_PROXY"):
        con.execute(f"set http_proxy = '{proxy.removeprefix('http://')}'")
    return con


def extract(con: duckdb.DuckDBPyConnection, query: str, path: Path) -> None:
    partial = path.with_suffix(".partial")
    for attempt in range(1, ATTEMPTS + 1):
        try:
            con.cursor().execute(f"copy ({query}) to '{partial}' (format parquet, compression zstd)")
            break
        except duckdb.Error as error:
            if attempt == ATTEMPTS:
                raise
            logger.warning("  %s: retry %d: %s", path.name, attempt, str(error).splitlines()[0])
            time.sleep(5 * attempt)
    partial.rename(path)


def download_openalex(output_dir: Path = OUTPUT_DIR) -> str:
    manifests = {entity: manifest(entity) for entity in (*QUERIES, "funders")}
    dates = {m["date"] for m in manifests.values()}
    if len(dates) != 1:
        raise RuntimeError(f"snapshot is being replaced: {sorted(dates)}")
    date = dates.pop()
    snapshot = output_dir / date
    con = connect()
    funders = [https_url(f["url"]) for f in manifests["funders"]["files"]]
    con.execute(f"create table funders as select id, country_code from read_parquet({funders})")
    for entity, query in QUERIES.items():
        folder = snapshot / entity
        folder.mkdir(parents=True, exist_ok=True)
        jobs = {
            folder / f"{i:05d}.parquet": query.format(url=https_url(f["url"]))
            for i, f in enumerate(manifests[entity]["files"])
        }
        todo = {path: sql for path, sql in jobs.items() if not path.exists()}
        logger.info("  %s: %d files (%d to read)", entity, len(jobs), len(todo))
        with ThreadPoolExecutor(WORKERS) as pool:
            list(pool.map(lambda job: extract(con, job[1], job[0]), todo.items()))
    files = [
        {"entity": e, "url": https_url(f["url"]), "snapshot_date": date, **f["meta"]}
        for e, m in manifests.items()
        for f in m["files"]
    ]
    listing = snapshot / "files.json"
    listing.write_text(json.dumps(files))
    current = output_dir / "current"
    current.unlink(missing_ok=True)
    current.symlink_to(date)
    return date
