# Sources: Republika Srpska: labour, strike, safety at work and labour disputes

Part of `corpus/sources/rs.md`, which names the other parts; moved here word for word.

## Labour bylaws (MH-68, MH-257)

| Law, provision | Bylaw (issuing body) | Found | Status |
|---|---|---|---|
| RS Zakon o radu čl. 35 st. 8 | Правилник о обрасцима уговора о раду (Minister of Labour) | Službeni glasnik Republike Srpske 9/22 (repeals 77/18). The Ministry's list links `Pravilnik-Ugovor-o-radu-2022.pdf`; a letterhead PDF is also indexed at the Ministry's `Documents/` path (Cyrillic filename) | **Not ingested** (MH-257). vladars.net and vladars.rs do not answer from the runner, and the Wayback Machine has no capture of either PDF (CDX, 2026-12-14). The act is four articles plus three contract forms; the forms would not be ingested. A commercial consolidation was not used |
| RS Zakon o radu čl. 47 st. 2 | Правилник о регистрацији уговора о раду ван просторија послодавца и уговора о раду кућног помоћног особља | Službeni glasnik Republike Srpske 18/16 | **Ingested** from the Ministry's gazette page (Wayback Machine) |
| RS Zakon o radu čl. 67 st. 8 | Правилник о вођењу евиденција о присуству радника на раду | Službeni glasnik Republike Srpske 40/16 | **Ingested** (Wayback); attendance form not on the posted pages |
| RS Zakon o radu čl. 103 st. 2 | Правилник о пословима на које не може бити распоређен млађи радник | Službeni glasnik Republike Srpske 86/16 | **Ingested** (Wayback); annex of hazards not on the posted page |
| RS Zakon o radu čl. 119 st. 6 | Pravilnik on the medical certificate of temporary inability to work (Minister of Health) | Health ministry, not the labour ministry's list | Left to a health-insurance sweep |
| RS Zakon o radu čl. 126 st. 5 | Правилник о садржају писменог обрачуна плате | Službeni glasnik Republike Srpske 18/22, amended 65/22 | **Ingested** (Wayback); 65/22 applied (1 edit); form not ingested |
| RS Zakon o radu čl. 212 st. 2 | Правилник о упису синдикалних организација и удружења послодаваца у Регистар | Službeni glasnik Republike Srpske 31/16 | **Ingested** (Wayback); forms not ingested |
| RS Zakon o radu čl. 255 st. 2 | Правилник о регистрацији колективних уговора | Službeni glasnik Republike Srpske 40/16 | **Ingested** (Wayback); forms not ingested |
| RS Zakon o radu čl. 260 st. 1 | Правилник о радној књижици | Službeni glasnik Republike Srpske 31/16 | **Ingested** (Wayback); forms not ingested |

## Strike, safety at work and labour disputes (MH-2325)

Built by `scripts/corpus/labour_rs_brcko.py` (all addresses in its `ACTS` and in each `meta.json`). Read on 2026-12-26.

| Act | Gazette | Texts used |
|---|---|---|
| Zakon o štrajku | 111/08 (28. 11. 2008) | gazette page, Ministry of Labour (`mpb/PAO/Documents/Zakon-o-strajku.pdf` on vladars.net, Wayback Machine; old YU font); Assembly's adopted text (`Zakon_o_strajku_0.zip`: the .doc holds the law twice, the first copy is used) |
| izmjene i dopune | 23/20 (13. 3. 2020) | Assembly's adopted text only; no gazette page found |
| Zakon o zaštiti na radu | 1/08 (4. 1. 2008) | gazette page (`Zakon o zastiti na radu.pdf`, same folder); adopted text |
| izmjene i dopuna | 13/10 (22. 2. 2010) | gazette page (`Zakon o zastiti na radu - izmjene i dopune.pdf`); the Assembly's web page of the law drops the letters of its lists |
| Zakon o mirnom rješavanju radnih sporova | 91/16 (28. 10. 2016) | gazette page (`Zakon-Mirno-rjesavanje-sporova.pdf`; Cyrillic text layer); adopted text |

- **vladars.net** did not answer; the Wayback Machine holds the folder `mpb/PAO/Documents/` with the gazette pages of the ministry's laws.
- **Amendment check**: act lists 2007–2026 (`gazette_toc.py`, matches STRAJK, ZASTITI NA RADU, ZDRAVLJU NA RADU, RADNIH SPOROVA). 100/11 amends the
  earlier disputes law 71/09. 104/25 holds no law on disputes, only the Government's decision on the fees of arbitrators and conciliators.
- **Constitutional Court of RS**: its site did not answer, so its decisions on these laws were not checked.
- **Seen, not ingested**: the bylaws under these laws and that decision on fees.
