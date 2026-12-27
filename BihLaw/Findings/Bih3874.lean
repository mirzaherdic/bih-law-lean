import BihLaw.Defeasible

/-!
# BIH-3874: limitation of a misdemeanour with a small fine and a longer prison term: one year (RS Zakon o prekršajima čl. 99 st. 1 tač. 1) vs two years (tač. 2)

Formalized in MH-2594. Act: Zakon o prekršajima Republike Srpske (63/14, 110/16, 100/17, 90/23), consolidated by hand in `corpus/`; čl. 99 st. 1 was never amended.

* Čl. 99 st. 1: 'Prekršajni postupak ne može se pokrenuti ni voditi:
  1) za prekršaje za koje je propisana novčana kazna do 3.000 KM ili kazna zatvora u trajanju do 15 dana, kada protekne godinu dana od dana kada je prekršaj izvršen i
  2) za prekršaje za koje je propisana novčana kazna veća od 3.000 KM ili kazna zatvora u trajanju dužem od 15 dana, kada proteknu dvije godine od dana kada je prekršaj izvršen.'
* Čl. 99 st. 2: 'Za poreske, carinske i finansijske prekršaje Zakonom se mogu odrediti duži rokovi …'
* Čl. 39 st. 1: 'Za prekršaj se može propisati kazna zatvora ili novčana kazna, koje se mogu izreći i zajedno.' Čl. 42 st. 1: prison from ten to 60 days; st. 2: only for some misdemeanours, among them domestic violence.

**What tač. 2 says before two years are over.** By its words st. 1 only forbids, and whoever stops after one year breaks neither point (`no_conflict_if_both_only_forbid`). Read here: a limitation period also says until when proceedings
may still be started and conducted; else tač. 2 would say nothing for this misdemeanour. An inference.

**Which penalty decides.** Both points join the fine and the prison term with 'ili', and the act has no rule for a misdemeanour with both. The RS Krivični zakonik has one (čl. 95 st. 2: 'Ako je za krivično djelo propisano više
kazni, rok zastarjelosti se određuje prema najtežoj propisanoj kazni.'), but the misdemeanour law does not refer to it. If the heavier penalty decided, tač. 2 alone would apply (`no_conflict_if_heavier_decides`).

A penalty laid down as a range is measured by its upper end. Čl. 99 st. 3 (responsible persons) does not matter: they cannot be sent to prison (čl. 39 st. 2).
**Priority.** One act, no clause; the conditions cross.
-/

namespace BihLaw.Findings.Bih3874

/-- A misdemeanour of a natural person and the time since it was done. -/
structure Case where
  /-- upper end of the fine prescribed, in KM -/
  fine : Option Nat
  /-- upper end of the prison term prescribed, in days -/
  prison : Option Nat
  /-- full months since the misdemeanour -/
  months : Nat
  /-- another law sets a longer period under čl. 99 st. 2 -/
  longerBySt2 : Bool
  deriving Repr, DecidableEq

/-- What the authorised body or the court does. -/
inductive Step where
  | proceeds
  | stops
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- 'propisana novčana kazna do 3.000 KM ili kazna zatvora u trajanju do 15 dana' -/
def Lighter (c : Case) : Prop := (∃ f, c.fine = some f ∧ f ≤ 3000) ∨ ∃ d, c.prison = some d ∧ d ≤ 15

/-- 'propisana novčana kazna veća od 3.000 KM ili kazna zatvora u trajanju dužem od 15 dana' -/
def Graver (c : Case) : Prop := (∃ f, c.fine = some f ∧ 3000 < f) ∨ ∃ d, c.prison = some d ∧ 15 < d

def specialPeriod : Exception Case := { source := src "čl. 99 st. 2", holds := fun c => c.longerBySt2 = true }

/-- Čl. 99 st. 1 tač. 1 (quoted above). Exception: st. 2. Compliant: no proceedings once a year has passed. -/
def oneYear : Norm Case Step :=
  { source := src "čl. 99 st. 1 tač. 1"
    scope := Lighter
    exceptions := [specialPeriod]
    deontic := .duty fun c a => 12 ≤ c.months → a = .stops }

/-- Čl. 99 st. 1 tač. 2 (quoted above), as the period in which proceedings may still run. Exception: st. 2. Allowed: proceeding until two years have passed. -/
def twoYears : Norm Case Step :=
  { source := src "čl. 99 st. 1 tač. 2"
    scope := Graver
    exceptions := [specialPeriod]
    deontic := .permission fun c a => c.months < 24 ∧ a = .proceeds }

/-- A fine of up to 1.500 KM or prison of up to 30 days; 18 months have passed. -/
def witness : Case := { fine := some 1500, prison := some 30, months := 18, longerBySt2 := false }

theorem no_special {c : Case} (h : c.longerBySt2 = false) : ∀ e ∈ [specialPeriod], ¬ e.holds c := by
  intro e he h'
  cases he with
  | head => exact Bool.noConfusion (h.symm.trans h')
  | tail _ he => cases he

theorem unsettled : ¬ Settled twoYears oneYear ∧ ¬ Settled oneYear twoYears := by
  refine unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ⟨some 5000, none, 18, false⟩) (Or.inl ⟨5000, rfl, by decide⟩) ?_)
    (not_moreSpecific_of (t := ⟨some 1500, none, 18, false⟩) (Or.inl ⟨1500, rfl, by decide⟩) ?_)
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    cases h with
    | inl h => obtain ⟨f, hf, hl⟩ := h; cases hf; exact absurd hl (by decide)
    | inr h => obtain ⟨d, hd, _⟩ := h; cases hd
  · intro h
    cases h with
    | inl h => obtain ⟨f, hf, hl⟩ := h; cases hf; exact absurd hl (by decide)
    | inr h => obtain ⟨d, hd, _⟩ := h; cases hd

