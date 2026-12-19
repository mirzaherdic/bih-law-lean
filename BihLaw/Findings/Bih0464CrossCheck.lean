import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0464, cross-check (MH-617)

Second formalization, written without reading `BihLaw.Findings.Bih0464` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**Law.** Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26); paragraphs
cited by position. "privatna praksa" is defined in čl. 5: "zdravstveni djelatnici u privatnoj zdravstvenoj
djelatnosti (u daljnjem tekstu: privatna praksa)". Neither article was changed by 1/13, 13/19 or 7/26.

* čl. 95 st. 1: "Zdravstveni djelatnici koji obavljaju privatnu praksu mogu privremeno obustaviti rad zbog
  bolesti, vojne obveze ili drugog opravdanog razloga. O toj činjenici dužni su izvijestiti Županijsko
  ministarstvo, ako su odsutni više od 30 radnih dana u tijeku godine."
* čl. 95 st. 2: "Županijsko ministarstvo će utvrditi postoje li razlozi za privremenu obustavu rada i o tome
  donijeti rješenje."
* čl. 123 st. 1: "Novčanom kaznom u iznosu od 500 do 2.000 KM kaznit će se za prekršaj privatni zdravstveni
  djelatnik ako: … 7. privremeno obustavi rad bez rješenja nadležnog tijela (članak 95. stavak 1.);"

*Reading of čl. 95.* St. 1 allows a private practitioner to suspend work temporarily for illness, military service
or another justified reason; its only duty is to inform the Ministry, and only for an absence of more than 30
working days in the year. St. 2 has the Ministry decide on the reasons: it can decide on a suspension it is told
of, so a rješenje comes only after a notice, which an absence of up to 30 working days does not need. The
permission is not made conditional on a rješenje: "mogu … obustaviti rad zbog bolesti" is given by the fact of
the illness. A reading of st. 1 and 2 under which every suspension, even a day's illness, needs a prior rješenje
would empty the 30-day threshold of st. 1 and is not taken.

*Reading of čl. 123 tač. 7.* The offence states a prohibition: a private practitioner may not suspend work
temporarily without a rješenje of the competent body. Its citation "(članak 95. stavak 1.)" names the suspension
it is about: the temporary suspension of čl. 95 st. 1, for one of its reasons. So the prohibition is given the
same conditions as the permission. This matters for priority: if the offence were read as covering every
suspension, with or without a reason, the permission would be strictly narrower and *lex specialis* would settle
the collision in its favour (`settled_if_offence_covers_every_suspension` below). The citation points the other
way: the legislature wrote the offence for the very suspensions of čl. 95 st. 1, so it is not the general rule a
special permission carves out of.

*Open term.* "drugog opravdanog razloga" is a term only the Ministry decides (st. 2). It is left out of the
situation type for both norms alike: the reason is illness, military service, or none of them. The witness is an
illness, which needs no determination.

**Witness.** A doctor in private practice suspends work for ten working days in the year because of illness,
without informing the Ministry and without a rješenje. čl. 95 st. 1 allows exactly that conduct; čl. 123 tač. 7
makes it an offence.

**Priority.** One act, one legal order and rank, the same conditions, no clause on priority
(`unsettled_within_act`): genuine.
-/

namespace BihLaw.Findings.Bih0464CrossCheck

open BihLaw

/-- The reason for the suspension, as čl. 95 st. 1 names them ("drugog opravdanog razloga", an open term, left out
for both norms alike). -/
inductive Reason where
  | illness
  | militaryService
  | none
  deriving Repr, DecidableEq

structure Situation where
  /-- a health worker in private practice under this law (čl. 5, čl. 95 st. 1, čl. 123 st. 1) -/
  privatePractitioner : Bool
  /-- the suspension of work is temporary -/
  temporarySuspension : Bool
  reason : Reason
  /-- working days of absence in the year ("odsutni više od 30 radnih dana u tijeku godine") -/
  workingDaysAbsentInYear : Nat
  deriving Repr, DecidableEq

structure Conduct where
  /-- the practitioner suspends work -/
  suspends : Bool
  /-- the practitioner informs the Županijsko ministarstvo -/
  informsMinistry : Bool
  /-- a rješenje of the competent body on the suspension exists -/
  hasRjesenje : Bool
  deriving Repr, DecidableEq

