import BihLaw.Defeasible

/-!
# BIH-2588: a municipal social protection service that denies a disability benefit, fined 2.000 to 10.000 KM as a 'centre for social work' (FBiH law 13/25 čl. 49 st. 1 tač. a with čl. 27) vs a municipality cannot be liable for a misdemeanour (FBiH Zakon o prekršajima čl. 10)

Formalized in MH-2665; the shape of BIH-2138 (the offender) and BIH-1600 (the priority).

**The benefits law** ("ZJN"): Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u FBiH, 13/25 (in force 1. 3. 2025), 36/26.
* čl. 27: at first instance the procedure is conducted by 'centri za socijalni rad i općinske službe socijalne zaštite sa područja Federacije, kojima su povjereni
  poslovi socijalne zaštite, … (u daljnjem tekstu: centri za socijalni rad)'.
* čl. 49 st. 1: 'Novčanom kaznom od 2.000,00 KM do 10.000,00 KM kaznit će se za prekršaj centar za socijalni rad ako: a) korisniku protivno odredbama ovog zakona,
  uskrati ili ograniči prava koja mu pripadaju'. 36/26 čl. 12 only added items d and e, so the fine and item a are of 13/25.

**The misdemeanour law** ("ZP"): Zakon o prekršajima, 63/14 (in force 14. 8. 2014), 19/25 (which touched none of these articles).
* čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.' No exception.
* čl. 2 st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.'
* čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'

**The short name takes in the municipal service.** Čl. 27 says so for the text after it, and čl. 49 comes after it. The later articles use the name for whoever decides at
first instance (čl. 31 st. 3, 39 st. 2, 41 st. 1, 45), so a municipal service has those duties only through the short name. Reading not taken: a penal provision is read
strictly, and čl. 49 means only the centres that are institutions; then nothing collides (`no_collision_if_institutions_only`).

**The service is the municipality.** The law on the basics of social protection (36/99 to 16/23) čl. 3 st. 1: the activity is carried out by 'ustanove socijalne zaštite ili
općinska služba za upravu'; st. 2 gives legal personality to the institutions only. Zakon o principima lokalne samouprave (49/06, 51/09) čl. 6: 'Jedinica lokalne samouprave ima
svojstvo pravnog lica.' As only persons commit misdemeanours (ZP čl. 2 st. 6), the legal person to be fined is the municipality.

**Kind.** Two duties on the decision about the misdemeanour. A fine presupposes liability (ZP čl. 2 st. 2), so a mitigated one collides too (`no_fine_is_allowed`). The fine of the
responsible person (ZJN čl. 49 st. 2) is not affected.

**Priority.** One legal order, one rank. The ZJN is later; the clause of ZP čl. 113 st. 2 points to the ZP: unsettled (`docs/method/conflicts--fines-and-penalties.md`, "Čl. 113").
The ZJN has no clause of its own on other laws in this matter. If the ZP's clause did not reach later laws, the ZJN would prevail (`settled_if_clause_not_prospective`).
-/

namespace BihLaw.Findings.Bih2588

/-- Who decides at first instance (ZJN čl. 27). -/
inductive Body where
  /-- a centre for social work that is an institution, a legal person of its own -/
  | centre
  /-- the municipality's own service for social protection -/
  | municipalService
  deriving Repr, DecidableEq

/-- The legal person that answers for the body. -/
inductive Person where
  | institution
  | municipality
  deriving Repr, DecidableEq

/-- 36/99 čl. 3 and the law on local self-government čl. 6 (quoted above). -/
def Body.person : Body → Person
  | .centre => .institution
  | .municipalService => .municipality

/-- What 'centar za socijalni rad' means in čl. 49. -/
inductive Reading where
  /-- the short name of čl. 27 -/
  | shortName
  /-- only the institutions -/
  | institutionsOnly
  deriving Repr, DecidableEq

def Named : Reading → Body → Prop
  | .shortName, _ => True
  | .institutionsOnly, b => b = .centre

structure Case where
  body : Body
  /-- the right belongs to the beneficiary under the ZJN -/
  rightExists : Bool
  /-- it was denied or limited contrary to the ZJN, culpably (ZP čl. 2 st. 2) -/
  denied : Bool
  deriving Repr

/-- The decision on the misdemeanour of the legal person. -/
inductive Decision where
  /-- held liable and fined this amount, in KM -/
  | fined (amount : Nat)
  | notLiable
  deriving Repr, DecidableEq

def benefitsAct : String := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"

def misdemeanourAct : String := "Zakon o prekršajima"

/-- ZJN čl. 49 st. 1 tač. a with čl. 27 (quoted above). Conditions: a body the name covers, a right that belongs to the beneficiary, denied or limited contrary to the law.
Compliant: a fine of 2.000 to 10.000 KM. -/
def fineOwed (r : Reading) : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := benefitsAct, gazette := "Službene novine Federacije BiH 13/25, 36/26",
                article := "čl. 49 st. 1 tač. a, čl. 27" }
    enacted := 20250301
    scope := fun c => Named r c.body ∧ c.rightExists = true ∧ c.denied = true
    deontic := .duty fun _ d => ∃ x, d = .fined x ∧ 2000 ≤ x ∧ x ≤ 10000 }

