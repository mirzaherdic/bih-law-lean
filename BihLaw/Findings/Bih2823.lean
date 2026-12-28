import BihLaw.Defeasible

/-!
# BIH-2823: a municipal veterans' service that denies a demobilised veteran their rights: the 'pravno lice' is fined up to 50.000 KM (FBiH Zakon o pravima demobiliziranih branilaca čl. 52 st. 1 tač. a) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-2685, decided like BIH-2507 and BIH-2595. Zakon o pravima demobiliziranih branilaca i članova njihovih porodica ("the Law"): Službene novine Federacije BiH 54/19, in force 8. 8. 2019; no amendment touched čl. 52.
Zakon o prekršajima (ZP): 63/14, in force 14. 8. 2014; 19/25 did not touch čl. 2, 10, 113.

* Law čl. 52 st. 1: 'Novčanom kaznom do 50.000.00 KM kaznit će se pravno lice, a novčanom kaznom od 20.000.00 KM kaznit će se za prekršaj odgovorno lice u organu uprave, ustanovi ili javnom preduzeću ili drugom pravnom licu, ako:
  a) korisniku suprotno odredbama ovog zakona uskrati ili ograniči prava koja mu pripadaju'. The fine of the responsible person is not affected.
* Law čl. 23 st. 1: 'Nadležna općinska služba za boračko-invalidsku zaštitu … rješava u prvom stepenu o pravu na novčanu egzistencijalnu naknadu'.
* ZP čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* ZP čl. 2 st. 2: liability presupposes a culpable unlawful act or omission.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
* ZP čl. 27: a reprimand only where the fine laid down is at most 3.000 KM, so not here.

**Who is fined.** The Law fines the legal person, not a body as the laws of BIH-2507 and BIH-2595 do. The service is a part of the municipality, and the municipality is a legal person (Zakon o principima lokalne samouprave, 49/06, 51/09,
čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.'). So the reading of those findings that the fine falls on the service itself does not arise.

**The general word 'pravno lice', the main doubt.** It may mean only the legal persons that can be liable. Then nothing collides (`no_collision_if_only_liable`). Against that reading: the same sentence counts the 'organ uprave' with the
legal persons ('u organu uprave, ustanovi … ili drugom pravnom licu'), and it is the municipal service that decides on the allowance. For it: item a also has other addressees, such as public institutions and companies
that owe the veterans priority (čl. 11, 14, 43), so the rule is not left empty. No words decide.

Conduct: the decision on the misdemeanour.

**Priority.** The Law is later; the clause of ZP čl. 113 st. 2 points to the ZP. The rules point opposite ways (`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113 of the FBiH misdemeanour law": a federal law later than 63/14).
Neither norm is the narrower (`not_special`).
-/

namespace BihLaw.Findings.Bih2823

/-- The legal person whose body, or which itself, acted. -/
inductive LegalPerson where
  /-- of the municipal service of čl. 23 -/
  | municipality
  /-- a public institution, a public company or another legal person outside ZP čl. 10 -/
  | other
  deriving Repr, DecidableEq

structure Case where
  person : LegalPerson
  /-- the day of the act, `YYYYMMDD` -/
  day : Nat
  /-- the right belongs to the beneficiary under the Law -/
  rightExists : Bool
  /-- it was denied or limited contrary to the Law -/
  denied : Bool
  /-- the act was culpable (ZP čl. 2 st. 2) -/
  culpable : Bool
  deriving Repr

/-- The decision on the misdemeanour of the legal person. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving DecidableEq, Repr

/-- Law čl. 52 st. 1 tač. a (quoted above). Conditions: a legal person, a right that belongs to the beneficiary, denied or limited contrary to the Law, culpably, since the Law is in force. Compliant: any fine up to 50.000 KM; the Law
names no lowest amount. -/
def fineOwed : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica",
                gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article := "čl. 52 st. 1 tač. a" }
    enacted := 20190808
    scope := fun c => 20190808 ≤ c.day ∧ c.rightExists = true ∧ c.denied = true ∧ c.culpable = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 0 < x ∧ x ≤ 50000 }

/-- ZP čl. 10 (quoted above), with the clause of čl. 113 st. 2. Conditions: the legal person is a municipality; an act since the ZP is in force. Compliant: it is not held liable. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službene novine Federacije BiH 63/14, 19/25", article := "čl. 10" }
    enacted := 20140814
    scope := fun c => c.person = .municipality ∧ 20140814 ≤ c.day
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"
    deontic := .duty fun _ d => d = .notLiable }

/-- In March 2025 a municipal service culpably refuses the allowance to a veteran who meets the conditions. -/
def witness : Case := ⟨.municipality, 20250310, true, true, true⟩

/-- The later date and the clause point opposite ways. -/
theorem unsettled : ¬ Settled fineOwed notLiable ∧ ¬ Settled notLiable fineOwed :=
  ⟨fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
    fun h => h.2 .posterior ⟨rfl, rfl,
      (by decide : "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica" ≠ "Zakon o prekršajima"),
      (by decide : 0 < 20140814), (by decide : 20140814 < 20190808)⟩⟩

/-- The witness in words: the municipal service denied the allowance contrary to the Law, so čl. 52 st. 1 has the legal person fined. That is the municipality, which ZP čl. 10 says cannot be liable. -/
theorem conflict : GenuineConflict fineOwed notLiable :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨(by decide : 20190808 ≤ 20250310), rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, (by decide : 20140814 ≤ 20250310)⟩,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled⟩

/-! ## Controls -/

/-- A legal person outside ZP čl. 10 can be fined. -/
theorem no_collision_other (c : Case) (h : c.person = .other) : ¬ Collide fineOwed notLiable c :=
  fun ⟨_, h2, _⟩ => LegalPerson.noConfusion (h.symm.trans h2.1.1)

/-- The reading not taken: 'pravno lice' means only the legal persons that can be liable for a misdemeanour. -/
def fineOwedOnlyLiable : Norm Case Decision :=
  { fineOwed with scope := fun c => fineOwed.scope c ∧ c.person ≠ .municipality }

theorem no_collision_if_only_liable (c : Case) : ¬ Collide fineOwedOnlyLiable notLiable c :=
  fun ⟨h1, h2, _⟩ => h1.1.2 h2.1.1

/-- Neither norm is the narrower: another legal person's misdemeanour, and a municipality's outside the Law. -/
theorem not_special : ¬ MoreSpecific fineOwed notLiable ∧ ¬ MoreSpecific notLiable fineOwed :=
  ⟨not_moreSpecific_of (t := ⟨.other, 20250310, true, true, true⟩)
      ⟨(by decide : 20190808 ≤ 20250310), rfl, rfl, rfl⟩ (fun h => LegalPerson.noConfusion h.1),
    not_moreSpecific_of (t := ⟨.municipality, 20250310, false, false, true⟩)
      ⟨rfl, (by decide : 20140814 ≤ 20250310)⟩ (fun h => Bool.noConfusion h.2.1)⟩

end BihLaw.Findings.Bih2823
