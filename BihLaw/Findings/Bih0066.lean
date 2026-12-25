import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0066: no dismissal during pregnancy, pregnancy sick leave or maternity leave (Zakon o radu Brčko distrikta BiH čl. 76 st. 1) vs dismissal without notice for a serious breach of duties (čl. 113 st. 1)

Zakon o radu Brčko distrikta Bosne i Hercegovine, official consolidated text (Službeni glasnik Brčko
distrikta BiH 12/25; 34/19, 2/21, 6/21, 15/22). Formalized in MH-282.

A pregnant worker is responsible for theft of the employer's property, a serious breach the act itself
lists (čl. 114 tač. b). Čl. 113 st. 1 allows the employer to dismiss her without notice; čl. 76 st. 1
forbids dismissing her during pregnancy. Neither article refers to the other, and neither's conditions
contain the other's (one is limited by the person, the other by the ground), so no rule of
`BihLaw.Defeasible` settles the collision.

**Decided in MH-1626: rejected** (`not_genuine`). The ban of čl. 76 st. 1 is a limit on the employer's power to dismiss, written as
an exception to čl. 113 st. 1; docs/method/conflicts.md, "A ban on using a power the same act gives", has the rule and its grounds.
`conflict` stays as the literal reading, with the two articles set side by side and no limit read into čl. 113.

The doubt this finding turned on, as for the FBiH pair (BIH-0054, `BihLaw.Findings.Bih0054`): the
protection of čl. 76 st. 1 may be read as absolute, an interpretive priority the four rules do not
encode and the act does not write. The act argues for that reading: where it wants a serious-breach
exception to a dismissal protection it writes one (čl. 85 st. 1, a worker injured at work, 'osim ako
je počinio težu povredu radne obaveze, usljed koje je došlo do povrede'), and čl. 76 has none. Read so,
čl. 113 does not reach a pregnant worker and the collision is settled (`settled_if_absolute`, encoded
as an express override). MH-282 left that doubt to the cross-check.

Modelling choices.
* Situation: a worker's protected status (none, pregnancy, pregnancy sick leave, maternity leave) and
  the facts of a dismissal for conduct: responsibility for a serious breach of the kinds čl. 114 lists,
  days since the employer learned of it and since it was committed (čl. 118 st. 1), whether the worker
  was heard (čl. 119). The written, reasoned decision with a legal remedy (čl. 115 st. 1, čl. 117
  st. 1) is part of the dismissal the conduct `true` stands for.
* Conduct: whether the employer gives notice of dismissal ('otkaz'). The expiry of a fixed-term
  contract is no 'otkaz' (čl. 76 st. 2) and is not this conduct.
* 'a koji su takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos' is
  an `OpenTerm` (the employer, under court review). The theorems take its determination as a
  hypothesis, in the witness and in one case outside čl. 76 (a worker with no protected status), which
  shows the permission is not narrower than the prohibition.
* Čl. 1 ('ako posebnim zakonom nije drugačije određeno') reserves other laws and bears on neither
  article against the other: not modelled. Čl. 116 tač. b makes the use of maternity leave an
  unjustified reason for dismissal; theft is not that reason, so it does not touch the witness.
-/

namespace BihLaw.Findings.Bih0066

open BihLaw

/-- The protected statuses of čl. 76 st. 1. -/
inductive Status where
  | none
  /-- 'tokom trudnoće' -/
  | pregnant
  /-- 'trudničkog bolovanja' -/
  | pregnancySickLeave
  /-- 'korištenja porodiljskog odsustva' -/
  | maternityLeave
  deriving Repr, DecidableEq

/-- A worker and the facts of a contemplated dismissal for her conduct. -/
structure Case where
  status : Status
  /-- 'radnik … odgovoran za težu povredu radnih obaveza iz ugovora o radu', of a kind čl. 114 lists. -/
  responsibleForSeriousBreach : Bool
  /-- Days since the employer learned of the fact (čl. 118 st. 1). -/
  daysSinceLearned : Nat
  /-- Days since the breach was committed (čl. 118 st. 1). -/
  daysSinceBreach : Nat
  /-- The worker was enabled to state her case on the elements of responsibility (čl. 119). -/
  heard : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o radu Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/25 (prečišćeni tekst: 34/19, 2/21, 6/21, 15/22)",
    article }

