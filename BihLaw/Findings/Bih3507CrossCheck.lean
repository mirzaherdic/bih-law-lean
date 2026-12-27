import BihLaw.Defeasible

/-!
# BIH-3507, second formalization (MH-2507)

Written from the claim and the articles alone. Someone is on trial for war crimes and appears before the court; there is no
judgment. The election law of BiH gives every citizen of age the right to be elected and takes it from those convicted of war
crimes (čl. 1.7b), those serving a sentence and those who evade the court (čl. 1.6 to 1.7a), not from the accused who answers
the summons. The canton's constitution (čl. 99) keeps such a person from every public office in the canton.
-/

namespace BihLaw.Findings.Bih3507CrossCheck

inductive Office where
  /-- Deputy in the Assembly of the canton: elected directly (Izborni zakon, chapter 13). -/
  | deputyInAssembly
  /-- Another public office in the canton, filled by election or appointment under cantonal law. -/
  | otherCantonalOffice
  /-- An office elsewhere. -/
  | elsewhere
  deriving Repr, DecidableEq

/-- A person whose election to an office is in question. -/
structure Situation where
  office : Office
  citizenOfBiH : Bool
  age : Nat
  /-- "upisan u Centralni birački spisak" (čl. 1.4 st. 2), in a municipality of the constituency by the day the elections are
  called (čl. 4.2 tač. 1). -/
  onVoterRoll : Bool
  /-- Stands for one office only, on one list (čl. 4.2 tač. 2). -/
  oneCandidacy : Bool
  /-- Serves a sentence of the ICTY, or is under its indictment and has not obeyed an order to appear (čl. 1.6). -/
  icty : Bool
  /-- Serves a sentence of a court in BiH, or has not obeyed its order to appear, for serious violations of humanitarian law, the
  ICTY having reviewed the file (čl. 1.7). -/
  domesticCourt : Bool
  /-- The same for a court of another country (čl. 1.7a). -/
  foreignCourt : Bool
  /-- Convicted of genocide, crimes against humanity or war crimes by any court (čl. 1.7b). -/
  convicted : Bool
  /-- Judicial proceedings for war crimes have been started against the person and are pending (Ustav čl. 99). -/
  proceedingsPending : Bool
  /-- Holds a post of čl. 1.8 st. 1 (judge, prosecutor, police officer, civil servant …) and has not resigned from it. -/
  barredPost : Bool
  deriving Repr, DecidableEq

/-- Whether the person is elected. -/
inductive Conduct where
  | elected
  | notElected
  deriving Repr, DecidableEq

def electionLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, \
32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article := article }

def cantonConstitution : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .constitution, act := "Ustav Zeničko-dobojskog kantona"
    gazette := "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04"
    article := "čl. 99" }

def fbihConstitution : Source :=
  { jurisdiction := .fbih, rank := .constitution, act := "Ustav Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 1/94, 13/97, 16/02, 22/02, 52/02, 60/02, 63/03, 9/04, 20/04, 33/04, 71/05, \
72/05, 88/08"
    article := "čl. V.5 st. 5" }

/-- Izborni zakon čl. 1.4 st. 1: "Svaki državljanin Bosne i Hercegovine sa navršenih osamnaest (18) godina života ima pravo da glasa
i da bude biran …, u skladu s odredbama ovog zakona", if on the voter roll (st. 2) and a candidate under čl. 4.2. What the law takes
out of the right stands as exceptions. It gives way only to its own provisions ('ovog zakona'), so no `yields` is set. The
exclusions of čl. 20.9a ended on 31. 12. 2007. -/
def mayBeElected : Norm Situation Conduct :=
  { source := electionLaw "čl. 1.4 st. 1"
    scope := fun s => s.office = .deputyInAssembly ∧ s.citizenOfBiH = true ∧ 18 ≤ s.age ∧ s.onVoterRoll = true ∧
      s.oneCandidacy = true
    exceptions :=
      [ { source := electionLaw "čl. 1.6 st. 1", holds := fun s => s.icty = true },
        { source := electionLaw "čl. 1.7", holds := fun s => s.domesticCourt = true },
        { source := electionLaw "čl. 1.7a", holds := fun s => s.foreignCourt = true },
        { source := electionLaw "čl. 1.7b", holds := fun s => s.convicted = true },
        { source := electionLaw "čl. 1.8 st. 1", holds := fun s => s.barredPost = true } ]
    deontic := .permission fun _ c => c = .elected }

