import BihLaw.Defeasible

/-!
# BIH-3423, cross-check (MH-2506)

A second formalization, written from the articles without the first one. Zakon o radu (FBiH): a branch
collective agreement for public institutions founded by a town or municipality that are budget users.
Who concludes it on the employers' side?

* čl. 138 st. 3: for employees of "javnih ustanova i drugih budžetskih korisnika", "nadležna ministarstva,
  odnosno Vlada Federacije i nadležna ministarstva i vlade kantona s jedne strane".
* čl. 138a st. 2: for "javne ustanove čiji je osnivač Federacija, kanton, grad ili općina",
  "reprezentativni sindikati i osnivači".

Čl. 138a was inserted by the amending act 89/18, which also amended čl. 138 (st. 1) and left its st. 3 as it
was. Neither article mentions the other. The conduct is who signs the agreement.
-/

namespace BihLaw.Findings.Bih3423CrossCheck

/-- The kind of collective agreement (čl. 137 st. 1). -/
inductive Level where
  | general | branch | individual
  deriving DecidableEq

/-- The employers whose employees the agreement is for. -/
inductive Employer where
  | civilServiceBody | judiciary | publicInstitution | publicEnterprise | company | other
  deriving DecidableEq

/-- Who founded the employers. -/
inductive Founder where
  | federation | canton | town | municipality | someoneElse
  deriving DecidableEq

