import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0054: no dismissal during pregnancy, maternity leave or the use of the rights of čl. 63–65 (FBiH Zakon o radu čl. 60 st. 1) vs dismissal without notice for a serious breach of duties (čl. 97 st. 1)

Zakon o radu of the Federation of BiH (Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka
Ustavnog suda FBiH), 44/22, 39/24; the corpus's consolidation, not an official consolidated text).
Formalized in MH-282.

A pregnant worker is responsible for theft of the employer's property, a serious breach under the
employer's pravilnik o radu (čl. 97 st. 4). Čl. 97 st. 1 allows the employer to dismiss her without
notice; čl. 60 st. 1 forbids dismissing her during pregnancy. Neither article refers to the other, and
neither's conditions contain the other's (one is limited by the person, the other by the ground), so
no rule of `BihLaw.Defeasible` settles the collision.

**Decided in MH-1626: rejected** (`not_genuine`). The ban of čl. 60 st. 1 is a limit on the employer's power to dismiss, written as
an exception to čl. 97 st. 1; docs/method/conflicts.md, "A ban on using a power the same act gives", has the rule and its grounds.
`conflict` stays as the literal reading, with the two articles set side by side and no limit read into čl. 97.

The doubt this finding turned on: the protection of čl. 60 st. 1 may be read as absolute, so that the
permission of čl. 97 st. 1 simply does not reach a pregnant worker. That is an interpretive priority
(the protective norm prevails), not one of the four rules; the act writes no such clause. If it is
adopted, the collision is settled (`settled_if_absolute`, which encodes it as an express override). The heading of čl. 60, 'Zabrana nejednakog postupanja', also allows a
narrower reading (only a dismissal *because of* pregnancy is forbidden); the words of the second limb
('niti može za vrijeme trudnoće … otkazati ugovor o radu') have no 'zbog', so the temporal reading is
kept here, and on the narrower one the theft dismissal is outside čl. 60 and nothing collides.

Modelling choices.
* Situation: a worker's protected status (none, pregnancy, maternity leave, use of a right of
  čl. 63–65) and the facts of a dismissal for conduct: responsibility for a serious offence or breach
  of the kinds the collective agreement or pravilnik o radu lists (čl. 97 st. 4), days since the
  employer learned of it and since it was committed (čl. 100), whether the worker was heard (čl. 101).
  The written, reasoned form (čl. 104) is part of the dismissal the conduct `true` stands for.
* Conduct: whether the employer gives notice of dismissal ('otkaz'). The expiry of a fixed-term
  contract is no 'otkaz' (čl. 60 st. 2) and is not this conduct.
* 'a koji su takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos' is
  an `OpenTerm` (the employer, under court review: čl. 102 puts the burden of proof on it). The
  theorems take its determination as a hypothesis, in the witness and in one case outside čl. 60 (a
  worker with no protected status), which shows the permission is not narrower than the prohibition.
* Čl. 1 ('ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno') reserves other laws
  and bears on neither article against the other: not modelled.
-/

namespace BihLaw.Findings.Bih0054

open BihLaw

/-- The protected statuses of čl. 60 st. 1. -/
inductive Status where
  | none
  /-- 'za vrijeme trudnoće' -/
  | pregnant
  /-- 'korištenja porođajnog odsustva' -/
  | maternityLeave
  /-- 'za vrijeme korištenja prava iz čl. 63., 64. i 65.' (half-time work, breastfeeding breaks) -/
  | rights63to65
  deriving Repr, DecidableEq

/-- A worker and the facts of a contemplated dismissal for her conduct. -/
structure Case where
  status : Status
  /-- 'radnik … odgovoran za teži prijestup ili za težu povredu radnih obaveza iz ugovora o radu', of
  a kind the collective agreement or pravilnik o radu lists (čl. 97 st. 4). -/
  responsibleForSeriousBreach : Bool
  /-- Days since the employer learned of the fact (čl. 100). -/
  daysSinceLearned : Nat
  /-- Days since the breach was committed (čl. 100). -/
  daysSinceBreach : Nat
  /-- The worker was enabled to state her case on the elements of responsibility (čl. 101). -/
  heard : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article }

/-- Čl. 97 st. 1: "… a koji su takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi
radni odnos." -/
def unreasonable : OpenTerm Case :=
  { term := "a koji su takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni odnos",
    source := src "čl. 97 st. 1",
    decidedBy := "the employer, under review by the court in a dismissal dispute (čl. 102: the employer bears the burden of proof)",
    why := "a judgement of the weight of the breach in the circumstances; the act gives no criteria" }

/-- Čl. 60 st. 1: "Poslodavac ne može odbiti da zaposli ženu zbog njene trudnoće niti može za vrijeme
trudnoće, korištenja porođajnog odsustva, te za vrijeme korištenja prava iz čl. 63., 64. i 65.ovog
zakona otkazati ugovor o radu ženi, odnosno radniku koji se koristi nekim od spomenutih prava."
St. 2: "Prestanak ugovora o radu na određeno vrijeme ne smatra se otkazom ugovora o radu u smislu stava
1. ovog člana." (no dismissal: outside the conduct modelled).

Conditions: a protected status. Compliant: no dismissal. -/
def protection : Norm Case Bool :=
  { source := src "čl. 60 st. 1"
    scope := fun s => s.status ≠ .none
    deontic := .duty fun _ dismisses => dismisses = false }

