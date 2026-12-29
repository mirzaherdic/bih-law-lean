# Sources: Bosnia and Herzegovina (state): bylaws on medicines, trials to inspection

Part of `corpus/sources/state.md`, which names the other parts. Authorisation, classification, labelling, prices and import (MH-3089): `corpus/sources/state--medicines.md`.

## Bylaws on medicines: trials, adverse reactions, manufacture, wholesale, quality, waste, inspection (MH-3090)

Recipe: `scripts/corpus/state_medicines_practice.py` (`--offline` re-splits `raw/`). Read on 2026-12-29. Each act page says 'Ovaj akt nije
unešen na bosanskom jeziku' and still carries the Bosnian edition. Each was compared line by line with the text layer of the free
whole-issue PDF; differences and corrections are in the acts' `meta.json` notes.

| Legal order | Act | Gazette | Source | Status |
|---|---|---|---|---|
| state | Pravilnik o kliničkim studijama lijeka | 52/26 | act page `/page/akt/cscaphfDuK8=`; issue PDF 52/2026 | **Ingested** (89 articles, Aneksi I–VI) |
| state | Pravilnik o kliničkom ispitivanju lijeka i medicinskog sredstva | 4/10 | act page `/page/akt/bSgzrtnIre0=`; issue PDF 4/2010 | **Ingested** (42 articles); Aneksi I–VI are not in the gazette, only in the Agency's copy |
| state | Pravilnik o načinu prijavljivanja, prikupljanja i praćenja neželjenih reakcija na lijekove | 27/26 | act page `/page/akt/9KOYSbw2pgo=`; issue PDF 27/2026 | **Ingested** (29 articles) |
| state | Pravilnik o načinu prijavljivanja, prikupljanja i praćenja neželjenih reakcija na lijekove (58/12) | 58/12 | act page `/page/akt/URZ5zfvxAu8=`; issue PDF 58/2012 | **Ingested** (17 articles); forms (5 images) not transcribed |
| state | Pravilnik o uslovima za proizvodnju lijeka | 73/14 | act page `/page/akt/xQsbT37er24=`; issue PDF 73/2014 | **Ingested** (30 articles); Prilog 1 (form) not transcribed |
| state | Pravilnik o dobroj proizvodnoj praksi (GMP) za lijekove | 24/10 | act page `/page/akt/cUtPHUKohz4nh78h77ojk=`; issue PDF 24/2010 | **Ingested** (24 articles, Prilog 1, Dodaci 1–14, Rječnik); Tabele 1 and 2 of Dodatak 9 transcribed from images |
| state | Pravilnik o dobroj proizvođačkoj praksi za medicinske gasove | 49/18 | act page `/page/akt/TkGRSaDgtv0=`; issue PDF 49/2018 | **Ingested** (52 articles) |
| state | Pravilnik o uslovima za obavljanje prometa lijekova na veliko | 49/14 | act page `/page/akt/FXekVc4waYA=`; issue PDF 49/2014 | **Ingested** (33 articles); Prilog 1 (form) not transcribed |
| state | Pravilnik o dobroj distributivnoj praksi (GDP) lijekova za humanu upotrebu | 75/13 | act page `/page/akt/MfOrD95jhMU=`; issue PDF 75/2013 | **Ingested** (50 articles); čl. 1, missing on the page, from the issue PDF |
| state | Pravilnik o načinu kontrole kvaliteta lijeka | 97/09 | the Agency's retyped copy, `almbih.gov.ba/wp-content/uploads/2023/09/pravilnik_o_nacinu_kontrole_kvaliteta_bos.pdf` | **Ingested** (47 articles); Prilozi 1–3 (forms) not transcribed; the gazette page was not read |
| state | Pravilnik o načinu praćenja neispravnosti u kvalitetu lijeka | 97/09 | the Agency's retyped copy, `almbih.gov.ba/wp-content/uploads/2023/09/pravilnik_o_nacinu_pracenja_neispravnosti_u_kvalitetu_bos.pdf` | **Ingested** (12 articles); Prilog 1 (form) not transcribed; the gazette page was not read |
| state | Pravilnik o zbrinjavanju farmaceutskog otpada | 23/11 | act page `/page/akt/XRjnRGc2DoY=`; issue PDF 23/2011 | **Ingested** (19 articles) |
| state | Pravilnik o načinu provođenja farmaceutsko-inspekcijskog nadzora | 23/11 | act page `/page/akt/rOChhos1hbs=`; issue PDF 23/2011 | **Ingested** (42 articles) |
| state | Pravilnik o polaganju ispita za farmaceutskog inspektora | 59/11 | act page `/page/akt/781tosUcgG0=`; issue PDF 59/2011 | **Ingested** (13 articles) |

- **75/13 čl. 37.** The Bosnian print lacks st. 3 to 6; the act page and the Croatian and Serbian prints have them. Kept from the page.
- **97/09 is not free in the gazette.** The issue page (`/page/i/A3wDHQx6KhM=`) lists titles only and the issue PDF answers without
  a right of access. The Agency offers retyped copies in three languages (`…/2023/09/…_bos.pdf`, `…_hr.pdf`, `…/2023/10/…-sr.pdf`); the
  Bosnian one is ingested. The third rulebook of 97/09, on collecting adverse effects, was replaced by 58/12 čl. 16 and is not ingested.
- **Which version applies.** Trials: 52/26 from 1. 8. 2026, for new trials; a trial approved under 4/10 continues under it to 1. 8. 2027 at the
  latest (52/26 čl. 87); the rules of 4/10 on medical devices stay (čl. 88). Adverse reactions: 58/12 to 16. 4. 2026, 27/26 from 17. 4. 2026.
- **Repealed entity rulebooks** named by these acts (not ingested, not searched): FBiH 61/04, 56/05, 45/03, 10/05, 38/02; RS 64/05, 23/07,
  9/08, 81/02.
- **Seen, not ingested.** Odluka o načinu i obimu provođenja/odabira parametara za kontrolu kvaliteta svake serije uvezenog lijeka 60/10;
  Pravilnik on engaging authorised laboratories 60/10; Smjernice dobre kliničke prakse 19/12 (act page `/page/akt/PYF4PE8SV3c=`, full text):
  filed as an ingest issue (MH-3341).
- **Amendments.** `gazette_toc.py --gazette bih`, 2008–2026 (2026 to its 89th issue), by title (LIJEK, KLINICK, FARMAKO, FARMACEUT, MEDICINSKI,
  PROIZVODACK, GALENSK, LJEKOV) and by issuing body, shows none to the ingested acts. Issues listing no act whose PDF was not conclusive:
  2013/016, 2014/091, 2015/015 047 049 064 066, 2016/027 050 073, 2017/031 061 063 065, 2018/073, 2019/018 031 047 049 051 057 058 067 071,
  2020/003 005 009 011 019 037 042 050, 2021/037 055 072, 2022/002 007 009 020 032 034 036 048 052 058 061 063 088, 2023/033 067 069 073 089,
  2024/001 030 045 076, 2025/019 027 055 061 080, 2026/001 005.
