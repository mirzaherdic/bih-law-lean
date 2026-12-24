import BihLaw.Findings.Bih1792

/-!
# BIH-1805: a convicted person may not be a member of a school board or, after three months of prison or more, the founder of a school, without a limit of time (KS Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 107 st. 6, čl. 11 st. 9) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1309, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo, Službene novine Kantona Sarajevo 27/24 (11. 7. 2024), in
force on the eighth day after publication, 19. 7. 2024, applied from the first day of the school year 2024/2025 (čl. 141).
* čl. 107 st. 6: 'U školskom odboru ne može se dozvoliti angažman licu za koje se odgovarajućom medicinskom procedurom utvrdi da je: alkoholičar, ovisnik o
  narkoticima, kao i lice osuđivano za krivična djela za koja se može izreći kazna zatvora u trajanju od najmanje jedne godine.'
* čl. 11 st. 9: 'Osnivač škole ne može biti fizičko lice pravosnažno osuđeno za krivično djelo na kaznu zatvora u trajanju od tri mjeseca i duže.'
* čl. 11 st. 1: the founder needs the Ministry's 'rješenje … o ispunjenosti uvjeta za osnivanje škole' and the consent of the Government and the Assembly.
The school board governs a school, a legal person: a function in the sense of KZ čl. 118 st. 2 tač. a. The founder's bar closes a decision of a body of
authority (tač. c).

**Čl. 107 st. 6 looks at the offence, not at the sentence.** It asks which punishment 'se može izreći' for the offence, so the situation type here adds the
range the law lays down for it (`Application`). Two readings (`OffenceReading`):
* `maximum`, the one taken: prison of one year or more can be imposed, so the highest measure is at least one year. These are the words: 'može izreći'.
* `minimum`: the lowest measure is at least one year ('od najmanje jedne godine' read as the offence's least punishment).
After prison the conflict stands on both (`conflict_on_either_reading`). The witness is robbery, KZ čl. 289 st. 1: 'kaznom zatvora od jedne do deset
godina'. After a fine it needs the first one: theft, KZ čl. 286 st. 1, 'novčanom kaznom ili kaznom zatvora do tri godine', is outside the second
(`theft_outside_minimum`); an offence with a least punishment of one year brings no fine even when mitigated (KZ čl. 51 st. 1 tač. d: three months of
prison).

**Čl. 11 st. 9 needs a sentence of prison of three months or more.** It never follows a fine, so only the case after prison is claimed. A suspended sentence
is a 'mjera upozorenja' in which the punishment is fixed but not carried out (KZ čl. 59, 62 st. 1); whether the person is 'osuđeno … na kaznu zatvora' can be
doubted, so it is left out, in favour of no conflict.
-/

namespace BihLaw.Findings.Bih1805

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article := article }

/-! ## The founder of a school -/

/-- 'na kaznu zatvora u trajanju od tri mjeseca i duže' (čl. 11 st. 9). -/
def ThreeMonthsOrMore : Sanction → Prop
  | .prison m => 3 ≤ m
  | .longTermPrison => True
  | _ => False

/-- KS čl. 11 st. 9 (quoted above). Conditions: founder of a school, a natural person; sentenced to prison of three months or more. -/
def cl11 : Norm Case Decision := bar (cantonalSource "čl. 11 st. 9") 20240719 [.founder] ThreeMonthsOrMore

/-- A person sentenced to six years of prison served the sentence eleven years ago, has no later conviction, meets every other condition and asks to found
a school: čl. 11 st. 9 bars them, KZ čl. 121 st. 1 lets them acquire every right. -/
theorem conflict_founder : GenuineConflict rehabilitation cl11 :=
  genuine_after_prison "Sarajevo" rfl .founder (by decide) (by simp [ThreeMonthsOrMore])

/-- Čl. 11 st. 9 collides with no case of KZ čl. 117 st. 2: it does not reach a fine, a suspended sentence, an admonition or a remitted punishment. -/
theorem founder_no_conflict_after_fine : ¬ GenuineConflict noConsequence cl11 := by
  rintro ⟨c, ⟨hf, hb, _⟩, _⟩
  have h1 : c.sanction.NoConsequence := hf.1.2.2.1
  have h2 : ThreeMonthsOrMore c.sanction := hb.1.2.1
  cases h : c.sanction <;> simp_all [Sanction.NoConsequence, ThreeMonthsOrMore]

