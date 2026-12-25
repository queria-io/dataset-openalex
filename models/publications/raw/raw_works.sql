{# OpenAlex の works（pipelines/openalex.py が取り出した行）。取得したままの形 #}

select * from read_parquet('data/openalex/current/works/*.parquet')
