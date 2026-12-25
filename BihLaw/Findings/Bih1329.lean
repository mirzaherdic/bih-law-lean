import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1329: no dismissal in Kanton 10 during pregnancy, maternity leave or the use of the rights of čl. 63–65 (K10 Zakon o radu čl. 60 st. 1) vs dismissal without notice for a serious breach of duties (čl. 97 st. 1)

Formalized in MH-1002. Act: Kanton 10 Zakon o radu (Narodne novine Hercegbosanske županije 10/22). The twin of BIH-0054 (the same
articles of the FBiH Zakon o radu), formalized with the same conditions so that the two are decided alike.

* čl. 60 st. 1: 'Poslodavac ne može odbiti uposliti ženu zbog njezine trudnoće niti može za vrijeme trudnoće, korištenja porodiljnog
  dopusta, te za vrijeme korištenja prava iz čl. 63., 64. i 65. ovoga zakona otkazati ugovor o radu ženi, odnosno radniku koji se koristi
  nekim od spomenutih prava.' St. 2: the end of a fixed-term contract is no dismissal in the sense of st. 1.
* K10 čl. 97 st. 1: 'Poslodavac može otkazati ugovor o radu radniku, bez obveze poštivanja otkaznog roka, u slučaju da je radnik
  odgovoran za teži prijestup ili za težu povredu radnih obveza iz ugovora o radu, a koji su takve prirode da ne bi bilo utemeljeno očekivati
  od poslodavca da nastavi radni odnos.' St. 4: the collective agreement or the work rules list the kinds of breach. Čl. 100: within
  60 days of learning of the fact and a year of the breach. Čl. 101: the worker is enabled to state a case.

**Decided in MH-1626: rejected** (`not_genuine`), with BIH-0054 and BIH-0066. The ban of čl. 60 st. 1 is a limit on the employer's
power to dismiss, written as an exception to čl. 97 st. 1 (as in `BihLaw.Findings.Bih1327`); docs/method/conflicts.md, "A ban on using
a power the same act gives", has the rule and its grounds. `conflict` stays as the literal reading.

**The question that was open, the same as for BIH-0054.** The protection may be read as absolute, prevailing over čl. 97. Čl. 71 st. 1 writes
'osim ako je počinio teži prijestup ili težu povredu radne obveze' for a worker injured at work, and čl. 60 has no such words: the
law knew how to except a serious breach and did not. That supports the prohibition's reaching this case, and also the reading that it was
meant to prevail. But no clause orders the two, and the four priority rules do not encode the priority of a protective norm. On the
absolute reading the pair is settled (`settled_if_absolute`). The theorem `conflict` proves the collision as written.

Modelling choices.
* 'za vrijeme' is read as a period, whatever the ground of the dismissal: the second limb of st. 1 has no 'zbog'.
* Conduct: whether the employer gives notice of dismissal. The end of a fixed-term contract is another conduct (st. 2).
* Čl. 1 (another law provides otherwise) is an exception to both norms.
* The weight of the breach is an `OpenTerm`. Its determination is a hypothesis for the witness, and for the same breach by a worker
  with no protected status, which shows that čl. 97 is not the narrower norm.
-/

namespace BihLaw.Findings.Bih1329

/-- The protected statuses of čl. 60 st. 1. -/
inductive Status where
  | none
  /-- 'za vrijeme trudnoće' -/
  | pregnant
  /-- 'korištenja porodiljnog dopusta' -/
  | maternityLeave
  /-- 'za vrijeme korištenja prava iz čl. 63., 64. i 65.' -/
  | rights63to65
  deriving Repr, DecidableEq

/-- A worker and the facts of a dismissal for conduct. -/
structure Case where
  status : Status
  /-- 'odgovoran za teži prijestup ili za težu povredu radnih obveza', of a listed kind (čl. 97 st. 1 and 4). -/
  responsibleForSeriousBreach : Bool
  /-- Days since the employer learned of the fact (čl. 100). -/
  daysSinceLearned : Nat
  /-- Days since the breach (čl. 100). -/
  daysSinceBreach : Nat
  /-- The worker was enabled to state a case (čl. 101). -/
  heard : Bool
  /-- A special law regulates the matter otherwise (čl. 1). -/
  specialLaw : Bool
  deriving Repr

def k10Src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article }

/-- Čl. 1 : a special law ('drugi zakon') regulates the matter otherwise. -/
def specialLaw (src : Source) : Exception Case := { source := src, holds := fun s => s.specialLaw = true }

/-- K10 čl. 97 st. 1: "… a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos." -/
def unreasonable : OpenTerm Case :=
  { term := "a koji su takve prirode da ne bi bilo utemeljeno očekivati od poslodavca da nastavi radni odnos",
    source := k10Src "čl. 97 st. 1",
    decidedBy := "the employer, under review by the court in a dismissal dispute",
    why := "a judgement of the weight of the breach in the circumstances; the act gives no criteria" }

/-- Čl. 60 st. 1 (quoted above). Conditions encoded: a protected status. Exception: čl. 1. Compliant: no dismissal. -/
def protection : Norm Case Bool :=
  { source := k10Src "čl. 60 st. 1"
    enacted := 20220921
    scope := fun s => s.status ≠ .none
    exceptions := [specialLaw (k10Src "čl. 1")]
    deontic := .duty fun _ dismisses => dismisses = false }

