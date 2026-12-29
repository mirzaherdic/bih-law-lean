# Norm conventions: human rights treaties

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"). Read it, after the README, to extract norms
from acts of this kind; notes on single acts are in `corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- General human rights treaties (MH-2071, the Covenant on Civil and Political Rights, the European Convention and Protocols 1, 4, 7, 12, 16). A right worded 'svako ima pravo' is a `permission` of its holder: `any person`,
  `citizen (građanin)`, `child`, `person charged with a criminal offence`, `convicted person`, `person deprived of liberty`. A protection worded 'niko ne može biti …' is a `prohibition` for the state; one worded passively
  ('bit će obaviješten', 'smatra se nevinim') an `obligation` of the state: `state party (država članica)` for the Covenant and Protocol 12, `high contracting party (visoka strana ugovornica)` for the Convention and the other protocols. A court is
  the addressee only of what it alone does (publicity, review of detention); slavery and forced marriage are prohibitions for `any person`.
- **Limitation clauses** ('ograničenja … predviđena zakonom i neophodna u demokratskom društvu') are a `prohibition` to restrict whose condition 'except where …' holds every test and every legitimate aim; where the text says 'može podlijegati' they are
  a `permission` with the tests as conditions. A power the article leaves to the state (armed forces and police, licensing of broadcasters) is a `permission` of its own. Listed exceptions ('ne smatra se prinudnim radom') are one `definition` each.
- Points printed 'a.' (Convention, Protocols 7 and 16) or irregularly (Covenant čl. 8, 10, 41, 42) have no `tač.` form: they are further norms on the paragraph, the point named in `action`.
- Bodies: `Human Rights Committee (Komitet)`, `ad hoc Conciliation Commission (Komisija)`, `European Court of Human Rights (Sud)`, `Chamber (vijeće)`, `Grand Chamber (Veliko vijeće)`, `Committee of Ministers (Komitet ministara)`. `—` is the addressee of rules
  on entry into force, territory and interpretation, as in the protocols on the death penalty (MH-244).
- Discrimination against women (MH-2873, CEDAW): every article commands the state, also where it speaks of a right of women ('priznaju ženama', 'osiguravaju pravo na'), so its norms are an `obligation` of `state party (država članica)`, never a `permission`
  of `woman`. A lead-in with a duty of its own ('poduzimaju sve odgovarajuće mjere …') is a norm, and each point a further one that repeats the lead-in's 'on the basis of equality of men and women' as a condition. Its Committee is `Committee on the Elimination of Discrimination against Women (Komitet)`.
  More keys: `members`, `members_initial`, `additional_members`, `interval_years_max`, `meetings_per_year`, `session_weeks_max`.
- Value keys: `notice_months_min`, `waiting_months` (time that must pass before a step), `term_years`, `remaining_term_months_min`, `membership_years_min`, `quorum`, `quorum_fraction`, `majority_fraction`, `support_fraction_min`, `acceptance_fraction`
  (strings, "2/3"), `committee_judges`, `chamber_judges`, `grand_chamber_judges`, `panel_judges`, `reports_per_year`; `count` with `deadline_months` is the number of ratifications an entry into force needs.
- Personal data treaties (MH-2914, Convention 108, ETS 181, CETS 223). A data principle worded passively ('dobijaju se i obrađuju na pravičan … način') is an `obligation` of the `state party`, which puts it into its law (Convention čl. 4), never of the controller;
  so is a duty worded 'strana osigurava da voditelj obrade …', the controller's part in `action`. A right worded 'svaka osoba ima pravo' (new čl. 9) is a `permission` of `any person`, one worded 'svakoj osobi treba biti omogućeno' (čl. 8) an `obligation` of the state. Special categories are a `prohibition` with the safeguards as an 'except where' condition.
  Bodies: `designated authority (imenovani organ)`, `supervisory authority (nadzorni organ)` or `(nadzorno tijelo)`, `Consultative Committee (Konsultativni komitet)`, `Convention Committee (Odbor Konvencije)`.
- **An amending treaty kept as an act of its own** (MH-2914, CETS 223): the norm sits on the amending protocol's article and paragraph, and `action` opens with the place in the amended treaty ('new čl. 5 st. 4 point b: …'); `refs` to the amended treaty name it ('Konvencija 108 kako je mijenja CETS 223, čl. 9'), so that they are not read as articles of the protocol.
  Changes of words, numbering and headings are a `definition` of the amended treaty; a paragraph that only replaces an article's title is a `no_norm` record. While the protocol is not in force, **the last condition of every norm says so**, in its own wording for the final clauses that work before the entry into force.
  More keys: `waiting_days`, `waiting_years`, `votes`.