/-! ## The school board -/

/-- The prison the law lays down for an offence, in full months: the least measure (one month, the general least of KZ čl. 43 st. 1, where none is named)
and the highest. -/
structure Offence where
  minMonths : Nat
  maxMonths : Nat
  deriving Repr, DecidableEq

/-- A convicted person with the offence of the conviction. -/
structure Application where
  person : Case
  offence : Offence
  deriving Repr

/-- A norm on convicted persons, read on applications: the offence plays no part in it. -/
def onApplication (n : Norm Case Decision) : Norm Application Decision :=
  { source := n.source
    enacted := n.enacted
    scope := fun a => n.scope a.person
    exceptions := n.exceptions.map fun e => { source := e.source, holds := fun a => e.holds a.person }
    overrides := n.overrides
    yields := n.yields
    outranks := n.outranks
    deontic := match n.deontic with
      | .duty f => .duty fun a d => f a.person d
      | .permission f => .permission fun a d => f a.person d }

/-- How 'krivična djela za koja se može izreći kazna zatvora u trajanju od najmanje jedne godine' is read. -/
inductive OffenceReading where
  | maximum
  | minimum
  deriving Repr, DecidableEq

/-- The offence is one of those čl. 107 st. 6 means. -/
def OffenceReading.Covers : OffenceReading → Offence → Prop
  | .maximum, o => 12 ≤ o.maxMonths
  | .minimum, o => 12 ≤ o.minMonths

/-- KS čl. 107 st. 6 (quoted above). Conditions: member of a school board; convicted of an offence the reading covers; the conviction not deleted.
Compliant: not letting the person onto the board. -/
def cl107 (r : OffenceReading) : Norm Application Decision :=
  { onApplication (bar (cantonalSource "čl. 107 st. 6") 20240719 [.schoolBoard] Convicted) with
    scope := fun a => (bar (cantonalSource "čl. 107 st. 6") 20240719 [.schoolBoard] Convicted).scope a.person ∧ r.Covers a.offence }

/-- KZ čl. 289 st. 1: 'od jedne do deset godina'. -/
def robbery : Offence := ⟨12, 120⟩

/-- KZ čl. 286 st. 1: 'novčanom kaznom ili kaznom zatvora do tri godine'. -/
def theft : Offence := ⟨1, 36⟩

theorem conflict_on_either_reading (r : OffenceReading) : GenuineConflict (onApplication rehabilitation) (cl107 r) := by
  refine ⟨⟨afterPrison .schoolBoard, robbery⟩, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by simp [Convicted, afterPrison], afterPrison_not_deleted _⟩, ?_⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ .canton "Sarajevo"; exact Jurisdiction.noConfusion) id id⟩
  · intro e he
    simp only [onApplication, rehabilitation, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl
    · exact Bool.false_ne_true
    · intro h
      have := h.2.2.1 132 rfl
      omega
  · cases r <;> simp [OffenceReading.Covers, robbery]

/-- The witness in words: a person sentenced to six years of prison for robbery served the sentence eleven years ago, has no later conviction and is
proposed for a school board. The conviction is deleted only after 15 years, so čl. 107 st. 6 bars them; under KZ čl. 119 st. 2 every ban from the
conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplication rehabilitation) (cl107 .maximum) :=
  conflict_on_either_reading .maximum

/-- The commoner case: a person fined for theft paid the fine a year ago. Three years of prison can be imposed for theft, so čl. 107 st. 6 bars them on
the reading taken; KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict (onApplication noConsequence) (cl107 .maximum) := by
  refine ⟨⟨afterFine .schoolBoard, theft⟩, ⟨⟨⟨rfl, rfl, trivial, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨⟨by decide, by simp [Convicted, afterFine], afterFine_not_deleted _⟩, ?_⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ .canton "Sarajevo"; exact Jurisdiction.noConfusion) id id⟩
  · intro e he
    simp only [onApplication, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact Bool.false_ne_true
  · simp [OffenceReading.Covers, theft]

/-- On the reading not taken theft is outside čl. 107 st. 6. -/
theorem theft_outside_minimum (c : Case) : ¬ (cl107 .minimum).applies ⟨c, theft⟩ := by
  intro h
  have : 12 ≤ theft.minMonths := h.1.2
  simp [theft] at this

end BihLaw.Findings.Bih1805