/-- Čl. 97 st. 1 with čl. 100 and 101 (quoted above). Conditions encoded: a serious breach, the open term, the periods of čl. 100
(a year as 365 days), the worker heard. Exception: čl. 1. Allowed: the dismissal. -/
def seriousBreachDismissal : Norm Case Bool :=
  { source := k10Src "čl. 97 st. 1"
    enacted := 20220921
    scope := fun s => s.responsibleForSeriousBreach = true ∧ unreasonable.Holds s ∧ s.daysSinceLearned ≤ 60 ∧
      s.daysSinceBreach ≤ 365 ∧ s.heard = true
    exceptions := [specialLaw (k10Src "čl. 1")]
    deontic := .permission fun _ dismisses => dismisses = true }

/-- A pregnant worker who stole the employer's property twelve days ago; the employer learned of it ten days ago and heard her. -/
def witness : Case :=
  { status := .pregnant, responsibleForSeriousBreach := true, daysSinceLearned := 10, daysSinceBreach := 12, heard := true,
    specialLaw := false }

/-- The same facts for a worker with no protected status. -/
def unprotected : Case := { witness with status := .none }

/-- The conditions cross: neither norm is the narrower one. -/
theorem neither_more_specific (h : unreasonable.Holds unprotected) :
    ¬ MoreSpecific protection seriousBreachDismissal ∧ ¬ MoreSpecific seriousBreachDismissal protection := by
  constructor
  · exact not_moreSpecific_of (t := { witness with responsibleForSeriousBreach := false })
      (show Status.pregnant ≠ Status.none by decide) (fun hs => Bool.noConfusion hs.1)
  · exact not_moreSpecific_of (t := unprotected) ⟨rfl, h, by decide, by decide, rfl⟩ (fun hs => hs rfl)

theorem collision (h : Determined [unreasonable] witness) : Collide seriousBreachDismissal protection witness := by
  refine ⟨⟨⟨rfl, h unreasonable (List.Mem.head _), by decide, by decide, rfl⟩, ?_⟩,
    ⟨show Status.pregnant ≠ Status.none by decide, ?_⟩, true, rfl, fun h => Bool.noConfusion h⟩
  · simp [seriousBreachDismissal, specialLaw, witness]
  · simp [protection, specialLaw, witness]

/-- A pregnant worker is responsible for stealing the employer's property, a serious breach under the work rules; the employer learned
of it ten days ago and heard her, and the employment cannot be expected to go on. Čl. 97 st. 1 allows the dismissal without notice,
čl. 60 st. 1 forbids any dismissal during pregnancy. One act, conditions that cross, no clause on priority. -/
theorem conflict (h : Determined [unreasonable] witness) (h' : Determined [unreasonable] unprotected) :
    GenuineConflict seriousBreachDismissal protection :=
  have hs := neither_more_specific (h' unreasonable (List.Mem.head _))
  ⟨witness, collision h, unsettled_within_act_of_incomparable rfl hs.2 hs.1
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 60 st. 1 read as absolute: as if it applied notwithstanding the other articles of the law. No clause says so. -/
def absoluteProtection : Norm Case Bool :=
  { protection with overrides := fun src => src.jurisdiction = .canton "10" ∧ src.act = "Zakon o radu" }

/-- On the absolute reading the collision is settled for the protection, and the finding would be rejected. -/
theorem settled_if_absolute (h : unreasonable.Holds unprotected) : Settled absoluteProtection seriousBreachDismissal := by
  refine ⟨⟨.express, rfl, Or.inr ⟨⟨rfl, rfl⟩, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (neither_more_specific h).2 hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- The ban of čl. 60 st. 1 as a limit on the power of Čl. 97 st. 1: an exception to it (docs/method/conflicts.md, "A ban on using a
power the same act gives"). Čl. 71 st. 1 writes 'osim ako je počinio teži prijestup ili težu povredu radne obveze …' into
the ban for a worker injured at work, and čl. 103 makes a ban give way to a consent: the act's bans on dismissal reach this ground
unless they say otherwise, and čl. 60 says nothing. -/
def ban : Exception Case :=
  { source := k10Src "čl. 60 st. 1", holds := fun s => s.status ≠ .none ∧ s.specialLaw = false }

/-- Čl. 97 st. 1 read with the act's ban: the same permission, except for a worker čl. 60 st. 1 protects. -/
def limitedDismissal : Norm Case Bool :=
  { seriousBreachDismissal with exceptions := ban :: seriousBreachDismissal.exceptions }

/-- With the ban read as a limit on the power, the two never collide: wherever čl. 60 st. 1 governs, the permission does not. The
finding is rejected on this theorem (MH-1626). -/
theorem not_genuine : ¬ GenuineConflict limitedDismissal protection := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  exact hp.2 ban (List.Mem.head _) ⟨hd.1, by
    cases h : s.specialLaw with
    | false => rfl
    | true => exact absurd h (hd.2 _ (List.Mem.head _))⟩

/-- The limit takes only the protected workers out: the same theft by a worker with no protected status may still end in dismissal. -/
theorem still_allows_unprotected (h : unreasonable.Holds unprotected) : limitedDismissal.applies unprotected := by
  refine ⟨⟨rfl, h, by decide, by decide, rfl⟩, ?_⟩
  simp [limitedDismissal, seriousBreachDismissal, ban, unprotected, witness, specialLaw]

end BihLaw.Findings.Bih1329
