# Norm conventions: companies and their registration

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Company laws (MH-2573: FBiH Zakon o privrednim društvima; `scripts/corpus/company_norms.py` holds the codes and the format of the hand-written lines in `scripts/corpus/company_norms/[0-9]_*.txt`) add these addressees:
  the company itself by its form (`company (društvo)` where the text means every form, `general partnership`, `limited partnership`, `joint-stock company`, `open` / `closed joint-stock company`, `limited liability company`, each with
  the Bosnian term), its bodies (`general meeting`, `supervisory board`, `management`, `director`, `audit committee`, `secretary of the company`), `shareholder`, `member of a …`, `founders of a …`, `successor company`, `liquidator`,
  `Securities Commission` and `Securities Registry`. `skupština` is general meeting, `odbor za reviziju` audit committee, `udio` and `dionica` both share: the addressee names the form of company.
- **What a document contains** (statute, founding act, decision, reorganisation plan) is an `obligation` of that document, one per item. **Powers of a body** ('odlučuje o', 'nadležan je da') are a `competence`, one per item.
- **Grounds on which a company ends or a decision is void** are a `definition`, one per item.
- **Passive sentences on a company's own acts** ('dividenda se isplaćuje'): the company is the addressee, with the condition `the text names no actor (passive)`.
- **Majorities and quorums**: `majority` is a string that names the base ('2/3 of the represented voting shares', 'per class', '2/3 of the votes of all members'): two majorities compare only on the same base. `quorum_percent_more_than` for 'više od',
  `quorum_percent_min` for a share that is enough; `quorum` (a string) for thirds. Shares held: `shares_percent_min` / `_more_than` (voting shares), `ownership_share_percent_min` (basic capital), `capital_percent_max`.
- Other value keys: `amount_min_km` (a minimum capital or contribution), `deadline_days_before` (counted back from a meeting or sale), `wait_minutes` (before a meeting without a quorum is postponed), `wait_years` (not before), `term_years`, `interval_days_min` / `_max` with `count` (repeated publication),
  `period_months` / `period_years` (a time in a condition).
- **Fines**: one `prohibition` per item of the penal article, with `fine_min_km` and `fine_max_km`; the breached article is in `refs`. The duty's own norm carries no fine.
- **Items 'aa)' to 'mm)'** have no `tač.` form: the norm stands on the article, one per item, the quote being the item.
- Company laws (MH-2574: Brčko Zakon o preduzećima; `scripts/corpus/brcko_company_norms.py` holds the codes and the format of the hand-written lines in `scripts/corpus/company_norms/*.txt`,
  and reports every sentence no norm quotes) use these addressees: `company (preduzeće, društvo)` for a rule on every form, and for one form `unlimited-liability partnership (… d.n.o.)`,
  `limited partnership (… k.d.)`, `joint-stock company (… d.d.)`, `limited liability company (… d.o.o.)`; `partner of an unlimited-liability partnership`, `general partner (komplementar)`,
  `limited partner (komanditor)`, `shareholder (dioničar)`, `member of a limited liability company`; `assembly (skupština)`, `supervisory board (nadzorni odbor)`, `management (uprava)`,
  `members of the management` where the duty or liability is personal; `liquidator`, `founding act (osnivački akt)`, `statute (statut)`.
- **Passive wording** ('prijava se podnosi', 'objavljuje se'): the body or company that does the act elsewhere in the law, with the condition `the text names no actor (passive)`.
- **What the statute may change**: 'ako statutom nije drugačije određeno' is a condition of the rule; 'statutom se može odrediti' is a `competence` of the statute
  (the RS norms, MH-2575, record it as a `permission`: compare both modalities).
- **Majorities and shares**: `majority_fraction_min` ("2/3") of the votes or shares represented, `basic_capital_fraction_min` of the whole basic capital: keep them apart, the law uses both.
  A minority right has `capital_share_percent_min`; a ceiling `basic_capital_percent_max`; a loss `loss_basic_capital_percent_min`. The minimum capital is `capital_min_km` (keys shared with the RS norms, MH-2575).
