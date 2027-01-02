import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Temporal

/-!
# BIH-3238: night work and work on state holidays of a Srednjobosanski kanton police officer: 35% (KU čl. 38 st. 1 a, b) vs 15% to 20% (ZPN čl. 17 st. 3)

Formalized in MH-2239.

Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 7/25; "KU"):
* čl. 38 st. 1: 'Osnovna plata policijskog službenika koji radi pod posebnim uvjetima rada uvećat će se: a) 35% za rad noću između 22 i 07 sati b) 35% za rad državnim praznikom'.
* čl. 74: 'na period od 1 (jedne) godine', then 'još 90 dana'; čl. 80: 'primjenjivat će se od 01. 05. 2025.godine'.

Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26; "ZPN"):
* čl. 2 tač. g: '"noćni rad" je rad između 22 sata uvečer i 7 sati ujutro'.
* čl. 17 st. 3: 'Osnovna plaća policijskoga službenika uvećava se za iznos od 15% do 20% za noćni rad i rad u vrijeme državnih praznika.' St. 4: the minister's rulebook regulates it.
* čl. 17 st. 5, inserted by 8/26 čl. 3, in force on 4 August 2026: 'Izuzetno od stava (3) ovog člana, visina uvećanja plate može se utvrditi u većem iznosu uredbom Vlade Kantona, u
  skladu s Kolektivnim ugovorom, s tim da ne može biti niža od iznosa utvrđenog ovim Zakonom.'

