import BihLaw.Defeasible

/-!
# BIH-2595: a municipal service that denies a civilian victim of war their rights: the 'nadležni općinski organ' is fined 2.000 to 10.000 KM (FBiH law on the protection of civilian victims of war čl. 53 st. 1) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-2670. Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine ("the Law"): Službene novine Federacije BiH 60/23, in
force 17. 8. 2023, applied from 1. 1. 2024 (čl. 58). Zakon o prekršajima (ZP): 63/14, in force 14. 8. 2014; 19/25 did not touch čl. 2, 10, 19, 113.

* Law čl. 53 st. 1: 'Novčanom kaznom od 2.000,00 KM do 10.000,00 KM kaznit će se za prekršaj nadležni općinski organ ako: a) korisniku, protivno
  odredbama ovog zakona, uskrati ili ograniči prava koja mu pripadaju'. St. 2 fines 'i' the responsible person in that body; it is not affected.
* Law čl. 12 st. 6: 'centar za socijalni rad ili nadležna općinska služba za upravu (u daljnjem tekstu: nadležni općinski organ)'. čl. 38: that body
  decides at first instance.
* ZP čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* ZP čl. 2 st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.' čl. 2 st. 2: liability presupposes a culpable unlawful act or omission.
* ZP čl. 19: in mitigating circumstances a fine below the minimum of the range, but not below the least statutory one (čl. 22 st. 4: 500 KM for a
  legal person). A reprimand (čl. 27) is only for misdemeanours with a fine of at most 3.000 KM, so not for this one.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**Who is fined.** An institution of social protection is a legal person (Zakon o osnovama socijalne zaštite …, 36/99, čl. 3 st. 2: 'Ustanove socijalne
zaštite imaju svojstvo pravnog lica'). The municipal service belongs to the municipal administration, and the legal person is the municipality (Zakon o
principima lokalne samouprave, 49/06, 51/09, čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.'). Čl. 53 st. 1 names the body and does not
say on whom its fine falls where the body has no personality. Two readings, the same as in BIH-2507:
* `municipality`: the legal person the service belongs to (`conflict`). ZP čl. 10 excludes it.
* `service`: the service itself, neither a natural nor a legal person. ZP čl. 2 st. 6 excludes it (`conflict_service_itself`).
The reading not taken: čl. 53 st. 1 reaches only first-instance bodies that are legal persons. Then nothing collides
(`no_collision_if_only_persons`), but čl. 12 st. 6 names the municipal service as such a body and čl. 53 carries no such limit.

Conduct: the decision on the misdemeanour.

**Priority.** The Law is later; the clause of ZP čl. 113 st. 2 points to the ZP. The rules point opposite ways (`docs/method/conflicts--fines-and-penalties.md`,
"Čl. 113 of the FBiH misdemeanour law": a federal law later than 63/14). Neither norm is the narrower (`not_special`).
-/

namespace BihLaw.Findings.Bih2595

/-- The bodies called 'nadležni općinski organ' (čl. 12 st. 6). -/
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
  /-- the bearer belongs to this body of the Law; `none` for someone else's misdemeanour -/
  body : Option Body
  bearer : Bearer
  /-- the day of the act, `YYYYMMDD` -/
  day : Nat
  /-- the right belongs to the beneficiary under the Law -/
  rightExists : Bool
  /-- it was denied or limited contrary to the Law -/
  denied : Bool
  /-- the act was culpable (ZP čl. 2 st. 2) -/
  culpable : Bool
  /-- the circumstances of ZP čl. 19 for a milder fine are present -/
  mitigating : Bool
  deriving Repr

/-- The decision on the misdemeanour. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving DecidableEq, Repr

/-- Law čl. 53 st. 1 tač. a with čl. 12 st. 6 (quoted above). Conditions: a 'nadležni općinski organ', a right that belongs to the beneficiary, denied
or limited contrary to the Law, culpably, since the Law applies. Compliant: a fine of 2.000 to 10.000 KM, or a milder one under ZP čl. 19. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 60/23", article := "čl. 53 st. 1 tač. a, čl. 12 st. 6" }
    enacted := 20230817
    scope := fun c => c.body ≠ none ∧ 20240101 ≤ c.day ∧ c.rightExists = true ∧ c.denied = true ∧ c.culpable = true
    deontic := .duty fun c d => ∃ x, d = .fined x ∧ x ≤ 10000 ∧ (2000 ≤ x ∨ c.mitigating = true ∧ 500 ≤ x) }

