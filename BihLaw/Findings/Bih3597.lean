import BihLaw.Findings.Bih3591

/-!
# BIH-3597 (rejected): health contribution of social protection beneficiaries: from the municipal budget (RS Zakon o doprinosima čl. 20 st. 2) vs from the budget of the Republic (Zakon o obaveznom zdravstvenom osiguranju čl. 103 st. 3)

Decided in MH-2526. Source of the first law: `BihLaw/Findings/Bih3591.lean`.

* Zakon o doprinosima čl. 20 st. 2: 'Za lica iz člana 8. stav 1. tačka 4) ovog zakona **uplata** doprinosa vrši se transferom sredstava iz budžeta jedinice lokalne samouprave putem nadležnih organa, odnosno, službi
  za socijalni rad.' Čl. 8 st. 1 says of the same persons that 'Republika, odnosno jedinica lokalne samouprave' secures their insurance.
* Zakon o obaveznom zdravstvenom osiguranju ("ZOZO") čl. 103 st. 3: 'iz budžeta Republike **obezbjeđuju se sredstva** za doprinos … za lica za koja je u skladu sa posebnim propisima obezbijeđen status osiguranog lica'.
  Čl. 103 st. 2 leaves the payment to 'propisi kojim se uređuje oblast doprinosa'.
* Zakon o socijalnoj zaštiti ("ZSZ"), the 'posebni propis' for these persons, on financial assistance and the supplement for assistance and care: 'budžet Republike obezbjeđuje sredstva za zdravstveno osiguranje u
  visini od 50% od potrebnog iznosa' (čl. 133 st. 2), and the unit of local self-government the same 50% (čl. 134 st. 2). Čl. 135 st. 2 and 3: the minister's instruction lays down how the money secured under čl. 133
  in the budget of the Republic is paid 'jedinicama lokalne samouprave'.

**Two steps.** Čl. 20 st. 2 says who pays the contribution to the Fund, čl. 103 st. 3 who provides money for it. The Republic gives its share to the municipality, and the municipal budget pays the whole contribution. Čl. 103 st. 3
does not say that the Republic's share is the whole, and ZSZ, which divides the cost, is the regulation it refers to. An inference from čl. 133 to 135 ZSZ: no clause of either law says that čl. 20 st. 2 speaks of payment alone.

For placement in an institution or a foster family (ZSZ čl. 41, 45) čl. 134 st. 3 names the municipal budget and no share of the Republic. The model therefore takes the strictest reading of čl. 103 st. 3 for them, the whole amount.
The two steps fit even then. `conflict_if_sole_source` is the reading not taken: each article names the budget that bears the cost, with nothing passed on.
-/

namespace BihLaw.Findings.Bih3597

open BihLaw BihLaw.Findings.Bih3591

def zozo (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o obaveznom zdravstvenom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 93/22, 132/22, 67/26", article := article }

def zsz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o socijalnoj zaštiti",
    gazette := "Službeni glasnik Republike Srpske 37/12, 90/16, 94/19, 42/20, 36/22, 59/26", article := article }

/-- The special regulation that gives a person the status of an insured person. -/
inductive Ground where
  /-- ZSZ čl. 29, 35: financial assistance, or the supplement for assistance and care by another person -/
  | cashOrCare
  /-- ZSZ čl. 41, 45: placement in an institution or in a foster family -/
  | placement
  /-- another special regulation (ZOZO čl. 15 tač. 17: fighters, war victims, refugees and returnees) -/
  | other
  deriving DecidableEq, Repr

/-- A person not insured on another ground (čl. 8 st. 2; ZSZ čl. 29, 35, 41, 45), in one month. -/
structure Person where
  ground : Ground
  /-- Half of the health contribution due for the month, so that the 50% is exact. -/
  half : Nat
  deriving Repr

/-- The contribution due. -/
def Person.due (p : Person) : Nat := 2 * p.half

/-- čl. 8 st. 1 tač. 4: 'lice koje je korisnik prava u skladu sa zakonom kojim se uređuje prava iz oblasti socijalne zaštite' -/
def Social (p : Person) : Prop := p.ground ≠ .other

