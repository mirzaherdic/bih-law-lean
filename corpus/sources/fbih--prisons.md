# Sources: Federation of BiH: house rules of the prisons

Part of `corpus/sources/fbih.md`, which names the other parts. Bylaws of the Minister on the same subject: `corpus/sources/several--criminal-bylaws.md`.

## House rules of the prisons in Sarajevo and Zenica (MH-2909)

`scripts/corpus/fbih_prison_house_rules.py` (`--offline` uses `raw/`). Found by MH-2829, read on 2026-12-29. Neither act is in a gazette: they are internal acts of the prisons (law on execution čl. 100 st. 2).

| Act | Text | Use |
|---|---|---|
| House rules of the semi-open prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024 | `https://kpzptsa.gov.ba/file/pravilnik/4` (PDF with a text layer, 495,280 bytes) | **Ingested**, 110 articles |
| House rules of the closed prison in Zenica, broj 01-02-5103/17 of 7. 12. 2017 | `https://kpzzt.gov.ba/wp-content/uploads/2024/10/Pravilnik-o-kucnom-redu-vazeci.pdf` (PDF with a text layer, 371,629 bytes) | **Ingested**, 211 articles |
| Earlier house rules of the prison in Sarajevo, February 2014 (01-12-841/13) | `https://kpzptsa.gov.ba/file/pravilnik/3`, still served, linked nowhere | Not ingested: replaced by čl. 110 of the new ones. There for a question on the time before October 2024 |

- **Compared**: all letters and digits of the ingested articles and titles, in order, with the text layer of the PDF: the same. The recipe checks each file's SHA-256 and stops when the site has another one.
- **In force?** Sarajevo: the page `/novi-link-2` ('Pravilnik o kućnom redu za osuđene osobe') links this file, and the numbers 7 and 8 after it are no files. Zenica: the page `/dokumenti/` and the site's media list (`/wp-json/wp/v2/media`) have this text and the European Prison Rules only;
  the file is named 'vazeci' and was put there on 22. 10. 2024. No title of the site's posts names a change of the house rules. An internal act can be changed without any publication, so this is what the prisons show, not proof.
- **Gazette**: act lists of Službene novine FBiH 2017–2026 (`gazette_toc.py --gazette fbih`, 1,023 issues; house rules, criminal sanctions, prisons, convicts, solitary confinement, isolation): no act on either house rules, nor on the consent to them.
  The only house rules in the lists are those in detention (amendment 104/24, MH-2908); the last amendment of the law on execution is 39/24. Issues that list no act and are not conclusive: 2018/090; 2019/059, 061; 2022/004, 005 (the same as in MH-2829).
- **Access**: kpzptsa.gov.ba answers 406 to a bare 'Mozilla/5.0' and serves the corpus User-Agent. On 2026-12-29 connections to many sites failed at times ('No route to host'): repeat.
- **Not found**: the form for telephone numbers that is part of the Zenica rules (čl. 67); the date of the Minister's consent to them; both prisons' rulebooks on classification and on pay for work; the rulebook 15/99. House rules of the other prisons: `several--criminal-bylaws.md`.
