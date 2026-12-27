# 研究分野・研究機関・論文（OpenAlex）

世界の研究分野と研究機関、日本の研究費の助成、日本の研究機関の論文を、ID でつないだデータセットです。論文の公開データベース [OpenAlex](https://openalex.org/) が四半期ごとに公開するスナップショットから作ります。

## テーブル

| テーブル | 内容 |
| --- | --- |
| `fields.topics` | 研究分野のトピック。領域・分野・小分野を同じ行に持ちます。世界共通 |
| `organizations.institutions` | 大学・企業・病院・官公庁などの研究機関。ROR と Wikidata の ID、国、位置。世界 |
| `organizations.institution_topics` | 研究機関が多く論文を出しているトピックと論文の数。世界 |
| `organizations.institution_years` | 研究機関ごと・年ごとの論文の数と引用された数。世界 |
| `funding.awards` | 研究費の助成。科研費など日本の助成機関が出したものと、日本の研究機関が受けたもの |
| `funding.award_institutions` | 助成と、それを受けた研究機関の組 |
| `funding.award_works` | 助成と、その成果の論文の組 |
| `publications.works` | 日本の研究機関に所属する著者がいる論文・本など。題名・DOI・掲載誌・引用された数 |
| `publications.work_institutions` | 論文と、著者が所属する研究機関の組。共著の相手の海外の機関も含みます |
| `snapshot.files` | 読んだスナップショットのファイルの一覧 |

研究者の氏名、論文の要旨、研究課題の概要は収録していません。各行の URL や DOI の先で読めます。

## 使い方

研究分野ごとに、論文の多い日本の企業を並べる:

```sql
SELECT t.name AS topic, i.name AS company, it.works_count
FROM openalex.organizations.institution_topics AS it
JOIN openalex.organizations.institutions AS i USING (institution_id)
JOIN openalex.fields.topics AS t USING (topic_id)
WHERE i.country_code = 'JP' AND i.institution_type = 'company' AND t.subfield = 'Artificial Intelligence'
ORDER BY it.works_count DESC
LIMIT 20;
```

研究機関を法人番号で結合する:

```sql
SELECT c.company_id AS legal_entity_number, i.name, i.works_count
FROM openalex.organizations.institutions AS i
JOIN company_profile.profile.company_identifiers AS c
    ON c.id_type = 'ror' AND c.id_value = i.ror_id
WHERE c.country = 'JP'
ORDER BY i.works_count DESC
LIMIT 20;
```

科研費の課題と、その成果の論文を並べる:

```sql
SELECT a.award_number, a.name, a.amount, w.title, w.doi
FROM openalex.funding.awards AS a
JOIN openalex.funding.award_works AS aw USING (award_id)
JOIN openalex.publications.works AS w USING (work_id)
WHERE a.provenance = 'kaken' AND a.start_year = 2020
ORDER BY w.cited_by_count DESC
LIMIT 20;
```

## 注意

- 分野・所属・助成とのつながりは、OpenAlex が論文の記載から機械で判定したものです。誤りや抜けがあります
- 実験データなどの登録（OpenAlex の種類が `dataset`）と、OpenAlex が 2025 年に追加した拡張分（`is_xpac`）は `publications.works` に入れていません。研究機関ごとの論文の数は OpenAlex の値のままなので、`publications.works` を数えた値とは一致しません

## 出典と利用条件

[OpenAlex](https://openalex.org/) のスナップショットを加工しています。OpenAlex のデータは [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) で提供されています。

## ライセンス

このリポジトリのコードのライセンスは [MIT](LICENSE.md) です。データには適用されません。データの利用条件は、出典の説明を確認してください。