/-- What the two budgets do in the month. -/
structure Money where
  /-- provided by the budget of the Republic for the contribution -/
  republicProvides : Nat
  /-- provided by the municipality from its own funds -/
  municipalityProvides : Nat
  /-- paid to the Health Insurance Fund by transfer from the municipal budget -/
  municipalityPays : Nat

/-- The Republic's share: half for the rights of ZSZ čl. 133 st. 2; the whole, the strictest reading of ZOZO čl. 103 st. 3, where the special regulation read here states none. -/
def republicShare (p : Person) : Nat := if p.ground = .cashOrCare then p.half else p.due

/-- Zakon o doprinosima čl. 20 st. 2 (in force 1. 1. 2018, čl. 33). -/
def cl20 : Norm Person Money :=
  { source := zd "čl. 20 st. 2", enacted := 20180101, scope := Social, deontic := .duty fun p m => m.municipalityPays = p.due }

/-- ZOZO čl. 103 st. 3 (93/22, in force 29. 9. 2022, čl. 118: the eighth day). Condition: the status of an insured person rests on special regulations, as for everyone modelled. -/
def cl103 : Norm Person Money :=
  { source := zozo "čl. 103 st. 3", enacted := 20220929, scope := fun _ => True, deontic := .duty fun p m => m.republicProvides = republicShare p }

/-- ZSZ čl. 134 st. 2 (37/12, in force 5. 5. 2012, čl. 152): the municipality's half. -/
def cl134 : Norm Person Money :=
  { source := zsz "čl. 134 st. 2", enacted := 20120505, scope := fun p => p.ground = .cashOrCare
    deontic := .duty fun p m => m.municipalityProvides = p.half }

/-- The Republic provides its share and the municipality pays the contribution: the finding is rejected. -/
theorem no_conflict : ¬ GenuineConflict cl20 cl103 := by
  rintro ⟨p, hc, _⟩
  exact hc.2.2 ⟨republicShare p, 0, p.due⟩ ⟨rfl, rfl⟩

/-- For financial assistance and the supplement for care, one conduct meets both articles and both halves of ZSZ čl. 133 st. 2 and 134 st. 2, and what the municipality pays is exactly what the two budgets provide. -/
theorem halves_add_up (p : Person) (h : p.ground = .cashOrCare) :
    ∃ m : Money, m.municipalityPays = p.due ∧ m.republicProvides = republicShare p ∧ m.republicProvides = p.half ∧
      m.municipalityProvides = p.half ∧ m.municipalityPays = m.republicProvides + m.municipalityProvides := by
  refine ⟨⟨p.half, p.half, p.due⟩, rfl, ?_, rfl, rfl, ?_⟩
  · simp [republicShare, h]
  · show 2 * p.half = p.half + p.half
    omega

/-- The reading not taken. Conduct: how much of the contribution the budget of the Republic bears; the municipal budget bears the rest. -/
def cl20Sole : Norm Person Nat := { source := cl20.source, enacted := cl20.enacted, scope := cl20.scope, deontic := .duty fun _ r => r = 0 }
def cl103Sole : Norm Person Nat :=
  { source := cl103.source, enacted := cl103.enacted, scope := cl103.scope, deontic := .duty fun p r => r = republicShare p }

/-- Control: if each article named the budget that finally bears the cost, they would collide, and the narrower rule is the earlier one. Witness: a recipient of financial assistance whose contribution is 200. -/
theorem conflict_if_sole_source : GenuineConflict cl20Sole cl103Sole := by
  refine ⟨⟨.cashOrCare, 100⟩, ⟨Norm.applies_of_no_exceptions rfl (by simp [cl20Sole, cl20, Social]), Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, fun _ _ => trivial, ⟨.other, 100⟩, trivial, by simp [cl20Sole, cl20, Social]⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩
  intro r ⟨h, h'⟩
  have h1 : r = 0 := h
  have h2 : r = 100 := h'
  omega

end BihLaw.Findings.Bih3597