/-- Čl. 113 st. 1: "… a koji su takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi
radni odnos." -/
def unreasonable : OpenTerm Case :=
  { term := "a koji su takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos",
    source := src "čl. 113 st. 1",
    decidedBy := "the employer, under review by the court in a dismissal dispute",
    why := "a judgement of the weight of the breach in the circumstances; the act gives no criteria" }

/-- Čl. 76 st. 1: "Poslodavac ne smije tražiti bilo kakve podatke o trudnoći, ne može odbiti da zaposli
ženu zbog trudnoće, niti joj može otkazati ugovor o radu tokom trudnoće, trudničkog bolovanja ili
korištenja porodiljskog odsustva." St. 2: "Prestanak ugovora o radu na određeno vrijeme ne smatra se
otkazom ugovora o radu u skladu sa stavom 1 ovog člana." (no dismissal: outside the conduct modelled).

Conditions: a protected status. Compliant: no dismissal. -/
def protection : Norm Case Bool :=
  { source := src "čl. 76 st. 1"
    scope := fun s => s.status ≠ .none
    deontic := .duty fun _ dismisses => dismisses = false }

/-- Čl. 113 st. 1: "Poslodavac može bez otkaznog roka otkazati ugovor o radu radniku u slučaju da je
radnik odgovoran za težu povredu radnih obaveza iz ugovora o radu, a koji su takve prirode da ne bi
bilo osnovano očekivati od poslodavca da nastavi radni odnos." Čl. 114: "Težom povredom iz člana 113
stava 1 ovog zakona smatra se: … b) krađa, namjerno uništenje, oštećenje ili nezakonito raspolaganje
sredstvima poslodavca, …". Čl. 118 st. 1: "U slučajevima iz članova 112, 113 i 116 ovog zakona, ugovor
o radu može se otkazati u roku od trideset (30) dana od dana saznanja za činjenicu zbog koje se daje
otkaz, ali najduže u roku od jedne godine od dana učinjene povrede." Čl. 119: "… obavezan je omogućiti
radniku da se izjasni o elementima odgovornosti koja mu se stavlja na teret."

Conditions: responsibility for a serious breach of čl. 114; the open term; within 30 days of learning
and a year (365 days) of the breach; the worker heard. Allowed: dismissal. -/
def seriousBreachDismissal : Norm Case Bool :=
  { source := src "čl. 113 st. 1"
    scope := fun s => s.responsibleForSeriousBreach = true ∧ unreasonable.Holds s ∧
      s.daysSinceLearned ≤ 30 ∧ s.daysSinceBreach ≤ 365 ∧ s.heard = true
    deontic := .permission fun _ dismisses => dismisses = true }

/-- The witness: a pregnant worker took the employer's property; the employer learned of it ten days
ago (the theft was twelve days ago) and heard her. -/
def witness : Case :=
  { status := .pregnant, responsibleForSeriousBreach := true, daysSinceLearned := 10,
    daysSinceBreach := 12, heard := true }

/-- The same facts for a worker with no protected status. -/
def unprotected : Case := { witness with status := .none }

/-- Neither norm's conditions contain the other's: a pregnant worker who committed no breach is under
čl. 76 only; a worker with no protected status dismissed for the theft (if the open term holds for
her) is under čl. 113 only. -/
theorem neither_more_specific (h : unreasonable.Holds unprotected) :
    ¬ MoreSpecific protection seriousBreachDismissal ∧ ¬ MoreSpecific seriousBreachDismissal protection := by
  constructor
  · intro ⟨hsub, _⟩
    have := (hsub { witness with responsibleForSeriousBreach := false }
      (show Status.pregnant ≠ Status.none by decide)).1
    cases this
  · intro ⟨hsub, _⟩
    exact hsub unprotected ⟨rfl, h, by decide, by decide, rfl⟩ rfl

/-- Two norms of one act, neither more specific, with no clause on priority: no rule settles them. -/
theorem unsettled {a b : Norm Case Bool}
    (hact : a.source.act = b.source.act)
    (hab : ¬ MoreSpecific a b) (hba : ¬ MoreSpecific b a)
    (hya : ∀ src, ¬ a.yields src) (hyb : ∀ src, ¬ b.yields src)
    (hoa : ∀ src, ¬ a.overrides src) (hob : ∀ src, ¬ b.overrides src) :
    ¬ Settled a b ∧ ¬ Settled b a := by
  have key : ∀ {x y : Norm Case Bool}, x.source.act = y.source.act →
      ¬ MoreSpecific x y → (∀ src, ¬ x.overrides src) → (∀ src, ¬ y.yields src) →
      ¬ Settled x y := by
    intro x y hxy hs hox hyy ⟨⟨β, hr, hp⟩, _⟩
    cases β with
    | specialis => exact hs hp.2.2
    | posterior => exact hp.2.2.1 hxy
    | superior => cases hr
    | express =>
      cases hp with
      | inl h => exact hyy _ h
      | inr h => exact hox _ h.1
  exact ⟨key hact hab hoa hyb, key (Eq.symm hact) hba hob hya⟩