- **Time limits**: also `deadline_weeks`, `deadline_working_days`; `deadline_days_before` counted back from an assembly; `wait_months`, `wait_years` for a time before which an act may not be done;
  `limitation_years` for a limitation period; `term_years_max` and `term_years_min` for a term of office.
- **Void acts** ('ništav', 'nema pravno dejstvo') are a `definition` of the act's effect, beside the `prohibition` where the text states one.
- **Fines** of a company: one `prohibition` per item with the fine; the fine of the responsible person for the same misdemeanours is one norm on its paragraph.
- More English words: `pripajanje` merger, `spajanje` consolidation, `promjena oblika` change of form, `pravo preče kupovine` pre-emptive right, `prinudno poravnanje` compulsory settlement.
- Laws on the registration of business entities (MH-81: state, FBiH, Brčko, RS; `scripts/corpus/registration_norms.py` holds the codes and the format of the hand-written lines
  in `scripts/corpus/registration_norms/*.txt`) use these addressees: `registration court (registarski sud)`, `competent registration court (nadležni registarski sud)`,
  `applicant (podnosilac prijave)`, `registered entity (subjekt upisa)`, `person with a legal interest (lice koje ima pravni interes)`, `special category of applicants for deletion
  (posebna kategorija podnosilaca zahtjeva)`, the tax authority, the authority for classification by activity and, in Republika Srpska, the Agency (APIF), which receives the applications.
- **Registration court or competent registration court**: the one the paragraph names. Where it names none (passive), the court that does the act elsewhere in the law, with the
  condition `the text names no actor (passive)`.
- **Lists of documents** ('uz prijavu … podnose se sljedeće isprave') are one `obligation` of the applicant per item; the action repeats the kind of entry, so each norm can be read alone.
  A duty that holds only for some applicants ('ako je posebnim zakonom predviđeno') has that part in `conditions`.
- **Lists of data** entered in the Register are one `obligation` of the court per item. What an application, decision or conclusion contains is an `obligation` of that paper.
- **Items without a `tač.` form** (đ, ž, lj, nj, ć and items printed twice): the norm stands on the paragraph, one per item.
- **The court refuses or rejects**: `odbija` is refuse, `odbacuje` is reject. Keep them apart; the laws use both for defects of an application.
- **Time limits**: `deadline_days` with `deadline_from`; `deadline_working_days` when the text says 'radnih dana'; `deadline_days_min` and `deadline_days_max` for a time the court sets within a
  range; a subjective and an objective limit together are `deadline_days` and `deadline_days_objective`, each with its `…_from`. `validity_days` for a reservation of a name, `deadline_days_before`
  when counted back from an assembly, `ownership_share_percent` and `minority_share_percent_min` for shares in a company.
- More English words: `firma` firm, `poslovno ime` business name, `podružnica` branch, `spajanje` consolidation, `pripajanje` merger, `podjela` division, `osnovni kapital` basic capital,
  `prokura` procuration, `zaključak` conclusion (procedural order), `rješenje` decision, `izvod` extract.
