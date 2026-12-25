import BihLaw.Findings.Bih1805

/-!
# BIH-2190: a person convicted of an offence punishable by three months of prison or more may not be head or assistant head of a school, without a limit of time (KS Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 109 st. 10) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1599, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117–121 and 125, quoted
there, the situation type, the three common questions, the priority question and the readings not taken) and the offence's range of prison from BIH-1805.
This module also holds what BIH-2202, 2204, 2211 and 2212 share: the shape of a bar that looks at the offence, its general theorems and the witnesses.

**The cantonal law.** Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo, Službene novine Kantona Sarajevo 27/24 (11. 7. 2024), in
force on the eighth day after publication, 19. 7. 2024, applied from the first day of the school year 2024/2025 (čl. 141).
* čl. 109 st. 10: 'Za direktora i pomoćnika direktora/voditelja dijela nastavnog procesa ne može biti imenovano lice protiv kojeg je potvrđena optužnica ili
  izrečena pravosnažna presuda ili mjera za jedno ili više krivičnih djela za koja se odredbama Krivičnog zakona Federacije Bosne i Hercegovine može izreći
  kazna zatvora u trajanju od tri mjeseca i više.'
St. 7 lets a person who meets 'opće' and the special conditions be appointed; st. 10 names no rehabilitation, no time and no sentence. The head is an organ
of the school (st. 1): a function in a legal person (KZ čl. 118 st. 2 tač. a). BIH-1805 holds the bars of this law on the school board and founders.

**Only 'izrečena pravosnažna presuda' is claimed,** and of these judgments only convictions. The confirmed indictment is no consequence of a conviction, and a
'mjera' imposed without one is left out. The words are read to end with the deletion of the conviction (KZ čl. 125 st. 7), in favour of no conflict.

**The offence, not the sentence** (`Reaches`). 'Može izreći … tri mjeseca i više' is read as in BIH-1805:
* `maximum`, the reading taken: the highest measure is at least three months. These are the words: 'može izreći'.
* `minimum`: the least measure is at least three months.
The conflict stands on both, after prison (`conflict_on_either_reading`) and after a suspended sentence (`conflict_after_suspended`). After a fine it needs
the first, since an offence with a least measure of three months brings no fine even when mitigated (KZ čl. 51 st. 1 tač. e).

**The witnesses** (none an offence whose conviction is never deleted, KZ čl. 125 st. 4):
* prison: grave bodily injury, KZ čl. 172 st. 2, 'kaznom zatvora od jedne do osam godina'; six years imposed, served eleven years ago;
* a fine: light bodily injury, KZ čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'; paid a year ago;
* a suspended sentence: bodily injury, KZ čl. 172 st. 1, 'kaznom zatvora od šest mjeseci do pet godina'; possible for a sentence of up to two years (KZ
  čl. 62 st. 3); the probation ended six months ago, so the conviction stands for six more (čl. 125 st. 1 tač. b).
-/

namespace BihLaw.Findings.Bih2190

open BihLaw Bih1792
open Bih1805 (Offence Application onApplication OffenceReading)

/-! ## Shared: a bar that looks at the offence -/

/-- 'krivičnih djela za koja se … može izreći kazna zatvora u trajanju od tri mjeseca i više', on either reading. -/
def Reaches : OffenceReading → Application → Prop
  | .maximum, a => 3 ≤ a.offence.maxMonths
  | .minimum, a => 3 ≤ a.offence.minMonths

/-- A bar after a final conviction for an offence of a kind, without a limit of time. Conditions: one of the posts `ps`; a conviction (`Convicted`, which leaves
out the court admonition), not deleted (KZ čl. 125 st. 7); the offence is one the provision `covers`. Compliant: not admitting the person. -/
def offenceBar (src : Source) (inForce : Nat) (ps : List Post) (covers : Application → Prop) : Norm Application Decision :=
  { source := src
    enacted := inForce
    scope := fun a => a.person.post ∈ ps ∧ Convicted a.person.sanction ∧ ¬ a.person.Deleted ∧ covers a
    deontic := .duty fun _ d => d = .shutOut }