/-- In the witness čl. 113 st. 1 allows the dismissal (once the employer, under court review, finds
continued employment unreasonable) and čl. 76 st. 1 forbids it. -/
theorem collide (h : Determined [unreasonable] witness) :
    Collide seriousBreachDismissal protection witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, h unreasonable (List.Mem.head _), by decide, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show Status.pregnant ≠ Status.none by decide),
    true, rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: a pregnant worker is responsible for stealing the employer's property, a
serious breach under čl. 114 tač. b; the employer learned of it ten days ago and heard her, and finds
(under court review) that continuing the employment cannot be expected. Čl. 113 st. 1 allows a
dismissal without notice; čl. 76 st. 1 forbids any dismissal during pregnancy. One act, neither
article's conditions narrower than the other's, no clause on priority: the collision is genuine. The
second determination (the same theft by a worker with no protected status) only shows that čl. 113 is
not narrower than čl. 76. -/
theorem conflict (h : Determined [unreasonable] witness) (h' : Determined [unreasonable] unprotected) :
    GenuineConflict seriousBreachDismissal protection :=
  ⟨witness, collide h,
    unsettled rfl (neither_more_specific (h' unreasonable (List.Mem.head _))).2
      (neither_more_specific (h' unreasonable (List.Mem.head _))).1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 76 st. 1 read as absolute: as if it applied 'bez obzira na' the other grounds for dismissal of
this act (the *a contrario* argument from čl. 85 st. 1). No clause says so; this is the interpretive
reading the finding's doubt is about. -/
def absoluteProtection : Norm Case Bool :=
  { protection with overrides := fun src =>
    src.jurisdiction = .brcko ∧ src.act = "Zakon o radu Brčko distrikta Bosne i Hercegovine" }

/-- On the absolute reading the protection prevails by an express override and nothing points the
other way: the collision is settled and the finding would be rejected. -/
theorem settled_if_absolute (h : unreasonable.Holds unprotected) :
    Settled absoluteProtection seriousBreachDismissal := by
  refine ⟨⟨.express, rfl, Or.inr ⟨⟨rfl, rfl⟩, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact (neither_more_specific h).2 hp.2.2
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- The ban of čl. 76 st. 1 as a limit on the power of Čl. 113 st. 1: an exception to it (docs/method/conflicts.md, "A ban on using a
power the same act gives"). Čl. 85 st. 1 writes 'osim ako je počinio težu povredu radne obaveze, usljed koje je
došlo do povrede' into the ban for a worker injured at work, and čl. 121 makes a ban give way to a consent: the act's bans on
dismissal reach this ground unless they say otherwise, and čl. 76 says nothing. -/
def ban : Exception Case :=
  { source := src "čl. 76 st. 1", holds := fun s => s.status ≠ .none }

/-- Čl. 113 st. 1 read with the act's ban: the same permission, except for a worker čl. 76 st. 1 protects. -/
def limitedDismissal : Norm Case Bool :=
  { seriousBreachDismissal with exceptions := ban :: seriousBreachDismissal.exceptions }

/-- With the ban read as a limit on the power, the two never collide: wherever čl. 76 st. 1 governs, the permission does not. The
finding is rejected on this theorem (MH-1626). -/
theorem not_genuine : ¬ GenuineConflict limitedDismissal protection := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  exact hp.2 ban (List.Mem.head _) hd.1

/-- The limit takes only the protected workers out: the same theft by a worker with no protected status may still end in dismissal. -/
theorem still_allows_unprotected (h : unreasonable.Holds unprotected) : limitedDismissal.applies unprotected := by
  refine ⟨⟨rfl, h, by decide, by decide, rfl⟩, ?_⟩
  simp [limitedDismissal, seriousBreachDismissal, ban, unprotected, witness]

end BihLaw.Findings.Bih0066