/-- The witness in words: a misdemeanour for which a law prescribes a fine of up to 1.500 KM or prison of up to 30 days, 18 months after the act. By its fine it falls under tač. 1 and the proceedings are barred; by its prison term it
falls under tač. 2, whose period still runs. -/
theorem conflict : GenuineConflict twoYears oneYear :=
  ⟨witness,
   ⟨⟨Or.inr ⟨30, rfl, by decide⟩, no_special rfl⟩, ⟨Or.inl ⟨1500, rfl, by decide⟩, no_special rfl⟩,
    .proceeds, ⟨by decide, rfl⟩, fun h => Step.noConfusion (h (by decide))⟩,
   unsettled⟩

/-- The other way round: a fine of up to 5.000 KM and prison of up to 15 days. -/
theorem conflict_large_fine : GenuineConflict twoYears oneYear :=
  ⟨⟨some 5000, some 15, 18, false⟩,
   ⟨⟨Or.inl ⟨5000, rfl, by decide⟩, no_special rfl⟩, ⟨Or.inr ⟨15, rfl, by decide⟩, no_special rfl⟩,
    .proceeds, ⟨by decide, rfl⟩, fun h => Step.noConfusion (h (by decide))⟩,
   unsettled⟩

/-! ## Controls -/

/-- Tač. 2 as a ban only. -/
def twoYearsBan : Norm Case Step := { twoYears with deontic := .duty fun c a => 24 ≤ c.months → a = .stops }

/-- If both points only forbid, stopping keeps both. -/
theorem no_conflict_if_both_only_forbid : ¬ GenuineConflict twoYearsBan oneYear :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h .stops ⟨fun _ => rfl, fun _ => rfl⟩

/-- Tač. 1 on the reading that the heavier penalty decides: it leaves the cases of tač. 2. -/
def oneYearIfHeavierDecides : Norm Case Step :=
  { oneYear with exceptions := [specialPeriod, { source := src "čl. 99 st. 1 tač. 2", holds := Graver }] }

theorem no_conflict_if_heavier_decides : ¬ GenuineConflict twoYears oneYearIfHeavierDecides :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) ha.1

/-- A misdemeanour with a fine only never falls under both points. -/
theorem no_collision_fine_only (c : Case) (h : c.prison = none) : ¬ Collide twoYears oneYear c := by
  intro ⟨ha, hb, _⟩
  cases ha.1 with
  | inr h1 => obtain ⟨d, hd, _⟩ := h1; rw [h] at hd; cases hd
  | inl h1 =>
    cases hb.1 with
    | inr h2 => obtain ⟨d, hd, _⟩ := h2; rw [h] at hd; cases hd
    | inl h2 =>
      obtain ⟨f, hf, hl⟩ := h1
      obtain ⟨g, hg, hk⟩ := h2
      rw [hf] at hg
      cases hg
      exact Nat.lt_irrefl _ (Nat.lt_of_lt_of_le hl hk)

end BihLaw.Findings.Bih3874
