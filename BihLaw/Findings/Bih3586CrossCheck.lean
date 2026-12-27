import BihLaw.Defeasible

/-!
# BIH-3586, second formalization (MH-2538)

Written from the claim and the articles alone. The rulebook on diplomatic passports gives former members of the Presidency, chairs of the
Council of Ministers and foreign ministers such a passport (čl. 3 st. 1 tač. a, list A items 29 to 31) and refuses it to those among them
who were ever punished for an offence (čl. 4 st. 2). The state Krivični zakon: consequences of a conviction can be laid down only by a law
(čl. 113 st. 3), never follow a fine or a suspended sentence (st. 2), last at most ten years (čl. 115 st. 2), and otherwise the person
may acquire every right laid down by the constitution, a law or another regulation (čl. 117 st. 1).

What carries the result:

* **A bylaw against a law.** Neither the date nor the narrower case of the rulebook settles that (`unsettled_of_rank_ne`).
* **The passport is a right.** The rulebook says so itself: "ostvaruju pravo na diplomatski pasoš", "neće moći ostvariti pravo na
  diplomatski pasoš ukoliko su krivično kažnjavani" (list A). A ban on acquiring it because of a conviction is what čl. 113 st. 1 and
  čl. 114 st. 2 tač. c describe. An inference: if the clean record only shaped a favour the rulebook need not give, nothing would
  collide (`no_conflict_if_part_of_the_grant`).
* **No law lays the ban down.** The law on travel documents, under which the rulebook was issued, lists the grounds of refusal in čl. 21; a
  past conviction is not among them. If a law did, the first ten years after prison would be excepted (`noLongerFree`).
* An erased conviction (čl. 121 st. 7) is outside čl. 4 st. 2.
-/

namespace BihLaw.Findings.Bih3586CrossCheck

inductive Sentence where
  | prison
  | fine
  | suspended
  | released
  deriving Repr, DecidableEq

/-- A diplomatic passport is requested for a former office holder. -/
structure Situation where
  /-- Former member of the Presidency, chair of the Council of Ministers or foreign minister, in office since the Constitution entered into
  force (list A, items 29 to 31 and the note to them). -/
  formerHolder : Bool
  /-- Now holds another office of list A or B, and so has no right from the former one. -/
  holdsListedOffice : Bool
  /-- The competent body asked for the passport, with the documents (čl. 5, 6). -/
  requested : Bool
  /-- A ground of čl. 21 of the law on travel documents exists (čl. 4 st. 1). -/
  travelLawGround : Bool
  /-- Was removed from the office. -/
  dismissed : Bool
  /-- Criminal proceedings are running. -/
  proceedings : Bool
  /-- Convicted by a final judgment, not erased. -/
  convicted : Bool
  /-- For an offence laid down in a law of BiH (Krivični zakon čl. 13 st. 1). -/
  offenceOfStateLaw : Bool
  sentence : Sentence
  /-- The prison sentence has been served, remitted or is time-barred. -/
  punishmentOver : Bool
  /-- Full years since then. -/
  yearsSince : Nat
  /-- A law, and not a bylaw, bars the convicted person from the passport. -/
  barredByLaw : Bool
  /-- A security measure restricts the right. -/
  securityMeasure : Bool
  deriving Repr, DecidableEq

inductive Conduct where
  | issue
  | refuse
  deriving Repr, DecidableEq

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o izdavanju diplomatskih pasoša"
    gazette := "Službeni glasnik BiH 95/14, 28/18, 36/20", article }

def code (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23"
    article }

/-- Čl. 4 st. 2: "Diplomatski pasoš neće se izdati bivšem funkcioneru sa liste A iz tačke 29., 30. i 31., ukoliko je krivično kažnjavan ili
se protiv njega vodi krivični postupak, ili ukoliko se radi o funkcioneru koji je smijenjen." -/
def refusal : Norm Situation Conduct :=
  { source := rulebook "čl. 4 st. 2", enacted := 20141217
    scope := fun s => s.formerHolder = true ∧ (s.convicted = true ∨ s.proceedings = true ∨ s.dismissed = true)
    deontic := .duty fun _ c => c = .refuse }

/-- "osim onih koja su im ograničena … nastupanjem pravne posljedice osude" (čl. 117 st. 1): only one that a law lays down (čl. 113 st. 3),
after a prison sentence (čl. 113 st. 2), for ten years at most (čl. 115 st. 2). -/
def noLongerFree : Exception Situation :=
  { source := code "čl. 117 st. 1; čl. 113 st. 2; čl. 113 st. 3; čl. 115 st. 2"
    holds := fun s => s.barredByLaw = true ∧ s.sentence = .prison ∧ s.yearsSince ≤ 10 }

