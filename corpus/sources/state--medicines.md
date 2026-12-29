# Sources: Bosnia and Herzegovina (state): bylaws on medicines

Part of `corpus/sources/state.md`, which names the other parts (medical devices rulebooks and the law 58/08: there, MH-653, MH-664).

## Bylaws on medicines: authorisation, classification, labelling, advertising, prices, import, costs (MH-3089)

Recipe: `scripts/corpus/state_medicines_bylaws.py` (`--offline` re-splits `raw/`). Read on 2026-12-29. Act pages found from the issue
pages; each says 'Ovaj akt nije unešen na bosanskom jeziku' and still carries the Bosnian edition. Each was compared by paragraph
with the text layer of the free whole-issue PDF; differences and corrections are in the acts' `meta.json` notes.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o postupku i načinu davanja dozvole za stavljanje lijeka u promet | 75/11 | act page `/page/akt/7iXyEjXU2IQ=`; issue PDF 75/2011 | **Ingested** (79 articles); Dodaci I–VII and Prilozi 1–3 (152 page images) not transcribed |
| state | Pravilnik o načinu i postupku razvrstavanja lijekova | 50/25 | act page `/page/akt/3pgKorgrqDo=`; issue PDF 50/2025 | **Ingested** (16 articles, Aneks I transcribed) |
| state | Pravilnik o sadržaju i načinu obilježavanja spoljašnjeg i unutrašnjeg pakovanja lijeka i sadržaju uputstva za pacijenta | 52/26 | act page `/page/akt/ifgWAgfwgztz5k76kjn45hC8=`; issue PDF 52/2026 | **Ingested** (50 articles, Aneks I transcribed) |
| state | Pravilnik o načinu oglašavanja lijekova i medicinskih sredstava | 40/10 | act page `/page/akt/5iZQcCHO7G8=`; issue PDF 40/2010 | **Ingested** (27 articles) |
| state | Pravilnik o načinu kontrole cijena, načinu oblikovanja cijena lijekova i načinu izvještavanja o cijenama lijekova u BiH | 3/17 | act page `/page/akt/jyAz7hDsPrs=`; issue PDF 3/2017 | **Ingested** (23 articles); Obrasci 1–3 not transcribed |
| state | Pravilnik o uslovima za uvoz lijekova koji nemaju dozvolu za stavljanje u promet u BiH | 23/11 | act page `/page/akt/Q95fzDGUdFE=`; issue PDF 23/2011 | **Ingested** (12 articles); Prilog 1 (form) not transcribed |
| state | Odluka o postupku pribavljanja dozvole za uvoz rizičnih lijekova koji imaju dozvolu za stavljanje u promet u BiH | 23/11 | act page `/page/akt/V7v7YPDeQ50=`; issue PDF 23/2011 | **Ingested** (4 articles); Prilog 1 (list of medicines, 23 page images) not transcribed. Not named in the issue: found in the same gazette issue, on the same basis (čl. 66 st. 9 of the law) |
| state | Uputstvo o postupanju u procedurama za uvoz lijekova i medicinskih sredstava humanitarnog karaktera … | 54/14 | act page `/page/akt/6DXMoszslhE=`; issue PDF 54/2014 | **Ingested** (6 articles) |
| state | Pravilnik o vrsti, visini i načinu plaćanja troškova za obavljanje poslova Agencije … | 70/09 | the Agency's retyped copy, `almbih.gov.ba/wp-content/uploads/2023/09/pravilnik_placanje_70_09_bos.pdf`; amounts compared with its Serbian copy `2023/10/pravilnik_placanje70_09-sr.pdf` (126 of 126 agree) | **Ingested** (24 articles); the gazette page was not read: sluzbenilist.ba gives only the title, its issue PDF needs a subscription |

- **Repealed, not ingested.** Authorisation 15/10 (`/page/akt/ZQWP3UmDobg=`, by 75/11 čl. 79); classification 69/14 (`/page/akt/CF2FTeWouR4=`)
  with 38/24 (`/page/akt/6dgztz5k76kjn45hI2M07cU4=`), by 50/25 čl. 14; labelling 40/10 (`/page/akt/VzfnurigrAA=`) with 36/13
  (`/page/akt/1T3OkwO1VcA=`), by 52/26 čl. 49 from 1. 8. 2026; prices 82/11 (`/page/akt/7zt1PUK2upc=`, by 3/17 čl. 22). Their act pages are free: ingest
  one when a finding needs its period. No finding cites them.
- **Seen in the act lists, not ingested.** Naredba o uplatnom računu za uplatu troškova predviđenih Zakonom o lijekovima i medicinskim
  sredstvima 72/09 (title only, issue PDF by subscription); Politika lijekova i medicinskih sredstava 55/11; Odluka o načinu i obimu
  provođenja/odabira parametara za kontrolu kvaliteta svake serije uvezenog lijeka 60/10; the essential medicines list 35/26.
- **Amendments.** `gazette_toc.py --gazette bih --match LIJEK --match FARMAKO`, 2009–2026 (2026 to its 89th issue), shows none to the
  ingested acts. Issues listing no act whose PDF was not conclusive: 2013/016, 2014/091, 2015/015 047 049 064 066, 2016/027 050 073,
  2017/031 061 063 065, 2018/073, 2019/018 031 047 049 051 057 058 067 071, 2020/003 005 009 011 019 037 042 050, 2021/037 055 072,
  2022/002 007 009 020 032 034 036 048 052 058 061 063 088, 2023/033 067 069 073 089, 2024/001 030 045 076, 2025/019 027 055 061 080,
  2026/001 005.