- RS Zakon o privrednim društvima (MH-2575, čl. 1 to 178; MH-2576, čl. 179 to 446; codes in `WHO` and `SAID` of `scripts/corpus/rs_companies_norms.py`) uses these addressees: `company (privredno društvo)` in the general part,
  then the legal form (`general partnership (ortačko društvo)`, `limited partnership (komanditno društvo)`, `limited liability company (…)`, `joint-stock company (akcionarsko društvo)`); `partner of a general partnership (ortak)`,
  `general partner (komplementar)`, `limited partner (komanditor)`, `member of a limited liability company (član društva)`, `shareholder (akcionar)`, together `partner, member or shareholder (…)`; `assembly of members (skupština članova)`,
  `director or management board (direktor ili upravni odbor)`, `audit committee (odbor za reviziju)`, `internal auditor (interni revizor)`; `person with duties to the company (lice iz čl. 31 st. 1)`; `Central Registry (Centralni registar)`.
  - **Optional rules**: 'ако оснивачким актом … није другачије одређено' is always a condition ("the founding act or the members' agreement does not provide otherwise"), also where a separate article or paragraph says it for a whole
    group (čl. 67, 94, 155 st. 7, 157 st. 5: named in brackets). A norm without that condition binds whatever the acts of the company say, so compare the conditions before two norms.
  - **What an act of the company may provide** is a `permission` of that act (`founding act`, `partnership agreement`, `members' agreement`); what it must contain an `obligation` of it, one per item.
  - **Liability** ('одговара', 'одговоран је') is an `obligation` of who is liable; 'не одговара' a `definition`. Competence of a body ('одлучује о', 'надлежан је за') is a `competence`, one per item; how it must decide (majority, quorum, time)
    an `obligation` with `majority` or `quorum`.
  - **Convening** and other acts of the company in the passive: the body that does them elsewhere in the law, else the company, with the condition `the text names no actor (passive)`.
  - **Lists in Cyrillic letters** have no `tač.` form: one norm per item on the paragraph, its quote the item alone; `refs` also take what the words above the list cite.
  - Value keys: `capital_share_percent_min` (a share in the basic capital), `votes_percent_min`, `members_max`, `founders_min`, `capital_min_km`; `limitation_months` / `limitation_years_objective` for claims that become time-barred, `deadline_months` /
    `deadline_years_objective` for the time to bring an action, each with its `…_from`; `deadline_years_max_by_founding_act`; `deadline_days_before_min` / `…_max` for an invitation.
  - English words: `udio` share, `ulog` contribution, `sopstveni udio` own share, `istupanje` leaving, `isključenje` exclusion, `pravo prečeg sticanja` pre-emption, `imovina velike vrijednosti` large property, `prokura` procuration.
  - **Joint-stock company and later chapters (MH-2576)**: `joint-stock company`, or `open …` / `closed joint-stock company (otvoreno / zatvoreno akcionarsko društvo)` where the article is about one of them only; `general meeting of shareholders (skupština akcionara)`
    (never "assembly", which is that of a limited liability company), `founding meeting (osnivačka skupština)`, `management board (upravni odbor)`, `executive board (izvršni odbor)`, `general director (generalni direktor)`, `acquiring company (društvo sticalac)`,
    `merged company (društvo prestalo pripajanjem)`, `buyer of minority shares (otkupilac)`, `dissenting shareholder (nesaglasni akcionar)`, `liquidation trustee (likvidacioni upravnik)`.
  - **Lists that work only as a whole** (conditions met together, an order of payment, a definition with cumulative marks) are one norm that names every item, with a `covered` record; the action or a condition keeps the letters a), b), v), g) … of the text.
  - **What a decision, call, report or contract contains** is an `obligation` of that paper, one per item.
  - **Majority of the general meeting** is part of the `competence` ('majority' in `values`); 'kvalifikovana većina' of čl. 284 st. 2 is `2/3 of votes present and cast in writing`.
  - **Fines** (čl. 441): one `prohibition` per item with `fine_min_km` and `fine_max_km`; `refs` keep the articles the item cites, also where they do not fit.
  - More value keys: `minority_share_percent_min` (what a minority needs to use a right), `votes_percent_above`, `increase_percent_max`, `cash_supplement_percent_max`, `waiting_days_min` (an act allowed only after a time), `interval_days_min` / `…_max`, `publications_min`,
    `deadline_weeks_before`, `deadline_months_before`, `deadline_months_objective`, `interest_from`, `retention_years`, `validity_months`.
  - More English words: `spajanje uz pripajanje` merger (by acquisition), `spajanje uz osnivanje` consolidation, `podjela` division, `odvajanje` separation, `sopstvene akcije` own shares, `odobrene akcije` authorised shares, `zamjenljive obveznice` convertible bonds, `dan dividende` dividend day.