/-- "osim onih koja su im ograničena mjerom sigurnosti" (čl. 117 st. 1). -/
def measure : Exception Situation :=
  { source := code "čl. 117 st. 1", holds := fun s => s.securityMeasure = true }

/-- Čl. 117 st. 1: after the prison sentence "osuđene osobe uživaju sva prava utvrđena ustavom, zakonom i drugim propisima i mogu sticati
sva prava"; after a fine, a suspended sentence or a release no consequence can set in at all (čl. 113 st. 2). The right is that of čl. 3
st. 1 tač. a of the rulebook ("Diplomatski pasoš izdaje se: … bivšim funkcionerima koji su navedeni u istoj"), under its other conditions. -/
def mayAcquire : Norm Situation Conduct :=
  { source := code "čl. 113 st. 2; čl. 113 st. 3; čl. 115 st. 2; čl. 117 st. 1", enacted := 20030301
    scope := fun s =>
      s.convicted = true ∧ s.offenceOfStateLaw = true ∧ (s.sentence = .prison → s.punishmentOver = true) ∧
      s.formerHolder = true ∧ s.holdsListedOffice = false ∧ s.requested = true ∧ s.travelLawGround = false ∧
      s.dismissed = false ∧ s.proceedings = false
    exceptions := [noLongerFree, measure]
    deontic := .permission fun _ c => c = .issue }

/-- A former foreign minister, sentenced after the term of office to six years for an offence of the state code, served twelve years ago. No
law bars them from the passport; erasure takes fifteen years (čl. 121 st. 1 tač. f). -/
def witness : Situation :=
  { formerHolder := true, holdsListedOffice := false, requested := true, travelLawGround := false, dismissed := false
    proceedings := false, convicted := true, offenceOfStateLaw := true, sentence := .prison, punishmentOver := true, yearsSince := 12
    barredByLaw := false, securityMeasure := false }

/-- The same person, only fined. -/
def finedWitness : Situation := { witness with sentence := .fine, punishmentOver := false, yearsSince := 0 }

theorem unsettled : ¬ Settled mayAcquire refusal ∧ ¬ Settled refusal mayAcquire :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The permission governs whoever meets its conditions where no law bars them and no measure is in force. -/
theorem mayAcquire_applies {s : Situation} (h : mayAcquire.scope s) (hb : s.barredByLaw = false) (hm : s.securityMeasure = false) :
    mayAcquire.applies s := by
  refine ⟨h, ?_⟩
  intro e he hs
  simp only [mayAcquire, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact absurd (hb.symm.trans hs.1) (by decide)
  · exact absurd (hm.symm.trans hs) (by decide)

/-- **BIH-3586.** The code lets the former minister of the witness situation acquire the right to the passport; the rulebook has it refused. -/
theorem conflict : GenuineConflict mayAcquire refusal :=
  ⟨witness, ⟨mayAcquire_applies ⟨rfl, rfl, fun _ => rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩ rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, .issue, rfl, fun h => by cases h⟩, unsettled⟩

/-- The same after a fine. -/
theorem conflict_fined : GenuineConflict mayAcquire refusal :=
  ⟨finedWitness, ⟨mayAcquire_applies ⟨rfl, rfl, (fun h => by cases h), rfl, rfl, rfl, rfl, rfl, rfl⟩ rfl rfl,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, .issue, rfl, fun h => by cases h⟩, unsettled⟩

/-- Even a law that laid the ban down could not keep it after twelve years. -/
theorem conflict_even_if_barred_by_law : GenuineConflictAt mayAcquire refusal { witness with barredByLaw := true } := by
  refine ⟨⟨⟨⟨rfl, rfl, fun _ => rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩, .issue, rfl, fun h => by cases h⟩, unsettled⟩
  intro e he hs
  simp only [mayAcquire, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact absurd hs.2.2 (by decide)
  · exact absurd (show false = true from hs) (by decide)

/-- Control: the clean record as part of what the rulebook grants, so that a punished person never had a right to lose. -/
def withoutGrant : Norm Situation Conduct :=
  { mayAcquire with exceptions := [{ source := rulebook "čl. 4 st. 2", holds := fun s => s.convicted = true }] }

theorem no_conflict_if_part_of_the_grant : ¬ GenuineConflict withoutGrant refusal := by
  rintro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self .., hg.1.1.1.1⟩) hg

end BihLaw.Findings.Bih3586CrossCheck