**Two periods.** From 1 May 2025 to 29 July 2026 KU applied by its own terms and čl. 17 had no st. 5: no act below the law could go above 20%. `conflict` has its witness there and needs
neither the late extension of KU (BIH-3249) nor a reading of st. 5. From 4 August 2026 a Government decree may set more. The decree 13/26 sets no figure (čl. 3 st. 2 sends the matter to
the minister's rulebook under st. 4); the Government's consent to KU is no decree. `conflict_after_8_26` takes as hypotheses what it then rests on.

**Priority.** An agreement regulates rights 'u skladu sa zakonom i drugim propisima' (FBiH Zakon o radu čl. 141 st. 1), so KU stands below ZPN. Čl. 97 of the police officials
law lets agreements in where *that* law does not provide otherwise and does not speak of ZPN. KU čl. 5 st. 3 ('Ako je neko pravo iz radnog odnosa različito uređeno Zakonom o radu F BiH ili drugim
zakonima koji definišu radno-pravne odnose, ovim Ugovorom, … primjenjuje se za policijskog službenika povoljnije pravo') is encoded as `overrides`; it stands in the lower act and has no
effect across ranks (`docs/method/conflicts--pay-and-collective-agreements.md`, MH-1070).

**15% to 20% is no minimum.** The law writes both ends, and st. 5 would be needless if the upper one did not bind. ZPN čl. 33 fines the minister 'ako odredi naknade protivno članovima od 14. do 28. ovoga zakona', and where the law means a minimum it says so (čl. 6 st. 3 'ne može biti manja od',
čl. 17 st. 5 'ne može biti niža od'). The other reading is a control.

Modelling choices.
* Situation: a shift within regular hours (overtime has its own rules, KU čl. 38 st. 1 c, d), on one ground only; whether the two rates add up when a holiday is worked by night, no text says.
* Conduct: the rate the ministry pays, in basis points of the basic salary.
-/

namespace BihLaw.Findings.Bih3238

open BihLaw

set_option maxRecDepth 8000

/-- The ground of the increase. -/
inductive Ground where
  | night
  | stateHoliday
  deriving DecidableEq, Repr

/-- A police officer's shift within regular hours, on one of the two grounds. -/
structure Shift where
  day : Date
  ground : Ground
  /-- the rate a decree of the Government sets for this work (ZPN čl. 17 st. 5), if one does, in basis points -/
  decreeRate : Option Nat
  deriving Repr

def kuSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
    act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 7/25", article }

def zpnSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 11/11, 5/14, 6/19, 8/26", article }

/-- KU čl. 80: applied from 1 May 2025. -/
def kuFrom : Date := { year := 2025, month := 5, day := 1 }

/-- KU čl. 74: one year and 90 more days, so to 29 July 2026 (`kuTo_eq`). -/
def kuTo : Date := { year := 2026, month := 7, day := 29 }

theorem kuTo_eq : ({ year := 2026, month := 4, day := 30 } : Date).addDays 90 = kuTo := by decide

/-- Whether the agreement of 14 July 2026 (8/26) gives KU force again from 1 August 2026, as a new agreement with the old text. As a mere extension it came too late
(FBiH Zakon o radu čl. 140 st. 3, 4); BIH-3249. -/
def newAgreement : OpenTerm Shift :=
  { term := "produžava se važenje Kolektivnog ugovora"
    source := { jurisdiction := .canton "Srednjobosanski", rank := .bylaw,
                act := "Sporazum o produženju važenja Kolektivnog ugovora za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
                gazette := "Službene novine Srednjobosanskog kantona 8/26", article := "čl. 1" }
    decidedBy := "the competent court in a dispute on the application of the agreement (KU čl. 77, Zakon o radu čl. 149)"
    why := "the act calls itself an extension, but the parties may conclude a new agreement at any time and no text says whether an extension agreed too late counts as one" }

def extFrom : Date := { year := 2026, month := 8, day := 1 }
/-- 'do 31. srpnja 2027.' (Croatian edition; the Bosnian one prints 2026, before the first day). -/
def extTo : Date := { year := 2027, month := 7, day := 31 }

/-- 8/26, the act that inserted st. 5, in force. -/
def st5From : Date := { year := 2026, month := 8, day := 4 }

/-- KU čl. 38 st. 1 tač. a, b (quoted above). Condition: the shift falls in the time KU applies. Compliant: 35%. -/
def agreement : Norm Shift Nat :=
  { source := kuSource "čl. 38 st. 1 tač. a, b"
    scope := fun s => (kuFrom ≤ s.day ∧ s.day ≤ kuTo) ∨ (extFrom ≤ s.day ∧ s.day ≤ extTo ∧ newAgreement.Holds s)
    overrides := fun src => src.rank = .law
    deontic := .duty fun _ rate => rate = 3500 }

/-- ZPN čl. 17 st. 3 (quoted above), for night work and work on state holidays alike. Exception: st. 5, from 4 August 2026, where a decree sets more. Compliant: 15% to 20%. -/
def law : Norm Shift Nat :=
  { source := zpnSource "čl. 17 st. 3"
    scope := fun _ => True
    exceptions := [{ source := zpnSource "čl. 17 st. 5", holds := fun s => st5From ≤ s.day ∧ ∃ r, s.decreeRate = some r ∧ 2000 < r }]
    deontic := .duty fun _ rate => 1500 ≤ rate ∧ rate ≤ 2000 }

theorem unsettled : ¬ Settled agreement law ∧ ¬ Settled law agreement :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem clash (s : Shift) : Deontic.Clash agreement.deontic law.deontic s := by
  intro rate ⟨h₁, h₂⟩
  have h₁ : rate = 3500 := h₁
  have h₂ : 1500 ≤ rate ∧ rate ≤ 2000 := h₂
  omega

/-- A night shift on 15 March 2026; no decree sets a rate. -/
def witness : Shift := { day := { year := 2026, month := 3, day := 15 }, ground := .night, decreeRate := none }

theorem law_applies {s : Shift} (h : ¬ (st5From ≤ s.day ∧ ∃ r, s.decreeRate = some r ∧ 2000 < r)) : law.applies s :=
  ⟨trivial, fun e he => by cases List.mem_singleton.1 he; exact h⟩

/-- Every shift in KU's own time, by night or on a holiday and whatever a decree said: čl. 17 had no st. 5 yet. -/
theorem collide_in_term (s : Shift) (h₁ : kuFrom ≤ s.day) (h₂ : s.day ≤ kuTo) : Collide agreement law s :=
  ⟨Norm.applies_of_no_exceptions rfl (Or.inl ⟨h₁, h₂⟩),
    law_applies fun h => absurd (show st5From ≤ kuTo from Nat.le_trans h.1 h₂) (by decide), clash s⟩

/-- An officer works a night shift on 15 March 2026, in the year of KU. KU has the basic salary raised by 35%, the law by 15% to 20%, then without any clause for more. No rate honours both;
KU stands below the law, and no reconciling rule decides. -/
theorem conflict : GenuineConflict agreement law :=
  ⟨witness, collide_in_term _ (by decide) (by decide), unsettled⟩

/-- The rule to apply is the law's: it is the higher one. -/
theorem law_prevails : Prevails law agreement witness :=
  (superior_beats_posterior (a := law) (b := agreement) (s := witness) rfl (by decide) (fun h => h) (fun h => h)
    (collide_in_term witness (by decide) (by decide)).2.1 (collide_in_term witness (by decide) (by decide)).1).2

/-- A night shift on 1 December 2026, under st. 5; the decree 13/26 sets no rate. -/
def later : Shift := { day := { year := 2026, month := 12, day := 1 }, ground := .night, decreeRate := none }

/-- The same under the law as amended, if the late extension of KU counts as a new agreement (BIH-3249). -/
theorem conflict_after_8_26 (h : newAgreement.Holds later) : GenuineConflict agreement law :=
  ⟨later, ⟨Norm.applies_of_no_exceptions rfl (Or.inr ⟨by decide, by decide, h⟩), law_applies (fun h => by obtain ⟨_, r, hr, _⟩ := h; cases hr), clash _⟩, unsettled⟩

/-- Control: once a decree sets the 35% under st. 5 (or the Government's consent to KU is taken for one), nothing collides. -/
theorem no_collision_if_decree (s : Shift) (h : st5From ≤ s.day) (hr : s.decreeRate = some 3500) : ¬ Collide agreement law s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h, 3500, hr, by decide⟩

/-- ZPN čl. 17 st. 3 read as a minimum only. -/
def lawMinimum : Norm Shift Nat := { law with deontic := .duty fun _ rate => 1500 ≤ rate }

/-- Control: on that reading, not taken, nothing collides. -/
theorem compatible_if_minimum (s : Shift) : ¬ Collide agreement lawMinimum s :=
  fun hc => hc.2.2 3500 ⟨rfl, show 1500 ≤ 3500 by decide⟩

end BihLaw.Findings.Bih3238
