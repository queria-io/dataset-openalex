"""OpenAlex のデータパイプライン。

1. openalex: スナップショットから使う行と列を取り出す
2. dbt: dbt ビルド
"""

import logging

from dbt.cli.main import dbtRunner

from pipelines.openalex import download_openalex

logging.basicConfig(level=logging.INFO, format="%(message)s")
logger = logging.getLogger("pipelines")


def dbt_build():
    dbt = dbtRunner()
    for command in (["deps"], ["build"], ["docs", "generate"]):
        result = dbt.invoke(command)
        if not result.success:
            raise SystemExit(f"dbt {' '.join(command)} failed")


def main():
    logger.info("1/2: openalex (研究分野・研究機関・研究費・論文)")
    logger.info("  snapshot %s", download_openalex())

    logger.info("2/2: dbt build")
    dbt_build()


if __name__ == "__main__":
    main()
