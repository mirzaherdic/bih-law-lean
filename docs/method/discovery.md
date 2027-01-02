# Method: deterministic discovery schedules

Part of the method (`docs/method.md`). Read before writing, reviewing or changing a schedule in
`scripts/discovery/schedules/` (candidate searches and bulk runs) or `scripts/discovery/run.py`. This subsection
belonged to "Exceptions, priority rules and open terms"; the grid it runs on is in `search-tools.md`.

## Search tools (continued)

**Deterministic discovery (MH-355, MH-374, MH-383, MH-387, MH-394, pilot).** A threshold schedule can be written as data instead of a module:
`scripts/discovery/schedules/<id>.json` (measures, rules as `[endpoint, measure, threshold]` conjunctions with a
fixed outcome, the gap domain with its quote, readings, constraints between measures, and `outside` for every
provision the grid cannot take). `python3 scripts/discovery/run.py` checks each field against `corpus/` (quote
verbatim; threshold, amount, unit and endpoint words in the quote), asks Lean for the answers (`--search`), and
generates `BihLaw/Discovery/<Module>.lean`, where every answer and each raw collision's priority verdict
(`GenuineConflictAt` or `Settled`) is a theorem; `--check` (CI) fails if a generated file is stale. Rules:

- Write the schedule from the article text; never derive a condition from a norm's `action` string or infer a
  missing one. A computed value (or anything else the grid cannot take) goes into `outside` as `unsupported`, and
  the report says it was not searched, never that it has no defect.
