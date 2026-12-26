{# スナップショットのファイルの一覧（pipelines/openalex.py が manifest.json から書く）。取得したままの形 #}

select * from read_json('data/openalex/current/files.json')
