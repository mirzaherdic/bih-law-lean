import BihLaw.Defeasible

/-!
# BIH-3717, second formalization (MH-2542)

Written from the claim and the articles alone. Zakon o radu u Kantonu Sarajevo čl. 6 st. 1 gives a worker exposed to harmful effects 30 to
45 working days of annual leave; the federal Zakon o radu čl. 47 st. 1 has at most 30, and more only where a collective agreement provides it.

Readings, each with a control:

* **"Najduže 30 radnih dana" is a limit**, not only a description: the next sentence allows more "izuzetno … ukoliko je to uređeno
  kolektivnim ugovorom". If it bound nobody, nothing would collide: `no_collision_if_limit_binds_nobody`.
* **A cantonal law is not "drugi zakon" of čl. 1** of the federal law ("ako drugim zakonom ili međunarodnim ugovorom nije drugačije
  određeno"). That law calls cantonal rules "propis kantona" where it makes room for them (čl. 33, 40 st. 1, 53 st. 6, 63 st. 1, 81), does
  not do so in čl. 47, and orders the cantons to align their rules with it (čl. 181). An inference; on the other reading the federal norm
  gives way: `settled_if_cantonal_law_is_another_law`.
* **Čl. 19 st. 2 and 3** (the more favourable right) name the collective agreement, the employer's rulebook and the contract, not a cantonal
  law. A rulebook or contract that gives more is taken out here as an exception, in favour of no conflict; the witness has none.
* **Čl. 180 st. 2** (earlier regulations apply until those "predviđeni za provođenje ovog zakona" are adopted) does not reach čl. 6: the law
  foresees no regulation on the length of leave.
* The cantonal law carries out the federal law 43/99, which 26/16 čl. 183 ended. No text ends the cantonal law; it is read as in force.
-/

namespace BihLaw.Findings.Bih3717CrossCheck

/-- A worker and their annual leave for one calendar year. -/
structure Situation where
  /-- Employed under a contract of employment (federal law čl. 6). -/
  employed : Bool
  /-- The employment is in Kanton Sarajevo (cantonal law čl. 1). -/
  inKantonSarajevo : Bool
  /-- Share of working time, in percent, on jobs where protection at work cannot shield from harmful effects. -/
  harmfulWorkPercent : Nat
  /-- A collective agreement provides for more than 30 working days, by the nature of the job and the conditions of work. -/
  collectiveAgreementGivesMore : Bool
  /-- The employer's rulebook or the contract of employment gives more than 30 working days. -/
  rulebookOrContractGivesMore : Bool
  deriving Repr, DecidableEq

def cantonArt (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o radu u Kantonu Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 19/00", article }

def fedArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu"
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Cantonal law čl. 6 st. 1: "Zaposlenik koji najmanje 30% radnog vremena radi na poslovima na kojima se uz primjenu mjera zaštite na radu
nije moguće zaštititi od štetnih uticaja ima pravo na godišnji odmor u trajanju od najmanje 30, a najviše do 45 radnih dana." The jobs are
listed in st. 2. The conduct is the leave granted, in working days. -/
def cantonalLeave : Norm Situation Nat :=
  { source := cantonArt "čl. 6 st. 1"
    scope := fun s => s.employed = true ∧ s.inKantonSarajevo = true ∧ 30 ≤ s.harmfulWorkPercent
    deontic := .permission fun _ days => 30 ≤ days ∧ days ≤ 45 }

/-- Federal law čl. 47 st. 1, second sentence: "Izuzetno godišnji odmor može da traje i duže od 30 radnih dana, ukoliko je to uređeno
kolektivnim ugovorom, a prema prirodi posla i uvjetima rada." -/
def byAgreement : Exception Situation :=
  { source := fedArt "čl. 47 st. 1", holds := fun s => s.collectiveAgreementGivesMore = true }

/-- Federal law čl. 19 st. 2: "Kolektivnim ugovorom, pravilnikom o radu ili ugovorom o radu mogu se utvrditi povoljnija prava od prava
utvrđenih ovim zakonom." -/
def moreFavourable : Exception Situation :=
  { source := fedArt "čl. 19 st. 2", holds := fun s => s.rulebookOrContractGivesMore = true }

/-- Federal law čl. 47 st. 1, first sentence: "Radnik, za svaku kalendarsku godinu, ima pravo na plaćeni godišnji odmor u trajanju od
najmanje 20 radnih dana, a najduže 30 radnih dana." -/
def federalLimit : Norm Situation Nat :=
  { source := fedArt "čl. 47 st. 1"
    scope := fun s => s.employed = true
    exceptions := [byAgreement, moreFavourable]
    deontic := .duty fun _ days => 20 ≤ days ∧ days ≤ 30 }

/-- A worker in Sarajevo spends half of the working time with carcinogenic substances. No agreement, rulebook or contract gives more than
30 working days. -/
def witness : Situation :=
  { employed := true, inKantonSarajevo := true, harmfulWorkPercent := 50, collectiveAgreementGivesMore := false
    rulebookOrContractGivesMore := false }

/-- Every leave of 31 to 45 working days is allowed by the canton and forbidden by the Federation in the witness situation. -/
theorem collide_at (days : Nat) (h₁ : 31 ≤ days) (h₂ : days ≤ 45) :
    cantonalLeave.applies witness ∧ federalLimit.applies witness ∧ (30 ≤ days ∧ days ≤ 45) ∧ ¬ (20 ≤ days ∧ days ≤ 30) :=
  ⟨⟨by simp [cantonalLeave, witness], by simp [cantonalLeave]⟩,
    ⟨by simp [federalLimit, witness], by simp [federalLimit, byAgreement, moreFavourable, witness]⟩, by omega, by omega⟩

theorem collide : Collide cantonalLeave federalLimit witness :=
  have h := collide_at 45 (by omega) (by omega)
  ⟨h.1, h.2.1, 45, h.2.2.1, h.2.2.2⟩

/-- The worker of `witness` falls under čl. 6 (more than 30 % of the time on such jobs, in the canton) and under čl. 47 (every worker), and
neither exception holds. The canton allows 45 working days, the Federation at most 30. The laws are of two legal orders and no clause
orders them. -/
theorem conflict : GenuineConflict cantonalLeave federalLimit :=
  ⟨witness, collide, unsettled_of_order_ne (by simp [cantonalLeave, federalLimit, cantonArt, fedArt]) (fun h => h) (fun h => h)⟩

/-- Control: where a collective agreement provides for more, nothing collides. -/
theorem no_collision_with_agreement (s : Situation) (h : s.collectiveAgreementGivesMore = true) :
    ¬ Collide cantonalLeave federalLimit s :=
  not_collide_of_defeated_right ⟨byAgreement, by simp [federalLimit], h⟩

/-- Control: exactly 30 working days meet both laws, so as two duties they would not collide; only the days above 30 do. -/
theorem thirty_days_meet_both : (30 ≤ 30 ∧ 30 ≤ 45) ∧ (20 ≤ 30 ∧ 30 ≤ 30) := by omega

/-- Control: čl. 47 read without the upper limit. -/
theorem no_collision_if_limit_binds_nobody (s : Situation) :
    ¬ Collide cantonalLeave { federalLimit with deontic := .duty fun _ days => 20 ≤ days } s := by
  intro ⟨_, _, days, h₁, h₂⟩
  have h₁' : 30 ≤ days ∧ days ≤ 45 := h₁
  have h₂' : ¬ 20 ≤ days := h₂
  omega

/-- Control: if a cantonal law were "drugi zakon" in čl. 1, the federal norm would give way and nothing genuine would remain. -/
theorem settled_if_cantonal_law_is_another_law :
    Settled cantonalLeave { federalLimit with yields := fun src => src.jurisdiction = .canton "Sarajevo" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β <;> simp [PrevailsBy, SameOrder, StateConstitutionOver, cantonalLeave, federalLimit, cantonArt, fedArt] at hp

end BihLaw.Findings.Bih3717CrossCheck
