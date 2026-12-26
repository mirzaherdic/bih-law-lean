import BihLaw.Defeasible

/-!
# BIH-2289, cross-check: who elects the judges of the Council for the Protection of Vital Interests

Second, independent formalization (MH-2123), written before the first was opened.

* Zakon o postupku pred Ustavnim sudom Federacije BiH čl. 42 st. 2 (as replaced by 37/03): the House of
  Representatives and the House of Peoples elect them.
* Ustav Federacije BiH čl. IV.A.17b st. 3 (as replaced by Amendment CXVII, 79/22): the Constitutional Court elects
  them from among its own judges.

The law repeats the earlier wording of the constitutional paragraph ('Sudije bira Zastupnički dom i Dom naroda'),
which the amendment replaced; the law was not changed after 37/03.
-/

namespace BihLaw.Findings.Bih2289CrossCheck

/-- The body in which a seat is filled. -/
inductive Body where
  /-- The Council for the Protection of Vital Interests at the Constitutional Court of the Federation. -/
  | vitalInterestCouncil
  /-- Any other body, the Constitutional Court itself included (its judges: čl. IV.C.6 of the Constitution). -/
  | other
  deriving DecidableEq

/-- Seats of the Council: "два из сваког конститутивног народа и један члан из реда осталих" /
"po dva iz svakog konstitutivnog naroda i jedan član iz reda Ostalih". Both rules cover all of them alike. -/
inductive Seat where
  | bosniak | croat | serb | others
  deriving DecidableEq

/-- A seat to be filled by election on a day (`YYYYMMDD`). -/
structure Situation where
  body : Body
  seat : Seat
  day : Nat

/-- Who decides the election. -/
inductive Elector where
  /-- The House of Representatives and the House of Peoples, both. -/
  | bothHouses
  | constitutionalCourt
  | someoneElse
  deriving DecidableEq

/-- How the seat is filled: who elects, and whether the person elected is a judge of the Constitutional Court. -/
structure Election where
  elector : Elector
  electedIsCourtJudge : Bool

def lawSource : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o postupku pred Ustavnim sudom Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 6/95, 37/03"
  article := "čl. 42 st. 2"

def amendmentSource : Source where
  jurisdiction := .fbih
  rank := .constitution
  act := "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 79/22 (5. 10. 2022), ispravka 80/22 (7. 10. 2022)"
  article := "Amandman CXVII"

/-- Čl. 42 st. 2: "Вијеће се састоји од седам чланова, два из сваког конститутивног народа и један члан из реда
осталих. Судије бира Представнички дом и Дом народа."

Conditions: the seat is one of the Council that st. 1 founds at the Constitutional Court ('Вијеће за заштиту
виталних интереса'; 'судије' in st. 2 are its seven members, who are judges of the Court: čl. 44 st. 1), and the
paragraph is in force (37/03, in force on 1. 8. 2003). It has no exception and no clause giving way to
other rules. That the member is a judge of the Court is not in st. 2; čl. 44 st. 1 supposes it, so it is required
here too, which favours compatibility: the two rules then differ on the elector only. -/
def housesElect : Norm Situation Election where
  source := lawSource
  enacted := 20030801
  scope s := s.body = .vitalInterestCouncil ∧ 20030801 ≤ s.day
  deontic := .duty fun _ c => c.elector = .bothHouses ∧ c.electedIsCourtJudge = true

/-- Amendment CXVII, čl. IV.A.17b st. (3): "Vijeće za zaštitu vitalnog interesa sastoji se od sedam članova, po dva iz
svakog konstitutivnog naroda i jedan član iz reda Ostalih. Sudije bira Ustavni sud iz reda sudija tog suda."

Conditions: a seat of the Council of čl. IV.A.17b st. (2), once the amendment is in force ('stupaju na snagu odmah',
published on 5. 10. 2022). The transitional čl. IX.11g (Amendment CXXIX) is about vacancies of judges of the Court,
not about the Council, and is no exception.

`overrides`: the decision, second paragraph: "Ovi amandmani će imati prvenstvo u odnosu na bilo koje nekonzistentne
odredbe zakona, propisa i akata. … Međutim, organi vlasti u Federaciji BiH ostaju u obavezi da usklade takve zakone,
propise i akte s Ustavom". It states the priority the higher rank gives anyway and keeps the duty to change the
law, so it does not reconcile the two. -/
def courtElects : Norm Situation Election where
  source := amendmentSource
  enacted := 20221005
  scope s := s.body = .vitalInterestCouncil ∧ 20221005 ≤ s.day
  overrides src := src.jurisdiction = .fbih ∧ src.rank ≠ .constitution
  deontic := .duty fun _ c => c.elector = .constitutionalCourt ∧ c.electedIsCourtJudge = true

/-- A Bosniak seat of the Council to be filled on 1 December 2026. -/
def witness : Situation := ⟨.vitalInterestCouncil, .bosniak, 20261201⟩

/-- In every situation both rules govern, whatever the seat, they collide. -/
theorem collide_of_applies (s : Situation) (ha : housesElect.applies s) (hb : courtElects.applies s) :
    Collide housesElect courtElects s := by
  refine ⟨ha, hb, ?_⟩
  intro c ⟨h₁, h₂⟩
  have h := h₁.1.symm.trans h₂.1
  cases h

/-- The witness: a seat of the Council falls vacant and is filled on 1 December 2026. It is a seat of the
Council, and both paragraphs are in force on that day, so it falls under both. The law has the two Houses elect the
judge, the Constitution the Constitutional Court; one election cannot be decided by both. The norms differ in
rank and neither gives way by its own words to the other, so no reconciling rule settles them. -/
theorem conflict : GenuineConflict housesElect courtElects :=
  ⟨witness,
    collide_of_applies witness
      (Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩)
      (Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Which rule to apply: the Constitution's (*lex superior*). The law is unconstitutional where it collides. -/
theorem court_prevails : Prevails courtElects housesElect witness :=
  (superior_beats_posterior (a := courtElects) (b := housesElect) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩)
    (Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩)).2

/-- Control: before the amendment (5 October 2022) nothing collides; the Constitution then said what the law says. -/
theorem no_collision_before_amendment (s : Situation) (h : s.day < 20221005) :
    ¬ Collide housesElect courtElects s :=
  fun hc => Nat.not_le_of_lt h hc.2.1.1.2

/-- Control: the appointment of the judges of the Constitutional Court itself falls under neither rule. -/
theorem no_collision_other_body (s : Situation) (h : s.body = .other) :
    ¬ Collide housesElect courtElects s := by
  intro hc
  have h' := h.symm.trans hc.1.1.1
  cases h'

end BihLaw.Findings.Bih2289CrossCheck
