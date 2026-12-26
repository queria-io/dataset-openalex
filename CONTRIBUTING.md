# ビルドと更新

データセットの概要は [README.md](README.md) にあります。ここにはこのリポジトリでデータセットをビルド・更新する手順を書きます。

## ビルド

```bash
git clone https://github.com/queria-io/dataset-shared.git shared  # 更新は git -C shared pull
uv sync
scripts/build.sh   # fdl clone → python main.py → fdl commit
```

公開せずに手元で確かめるときは、取り出しのあとに `uv run dbt build --profiles-dir ci` を実行します。`target/openalex.duckdb` にできます。

## 取り出し

`pipelines/openalex.py` が、スナップショットの Parquet を S3 から直接読み、使う列と行だけを `data/openalex/<日付>/` に書きます。論文のファイルは全部で 700 GB を超えますが、読むのは使う列だけです。1 ファイルごとに保存するので、止まっても実行し直せば続きから始まります。

スナップショットの公開は 1 月・4 月・7 月・10 月の第 2 水曜日です。Apply はその翌週に実行します。
