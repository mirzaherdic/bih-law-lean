# Norm conventions: public procurement and concessions

Part of the `norms.jsonl` conventions of `corpus/README.md` ("Conventions (MH-56)"), moved here unchanged by
MH-638. Read it, after the README, to extract norms from acts of this kind; notes on single acts are in
`corpus/notes/` (index: `corpus/conventions-and-notes.md`).

- Public procurement and concession laws (MH-112) use these addressees where they fit: `contracting authority`
  (ugovorni organ), `sectoral contracting authority` (sektorski ugovorni organ), `contracting authority or sectoral
  contracting authority` where the text names both, `economic operator` (privredni subjekat), `tenderer` (ponuđač),
  `candidate` (kandidat, who asked to take part), `group of tenderers` (grupa ponuđača), `supplier` (dobavljač, the
  operator awarded the contract), `selected tenderer`, `procurement committee` (komisija za nabavke), `central
  purchasing body` (centralni nabavni organ), `Public Procurement Agency` (Agencija za javne nabavke), `Procurement
  Review Body` (Ured za razmatranje žalbi, URŽ), `appellant` (žalilac), `Council of Ministers`, `Court of BiH`,
  `responsible person`, `any person`; concessions: `concession grantor` (koncedent; the act's own term follows where
  it differs, e.g. nadležni organ), `concessionaire` (koncesionar), `Concessions Commission` (Komisija za koncesije,
  with its legal order: BiH, FBiH, RS, Brčko distrikt), `tenderer` (ponuđač), `initiator` (podnosilac
  samoinicijativne ponude), `government` (Vijeće ministara, Vlada FBiH / RS / Brčko distrikta), `ministry (…)`,
  `municipality`, `inspector`. Value keys besides deadlines and fines: `threshold_km` (a value class or threshold;
  `threshold_km_min` where the class starts there), `amount_km` / `amount_km_max` / `amount_km_min`, `percent` /
  `percent_max` / `percent_min` (a guarantee, a share), `count` / `count_min` / `count_max` (e.g. the minimum number of
  candidates invited), `period_years` / `period_years_max` (a concession's or contract's duration), `period_months`,
  `period_days`, `retention_years_min`, `applies_from` (an ISO date). A provision that applies only from a later event
  (ZJN čl. 4a and 4b from BiH's accession to the EU, 59/22 čl. 59) carries that as a condition.

- Public procurement bylaws (MH-113) use the procurement addressees and the bylaw conventions of MH-70 and MH-76 (a
  list of a notice's, document's or register's content is one norm on the paragraph; lists of duties, powers, sources
  or exempt cases one norm per item; the law cited in `refs` as "Zakon o javnim nabavkama čl. 87 st. 3"). They add
  `JP NIO Službeni list BiH (publisher of the official gazette)`, `ministry (Ministarstvo finansija i trezora BiH)`,
  `Competition Council of BiH (Konkurencijsko vijeće BiH)`, `public procurement officer` (službenik za javne nabavke,
  lice), `registered user of the Portal`, `applicant`, `procurement committee member`, `director of the Public
  Procurement Agency`, the roles of a joint procurement (`contracting authority (lead of the joint procurement;
  Provoditelj zajedničke nabavke)`, `contracting authority (member of the joint procurement)`, `contracting authority
  (served by a central purchasing body)`) and `e-Procurement system (sistem e-Nabavke, run by the Public Procurement
  Agency)` for what the system does automatically. Further value keys: `deadline_date` (a calendar date, ISO where the
  year is fixed, else in words: "31 March of the current year"), `deadline_hours_min`, `period_minutes` /
  `period_minutes_min` / `period_minutes_max` (an e-Auction's duration), `multiplier_max` (a turnover cap as a multiple
  of the contract value), `hours_per_year`, `hours_min` (training hours), `reports_per_year_min`. Working days are
  `deadline_days` with "working days (radni dani)" in `action`.
