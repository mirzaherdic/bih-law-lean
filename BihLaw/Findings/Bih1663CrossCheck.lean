import BihLaw.Defeasible

/-!
# BIH-1663, cross-check (MH-1501)

Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10,
111/12, 20/17), čl. 54 st. 1 against st. 2. Written from the claim and the corpus text, before the first module was
opened.

**'Do 15 godina' includes 15.** The act itself counts so: čl. 40 has the bands 'do 10 godina', 'od 11 do 30 godina' and
'preko 30 godina', which leave 10 and 30 to the bands that end with 'do'. `no_collision_if_do_excludes` shows what the
finding rests on.

**Two lengths of service.** St. 1 counts all 'penzijski staž'; st. 2 only the one earned 'kao službenici sudske policije i
zatvorski policajci - stražari'. The second is never longer than the first, so both paragraphs govern only a person whose
whole pensionable service, exactly 15 years, was in the two services.
-/

namespace BihLaw.Findings.Bih1663CrossCheck

open BihLaw

/-- A person dismissed from a post in an organ of the Federation. -/
structure Situation where
  /-- 'službenik sudske policije' or 'zatvorski policajac – stražar' (čl. 2 tač. 9 and 10) -/
  courtOrPrisonOfficer : Bool
  /-- 'otpust zbog viška … u skladu sa zakonom' -/
  lawfullyDismissedAsSurplus : Bool
  /-- all pensionable service, in months -/
  totalMonths : Nat
  /-- the part of it earned as court police officer or prison guard, in months -/
  serviceMonths : Nat
  /-- the income census of čl. 42 bars this allowance -/
  censusBars : Bool

/-- The severance paid, as a number of the monthly salaries the person received when declared surplus. -/
abbrev Severance := Nat

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17"
    article := article }

/-- Čl. 42 st. 1: 'Za korisnike naknada po ovom zakonu, oporezive naknade, osim plaće, uvjetovane su prihodovnim
cenzusom.' It would bar either sum alike. -/
def census : Exception Situation :=
  { source := src "čl. 42 st. 1", holds := fun s => s.censusBars = true }

/-- Čl. 54 st. 1: 'U slučaju otpusta zbog viška službenika sudske policije i zatvorskih policajaca – stražara u skladu sa
zakonom, otpušteni službenik sudske policije i zatvorski policajac – stražar koji ima do 15 godina penzijskog staža ima
pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kad je proglašen viškom, obračunate za period od
pet mjeseci.' -/
def fiveSalaries : Norm Situation Severance :=
  { source := src "čl. 54 st. 1"
    enacted := 20100730
    scope := fun s => s.courtOrPrisonOfficer = true ∧ s.lawfullyDismissedAsSurplus = true ∧ s.totalMonths ≤ 15 * 12
    exceptions := [census]
    deontic := .duty fun _ c => c = 5 }

/-- Čl. 54 st. 2: 'Otpremnina iz stava 1. ovog člana iznosi 10 mjesečnih plaća za službenike sudske policije i zatvorske
policajce - stražare koji imaju najmanje 15 godina penzijskog staža kao službenici sudske policije i zatvorski policajci -
stražari.' 'Otpremnina iz stava 1.' brings in the dismissal as surplus. It cannot bring in 'do 15 godina' as well: the
paragraph would then reach nobody but the person with exactly 15 years. It does not say 'izuzetno od stava 1.'. -/
def tenSalaries : Norm Situation Severance :=
  { source := src "čl. 54 st. 2"
    enacted := 20100730
    scope := fun s => s.courtOrPrisonOfficer = true ∧ s.lawfullyDismissedAsSurplus = true ∧ 15 * 12 ≤ s.serviceMonths
    exceptions := [census]
    deontic := .duty fun _ c => c = 10 }

/-- Exactly 15 years, all of them as a court police officer. -/
def witness : Situation := ⟨true, true, 180, 180, false⟩

/-- The witness is a possible person: the part is not longer than the whole. -/
theorem witness_possible : witness.serviceMonths ≤ witness.totalMonths := Nat.le_refl _

theorem not_barred {s : Situation} (h : s.censusBars = false) : ∀ e ∈ [census], ¬ e.holds s := by
  intro e he hh
  simp only [List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (h.symm.trans hh)

/-- Neither paragraph is the narrower: 10 years fall under st. 1 only, 20 years under st. 2 only. -/
theorem unsettled : ¬ Settled fiveSalaries tenSalaries ∧ ¬ Settled tenSalaries fiveSalaries :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨true, true, 120, 120, false⟩) (by simp [fiveSalaries]) (by simp [tenSalaries]))
    (not_moreSpecific_of (t := ⟨true, true, 240, 240, false⟩) (by simp [tenSalaries]) (by simp [fiveSalaries]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- **The conflict.** A court police officer is dismissed as surplus with exactly 15 years of pensionable service, all in
the court police. 'Do 15 godina' gives five monthly salaries, 'najmanje 15 godina' ten. -/
theorem conflict : GenuineConflict fiveSalaries tenSalaries :=
  ⟨witness,
    ⟨⟨by simp [fiveSalaries, witness], not_barred rfl⟩, ⟨by simp [tenSalaries, witness], not_barred rfl⟩,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled⟩

/-- The two meet at exactly 15 years and nowhere else. -/
theorem only_at_fifteen {s : Situation} (hp : s.serviceMonths ≤ s.totalMonths)
    (h : Collide fiveSalaries tenSalaries s) : s.totalMonths = 180 ∧ s.serviceMonths = 180 := by
  have h1 : s.totalMonths ≤ 15 * 12 := h.1.1.2.2
  have h2 : 15 * 12 ≤ s.serviceMonths := h.2.1.1.2.2
  omega

/-- St. 1 with 'do 15' read as 'less than 15'. -/
def fiveSalariesBelow : Norm Situation Severance :=
  { fiveSalaries with
    scope := fun s => s.courtOrPrisonOfficer = true ∧ s.lawfullyDismissedAsSurplus = true ∧ s.totalMonths < 15 * 12 }

/-- Control: on that reading, which čl. 40 speaks against, nobody falls under both. -/
theorem no_collision_if_do_excludes {s : Situation} (hp : s.serviceMonths ≤ s.totalMonths) :
    ¬ Collide fiveSalariesBelow tenSalaries s := by
  intro h
  have h1 : s.totalMonths < 15 * 12 := h.1.1.2.2
  have h2 : 15 * 12 ≤ s.serviceMonths := h.2.1.1.2.2
  omega

end BihLaw.Findings.Bih1663CrossCheck