/-- KZ čl. 172 st. 2: 'od jedne do osam godina'. -/
def graveInjury : Offence := ⟨12, 96⟩

/-- KZ čl. 172 st. 1: 'od šest mjeseci do pet godina'. -/
def bodilyInjury : Offence := ⟨6, 60⟩

/-- KZ čl. 173 st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'; no least measure named, so the general one (čl. 43 st. 1). -/
def lightInjury : Offence := ⟨1, 12⟩

/-- Given a suspended sentence, the probation over for six months. -/
def afterSuspended (p : Post) : Case :=
  { post := p, sanction := .suspended, monthsSince := some 6, deletionBlocked := false, deletedByCourt := false,
    consequenceEndedByCourt := false, securityMeasure := false, eligible := true }

/-- Six months after the probation the conviction is not deleted: čl. 125 st. 1 tač. b asks for a year. -/
theorem afterSuspended_not_deleted (p : Post) : ¬ (afterSuspended p).Deleted := by
  rintro ⟨_, t, ht, h⟩
  simp only [afterSuspended, Option.some.injEq] at ht
  subst ht
  rcases h with ⟨q, hq, hle⟩ | ⟨m, hm, _⟩
  · simp [afterSuspended, deletionPeriod] at hq
    omega
  · simp [afterSuspended] at hm

/-- Six years of prison for grave bodily injury, served eleven years ago. -/
def prisonWitness (p : Post) : Application := ⟨afterPrison p, graveInjury⟩

/-- A fine for light bodily injury, paid a year ago. -/
def fineWitness (p : Post) : Application := ⟨afterFine p, lightInjury⟩

/-- A suspended sentence for bodily injury, the probation over for six months. -/
def suspendedWitness (p : Post) : Application := ⟨afterSuspended p, bodilyInjury⟩

