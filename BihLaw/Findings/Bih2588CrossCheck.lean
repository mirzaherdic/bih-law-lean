import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2588, cross-check: a municipal social protection service fined as a 'centar za socijalni rad' vs no liability of a municipality for a misdemeanour

Second formalization, written in MH-2749 from the claim and the articles alone.

Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine (ZLI): Službene novine
Federacije BiH 13/25, in force 1. 3. 2025, amended by 36/26, which added items d) and e) to čl. 49 st. 1 and left its fine and item a) alone.
Zakon o prekršajima (ZP): 63/14, in force 14. 8. 2014; 19/25 changed neither čl. 2, čl. 10 nor čl. 113.

* ZLI čl. 49 st. 1 tač. a: 'Novčanom kaznom od 2.000,00 KM do 10.000,00 KM kaznit će se za prekršaj centar za socijalni rad ako: a) korisniku
  protivno odredbama ovog zakona, uskrati ili ograniči prava koja mu pripadaju'.
* ZLI čl. 27: 'Postupak … u prvostepenom postupku, provode centri za socijalni rad i općinske službe socijalne zaštite sa područja Federacije,
  kojima su povjereni poslovi socijalne zaštite, … (u daljnjem tekstu: centri za socijalni rad)'.
* ZP čl. 10: 'Za prekršaj ne mogu biti odgovorni Federacija, kanton, grad, općina i mjesne zajednice.'
* ZP čl. 2 st. 6: 'Prekršaj mogu počiniti fizička i pravna lica.' St. 2: liability presupposes a 'protivpravnu skrivljenu radnju'.
* ZP čl. 113 st. 2: 'U slučaju da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.'
* Zakon o osnovama socijalne zaštite … čl. 3 st. 1: the activity is carried out by 'ustanove socijalne zaštite ili općinska služba za
  upravu'; st. 2: 'Ustanove socijalne zaštite imaju svojstvo pravnog lica.'
* Zakon o principima lokalne samouprave čl. 6: 'Jedinica lokalne samouprave ima svojstvo pravnog lica.'

**Who answers for the service.** Only natural and legal persons commit misdemeanours. A municipal service is an administrative body of the
municipality (Zakon o organizaciji organa uprave u Federaciji BiH, 35/05, čl. 49 st. 1), and no article read gives it legal personality; the
legal person is the municipality. That a fine 'on the centre' then falls on the municipality is an inference. If the fine were meant for the
service itself, čl. 2 st. 6 would exclude it (`conflict_if_service_itself`). Čl. 54 st. 3 of that law lets a founding act give personality to
support services set up for the bodies' own needs; the model keeps personality as a condition (`no_collision_if_legal_person`).

**Priority.** The ZLI is later; the clause of ZP čl. 113 st. 2 points to the ZP. The conditions cross. The ZLI has no clause on other laws
but čl. 6, on the administrative procedure.
-/

namespace BihLaw.Findings.Bih2588CrossCheck

/-- The body whose act is judged. -/
inductive Body where
  /-- A centre for social work set up as an institution. -/
  | centre
  /-- 'općinska služba socijalne zaštite'. -/
  | municipalService
  /-- Any other body or legal person. -/
  | other
  deriving Repr, DecidableEq

/-- A misdemeanour case about an act of a body. -/
structure Case where
  body : Body
  /-- The municipal service has been given legal personality of its own. -/
  servicePersonality : Bool
  /-- 'kojima su povjereni poslovi socijalne zaštite' (ZLI čl. 27). -/
  entrusted : Bool
  /-- The body denied or limited, contrary to the ZLI, a right that belongs to the beneficiary (čl. 49 st. 1 tač. a). -/
  deniedRight : Bool
  /-- The act was culpable (ZP čl. 2 st. 2, 3 and 5). -/
  culpable : Bool
  /-- Circumstances that let the court go below the range (ZP čl. 19; the reprimand of čl. 27 needs a range of at most 3.000 KM). -/
  mitigating : Bool
  deriving Repr

/-- Whether the legal person that answers for the body is found liable, and its fine in KM (0: none). -/
structure Decision where
  liable : Bool
  fine : Nat
  deriving Repr

/-- The legal person that answers for the body. -/
inductive Bearer where
  | itself
  | municipality
  deriving Repr, DecidableEq

/-- An institution is a legal person; a municipal service without personality acts for the municipality. -/
def Case.bearer (s : Case) : Bearer :=
  if s.body = .municipalService ∧ s.servicePersonality = false then .municipality else .itself

/-- 'centri za socijalni rad' as ZLI čl. 27 defines them for the rest of the law. -/
def Case.centreInLaw (s : Case) : Prop :=
  (s.body = .centre ∨ s.body = .municipalService) ∧ s.entrusted = true

def disabilitySource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o jedinstvenim načelima i okviru materijalne podrške licima sa invaliditetom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 13/25, 36/26", article := "čl. 49 st. 1 tač. a" }

def misdemeanourSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article := article }

/-- ZLI čl. 49 st. 1 tač. a with čl. 27 (quoted above). Conditions: a centre in the sense of čl. 27, a right denied or limited contrary to the
law, culpably. Compliant: whoever answers for the centre is liable and, without mitigating circumstances, fined 2.000 to 10.000 KM. -/
def fineCentre : Norm Case Decision :=
  { source := disabilitySource
    enacted := 20250301
    scope := fun s => s.centreInLaw ∧ s.deniedRight = true ∧ s.culpable = true
    deontic := .duty fun s d => d.liable = true ∧ (s.mitigating = true ∨ (2000 ≤ d.fine ∧ d.fine ≤ 10000)) }

