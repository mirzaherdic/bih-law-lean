import BihLaw.Defeasible

/-!
# BIH-3899: the supervisory board issues new shares up to a third of the capital: by its own power (FBiH Zakon o privrednim društvima čl. 257 tač. m) and only when authorised (čl. 130 st. 1 tač. a, čl. 129 st. 1)

Formalized in MH-84. Službene novine Federacije BiH 81/15, 75/21.

* čl. 257 tač. m: 'Nadzorni odbor dioničkog društva nadležan je da: … m) odobrava emisiju novih dionica postojeće klase u iznosu do trećine zbira nominalne vrijednosti postojećih dionica i određuje iznos, vrijeme prodaje i cijenu ovih dionica koja ne može biti manja od
  prosječne tržišne vrijednosti postojećih dionica iste klase u 30 uzastopnih dana prije dana donošenja odluke.'
* čl. 129 st. 1: 'Povećanje osnovnog kapitala vrši se na osnovu odluke koju, na prijedlog nadzornog odbora, donosi skupština dioničkog društva …'
* čl. 130 st. 1: 'Nadzorni odbor dioničkog društva može statutom ili odlukom skupštine biti ovlašten za donošenje odluke o povećanju osnovnog kapitala i to: a) emisijom novih dionica; …' St. 2: 'najviše do jedne trećine iznosa osnovnog kapitala na dan donošenja odluke.' St. 3: the
  authorisation 'važi najduže pet godina'.

**What is compared.** Both speak to the board of every joint-stock company and ask what issue of shares it may decide. Class, amount and price are features of the decision, so they stand in the conduct; the authorisation is a fact of the company.
Čl. 257 tač. m names no authorisation. Its item h is built the same way (transactions of 15 to 33 % of the assets are the board's, larger ones the meeting's by čl. 234 tač. j), which speaks for a power of its own; čl. 234 tač. b (the meeting decides on new shares of an existing class) and the
fine of čl. 367 tač. d for an increase against čl. 130 speak the other way.

**Readings not taken** (controls): item m only describes the power čl. 130 lets the company give (`no_collision_if_item_describes`); the issues item m names compared as cases with all increases by the board (`settled_if_issues_are_cases`: item m is then narrower and prevails).
-/

namespace BihLaw.Findings.Bih3899

open BihLaw

/-- A joint-stock company whose earlier shares are paid in full (čl. 139 st. 1), on the day its supervisory board decides. Amounts in KM. -/
structure Company where
  /-- the sum of the nominal value of the existing shares: the basic capital -/
  capital : Nat
  /-- years since the statute or a decision of the general meeting authorised the board; none: never -/
  authorisedSince : Option Nat
  deriving Repr

/-- An issue of new shares the board decides. -/
structure Issue where
  existingClass : Bool
  /-- total nominal value of the new shares -/
  nominalTotal : Nat
  /-- price of one share -/
  price : Nat
  /-- nominal value of one share (čl. 128 st. 1: the price is not lower) -/
  nominalValue : Nat
  /-- average market value of the existing shares of the class in the 30 days before -/
  marketAverage : Nat
  deriving Repr

/-- What item m names: an existing class, up to a third, at a price not below the average market value (and not below the nominal value, čl. 128 st. 1). -/
def ItemM (s : Company) (c : Issue) : Prop :=
  c.existingClass = true ∧ 3 * c.nominalTotal ≤ s.capital ∧ c.marketAverage ≤ c.price ∧ c.nominalValue ≤ c.price

/-- The authorisation of čl. 130 st. 1 and 3 exists and is not older than five years. -/
def Company.Authorised (s : Company) : Prop := ∃ y, s.authorisedSince = some y ∧ y ≤ 5

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o privrednim društvima", gazette := "Službene novine Federacije BiH 81/15, 75/21", article := article }

/-- Čl. 257 tač. m (quoted above): the board may decide such an issue. -/
def ownPower : Norm Company Issue :=
  { source := src "čl. 257 tač. m", enacted := 20151022, scope := fun _ => True, deontic := .permission ItemM }

/-- Čl. 130 st. 1 to 3 with čl. 129 st. 1 (quoted above): the board decides an increase by new shares only when authorised, and up to a third. -/
def onlyAuthorised : Norm Company Issue :=
  { source := src "čl. 130 st. 1 tač. a, čl. 129 st. 1", enacted := 20151022, scope := fun _ => True, deontic := .duty fun s c => s.Authorised ∧ 3 * c.nominalTotal ≤ s.capital }

/-- Capital of 1.000.000 KM; neither the statute nor the meeting ever authorised the board. -/
def witness : Company := { capital := 1000000, authorisedSince := none }

/-- New ordinary shares for 200.000 KM, a fifth of the capital, at 12 KM each; nominal value 10 KM, average market value 11 KM. -/
def issue : Issue := { existingClass := true, nominalTotal := 200000, price := 12, nominalValue := 10, marketAverage := 11 }

theorem issue_itemM : ItemM witness issue := ⟨rfl, by decide, by decide, by decide⟩

theorem witness_not_authorised : ¬ witness.Authorised := fun ⟨_, h, _⟩ => Option.noConfusion h

/-- The board of the witness falls under both: item m allows the issue, čl. 130 and 129 leave it to the meeting. One act, the same cases, no clause that orders them. -/
theorem conflict : GenuineConflict ownPower onlyAuthorised :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, issue, issue_itemM, fun h => witness_not_authorised h.1⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls -/

/-- The reading not taken: item m lists the power of a board that has been authorised. -/
def describedPower : Norm Company Issue :=
  { ownPower with deontic := .permission fun s c => ItemM s c ∧ s.Authorised }

theorem no_collision_if_item_describes (s : Company) : ¬ Collide describedPower onlyAuthorised s :=
  fun ⟨_, _, _, hp, hn⟩ => hn ⟨hp.2, hp.1.2.1⟩

/-- A company together with the issue its board is asked to decide: the issue as part of the case. The conduct is whether the board decides it. -/
structure Case where
  company : Company
  issue : Issue

def ownPowerByCase : Norm Case Bool :=
  { source := src "čl. 257 tač. m", enacted := 20151022, scope := fun s => ItemM s.company s.issue, deontic := .permission fun _ decided => decided = true }

def onlyAuthorisedByCase : Norm Case Bool :=
  { source := src "čl. 130 st. 1 tač. a, čl. 129 st. 1", enacted := 20151022, scope := fun _ => True
    deontic := .duty fun s decided => decided = true → s.company.Authorised ∧ 3 * s.issue.nominalTotal ≤ s.company.capital }

/-- Then item m covers only some of the issues čl. 130 covers (none of a new class), is the narrower rule and prevails: the board needs no authorisation. -/
theorem settled_if_issues_are_cases : Settled ownPowerByCase onlyAuthorisedByCase :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { company := witness, issue := { issue with existingClass := false } }, trivial, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3899