/-- Ustav FBiH čl. V.5 st. 5: "Svaki birač može biti biran za kantonalnog poslanika." Čl. IX.4 st. 3 bars whoever serves a sentence of
the ICTY, or is accused by it and does not appear (added after the comparison, MH-2507). -/
def everyVoter : Norm Situation Conduct :=
  { source := fbihConstitution
    scope := fun s => s.office = .deputyInAssembly ∧ s.citizenOfBiH = true ∧ 18 ≤ s.age ∧ s.onVoterRoll = true
    exceptions := [{ source := { fbihConstitution with article := "čl. IX.4 st. 3" }, holds := fun s => s.icty = true }]
    deontic := .permission fun _ c => c = .elected }

/-- Ustav kantona čl. 99: "Na javne dužnosti u Kantonu ne mogu se birati osobe osuđene za ratne zločine ili one protiv kojih je
pokrenut sudski postupak zbog ratnih zločina, odnosno za djela koja ih čine moralno nepodobnim za vršenje tih dužnosti." A deputy
holds a public office of the canton. The last words, on acts that make a person morally unfit, add further cases for a body to
judge; they are not modelled, and the war-crimes limb does not depend on them. The article stands among the transitional
provisions, but nothing in it or in the amendments limits it in time. -/
def notToPublicOffice : Norm Situation Conduct :=
  { source := cantonConstitution
    scope := fun s => s.office ≠ .elsewhere ∧ (s.convicted = true ∨ s.proceedingsPending = true)
    deontic := .duty fun _ c => c = .notElected }

/-- A 50-year-old voter of the canton stands for its Assembly. The person is on trial for war crimes before the Court of BiH and
attends every hearing. -/
def witness : Situation :=
  { office := .deputyInAssembly, citizenOfBiH := true, age := 50, onVoterRoll := true, oneCandidacy := true, icty := false
    domesticCourt := false, foreignCourt := false, convicted := false, proceedingsPending := true, barredPost := false }

theorem right_applies : mayBeElected.applies witness :=
  ⟨⟨rfl, rfl, by decide, rfl, rfl⟩, by simp [mayBeElected, witness]⟩

theorem bar_applies : notToPublicOffice.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inr rfl⟩

/-- **BIH-3507.** The election law allows the accused to be elected; the canton's constitution forbids it. -/
theorem conflict : GenuineConflict mayBeElected notToPublicOffice :=
  ⟨witness, ⟨right_applies, bar_applies, .elected, rfl, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The FBiH Constitution allows it too. -/
theorem conflict_fbih : GenuineConflict everyVoter notToPublicOffice :=
  ⟨witness, ⟨⟨⟨rfl, rfl, by decide, rfl⟩, by simp [everyVoter, witness]⟩, bar_applies, .elected, rfl, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: once convicted the person is barred by the election law as well (čl. 1.7b), and nothing collides. -/
theorem no_conflict_once_convicted (s : Situation) (h : s.convicted = true) :
    ¬ GenuineConflictAt mayBeElected notToPublicOffice s :=
  not_genuine_of_defeated (Or.inl ⟨{ source := electionLaw "čl. 1.7b", holds := fun s => s.convicted = true },
    by simp [mayBeElected], h⟩)

/-- Control: without proceedings or a conviction the canton's bar does not apply. -/
theorem no_conflict_without_proceedings (s : Situation) (hc : s.convicted = false) (hp : s.proceedingsPending = false) :
    ¬ GenuineConflictAt mayBeElected notToPublicOffice s := by
  intro hg
  have h := hg.1.2.1.1.2
  simp [hc, hp] at h

end BihLaw.Findings.Bih3507CrossCheck
