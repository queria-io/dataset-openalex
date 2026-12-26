{# このデータセットを作るときに読んだファイルの一覧。1 行が 1 ファイル #}

select * from {{ ref('stg_files') }}
order by source_url