/-- ZP čl. 113 st. 2: the other laws of the Federation give way. -/
def clause (src : Source) : Prop :=
  src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"

/-- ZP čl. 10 (quoted above). Condition: the one who would answer is a municipality, for any misdemeanour. Compliant: not liable, no fine. The
other persons čl. 10 lists do not occur in the model. -/
def municipalityNotLiable : Norm Case Decision :=
  { source := misdemeanourSource "čl. 10"
    enacted := 20140814
    scope := fun s => s.bearer = .municipality
    overrides := clause
    deontic := .duty fun _ d => d.liable = false ∧ d.fine = 0 }

/-- A municipal service entrusted with social protection culpably denies a beneficiary the personal disability benefit the law gives them. -/
def witness : Case :=
  { body := .municipalService, servicePersonality := false, entrusted := true, deniedRight := true, culpable := true, mitigating := false }

theorem later_disability_law : PrevailsBy .posterior fineCentre municipalityNotLiable :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem clause_for_misdemeanour_law : PrevailsBy .express municipalityNotLiable fineCentre :=
  Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩

/-- The rules point opposite ways. -/
theorem unsettled : ¬ Settled fineCentre municipalityNotLiable ∧ ¬ Settled municipalityNotLiable fineCentre :=
  ⟨fun h => h.2 .express clause_for_misdemeanour_law, fun h => h.2 .posterior later_disability_law⟩

/-- The witness in words: a municipal social protection service, entrusted with these affairs, culpably denies a beneficiary the personal
disability benefit that belongs to them. It is a 'centar za socijalni rad' (ZLI čl. 27), so it is to be fined 2.000 to 10.000 KM (čl. 49 st. 1
tač. a). It is no legal person; the municipality it belongs to is, and cannot be liable for a misdemeanour (ZP čl. 10). -/
theorem conflict : GenuineConflict fineCentre municipalityNotLiable :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨Or.inr rfl, rfl⟩, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (show witness.bearer = .municipality by decide),
      fun _ ⟨h, h'⟩ => Bool.false_ne_true (h'.1.symm.trans h.1)⟩,
    unsettled⟩

/-- The conditions cross: a centre that is an institution, and another misdemeanour of a municipality. -/
theorem not_special :
    ¬ MoreSpecific fineCentre municipalityNotLiable ∧ ¬ MoreSpecific municipalityNotLiable fineCentre :=
  ⟨not_moreSpecific_of (t := { witness with body := .centre }) ⟨⟨Or.inl rfl, rfl⟩, rfl, rfl⟩
      (show ¬ Case.bearer { witness with body := .centre } = .municipality by decide),
    not_moreSpecific_of (t := { witness with deniedRight := false })
      (show Case.bearer { witness with deniedRight := false } = .municipality by decide) (fun h => Bool.false_ne_true h.2.1)⟩

/-! ## Controls: other readings -/

/-- ZP čl. 2 st. 6 (quoted above): a unit that is neither a natural nor a legal person commits no misdemeanour. -/
def onlyPersons : Norm Case Decision :=
  { source := misdemeanourSource "čl. 2 st. 6"
    enacted := 20140814
    scope := fun s => s.body = .municipalService ∧ s.servicePersonality = false
    overrides := clause
    deontic := .duty fun _ d => d.liable = false ∧ d.fine = 0 }

/-- If čl. 49 meant the service itself and not the municipality, it would collide with čl. 2 st. 6 in the same situation. -/
theorem conflict_if_service_itself : GenuineConflict fineCentre onlyPersons :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨Or.inr rfl, rfl⟩, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ ⟨h, h'⟩ => Bool.false_ne_true (h'.1.symm.trans h.1)⟩,
    fun h => h.2 .express (Or.inr ⟨⟨rfl, rfl, by decide⟩, rfl, rfl⟩),
    fun h => h.2 .posterior ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- A service with legal personality of its own answers itself, and nothing collides. -/
theorem no_collision_if_legal_person (s : Case) (h : s.servicePersonality = true) :
    ¬ Collide fineCentre municipalityNotLiable s := by
  intro hc
  have hb : s.bearer = .municipality := hc.2.1.1
  simp [Case.bearer, h] at hb

/-- The narrow reading: čl. 49 fines only centres that are legal persons, against the definition of čl. 27. -/
def fineInstitutionsOnly : Norm Case Decision :=
  { fineCentre with scope := fun s => fineCentre.scope s ∧ s.bearer = .itself }

theorem no_conflict_if_institutions_only : ¬ GenuineConflict fineInstitutionsOnly municipalityNotLiable := by
  intro ⟨_, hc, _⟩
  have h1 := hc.1.1.2
  have h2 : Case.bearer _ = .municipality := hc.2.1.1
  rw [h2] at h1
  exact Bearer.noConfusion h1

/-- The reading not taken: čl. 113 st. 2 does not reach later laws. -/
def notLiableNoClause : Norm Case Decision := { municipalityNotLiable with overrides := fun _ => False }

/-- Then the later disability law prevails. -/
theorem settled_if_clause_not_prospective : Settled fineCentre notLiableNoClause := by
  refine ⟨⟨.posterior, rfl, later_disability_law⟩, ?_⟩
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

end BihLaw.Findings.Bih2588CrossCheck