/-- A rule of the ZP that the bearer `b` cannot be liable, with the clause of čl. 113 st. 2. Condition: an act since the ZP is in force. -/
def excluded (b : Bearer) (article : String) : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }
    enacted := 20140814
    scope := fun c => c.bearer = b ∧ 20140814 ≤ c.day
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ d => d = .notLiable }

/-- ZP čl. 10 (quoted above). Condition: the bearer is a municipality. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision := excluded .municipality "čl. 10"

/-- ZP čl. 2 st. 6 (quoted above): what is neither a natural nor a legal person commits no misdemeanour. -/
def noPerson : Norm Case Decision := excluded .service "čl. 2 st. 6"

/-- In March 2025 a municipal service culpably refuses the disability allowance to a victim who meets the conditions; nothing mitigates. -/
def witness (b : Bearer) : Case := ⟨some .municipalService, b, 20250310, true, true, true, false⟩

theorem unsettled (b : Bearer) (art : String) :
    ¬ Settled fineOwed (excluded b art) ∧ ¬ Settled (excluded b art) fineOwed :=
  ⟨fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
    fun h => h.2 .posterior ⟨rfl, rfl,
      (by decide : "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine" ≠ "Zakon o prekršajima"),
      (by decide : 0 < 20140814), (by decide : 20140814 < 20230817)⟩⟩

theorem conflict_of (b : Bearer) (art : String) : GenuineConflict fineOwed (excluded b art) :=
  ⟨witness b,
    ⟨Norm.applies_of_no_exceptions rfl
        ⟨fun h => Option.noConfusion h, (by decide : 20240101 ≤ 20250310), rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 20140814 ≤ 20250310)⟩,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled b art⟩

/-- The witness in words: the municipal service denied a right contrary to the Law, so čl. 53 st. 1 has the 'nadležni općinski organ' fined. The legal
person is the municipality, which ZP čl. 10 says cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable := conflict_of _ _

/-- The same if the fine is taken to fall on the service itself: ZP čl. 2 st. 6 knows no such offender. -/
theorem conflict_service_itself : GenuineConflict fineOwed noPerson := conflict_of _ _

/-- Control: a centre for social work with its own legal personality can be fined. -/
theorem no_collision_institution (c : Case) (h : c.bearer = .institution) :
    ¬ Collide fineOwed notLiable c ∧ ¬ Collide fineOwed noPerson c :=
  ⟨fun ⟨_, h2, _⟩ => Bearer.noConfusion (h.symm.trans h2.1.1), fun ⟨_, h2, _⟩ => Bearer.noConfusion (h.symm.trans h2.1.1)⟩

/-- The reading not taken: čl. 53 st. 1 reaches only bodies that are legal persons of their own. -/
def fineOwedOnlyPersons : Norm Case Decision :=
  { fineOwed with scope := fun c => fineOwed.scope c ∧ c.bearer = .institution }

theorem no_collision_if_only_persons (c : Case) :
    ¬ Collide fineOwedOnlyPersons notLiable c ∧ ¬ Collide fineOwedOnlyPersons noPerson c :=
  ⟨fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1.1),
    fun ⟨h1, h2, _⟩ => Bearer.noConfusion (h1.1.2.symm.trans h2.1.1)⟩

/-- Neither norm is the narrower: a centre's misdemeanour, and a municipality's outside the Law. -/
theorem not_special : ¬ MoreSpecific fineOwed notLiable ∧ ¬ MoreSpecific notLiable fineOwed :=
  ⟨not_moreSpecific_of (t := ⟨some .centre, .institution, 20250310, true, true, true, false⟩)
      ⟨fun h => Option.noConfusion h, (by decide : 20240101 ≤ 20250310), rfl, rfl, rfl⟩ (fun h => Bearer.noConfusion h.1),
    not_moreSpecific_of (t := ⟨none, .municipality, 20250310, true, true, true, false⟩)
      ⟨rfl, (by decide : 20140814 ≤ 20250310)⟩ (fun h => h.1 rfl)⟩

end BihLaw.Findings.Bih2595
