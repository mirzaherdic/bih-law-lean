import BihLaw.Temporal
import BihLaw.Validity.Generated.FbihOdlukaOUpravljanjuKreditnimRizikomIUtvrdjivanjuOcekivani

/-!
# BihLaw.TemporalPilot

Pilot of `BihLaw.Temporal` (MH-347) on one banking bylaw in `corpus/`: the FBiH **Odluka o upravljanju
kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka** of the Agencija za bankarstvo FBiH
(Službene novine Federacije BiH 100/25; `corpus/fbih/odluka-o-upravljanju-kreditnim-riziko…/`), and the
decision of the same title it replaces (44/19, 37/20, 35/25), which is **not** in `corpus/`.

The dates of 100/25 are not written here: `validityNew` is the `Validity` generated from its `meta.json`
`validity` (MH-358) by `scripts/corpus/validity_lean.py` (MH-368), in
`BihLaw/Validity/Generated/FbihOdlukaOUpravljanjuKreditnimRizikomIUtvrdjivanjuOcekivani.lean`. What the texts
give, and nothing more:

* published 31. 12. 2025: the act list of Službene novine FBiH (`meta.json` `published`, MH-118);
* čl. 37: "Ova odluka stupa na snagu osmog dana od dana objavljivanja u "Službenim novinama Federacije
  BiH", a primjenjuje se od 30.06.2026. godine." Entry into force reckoned as the publication day plus
  eight (the day of publication not counted, as the findings' modules count it), 8. 1. 2026; applied
  from 30. 6. 2026;
* čl. 36 st. 3: "Danom početka primjene ove odluke prestaje da važi Odluka o upravljanju kreditnim
  rizikom i utvrđivanju očekivanih kreditnih gubitaka ("Službene novine Federacije BiH", br. 44/19,
  37/20 i 35/25)." So the old decision's last day of application is 29. 6. 2026; 30. 6. 2026 is the
  first day it no longer applies (half-open windows);
* no act amending or repealing 100/25 in the act lists 2017–2026 (read 2026-12-15, MH-118, MH-321).

The old decision's publication, entry into force and first day of application are **unknown** here: its
text and gazette record were not read. They are open bounds (`OpenTerm`s), so nothing below rests on
them. The norms are not modelled: every theorem holds for **any** provision of either decision, read on
the same date of the situation (the day the bank acts or reports), since čl. 36 keeps no provision of the
old decision for situations after 29. 6. 2026 (no carry-over clause). Čl. 36 st. 2 ("Član 27. stav (5)
ove odluke primjenjuje se za izloženosti koje su restrukturirane nakon 01.01.2018. godine") is a
condition on the exposure's own date, to be written in the scope of čl. 27 st. 5, not a validity bound.

This proves facts about dates, not a finding: nothing is recorded in `findings/findings.json`.
-/

namespace BihLaw.TemporalPilot

open BihLaw

/-- Where the dates of the 100/25 decision are written. -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka",
    gazette := "Službene novine Federacije BiH 100/25", article }

def published : Date := ⟨2025, 12, 31⟩
def appliesFrom : Date := ⟨2026, 6, 30⟩

/-- An unknown date of the replaced decision 44/19, 37/20, 35/25. -/
def gap (S : Type) (what : String) : OpenTerm S :=
  { term := what ++ " Odluke o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka " ++
      "(\"Službene novine Federacije BiH\", br. 44/19, 37/20 i 35/25)",
    source := src "čl. 36 st. 3",
    decidedBy := "the gazette record of Službene novine FBiH 44/19 and that decision's final article",
    why := "source history incomplete: the replaced decision is not in corpus/" }

/-- The 100/25 decision: every provision has these dates (no article sets its own, so the generated module
has no provision group). Generated from `meta.json` `validity`. -/
abbrev validityNew (S : Type) : Validity S :=
  BihLaw.Validity.Generated.FbihOdlukaOUpravljanjuKreditnimRizikomIUtvrdjivanjuOcekivani.act S

/-- The generated dates are the ones read above: published 31. 12. 2025, applied from 30. 6. 2026 by čl. 37,
unrepealed. -/
theorem validityNew_dates (S : Type) :
    (validityNew S).published.date? = some published ∧ (validityNew S).appliesFrom.date? = some appliesFrom ∧
      (validityNew S).ends.date? = none :=
  ⟨rfl, rfl, rfl⟩

/-- The replaced decision: only its end is known, from čl. 36 st. 3 of 100/25. -/
def validityOld (S : Type) : Validity S :=
  { published := .unknown (gap S "dan objavljivanja"),
    inForce := .unknown (gap S "dan stupanja na snagu"),
    appliesFrom := .unknown (gap S "dan početka primjene"),
    ends := .known appliesFrom
      (.text "čl. 36 st. 3 and čl. 37 of 100/25" "Danom početka primjene ove odluke prestaje da važi …") }

/-- The 100/25 decision's dates check: published ≤ in force, applied from a day before any end; and
application does not start before entry into force (not retroactive). Proved in the generated module. -/
theorem new_wellFormed (S : Type) :
    (validityNew S).wellFormed = true ∧ (validityNew S).retroactive = false :=
  ⟨BihLaw.Validity.Generated.FbihOdlukaOUpravljanjuKreditnimRizikomIUtvrdjivanjuOcekivani.act_wellFormed S,
    BihLaw.Validity.Generated.FbihOdlukaOUpravljanjuKreditnimRizikomIUtvrdjivanjuOcekivani.act_not_retroactive S⟩

/-- 'Osmog dana od dana objavljivanja' from 31. 12. 2025 is 8. 1. 2026, across the turn of the year;
as `Norm.enacted` it would be `20260108`. -/
theorem inForce_day : published.addDays 8 = ⟨2026, 1, 8⟩ ∧ (published.addDays 8).key = 20260108 := by
  decide

/-- The generated entry into force is that day ('osmog dana od dana objavljivanja', čl. 37). -/
theorem inForce_generated (S : Type) : (validityNew S).inForce.date? = some (published.addDays 8) :=
  (BihLaw.Validity.Generated.FbihOdlukaOUpravljanjuKreditnimRizikomIUtvrdjivanjuOcekivani.act_inForce_reckoned S).symm

theorem dates_valid : published.Valid ∧ appliesFrom.Valid ∧ (published.addDays 8).Valid := by decide

/-- **Delayed applicability.** On 29. 6. 2026 the 100/25 decision is in force but not yet applied: entry
into force and application are different dates. -/
theorem eve_in_force_not_applied {S : Type} (s : S) :
    (validityNew S).InForceAt s ⟨2026, 6, 29⟩ ∧ ¬ (validityNew S).AppliesAt s ⟨2026, 6, 29⟩ := by
  refine ⟨⟨?_, trivial⟩, fun ⟨h, _⟩ => ?_⟩
  · show (⟨2026, 1, 8⟩ : Date).key ≤ (⟨2026, 6, 29⟩ : Date).key
    decide
  · have : ¬ appliesFrom.key ≤ (⟨2026, 6, 29⟩ : Date).key := by decide
    exact this h

/-- **Endpoint.** On 30. 6. 2026 the new decision applies and the old one does not. -/
theorem handover_day {S : Type} (s : S) :
    (validityNew S).AppliesAt s appliesFrom ∧ ¬ (validityOld S).AppliesAt s appliesFrom :=
  ⟨⟨Nat.le_refl _, trivial⟩, fun ⟨_, h⟩ => Nat.lt_irrefl _ h⟩

/-- **Unknown bounds stay unknown.** Whether the old decision applied on 29. 6. 2026 is exactly whether
its unknown first day of application had been reached: the end is known, the start is not, and no
proof can settle `OpenTerm.Holds`. -/
theorem old_on_eve_iff {S : Type} (s : S) :
    (validityOld S).AppliesAt s ⟨2026, 6, 29⟩ ↔ (gap S "dan početka primjene").Holds s := by
  constructor
  · exact fun h => h.1
  · intro h
    exact ⟨h, show (⟨2026, 6, 29⟩ : Date).key < appliesFrom.key by decide⟩

/-- The two known windows check: the new one from 30. 6. 2026, unrepealed, and the old one's end on the
same day, from a start no later than that (any day: here 1. 1. 2019, for the check only) do not overlap,
and the old window's end day is the new one's first day. -/
theorem windows_disjoint :
    Window.overlaps ⟨⟨2019, 1, 1⟩, some appliesFrom⟩ ⟨appliesFrom, none⟩ = false ∧
      (validityNew Unit).window? = some ⟨appliesFrom, none⟩ := by
  exact ⟨Window.not_overlaps_handover _ _ _, rfl⟩

theorem endsBefore (S : Type) : (validityOld S).EndsBefore (validityNew S) :=
  ⟨appliesFrom, appliesFrom, rfl, rfl, Nat.le_refl _⟩

/-- **No collision across the handover.** Any provision `old` of the replaced decision and any provision
`new` of 100/25, dated as above and read on the same date of the situation, are in no genuine conflict, in
either order, whatever they say and whatever the old decision's unknown dates are. -/
theorem no_conflict_across_handover {S C : Type} (old new : Norm S C) (time : S → Date) :
    ¬ GenuineConflict (old.dated { validity := validityOld S, source := src "čl. 36 st. 3", time })
        (new.dated { validity := validityNew S, source := src "čl. 37", time }) ∧
      ¬ GenuineConflict (new.dated { validity := validityNew S, source := src "čl. 37", time })
        (old.dated { validity := validityOld S, source := src "čl. 36 st. 3", time }) :=
  not_genuine_of_endsBefore (endsBefore S) (fun _ => rfl) rfl

end BihLaw.TemporalPilot
