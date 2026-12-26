import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2546, cross-check: a farmer with workers who does not register a worker: 2.000–20.000 KM vs at most 10.000 KM

Second formalization (MH-2300), written from the claim and the articles in `corpus/` only.

**The fine.** Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (JS) čl. 30 st. 1: 'kaznit će se obveznik uplate doprinosa za
prekršaj ako: 1) ne podnese prijave osiguranja, …'; st. 3: 'Za prekršaj iz stava 1. ovog člana kaznit će se fizičko lice - poduzetnik novčanom
kaznom u iznosu od 2.000,00 KM do 20.000,00 KM.' Čl. 3 tač. 11: 'Fizičko lice - poduzetnik je lice koje obavlja djelatnost u svoje ime i za svoj račun radi
sticanja dohotka'; tač. 7 and 10: the payer is every employer, a legal or natural person; čl. 14 st. 1: the application for each new worker at
the latest the day before work begins. A farmer who works for income falls under tač. 11, whose words name no craft or register; the Zakon o
doprinosima čl. 8 st. 2 tač. e and f also calls 'poduzetnik' the one with a 'djelatnost poljoprivrede i šumarstva'. The amount of st. 1
(5.000–100.000 KM) is for payers other than those st. 3 names.

**The limit.** Zakon o prekršajima (ZP, 63/14, in force 14. 8. 2014) čl. 22 st. 5: 'Za prekršaj propisan zakonom novčana kazna može se
propisati za fizičko lice do 10.000,00 KM'. St. 4, 5, 6 and 7 treat the 'osoba koja obavlja samostalnu poslovnu djelatnost - obrt' as a category
apart from the 'fizičko lice' (st. 6: up to 20.000 KM), so not being a craftsman is a condition of st. 5. A farmer is none: the Zakon o obrtu i
srodnim djelatnostima (75/21) čl. 2 tač. f counts agriculture among activities 'koje se ne smatraju obrtom'. The ZP has no category
'poduzetnik'. St. 2 allows more only for a multiple or percentage of a debt or of goods; a range in KM is neither.

**Whom the limit binds.** 'Može se propisati' and čl. 12 st. 2 ('u granicama koje određuje ovaj zakon') speak to whoever prescribes fines; čl. 113
st. 2 ('U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon') tells whoever applies
the laws to apply this one. So the limit also bounds the fine imposed (an inference; `no_conflict_if_legislator_only` is the other reading).

**Priority.** 86/15 (published 6. 11. 2015, in force the next day) replaced the amounts, so the fine is later than the ZP; the clause of the ZP
points the other way. Neither norm is the narrower.
-/

namespace BihLaw.Findings.Bih2546CrossCheck

open BihLaw BihLaw.Patterns

/-- The points of JS čl. 30 st. 1, and any misdemeanour outside them. -/
inductive Offence where
  | workerNotRegistered | incorrectData | lateApplication | other
  deriving DecidableEq, Repr

structure Case where
  naturalPerson : Bool
  /-- 'osoba koja obavlja samostalnu poslovnu djelatnost - obrt' (ZP čl. 22 st. 6) -/
  craftsman : Bool
  /-- 'obveznik uplate doprinosa', here as an employer (JS čl. 3 tač. 7 and 10) -/
  payer : Bool
  /-- 'obavlja djelatnost u svoje ime i za svoj račun' (JS čl. 3 tač. 11) -/
  ownNameAndAccount : Bool
  /-- 'radi sticanja dohotka' (JS čl. 3 tač. 11) -/
  forIncome : Bool
  /-- 'prekršaj propisan zakonom' (ZP čl. 22 st. 5), not by a decree or decision (st. 7) -/
  laidDownByLaw : Bool
  offence : Offence
  deriving DecidableEq, Repr

def jsSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 30 st. 3" }

/-- JS čl. 30 st. 3 with st. 1 and čl. 3 tač. 7, 10, 11 (quoted above), amounts of 86/15 čl. 1. Conditions: a payer of contributions; a natural person
with an activity in their own name and for their own account, for income; one of the three points of st. 1. Allowed: any fine from 2.000 to
20.000 KM. -/
def mayFine : Norm Case (Qty .fening) :=
  { source := jsSource
    enacted := 20151107
    scope := fun s => s.naturalPerson = true ∧ s.payer = true ∧ s.ownNameAndAccount = true ∧ s.forIncome = true ∧ s.offence ≠ .other
    deontic := .permission fun _ x => km 2000 ≤ x ∧ x ≤ km 20000 }

def zpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
    article := "čl. 22 st. 5" }

/-- ZP čl. 22 st. 5 with st. 6 (quoted above). Conditions: a misdemeanour laid down by a law; a natural person who is no craftsman. Compliant: a
fine of at most 10.000 KM. Čl. 113 st. 2 overrides contrary laws of the Federation. -/
def limit : Norm Case (Qty .fening) :=
  { source := zpSource
    enacted := 20140814
    scope := fun s => s.naturalPerson = true ∧ s.craftsman = false ∧ s.laidDownByLaw = true
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := atMost fun _ => km 10000 }

/-- A farmer who employs a worker and has not filed the worker's application for insurance. -/
def witness : Case :=
  { naturalPerson := true, craftsman := false, payer := true, ownNameAndAccount := true, forIncome := true, laidDownByLaw := true,
    offence := .workerNotRegistered }

/-- *Lex posterior* points to the contributions law: the fine was written by 86/15. -/
theorem later_fine : PrevailsBy .posterior mayFine limit :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- ZP čl. 113 st. 2 points to the ZP. -/
theorem clause_for_limit : PrevailsBy .express limit mayFine :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

theorem unsettled : ¬ Settled mayFine limit ∧ ¬ Settled limit mayFine :=
  ⟨fun h => h.2 .express clause_for_limit, fun h => h.2 .posterior later_fine⟩

/-- The witness in words: a farmer working for income employs a worker and does not register them. JS čl. 30 st. 3 lets the court fine the
'fizičko lice - poduzetnik' 15.000 KM; for a natural person who is no craftsman ZP čl. 22 st. 5 stops at 10.000 KM. -/
theorem conflict : GenuineConflict mayFine limit :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [mayFine, witness]),
      Norm.applies_of_no_exceptions rfl (by simp [limit, witness]),
      km 15000, by simp [km], by simp [km]⟩,
    unsettled⟩

/-- Neither norm is the narrower: the fine also reaches craftsmen, the limit also other misdemeanours. -/
theorem not_special : ¬ MoreSpecific mayFine limit ∧ ¬ MoreSpecific limit mayFine :=
  ⟨not_moreSpecific_of (t := { witness with craftsman := true }) (by simp [mayFine, witness]) (by simp [limit, witness]),
    not_moreSpecific_of (t := { witness with offence := .other }) (by simp [limit, witness]) (by simp [mayFine, witness])⟩

/-- Control: a craftsman may be fined up to 20.000 KM (ZP čl. 22 st. 6), so nothing collides. -/
theorem no_collision_for_craftsman (s : Case) (h : s.craftsman = true) : ¬ Collide mayFine limit s := by
  intro hc
  have := hc.2.1.1.2.1
  rw [h] at this
  exact absurd this (by decide)

/-- Control: a fine of up to 10.000 KM honours both laws. -/
theorem common_fine : ∃ x : Qty .fening, (km 2000 ≤ x ∧ x ≤ km 20000) ∧ x ≤ km 10000 :=
  ⟨km 5000, by simp [km]⟩

/-- Control: were the fine dated by the law of 2009 and not by the amendment that wrote it, the later ZP with its clause would prevail. -/
theorem settled_if_dated_2009 : Settled limit { mayFine with enacted := 20090714 } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.1 hp.2.2
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- Control, the reading not taken: if ZP čl. 22 st. 5 spoke only to whoever prescribes fines, it would bind no court and nothing would collide. -/
theorem no_conflict_if_legislator_only :
    ¬ GenuineConflict mayFine { limit with deontic := .duty fun _ _ => True } := by
  intro ⟨_, ⟨_, _, _, _, h⟩, _⟩
  exact h trivial

/-- Control: were 'poduzetnik' only the craftsman of ZP čl. 22 st. 6, nothing would collide. -/
theorem no_conflict_if_entrepreneur_is_craftsman :
    ¬ GenuineConflict { mayFine with scope := fun s => mayFine.scope s ∧ s.craftsman = true } limit := by
  intro ⟨s, hc, _⟩
  have h1 := hc.1.1.2
  have h2 := hc.2.1.1.2.1
  rw [h1] at h2
  exact absurd h2 (by decide)

end BihLaw.Findings.Bih2546CrossCheck