- Sets of conducts and permissions (MH-383): with `outcome.kind = "set"` each value is quoted from the article
  that establishes it and the list as a whole has a `universe` (its quotes and the reading that it is the act's
  whole list). A rule names a set (`members` with the words for each, `all_except` for 'izuzev …', `articles`
  for 'iz čl. 25.-35.') and a `stance` with its words ('može' is a permission; 'dužan', 'obavez…', 'provodi', 'mora' (not 'ne mora', MH-209), 'upućuje se' (MH-230) a
  duty; it must agree with the norm's modality). The search uses `PermOutcomes.oneOf`: two duties clash when no
  conduct is in both sets, a permission and a duty when the permission allows a member the duty does not list,
  two permissions never. A permission that names a duty's cases and allows other conduct there ('može za
  vrijednosti iz st. (2) i (3) provesti …') is read as widening that duty (`also`, with its reading): read apart,
  *lex specialis* points to the duty and the permission would have no effect. The `noexc` variant drops the
  widening and the module proves each removed pair `apart_…`. A threshold written by reference ('od vrijednosti
  iz stava (1)') is an atom with `ref` (the cited quote holds the amount; the rule's words name the paragraph
  and give the endpoint, or `inherit` it), and an endpoint shared by several amounts is `shared`.
- Bounds as a share of a measure (MH-387): with `outcome.kind = "bound"` (an amount in a whole `unit`, with the
  rounding's reading and quotes) a rule gives a `stance` and `out.hi`: none (a permission naming no amount), a
  constant (`0` for 'ne može se zahtijevati': not at all), or a share (`{"share": "1,5%", "of": measure}`).
  `run.py` checks that the percentage and the measure's own `share_words` follow each other in the rule's words
  after a ceiling word ('neće preći', 'ne … u iznosu većem od'), and that the measure is counted in the
  outcome's unit. A prohibition ('ne može', 'neće') states a duty. Each pair of rules is searched with one probe
  (`pairCond`: both conditions and their clash as a threshold condition), so `none` holds for every value and
  each `found` point is a real clash (`fsapart_of_none`, `sclash_of_found`, norms by `fsnorm`). A permission and
  a prohibition of one paragraph with the same conditions ('može zahtijevati …' / '… ne može se zahtijevati u
  iznosu većem od 10%') are read together (`limited_by`, with its reading): read apart they collide and no
  priority rule orders them. The `noexc` variant drops the limit and the module proves the pair `apart_…`. A
  citation may name an item numbered '1)' (`čl. 73 st. 1 tač. 1`, MH-548), a numbered sub-item of a lettered item (`čl. 101 st. 2 tač. b 3`, MH-198; a finding cites it 'tač. b podtač. 3', matched to it as a duplicate), a row of a table printed as cells joined by ' | ' (`čl. 101 st. 2 row 3`, the N-th line of cells after the header, MH-216; a finding cites the paragraph and quotes the row; a table the text layer gave as one run of cells is cited by row through the header and rows the schedule declares in `table_rows`, which must make up the paragraph's last line exactly, MH-234, or its last lines one by one, MH-1099), a sentence (`čl. 61 st. 2 sentence 2`) or a clause of one (`čl. 94 st. 4 clause 2`, split at
  ', a ' and ', niti ', MH-394, and ', odnosno ', MH-683). Ceiling words also include 'ne smije prelaziti', 'ne smije biti veći od', 'ne može
  biti veće od', 'ne može preći', 'ne može … imati … koji prelazi' and 'Zabranjeno je … ima … učešće … koje prelazi'
  (MH-538; 'Zabranjeno je' is a prohibition); 'može biti najviše do 15%' sets a maximum and is read as a duty, never a
  permission (MH-538). A measure the act writes in several ways
  lists them all in `share_words`, each in one of its quotes (`evidence`, `also`), backed by its definition
  (`defined`): 'regulatorni kapital' and 'priznati kapital' are one measure only because the Zakon o bankama
  defines them together (čl. 2 tač. kk). A ceiling on another amount than the one the schedule bounds (the
  trading-book part of an exposure, a sum over all persons) goes into `outside`, however close its words.
- Yes/no flags and small categories (MH-374) are `features` (`bool` or `enum`, each quoted from the article that
  defines it), never measures: a rule tests them with `given` (feature, value and the words of its quote that say
  so), takes alternatives with `or` ('kao i', 'odnosno'), and names an exception written in another provision with
  `unless` (feature, value, the provision, its words and the **reading** that makes it an exception). Lean runs one
  grid per feature assignment (`BihLaw.Discovery.FSchedule`), so `none` holds for every assignment and value. A
  schedule with exceptions also runs without them (variant `noexc`): the report lists each collision an exception
  reading removes, and the module proves the pair never collides with it (`apart_…`). Whether a clause is an
  exception is a legal reading: quote it, and if the text does not settle it, the collision stays a candidate.
- Lists (MH-647): an item's text runs from its line to the next item of its kind, sub-items included (the medical devices
  rulebook prints 'a) Klasu I;' and its case on the line below); a `given` literal whose fourth element is `"lead-in"` quotes
  the words of the list's lead-in ('Sva neinvazivna medicinska sredstva koja dolaze u kontakt s oštećenom kožom razvrstavaju
  se u:'), which apply to every item, and an item's outcome label may stand in that lead-in too; an outcome value the act
  prints in several ways lists them in `spellings`, each matched as a whole word ('Klasu I' is not found in 'Klasu IIa'), also the value an a contrario rule names ('su donesene' / 'je donesena', MH-171);
  'st. N' of an article whose paragraphs carry no numbers is its N-th paragraph, as `norms.jsonl` counts them. A list numbered
  '1)', '2)', … with no lettered item has its lead-in before the first numbered item ('Porez na dohodak ne plaća se na:', MH-683). An express
  priority rule that orders outcomes, not conditions (the medical devices rulebook čl. 8 st. 7: the strictest rule, the
  higher class), is not taken by the grid: name it in the readings and reread each raw collision against it.
- One act and version per schedule, one legal order; restrictions of the situation type (a category left out)
  apply to every rule alike.
- Thresholds are checked as KM amounts (a space after the decimal comma, '2.000.000, 00 KM', as some gazettes print
  it, is read as the amount; 'preko X' is above X, MH-508, and 'iznad X', MH-1780; 'ne prelazi iznos od X' is at most X, MH-683; whole amounts without decimals, 'preko 30.000 KM', MH-531;
  the currency written out, '800 konvertibilnih maraka', MH-538). Counted measures (MH-525) take a unit of `COUNTED_UNITS`
  in `run.py` ('dan', 'radni dan', 'sedmica', 'mjesec', 'godina', 'sat' for sat/čas, 'radnik' for radnik/zaposleni,
  'član', 'lice' for lice/osoba, 'učenik', 'student' (also 'studenata', MH-221), 'dijete' ('djece', MH-3494), 'glas', …) or a date as days from an epoch written in the unit ('dan od
  1.1.2000'); a threshold is a count in digits ('180', '1.000') or number words ('deset', 'dvadeset i pet') just
  before a word naming the unit ('navršenih'/'punih' may stand between, 'navršenih' also after 'od'/'do', 'do navršenih 14 godina', MH-1052, and 'sa', ge, 'sa navršenih 14 godina', MH-1054; in a range 'od 400 do 600 učenika' the first
  number shares the unit word; digits restated in words in brackets, 'najmanje 3 (tri) godine', are the count, MH-209), or a date of the quote ('31.07.1998.', '1. januara 2011.'). Endpoint words for counts
  add 'najmanje', 'ne manje od' (ge), 'najviše', 'ne više od' (le), 'duže od', 'stariji od' (gt), 'kraće od', 'mlađi
  od', 'nema'/'nemaju' (lt: 'koja … nemaju 30 godina', MH-538), with the accusative 'stariju od'/'mlađu od' (MH-548) and the genitive 'starijeg od'/'mlađeg od' (MH-862), the dative 'starijem od'/'mlađem od' and the instrumental 'starijim od'/'mlađim od' (MH-1311) read like 'stariji od'/'mlađi od' and the dative 'dužem od'/'kraćem od' ('u trajanju dužem od tri mjeseca') like 'duže od'/'kraće od' (MH-167), the accusative 'dužu od'/'kraću od' likewise (MH-1317), and the Croatian 'dulje od' (dative 'duljem od', MH-987) like 'duže od' (MH-832), 'najduže' (le) and 'najkraće' (ge), 'jednak ili kraći od' (le) and 'jednak ili duži od' (ge, MH-1100), 'prije isteka roka od' (lt) and 'poslije isteka roka od' (gt, MH-732), 'ne'/'nije' (before 'duže od'/'dulje od' also 'ne može biti'/'ne smije biti', MH-1004) just before inverting them ('nije stariji od 50 godina' is le), and an 'i više'/'i manje'
  after the count when none stands before it ('za 15 godina penzijskog staža i više' is ge). An 'ili manje'/'ili kraći'/'ili više' just after the unit word also completes a bare 'od' ('od tri mjeseca ili manje' is le, MH-1446). Units are never
  converted: a calendar day is not a working day, a month is not 30 days, an ordinal ('18. godine') is not a count. Mass and
  volume (MH-714) count in 'kg', 'tona' (tona/tone/t) and 'litra', each its own unit (a tonne is never 1.000 kg), in whole counts
  only: a band end written '2,5 t' is not read, so such a list stays `unsupported`; 'od 50 - 100 t' gives 100 the endpoint `le`. Failing grades (MH-176) count in 'nedovoljna ocjena' ('dvije nedovoljne ocjene', 'ocjena nedovoljan (1)', 'nedovoljne zaključne brojčane ocjene'); an 'i više'/'ili više' between the count and the unit word gives `ge` ('tri i više nedovoljnih ocjena'), and a whole-count alternative 'jednu ili dvije ocjene' is the range 1 to 2 (`ge` 1, `le` 2). Failing subjects (MH-230) count in 'predmet' ('iz najviše dva predmeta', 'iz tri ili više predmeta'), an adjective 'nastavni' allowed between the count and the unit word ('iz najviše jednog nastavnog predmeta'). A canton name with diacritics matches its directory without them ('Zeničko-dobojski', canton-zenicko-dobojski; findings write 'canton:Zeničko-dobojski'). An item
  numbered '1.' (where no line starts '1)') runs to the next item numbered so, and 'čl. 10 tač. 1 c' cites its lettered sub-item 'c)'. A
  canton's schedule names the canton (`canton_name`, 'Unsko-sanski'). Bound outcomes stay in KM. `--search --only ID…`
  (or `--act DIR…`) searches a selection; `--resume` skips a schedule whose input key
  (`scripts/discovery/answer-inputs.json`: its probe, the Lean library it imports, the toolchain) is unchanged.
- A count with no endpoint word ('ima jednu nedovoljnu ocjenu') is exactly that count (MH-764): `["eq", measure, 1, {"exact": "ima"}]`,
  with the words just before the count; refused when they are an endpoint word. Say in the readings why it is not 'at least'. A
  band printed with a dash alone ('nosi 85-94 bodova') is `ge` and `le`, and so is one written 'ima 26 do 30 bodova' (MH-1225); 'nastavnih časova' counts in 'sat'.
- Cyrillic text (MH-732): `run.py` and `triage.py` read it in Latin letters (`scripts/cyrillic.py`, look-alike letters of the
  other alphabet inside a word included) before matching amounts, units, endpoints and stances. Copy every quote, label and
  word of a schedule from `articles.jsonl` in the act's own letters: `run.py` compares them with the published text and
  refuses a transliterated quote. Citations are in Latin: item 'б)' is `tač. b`, 'ц)' is `tač. c`, 'с)' is `tač. s`. Records from
  before MH-732 that call a Cyrillic provision `unsupported` only for its script are open to a search again.
- A contrario (MH-538): a provision that states one outcome on one side of a threshold ('podnosi se samo za iznose
  … veće od 800 konvertibilnih maraka', 'ne može biti manji od 100') may give a second rule for the other side, cited
  with ' (a contrario)' ('čl. 94 st. 5 (a contrario)') and carrying `contrario` (`of`: the value the words state,
  `words`: what makes the provision exclusive, 'samo', and the `reading`). `run.py` checks it only for a fixed outcome
  of two values and one threshold without alternatives, and checks the endpoint inverted (the words' 'veće od' for the
  rule's `le`). Whether the a contrario argument holds is a legal reading: write it, and where it is doubtful leave the
  rule out. The grid's priority verdict compares the rules' conditions, so when the measure is the conduct both rules
  judge (a notice in days, a class size), a special rule that lowers a floor can come out 'genuine' although it is
  *lex specialis* at the level of the norms' situations (`rs-zor-192`, BIH-0061): reread the verdict.
- A raw collision is matched against the findings and exported as a draft
  (`documentation/discovery/mh-394-candidates.json`); a new one is added (`findings.md`) as `candidate` only
  after the articles are reread, and is certified only through the cross-check. A gap needs the domain's quote and
  a reading the text itself fixes (the fening holes of ZJN čl. 108 st. 1 are not candidates).
- The pilot, its numbers and the decision: `documentation/discovery/mh-355.md`; features: `mh-374.md`; sets and
  permissions: `mh-383.md`; share bounds: `mh-387.md`; two shares and the FBiH Zakon o bankama: `mh-394.md`. A
  finding that cites both provisions of a raw collision together with another act (a law against its bylaw) is
  listed as `related`, not as a duplicate.