/-- ZP čl. 10 (quoted above). Condition: the legal person is a municipality. Compliant: it is not held liable. By čl. 113 st. 2 it applies where other laws of the
Federation are contrary to it. -/
def notLiable : Norm Case Decision :=
  { source := { jurisdiction := .fbih, rank := .law, act := misdemeanourAct, gazette := "Službene novine Federacije BiH 63/14, 19/25",
                article := "čl. 10, čl. 113 st. 2" }
    enacted := 20140814
    scope := fun c => c.body.person = .municipality
    overrides := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ misdemeanourAct
    deontic := .duty fun _ d => d = .notLiable }

/-- A municipal service refuses a disability benefit to a person who has the right to it. -/
def witness : Case := ⟨.municipalService, true, true⟩

/-- The clause of ZP čl. 113 st. 2 points to the ZP. -/
theorem clause_for_misdemeanour_law (r : Reading) : PrevailsBy .express notLiable (fineOwed r) := by
  cases r <;> exact Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

/-- *Lex posterior* points to the ZJN. -/
theorem later_benefits_law (r : Reading) : PrevailsBy .posterior (fineOwed r) notLiable := by
  cases r <;> exact ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The rules point opposite ways. -/
theorem unsettled (r : Reading) : ¬ Settled (fineOwed r) notLiable ∧ ¬ Settled notLiable (fineOwed r) :=
  ⟨fun h => h.2 .express (clause_for_misdemeanour_law r), fun h => h.2 .posterior (later_benefits_law r)⟩

/-- The witness in words: where a municipality has no centre for social work, its own service refuses a benefit to a person who meets the conditions. By the short name of čl. 27
the service is a 'centar za socijalni rad', so čl. 49 st. 1 tač. a has it fined; the legal person is the municipality, which ZP čl. 10 says cannot be liable. -/
theorem conflict : GenuineConflict (fineOwed .shortName) notLiable :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨trivial, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩,
    unsettled .shortName⟩

/-- A fine below the range (mitigating circumstances) is no way out: čl. 10 allows no fine at all. -/
theorem no_fine_is_allowed (x : Nat) : Decision.fined x ≠ .notLiable := fun h => Decision.noConfusion h

/-- Control: if čl. 49 means only the centres that are institutions, nothing collides. -/
theorem no_collision_if_institutions_only (c : Case) : ¬ Collide (fineOwed .institutionsOnly) notLiable c := by
  intro ⟨h1, h2, _⟩
  have hc : c.body = .centre := h1.1.1
  have hm : c.body.person = .municipality := h2.1
  rw [hc] at hm
  exact Person.noConfusion hm

/-- Control: a centre that is an institution is fined, and ZP čl. 10 does not name it. -/
theorem no_collision_centre (r : Reading) (a b : Bool) : ¬ Collide (fineOwed r) notLiable ⟨.centre, a, b⟩ :=
  fun ⟨_, h, _⟩ => Person.noConfusion h.1

/-- Neither norm is the narrower: the fine also reaches centres that are institutions, and ZP čl. 10 municipalities that denied nothing. -/
theorem not_special : ¬ MoreSpecific (fineOwed .shortName) notLiable ∧ ¬ MoreSpecific notLiable (fineOwed .shortName) :=
  ⟨not_moreSpecific_of (t := ⟨.centre, true, true⟩) ⟨trivial, rfl, rfl⟩ (fun h => Person.noConfusion h),
    not_moreSpecific_of (t := ⟨.municipalService, true, false⟩) rfl (fun h => Bool.false_ne_true h.2.2)⟩

/-- The fine for the municipal services alone, compared on its own. -/
def fineOwedService : Norm Case Decision :=
  { fineOwed .shortName with scope := fun c => c.body = .municipalService ∧ c.rightExists = true ∧ c.denied = true }

/-- Control: compared alone, that rule is strictly narrower than ZP čl. 10 and later. The clause still points to the ZP, so the conflict stays. -/
theorem conflict_service_alone : MoreSpecific fineOwedService notLiable ∧ GenuineConflict fineOwedService notLiable := by
  refine ⟨⟨fun t h => ?_, ⟨.municipalService, true, false⟩, rfl, fun h => Bool.false_ne_true h.2.2⟩, witness, ?_, ?_, ?_⟩
  · show t.body.person = .municipality
    rw [h.1]; rfl
  · exact ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      fun _ ⟨⟨_, h1, _⟩, h2⟩ => Decision.noConfusion (h1.symm.trans h2)⟩
  · exact fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩)
  · exact fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- The reading not taken: ZP čl. 113 st. 2 does not bind a later legislator. -/
def notLiableNoClause : Norm Case Decision := { notLiable with overrides := fun _ => False }

/-- On that reading the later ZJN prevails and the collision is no defect. -/
theorem settled_if_clause_not_prospective : Settled (fineOwed .shortName) notLiableNoClause := by
  refine ⟨⟨.posterior, rfl, later_benefits_law .shortName⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact not_special.2 hp.2.2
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

end BihLaw.Findings.Bih2588
