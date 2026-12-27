import BihLaw.Defeasible

/-!
# BIH-3703 (rejected): a child born in the mother's new marriage 270 to 300 days after the previous one ended (RS Porodični zakon čl. 127)

Porodični zakon (Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25). Formalized in MH-2458.

* Čl. 127 st. 2: 'Ocem djeteta rođenog u braku ili u periodu do 300 dana po prestanku braka smatra se muž majke djeteta.'
* Čl. 127 st. 4: 'Ako je dijete rođeno u kasnijem braku majke, ali prije isteka roka od 270 dana po prestanku njenog prethodnog braka, ocem će se smatrati muž majke iz prethodnog braka, osim
  ako muž majke iz kasnijeg braka sa njenim pristankom prizna dijete za svoje.'
* Čl. 127 st. 5: 'Ako bračni supružnik majke iz kasnijeg braka ospori svoje očinstvo, ocem djeteta smatra se muž majke iz prethodnog braka.'

**St. 4 and 5 divide the births in a later marriage between the two husbands.** St. 4 gives those of the first 270 days to the former husband, by way of exception ('ali prije isteka'), so the
others are left to the present husband. If the former husband's presumption of st. 2 went on until day 300 beside a later marriage, the limit of 270 days would decide nothing. St. 5
confirms it: the present husband can contest 'svoje očinstvo' only where he counts as the father, and it is then, and only then, that the former husband takes his place. So a birth in a later
marriage is an exception of the 300 days wherever st. 4 or 5 does not call the former husband. With it nobody has two fathers (`no_collision`) and up to day 300 nobody is without one
(`one_father`).

This is an inference (st. 4 a contrario), not a clause. The two limbs of st. 2 read alone would collide (`conflict_if_alone`).

'Prije isteka roka od 270 dana' is read as up to and including day 270; the result does not depend on it.
-/

namespace BihLaw.Findings.Bih3703

def pz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Porodični zakon",
    gazette := "Službeni glasnik Republike Srpske 17/23, 27/24, 59/24, 20/25, 61/25", article }

/-- A birth after the mother's marriage has ended. -/
structure Birth where
  /-- days since that marriage ended -/
  days : Nat
  /-- the mother has married again and the child is born in that marriage -/
  laterMarriage : Bool
  /-- the present husband recognised the child with her consent (st. 4) -/
  recognised : Bool
  /-- the present husband has successfully contested his paternity (st. 5) -/
  contested : Bool

inductive Husband where
  | former
  | present
  deriving DecidableEq

/-- St. 4 or 5 gives a child born in the later marriage to the former husband. -/
def ToFormer (s : Birth) : Prop := (s.days ≤ 270 ∧ s.recognised = false) ∨ s.contested = true

/-- St. 2, 'rođenog u braku': the father to be entered is the present husband. Exceptions: st. 4 and 5. -/
def present : Norm Birth Husband :=
  { source := pz "čl. 127 st. 2", scope := fun s => s.laterMarriage = true
    exceptions := [{ source := pz "čl. 127 st. 4 i 5", holds := ToFormer }]
    deontic := .duty fun _ c => c = .present }

/-- St. 2, 'u periodu do 300 dana po prestanku braka', by its words alone: the former husband. -/
def formerAlone : Norm Birth Husband :=
  { source := pz "čl. 127 st. 2", scope := fun s => s.days ≤ 300, deontic := .duty fun _ c => c = .former }

/-- The same with the exception that follows from st. 4 and 5: a birth in a later marriage which they do not give to the former husband. -/
def former : Norm Birth Husband :=
  { formerAlone with exceptions := [{ source := pz "čl. 127 st. 4 i 5", holds := fun s => s.laterMarriage = true ∧ ¬ ToFormer s }] }

theorem no_collision (s : Birth) : ¬ Collide present former s := by
  intro ⟨ha, hb, _⟩
  have h1 : ¬ ToFormer s := ha.2 _ (List.mem_singleton.2 rfl)
  exact hb.2 _ (List.mem_singleton.2 rfl) ⟨ha.1, h1⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict present former := fun ⟨s, h⟩ => no_collision s h.1

/-- Up to day 300 one of the two always applies. -/
theorem one_father (s : Birth) (h : s.days ≤ 300) : present.applies s ∨ former.applies s := by
  by_cases hl : s.laterMarriage = true ∧ ¬ ToFormer s
  · refine Or.inl ⟨hl.1, fun e he hh => ?_⟩
    rw [List.mem_singleton.1 he] at hh
    exact hl.2 hh
  · refine Or.inr ⟨h, fun e he hh => ?_⟩
    rw [List.mem_singleton.1 he] at hh
    exact hl hh

/-! ## The reading not taken -/

/-- Day 285 in the new marriage, nothing recognised or contested. -/
def witness : Birth := ⟨285, true, false, false⟩

theorem witness_not_former : ¬ ToFormer witness := fun h =>
  h.elim (fun h => absurd h.1 (by decide)) (fun h => Bool.noConfusion h)

/-- The two limbs of st. 2 read alone would name two fathers for that child, and neither is the narrower. -/
theorem conflict_if_alone : GenuineConflict present formerAlone := by
  refine ⟨witness, ⟨⟨rfl, fun e he h => ?_⟩, Norm.applies_of_no_exceptions rfl (show 285 ≤ 300 by decide), fun c hc => ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨400, true, false, false⟩) rfl (fun h => absurd (show 400 ≤ 300 from h) (by decide)))
      (not_moreSpecific_of (t := ⟨100, false, false, false⟩) (show 100 ≤ 300 by decide) (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · rw [List.mem_singleton.1 he] at h
    exact witness_not_former h
  · exact Husband.noConfusion (hc.1.symm.trans hc.2)

end BihLaw.Findings.Bih3703
