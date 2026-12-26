import BihLaw.Defeasible

/-!
# BIH-2507: a municipal social protection service that denies a family its rights: the 'nadležni prvostepeni organ' is fined 2.000 to 15.000 KM (FBiH law on material support to families with children čl. 43 st. 1) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-1867. Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine ("the Law"): Službene novine Federacije
BiH 52/22 (1. 7. 2022, in force on the eighth day, čl. 50), 58/24, which did not touch čl. 22 and 43. Zakon o prekršajima (ZP): 63/14, in force
14. 8. 2014, 19/25, which did not touch čl. 2, 10, 113.

* Law čl. 43 st. 1: 'Novčanom kaznom od 2.000,00 do 15.000,00 KM kaznit će se nadležni prvostepeni organ ako: … b) korisniku, protivno odredbama ovoga
  zakona, uskrati ili ograniči prava koja mu pripadaju'. St. 2 fines the responsible person in that body apart; it is not affected.
* Law čl. 22 st. 1 and 2: 'u prvom stepenu odlučuje nadležni centar za socijalni rad, odnosno opštinska služba socijalne zaštite'.
* ZP čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* ZP čl. 2 st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.'
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Who is fined.** An institution of social protection is a legal person (Zakon o osnovama socijalne zaštite …, 36/99, čl. 3 st. 2: 'Ustanove socijalne zaštite imaju
svojstvo pravnog lica'); the municipal service is a service of the municipal administration (its čl. 3 st. 1: 'općinska služba za upravu'), and the
legal person is the municipality (Zakon o principima lokalne samouprave, 49/06, 51/09, čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.').
Čl. 43 st. 1 fines the 'organ' without a word on personality, and čl. 22 names the municipal service as one. Two readings of whom that fine then falls on:
* `municipality`: the legal person the service belongs to (`conflict`). ZP čl. 10 excludes it.
* `service`: the service itself. It is neither a natural nor a legal person, and ZP čl. 2 st. 6 excludes it (`conflict_service_itself`).
So the clash does not turn on that choice. The reading not taken: čl. 43 st. 1 reaches only first-instance bodies that are legal persons; then nothing
collides (`no_collision_if_only_persons`), but the words carry no such limit.

Conduct: the decision on the misdemeanour, two duties as in the cantonal cases of the same shape.

**Priority.** The Law is later; the clause of ZP čl. 113 st. 2 points to the ZP. The rules point opposite ways (`docs/method/conflicts.md`, "Čl. 113 of the
FBiH misdemeanour law": a federal law later than 63/14). Neither norm is the narrower (`not_special`).
-/

namespace BihLaw.Findings.Bih2507

/-- The first-instance bodies of čl. 22. -/
inductive Body where
  | centre
  | municipalService
  deriving Repr, DecidableEq

/-- On whom a fine would fall. -/
inductive Bearer where
  /-- an institution with legal personality of its own -/
  | institution
  /-- the municipality, a legal person -/
  | municipality
  /-- the service, a part of the administration without personality -/
  | service
  deriving Repr, DecidableEq

structure Case where
  /-- the bearer belongs to this first-instance body of the Law; `none` for someone else's misdemeanour -/
  body : Option Body
  bearer : Bearer
  /-- the beneficiary has the right under the Law -/
  rightExists : Bool
  /-- it was denied or limited contrary to the Law, culpably (ZP čl. 2 st. 2) -/
  denied : Bool
  deriving Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving DecidableEq, Repr

/-- Law čl. 43 st. 1 tač. b with čl. 22 (quoted above). Conditions: a first-instance body, a right that belongs to the beneficiary, denied or
limited contrary to the Law. Compliant: a fine of 2.000 to 15.000 KM. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 43 st. 1 tač. b, čl. 22 st. 1" }
    enacted := 20220709
    scope := fun c => c.body ≠ none ∧ c.rightExists = true ∧ c.denied = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 2000 ≤ x ∧ x ≤ 15000 }

/-- A rule of the ZP that the bearer `b` cannot be liable, with the clause of čl. 113 st. 2. -/
def excluded (b : Bearer) (article : String) : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }
    enacted := 20140814
    scope := fun c => c.bearer = b
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ d => d = .notLiable }

/-- ZP čl. 10 (quoted above). Condition: the bearer is a municipality. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision := excluded .municipality "čl. 10"

/-- ZP čl. 2 st. 6 (quoted above): what is neither a natural nor a legal person commits no misdemeanour. -/
def noPerson : Norm Case Decision := excluded .service "čl. 2 st. 6"

/-- A municipal service refuses the child allowance to a child who meets the conditions. -/
def witness (b : Bearer) : Case := ⟨some .municipalService, b, true, true⟩

theorem unsettled (b : Bearer) (art : String) :
    ¬ Settled fineOwed (excluded b art) ∧ ¬ Settled (excluded b art) fineOwed :=
  ⟨fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
    fun h => h.2 .posterior ⟨rfl, rfl,
      (by decide : "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine" ≠ "Zakon o prekršajima"),
      (by decide : 0 < 20140814), (by decide : 20140814 < 20220709)⟩⟩

theorem conflict_of (b : Bearer) (art : String) : GenuineConflict fineOwed (excluded b art) :=
  ⟨witness b,
    ⟨Norm.applies_of_no_exceptions rfl ⟨fun h => Option.noConfusion h, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled b art⟩

/-- The witness in words: the municipal service denied a right contrary to the Law, so čl. 43 st. 1 has the first-instance body fined. The legal person
is the municipality, which ZP čl. 10 says cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable := conflict_of _ _

/-- The same if the fine is taken to fall on the service itself: ZP čl. 2 st. 6 knows no such offender. -/
theorem conflict_service_itself : GenuineConflict fineOwed noPerson := conflict_of _ _

/-- Control: a centre for social work with its own legal personality can be fined. -/
theorem no_collision_institution (c : Case) (h : c.bearer = .institution) :
    ¬ Collide fineOwed notLiable c ∧ ¬ Collide fineOwed noPerson c :=
  ⟨fun ⟨_, h2, _⟩ => Bearer.noConfusion (h.symm.trans h2.1), fun ⟨_, h2, _⟩ => Bearer.noConfusion (h.symm.trans h2.1)⟩

/-- The reading not taken: čl. 43 st. 1 reaches only first-instance bodies that are legal persons of their own. -/
def fineOwedOnlyPersons : Norm Case Decision :=
  { fineOwed with scope := fun c => fineOwed.scope c ∧ c.bearer = .institution }

theorem no_collision_if_only_persons (c : Case) :
    ¬ Collide fineOwedOnlyPersons notLiable c ∧ ¬ Collide fineOwedOnlyPersons noPerson c :=
  ⟨fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1), fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1)⟩

/-- Neither norm is the narrower: a centre's misdemeanour, and a municipality's outside the Law. -/
theorem not_special : ¬ MoreSpecific fineOwed notLiable ∧ ¬ MoreSpecific notLiable fineOwed :=
  ⟨not_moreSpecific_of (t := ⟨some .centre, .institution, true, true⟩) ⟨fun h => Option.noConfusion h, rfl, rfl⟩
      (fun h => Bearer.noConfusion h),
    not_moreSpecific_of (t := ⟨none, .municipality, true, true⟩) rfl (fun h => h.1 rfl)⟩

end BihLaw.Findings.Bih2507