/-- Čl. 97 st. 1: "Poslodavac može otkazati ugovor o radu radniku, bez obaveze poštivanja otkaznog
roka, u slučaju da je radnik odgovoran za teži prijestup ili za težu povredu radnih obaveza iz ugovora
o radu, a koji su takve prirode da ne bi bilo osnovano očekivati od poslodavca da nastavi radni
odnos." With čl. 100: "… može se otkazati u roku od 60 dana od dana saznanja za činjenicu zbog koje se
daje otkaz, ali najduže u roku od jedne godine od dana učinjene povrede", and čl. 101: "… obavezan je
omogućiti radniku da se izjasni o elementima odgovornosti koja mu se stavlja na teret."

Conditions: responsibility for a serious offence or breach; the open term; within 60 days of learning
and a year (365 days) of the breach; the worker heard. Allowed: dismissal. -/
def seriousBreachDismissal : Norm Case Bool :=
  { source := src "čl. 97 st. 1"
    scope := fun s => s.responsibleForSeriousBreach = true ∧ unreasonable.Holds s ∧
      s.daysSinceLearned ≤ 60 ∧ s.daysSinceBreach ≤ 365 ∧ s.heard = true
    deontic := .permission fun _ dismisses => dismisses = true }

/-- The witness: a pregnant worker took the employer's property; the employer learned of it ten days
ago (the theft was twelve days ago) and heard her. -/
def witness : Case :=
  { status := .pregnant, responsibleForSeriousBreach := true, daysSinceLearned := 10,
    daysSinceBreach := 12, heard := true }

/-- The same facts for a worker with no protected status. -/
def unprotected : Case := { witness with status := .none }

/-- Neither norm's conditions contain the other's: a pregnant worker who committed no breach is under
čl. 60 only; a worker with no protected status dismissed for the theft (if the open term holds for
her) is under čl. 97 only. -/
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

/-- In the witness čl. 97 st. 1 allows the dismissal (once the employer, under court review, finds
continued employment unreasonable) and čl. 60 st. 1 forbids it. -/
theorem collide (h : Determined [unreasonable] witness) :
    Collide seriousBreachDismissal protection witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      ⟨rfl, h unreasonable (List.Mem.head _), by decide, by decide, rfl⟩,
    Norm.applies_of_no_exceptions rfl (show Status.pregnant ≠ Status.none by decide),
    true, rfl, fun h => Bool.noConfusion h⟩

/-- The witness in words: a pregnant worker is responsible for stealing the employer's property, a
serious breach under the pravilnik o radu; the employer learned of it ten days ago and heard her, and
finds (under court review) that continuing the employment cannot be expected. Čl. 97 st. 1 allows a
dismissal without notice; čl. 60 st. 1 forbids any dismissal during pregnancy. One act, neither
article's conditions narrower than the other's, no clause on priority: the collision is genuine. The
second determination (the same theft by a worker with no protected status) only shows that čl. 97 is
not narrower than čl. 60. -/
theorem conflict (h : Determined [unreasonable] witness) (h' : Determined [unreasonable] unprotected) :
    GenuineConflict seriousBreachDismissal protection :=
  ⟨witness, collide h,
    unsettled rfl (neither_more_specific (h' unreasonable (List.Mem.head _))).2
      (neither_more_specific (h' unreasonable (List.Mem.head _))).1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 60 st. 1 read as absolute: as if it applied 'bez obzira na' the other grounds for dismissal of
this act. No clause says so; this is the interpretive reading the finding's doubt is about. -/
def absoluteProtection : Norm Case Bool :=
  { protection with overrides := fun src => src.jurisdiction = .fbih ∧ src.act = "Zakon o radu" }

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

/-- The ban of čl. 60 st. 1 as a limit on the power of Čl. 97 st. 1: an exception to it (docs/method/conflicts.md, "A ban on using a
power the same act gives"). Čl. 71 st. 1 writes 'osim ako je počinio teži prijestup ili težu povredu radne obaveze …' into
the ban for a worker injured at work, and čl. 103 makes a ban give way to a consent: the act's bans on dismissal reach this ground
unless they say otherwise, and čl. 60 says nothing. -/
def ban : Exception Case :=
  { source := src "čl. 60 st. 1", holds := fun s => s.status ≠ .none }

/-- Čl. 97 st. 1 read with the act's ban: the same permission, except for a worker čl. 60 st. 1 protects. -/
def limitedDismissal : Norm Case Bool :=
  { seriousBreachDismissal with exceptions := ban :: seriousBreachDismissal.exceptions }

/-- With the ban read as a limit on the power, the two never collide: wherever čl. 60 st. 1 governs, the permission does not. The
finding is rejected on this theorem (MH-1626). -/
theorem not_genuine : ¬ GenuineConflict limitedDismissal protection := by
  intro ⟨s, ⟨hp, hd, _⟩, _⟩
  exact hp.2 ban (List.Mem.head _) hd.1

/-- The limit takes only the protected workers out: the same theft by a worker with no protected status may still end in dismissal. -/
theorem still_allows_unprotected (h : unreasonable.Holds unprotected) : limitedDismissal.applies unprotected := by
  refine ⟨⟨rfl, h, by decide, by decide, rfl⟩, ?_⟩
  simp [limitedDismissal, seriousBreachDismissal, ban, unprotected, witness]

end BihLaw.Findings.Bih0054