def zp (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

/-- The conditions of čl. 95 st. 1 (and, through its citation, of čl. 123 tač. 7): a private practitioner, a
temporary suspension, for illness or military service. -/
def suspensionOf95 (s : Situation) : Prop :=
  s.privatePractitioner = true ∧ s.temporarySuspension = true ∧
    (s.reason = .illness ∨ s.reason = .militaryService)

/-- čl. 95 st. 1: "Zdravstveni djelatnici koji obavljaju privatnu praksu mogu privremeno obustaviti rad zbog
bolesti, vojne obveze ili drugog opravdanog razloga. O toj činjenici dužni su izvijestiti Županijsko ministarstvo,
ako su odsutni više od 30 radnih dana u tijeku godine." Permission: suspend, informing the Ministry where the
absence exceeds 30 working days in the year. -/
def permission : Norm Situation Conduct :=
  { source := zp "čl. 95 st. 1",
    scope := suspensionOf95,
    deontic := .permission fun s c =>
      c.suspends = true ∧ (30 < s.workingDaysAbsentInYear → c.informsMinistry = true) }

/-- čl. 123 st. 1 tač. 7: "… kaznit će se za prekršaj privatni zdravstveni djelatnik ako: … privremeno obustavi
rad bez rješenja nadležnog tijela (članak 95. stavak 1.);" Duty: no temporary suspension of čl. 95 st. 1 without a
rješenje. -/
def prohibition : Norm Situation Conduct :=
  { source := zp "čl. 123 st. 1 tač. 7",
    scope := suspensionOf95,
    deontic := .duty fun _ c => c.suspends = true → c.hasRjesenje = true }

/-- A private doctor ill for ten working days in the year. -/
def witness : Situation :=
  { privatePractitioner := true, temporarySuspension := true, reason := .illness, workingDaysAbsentInYear := 10 }

/-- Suspending without a notice and without a rješenje. -/
def suspendWithoutRjesenje : Conduct :=
  { suspends := true, informsMinistry := false, hasRjesenje := false }

theorem permission_applies : permission.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩

theorem prohibition_applies : prohibition.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl rfl⟩

/-- čl. 95 st. 1 allows the suspension without a rješenje (no notice needed below 31 days); čl. 123 tač. 7 forbids
it. -/
theorem clash : Deontic.Clash permission.deontic prohibition.deontic witness :=
  ⟨suspendWithoutRjesenje, ⟨rfl, fun h => absurd h (by decide)⟩, fun h => Bool.noConfusion (h rfl)⟩

/-- One act, the same conditions, no priority clause. -/
theorem unsettled : ¬ Settled permission prohibition ∧ ¬ Settled prohibition permission :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A doctor in private practice suspends work for ten working days because of illness, without a notice and
without a rješenje: allowed by čl. 95 st. 1 (notice only above 30 working days, no rješenje required), an offence
under čl. 123 tač. 7 ("privremeno obustavi rad bez rješenja nadležnog tijela (članak 95. stavak 1.)"). One act,
same conditions: genuine. -/
theorem conflict : GenuineConflict permission prohibition :=
  ⟨witness, ⟨permission_applies, prohibition_applies, clash⟩, unsettled⟩

/-! ## Controls -/

/-- Suspending with a rješenje honours both norms (it is allowed and not forbidden), so the clash lies only in
the permission's allowing the suspension without one. -/
theorem withRjesenje_honours_both :
    let c : Conduct := { suspends := true, informsMinistry := false, hasRjesenje := true }
    (c.suspends = true ∧ (30 < witness.workingDaysAbsentInYear → c.informsMinistry = true)) ∧
      (c.suspends = true → c.hasRjesenje = true) :=
  ⟨⟨rfl, by decide⟩, fun _ => rfl⟩

/-- The offence read as covering every temporary suspension of a private practitioner, whatever the reason. -/
def prohibitionBroad : Norm Situation Conduct :=
  { prohibition with
    scope := fun s => s.privatePractitioner = true ∧ s.temporarySuspension = true }

/-- On that reading the permission is *lex specialis* and the collision is settled: the genuineness rests on
reading the citation "(članak 95. stavak 1.)" as fixing the offence's conditions. -/
theorem settled_if_offence_covers_every_suspension : Settled permission prohibitionBroad := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun t h => ⟨h.1, h.2.1⟩, ?_⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)
  refine ⟨{ witness with reason := .none }, ⟨rfl, rfl⟩, ?_⟩
  intro ⟨_, _, h⟩
  rcases h with h | h <;> cases h

end BihLaw.Findings.Bih0464CrossCheck