/-- A collective agreement to be concluded, for employers of one kind and one kind of founder. -/
structure Agreement where
  level : Level
  employer : Employer
  founder : Founder
  /-- The employers are entered in a budget as budget users ("ostali koji su u budžet uvršteni kao budžetski
  korisnici", Zakon o budžetima u FBiH, čl. 2 st. 1 tač. 9). -/
  budgetUser : Bool

/-- Those who may sign for the employers' side. -/
inductive Body where
  | federalGovernment | federalMinistry | cantonalGovernment | cantonalMinistry
  | town | municipality | employersAssociation
  deriving DecidableEq

/-- Who signs: the bodies on the employers' side, and whether the representative trade union signs on the
other. -/
structure Signing where
  employersSide : Body → Bool
  representativeUnion : Bool

def zor (article : String) : Source := {
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o radu"
  gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24"
  article := article }

/-- The bodies čl. 138 st. 3 names. No body of a town or municipality is among them. -/
def ministryOrGovernment : Body → Prop
  | .federalGovernment | .federalMinistry | .cantonalGovernment | .cantonalMinistry => True
  | _ => False

/-- The employers of čl. 138 st. 3: "organima državne službe, sudske vlasti, javnih ustanova i drugih
budžetskih korisnika". "Drugih" makes the public institutions budget users too, so a public institution
outside every budget is left out. -/
def budgetSector (s : Agreement) : Prop :=
  s.employer = .civilServiceBody ∨ s.employer = .judiciary ∨ s.budgetUser = true

/-- Čl. 138 st. 3: "Granske kolektivne ugovore za zaposlene u organima državne službe, sudske vlasti, javnih
ustanova i drugih budžetskih korisnika zaključuju nadležna ministarstva, odnosno Vlada Federacije i nadležna
ministarstva i vlade kantona s jedne strane i reprezentativni sindikati … s druge strane."

Conditions: a branch agreement, for employees of the budget sector. The founder is not a condition. The
employers' side is one or more of the named bodies and nobody else; which of them is competent is left
open here, as no answer brings in a town or municipality. -/
def ministriesConclude : Norm Agreement Signing where
  source := zor "čl. 138 st. 3"
  scope := fun s => s.level = .branch ∧ budgetSector s
  deontic := .duty fun _ c =>
    c.representativeUnion = true ∧ (∃ b, c.employersSide b = true) ∧
      ∀ b, c.employersSide b = true → ministryOrGovernment b

/-- The body or bodies through which a founder signs. -/
def signsFor : Founder → Body → Prop
  | .federation, b => b = .federalGovernment ∨ b = .federalMinistry
  | .canton, b => b = .cantonalGovernment ∨ b = .cantonalMinistry
  | .town, b => b = .town
  | .municipality, b => b = .municipality
  | .someoneElse, _ => False

/-- Signed by the union and, for the employers, by the founders alone. -/
def byFounders (s : Agreement) (c : Signing) : Prop :=
  c.representativeUnion = true ∧ (∃ b, c.employersSide b = true) ∧
    ∀ b, c.employersSide b = true → signsFor s.founder b

/-- Čl. 138a st. 2: "Granske kolektivne ugovore za javna preduzeća i javne ustanove čiji je osnivač Federacija,
kanton, grad ili općina, zaključuju reprezentativni sindikati i osnivači."

Conditions: a branch agreement, for public enterprises or public institutions, founded by the Federation, a
canton, a town or a municipality. How they are financed is not a condition. It empowers the founders to
conclude the agreement with the union. -/
def foundersConclude : Norm Agreement Signing where
  source := zor "čl. 138a st. 2"
  scope := fun s => s.level = .branch ∧
    (s.employer = .publicEnterprise ∨ s.employer = .publicInstitution) ∧ s.founder ≠ .someoneElse
  deontic := .permission byFounders

/-- A branch agreement for the municipal kindergartens of a canton, all entered in the municipal budgets. -/
def witness : Agreement :=
  { level := .branch, employer := .publicInstitution, founder := .municipality, budgetUser := true }

/-- The municipalities and the representative union sign. -/
def municipalitiesSign : Signing :=
  { employersSide := fun b => decide (b = .municipality), representativeUnion := true }

/-- Neither article is narrower: čl. 138a st. 2 also covers public enterprises outside the budget, čl. 138
st. 3 also the courts. Both stand in one act and neither has a clause on priority. -/
theorem unsettled :
    ¬ Settled foundersConclude ministriesConclude ∧ ¬ Settled ministriesConclude foundersConclude :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of
      (t := { witness with employer := .publicEnterprise, budgetUser := false })
      (by simp [foundersConclude, witness]) (by simp [ministriesConclude, budgetSector, witness]))
    (not_moreSpecific_of (t := { witness with employer := .judiciary })
      (by simp [ministriesConclude, budgetSector, witness]) (by simp [foundersConclude, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Municipal kindergartens that are budget users: public institutions founded by municipalities (čl. 138a
st. 2) and public institutions in the budget sector (čl. 138 st. 3). The first lets the municipalities
conclude the branch agreement with the union; under the second only ministries and governments may. -/
theorem conflict : GenuineConflict foundersConclude ministriesConclude := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (by simp [foundersConclude, witness]),
    Norm.applies_of_no_exceptions rfl (by simp [ministriesConclude, budgetSector, witness]),
    municipalitiesSign, ?_, ?_⟩, unsettled⟩
  · exact ⟨rfl, ⟨.municipality, rfl⟩, fun b h => by simpa [municipalitiesSign] using h⟩
  · intro h
    exact h.2.2 .municipality rfl

/-- Read as a duty too (the founders conclude it, nobody else for the employers), čl. 138a st. 2 leaves no
signing that honours both, for a town or a municipality. -/
theorem no_common_signing {s : Agreement} (hs : s.founder = .town ∨ s.founder = .municipality)
    (c : Signing) :
    ¬ (byFounders s c ∧ ∀ b, c.employersSide b = true → ministryOrGovernment b) := by
  intro ⟨⟨_, ⟨b, hb⟩, hf⟩, hm⟩
  have h1 := hf b hb
  have h2 := hm b hb
  rcases hs with h | h <;> rw [h] at h1 <;> simp only [signsFor] at h1 <;> subst h1 <;> exact h2

/-- Where the Federation or a canton is the founder, its government or ministry signs and both articles are
honoured: the conflict is confined to towns and municipalities. -/
theorem collide_only_local {s : Agreement} (h : Collide foundersConclude ministriesConclude s) :
    s.founder = .town ∨ s.founder = .municipality := by
  obtain ⟨⟨⟨_, _, hne⟩, _⟩, _, c, ⟨hu, hex, hall⟩, hn⟩ := h
  cases hf : s.founder with
  | town => exact Or.inl rfl
  | municipality => exact Or.inr rfl
  | someoneElse => exact absurd hf hne
  | federation =>
    refine absurd ⟨hu, hex, fun b hb => ?_⟩ hn
    have := hall b hb
    rw [hf] at this
    rcases this with h | h <;> subst h <;> trivial
  | canton =>
    refine absurd ⟨hu, hex, fun b hb => ?_⟩ hn
    have := hall b hb
    rw [hf] at this
    rcases this with h | h <;> subst h <;> trivial

/-- Control, reading not taken: if čl. 138a st. 2 covered only employers outside the budget (st. 1 of that
article gives branches "koja se finansiraju iz budžeta" to governments and ministries), nothing would fall
under both. St. 2 has no such words, and speaks of the founder, not of the money. -/
theorem no_overlap_if_unfunded (s : Agreement) :
    ¬ ((foundersConclude.scope s ∧ s.budgetUser = false) ∧ ministriesConclude.scope s) := by
  intro ⟨⟨⟨_, he, _⟩, hb⟩, _, h⟩
  rcases h with h | h | h
  · rw [h] at he; simp at he
  · rw [h] at he; simp at he
  · rw [hb] at h; cases h

end BihLaw.Findings.Bih3423CrossCheck