/-- After prison such a bar is in genuine conflict with čl. 121 st. 1, whether or not it is a legal consequence. -/
theorem offence_after_prison (isConsequence : Bool) {src : Source} {inForce : Nat} {ps : List Post} {covers : Application → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (hc : covers (prisonWitness p)) :
    GenuineConflict (onApplication (rehabilitationUnder ⟨isConsequence, true⟩)) (offenceBar src inForce ps covers) := by
  refine ⟨prisonWitness p, ⟨⟨⟨rfl, trivial, ⟨132, rfl⟩, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨hp, by simp [Convicted, prisonWitness, afterPrison], afterPrison_not_deleted p, hc⟩,
    .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onApplication, rehabilitationUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact Bool.false_ne_true
  · intro h
    have := h.2.2.1 132 rfl
    omega

/-- For an applicant without prison (a fine, a suspended sentence, a remitted punishment) whose conviction is not deleted, such a bar is in genuine conflict
with čl. 117 st. 2. -/
theorem offence_without_prison {src : Source} {inForce : Nat} {ps : List Post} {covers : Application → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (a : Application) (hp : a.person.post ∈ ps) (hs : a.person.sanction.NoConsequence)
    (hcv : Convicted a.person.sanction) (hd : ¬ a.person.Deleted) (hsec : a.person.securityMeasure = false) (hel : a.person.eligible = true)
    (hc : covers a) : GenuineConflict (onApplication noConsequence) (offenceBar src inForce ps covers) := by
  refine ⟨a, ⟨⟨⟨rfl, rfl, hs, hel⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hp, hcv, hd, hc⟩, .accept, rfl, fun h => Decision.noConfusion h⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  intro e he
  simp only [onApplication, noConsequence, noConsequenceUnder, List.map_cons, List.map_nil, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  intro h
  exact Bool.false_ne_true (hsec.symm.trans h)

theorem offence_after_fine {src : Source} {inForce : Nat} {ps : List Post} {covers : Application → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (hc : covers (fineWitness p)) :
    GenuineConflict (onApplication noConsequence) (offenceBar src inForce ps covers) :=
  offence_without_prison canton hj (fineWitness p) hp trivial (by simp [Convicted, fineWitness, afterFine]) (afterFine_not_deleted p) rfl rfl hc

theorem offence_after_suspended {src : Source} {inForce : Nat} {ps : List Post} {covers : Application → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (p : Post) (hp : p ∈ ps) (hc : covers (suspendedWitness p)) :
    GenuineConflict (onApplication noConsequence) (offenceBar src inForce ps covers) :=
  offence_without_prison canton hj (suspendedWitness p) hp trivial (by simp [Convicted, suspendedWitness, afterSuspended])
    (afterSuspended_not_deleted p) rfl rfl hc

/-- Within ten years after prison KZ allows the bar: no collision with čl. 121 st. 1, unless a court ended the consequence. -/
theorem offence_no_collision_within_ten_years {src : Source} {inForce : Nat} {ps : List Post} {covers : Application → Prop} {a : Application}
    (ht : ∀ t, a.person.monthsSince = some t → t ≤ 120) (hcourt : a.person.consequenceEndedByCourt = false) :
    ¬ Collide (onApplication rehabilitation) (offenceBar src inForce ps covers) a :=
  fun ⟨hf, hb, _⟩ => hf.2 { source := (byConsequence taken).source, holds := fun a => (byConsequence taken).holds a.person }
    (by simp [onApplication, rehabilitation, rehabilitationUnder]) ⟨rfl, hf.1.2.1, ht, hb.1.2.2.1, hcourt⟩

theorem prison_reached (r : OffenceReading) (p : Post) : Reaches r (prisonWitness p) := by
  cases r <;> simp [Reaches, prisonWitness, graveInjury]

theorem suspended_reached (r : OffenceReading) (p : Post) : Reaches r (suspendedWitness p) := by
  cases r <;> simp [Reaches, suspendedWitness, bodilyInjury]

theorem fine_reached (p : Post) : Reaches .maximum (fineWitness p) := by
  simp [Reaches, fineWitness, lightInjury]

/-- On the reading not taken, light bodily injury is outside the bar. -/
theorem fine_outside_minimum (p : Post) : ¬ Reaches .minimum (fineWitness p) := by
  simp [Reaches, fineWitness, lightInjury]

/-! ## Kanton Sarajevo: head and assistant head of a school -/

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article := "čl. 109 st. 10" }

/-- KS čl. 109 st. 10 (quoted above). Conditions: head or assistant head of a school; a final conviction, not deleted; an offence for which prison of three
months or more can be imposed. -/
def cl109 (r : OffenceReading) : Norm Application Decision := offenceBar cantonalSource 20240719 [.schoolHead] (Reaches r)

/-- After prison, on either reading of the offence and whether or not the bar is a legal consequence. -/
theorem conflict_on_either_reading (isConsequence : Bool) (r : OffenceReading) :
    GenuineConflict (onApplication (rehabilitationUnder ⟨isConsequence, true⟩)) (cl109 r) :=
  offence_after_prison isConsequence "Sarajevo" rfl .schoolHead (by decide) (prison_reached r _)

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury served the sentence eleven years ago, has no later conviction,
meets every other condition and applies as head of a school. The conviction is deleted only after 15 years, so čl. 109 st. 10 bars them; under KZ čl. 119
st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplication rehabilitation) (cl109 .maximum) :=
  conflict_on_either_reading true .maximum

/-- The commoner case: a teacher fined for light bodily injury paid the fine a year ago and applies as head. A year of prison can be imposed for the offence,
so čl. 109 st. 10 bars them; KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict (onApplication noConsequence) (cl109 .maximum) :=
  offence_after_fine "Sarajevo" rfl .schoolHead (by decide) (fine_reached _)

/-- The same after a suspended sentence for bodily injury, on either reading of the offence. -/
theorem conflict_after_suspended (r : OffenceReading) : GenuineConflict (onApplication noConsequence) (cl109 r) :=
  offence_after_suspended "Sarajevo" rfl .schoolHead (by decide) (suspended_reached r _)

end BihLaw.Findings.Bih2190
