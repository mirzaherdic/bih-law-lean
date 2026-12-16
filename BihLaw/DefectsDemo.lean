import BihLaw.Defects

/-!
# BihLaw.DefectsDemo

**Fictional** controls for the two defect kinds with a proof predicate (`BihLaw.Defects`, MH-357): the
fixtures BIH-9002 (a dead rule) and BIH-9003 (an impossible duty) of
`scripts/schema/fixtures/defect_kinds.json`, each proved, and a repaired version of each proved **not** to
be a defect. `scripts/audit/test_audit.py` checks that the defect proofs, reused on the repaired norms, fail
to compile (`scripts/audit/fixtures/DeadRuleFalseProof.lean`, `ImpossibleDutyFalseProof.lean`). Nothing
here cites a real act or is a finding.
-/

namespace BihLaw.DefectsDemo

/-! ## A dead rule (fixture BIH-9002) -/

/-- A person, by age in completed years. -/
structure Person where
  age : Nat

def benefitSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o fiktivnoj naknadi (fictional fixture)",
    gazette := "fictional", article := "čl. 5 st. 2" }

/-- čl. 5 st. 2: "Pravo na naknadu ima lice mlađe od 18 godina koje je navršilo 65 godina života." Both
conditions bind the same person ('lice … koje'): under 18 and at least 65. The right is the authority's
duty to grant the benefit (`true`). -/
def benefit : Norm Person Bool :=
  { source := benefitSource, scope := fun p => p.age < 18 ∧ 65 ≤ p.age,
    deontic := .duty fun _ c => c = true }

/-- No age is below 18 and at least 65: the rule is dead. -/
theorem benefit_dead : DeadRule benefit := fun p h => by
  simp only [benefit] at h
  omega

/-- The repaired čl. 5 st. 2: "… lice mlađe od 18 godina ili lice koje je navršilo 65 godina života." -/
def benefitRepaired : Norm Person Bool :=
  { benefit with scope := fun p => p.age < 18 ∨ 65 ≤ p.age }

/-- A person of 70 meets the repaired condition, so it is not a dead rule. -/
theorem benefitRepaired_live : ¬ DeadRule benefitRepaired :=
  not_deadRule_of_scope (s := ⟨70⟩) (Or.inr (by decide))

/-! ## An impossible duty (fixture BIH-9003) -/

/-- What a filing asks for: the first entry in the register, or a change of an entry. -/
inductive Application where
  | entry
  | change
  deriving DecidableEq

/-- A filing with the register, and whether the association is entered at the time it files. -/
structure Filing where
  application : Application
  entered : Bool

/-- What a filing encloses: here, whether it encloses the certificate of entry. -/
structure Enclosure where
  certificate : Bool

def registerArt (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o fiktivnom registru (fictional fixture)",
    gazette := "fictional", article }

/-- čl. 12: "Uvjerenje o upisu izdaje se nakon upisa u registar." A certificate of entry exists only once
the association is entered (taking it to exist as soon as it is entered only helps compliance). -/
def CertificateExists (s : Filing) : Prop := s.entered = true

/-- čl. 7: "Podnosilac je dužan uz prijavu za upis u registar priložiti uvjerenje o upisu u registar."
Every application for entry; complying means enclosing the certificate, which can be enclosed only if
it exists (čl. 12). -/
def enclose : Norm Filing Enclosure :=
  { source := registerArt "čl. 7", scope := fun s => s.application = .entry,
    deontic := .duty fun s c => c.certificate = true ∧ CertificateExists s }

/-- An association not yet entered files its first application for entry: čl. 7 governs it, and no
filing complies, since the certificate it must enclose is issued only after the entry it applies for. -/
theorem enclose_impossible : ImpossibleDuty enclose :=
  ⟨⟨.entry, false⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Bool.false_ne_true h.2⟩

/-- The repaired čl. 7: "Podnosilac je dužan uz prijavu za promjenu upisa priložiti uvjerenje o upisu u
registar.", with the repaired čl. 10a: "Promjenu upisa može tražiti udruženje upisano u registar." -/
def encloseRepaired : Norm Filing Enclosure :=
  { enclose with scope := fun s => s.application = .change ∧ s.entered = true }

/-- Every filing the repaired čl. 7 governs is by an entered association, which can enclose its
certificate: no impossible duty. -/
theorem encloseRepaired_possible : ¬ ImpossibleDuty encloseRepaired :=
  not_impossibleDuty_of_meetable rfl fun _ ha => ⟨⟨true⟩, rfl, ha.1.2⟩

end BihLaw.DefectsDemo
