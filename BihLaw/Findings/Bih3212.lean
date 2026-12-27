import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3212: private use of a business asset: a supply of goods taxed on the purchase price (Zakon o PDV čl. 5 st. 1, čl. 20 st. 6) and a supply of services taxed on the consideration (čl. 9 st. 1 tač. 1, čl. 20 st. 7)

Bosnia and Herzegovina: Zakon o porezu na dodatu vrijednost (Službeni glasnik BiH 9/05 to 20/25; the Parliamentary
Assembly's unofficial consolidation). Formalized in MH-2212.

The texts.
* Čl. 5 st. 1: 'Kada dobra koja čine dio njegove poslovne imovine poreski obveznik koristi u privatne svrhe ili u
  privatne svrhe svojih zaposlenika, odnosno kada dobrima raspolaže besplatno ili uz smanjenu naknadu, ili koristi robu
  u svrhe koje nisu povezane s njegovim poslovnim djelatnostima, te ako se PDV na dobra koja su u pitanju ili njihove
  sastavne dijelove može u potpunosti ili djelimično odbiti, takva upotreba ili raspolaganje smatra se prometom dobara
  izvršenim uz naknadu.' Čl. 20 st. 6: the base is 'nabavna cijena tih ili sličnih dobara u momentu prometa'.
* Čl. 9 st. 1 tač. 1: 'Prometom usluga uz naknadu smatra se i: 1. upotreba dobara koja čine dio poslovne imovine, za
  vanposlovnu upotrebu poreskog obveznika, zaposlenih ili drugih lica, kada je PDV na takva dobra moguće u potpunosti
  ili djelimično odbiti'. Čl. 20 st. 7: 'Osnovica za promet usluga iz člana 9. ovog zakona je iznos naknade'.
* Čl. 8 st. 1: services are the acts 'koji ne čini promet dobara iz čl. 4. - 7. ovog zakona'.

What the result rests on. Three readings remove the clash, and the text decides for none; each is proved below.
1. Čl. 5 means only the final taking of goods and čl. 9 their use (`no_collision_if_only_disposal`). Against it: čl. 5
   says 'koristi' and 'upotreba ili raspolaganje', and rulebook čl. 63 st. 7 taxes the private share of use under čl. 5.
2. Čl. 9 tač. 1 is the special rule, because čl. 5 also covers disposal (`settled_if_compared_whole`). Against it: use and
   disposal are different facts, and alternatives of that sort are compared one by one (`conflicts.md`, MH-1247).
3. Čl. 8 st. 1 makes services residual, so čl. 5 prevails (`settled_if_residual`). Against it: čl. 9 deems 'i' the
   use a service, and tač. 1 would then have no case.
Readings 2 and 3 together point opposite ways and settle nothing (`unsettled_if_both`).

Modelling. The base of the service may be the consideration (čl. 20 st. 7) or, if lower, the market value (st. 8): the
service norm accepts both, so the clash does not depend on how st. 7 and st. 8 relate.
-/

namespace BihLaw.Findings.Bih3212

/-- What is done with the asset. -/
inductive Act where
  /-- It is used and stays in the business ('koristi', 'upotreba'). -/
  | use
  /-- It is disposed of free or for a reduced consideration ('raspolaže'). -/
  | disposal
  deriving DecidableEq, Repr

/-- For whose purposes. -/
inductive Purpose where
  | business
  | ownerPrivate
  | staffPrivate
  /-- Non-business purposes of others ('drugih lica'; čl. 5: 'svrhe koje nisu povezane s … djelatnostima'). -/
  | otherNonBusiness
  deriving DecidableEq, Repr

/-- One dealing of a taxable person with goods; amounts in fening, without VAT. -/
structure Dealing where
  businessAsset : Bool
  /-- VAT on the goods can be deducted wholly or partly. -/
  deductible : Bool
  /-- VAT on component parts can be deducted wholly or partly (čl. 5 only). -/
  partsDeductible : Bool
  act : Act
  purpose : Purpose
  /-- Purchase price of these or similar goods at the time of the supply (čl. 20 st. 6). -/
  purchasePrice : Nat
  /-- Consideration for the use (čl. 20 st. 7). -/
  consideration : Nat
  /-- Market value of the use (čl. 20 st. 8). -/
  marketValue : Nat

/-- The base the taxable person declares for the dealing, in fening. -/
structure Return where
  base : Nat

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

/-- Čl. 5 st. 1, the limb on private use, with čl. 20 st. 6. Conditions: goods of the business assets, VAT on them or on
their parts deductible, used for private purposes of the taxable person or its staff. Corrected in MH-2405: the first
version left out the parts ('ili njihove sastavne dijelove') and added the limb on unrelated purposes, which made the
conditions of the two norms look equal. -/
def goodsSupply : Norm Dealing Return :=
  { source := lawSrc "čl. 5 st. 1, čl. 20 st. 6"
    scope := fun s => s.businessAsset = true ∧ (s.deductible = true ∨ s.partsDeductible = true) ∧ s.act = .use ∧
      (s.purpose = .ownerPrivate ∨ s.purpose = .staffPrivate)
    deontic := .duty fun s r => r.base = s.purchasePrice }

/-- Čl. 9 st. 1 tač. 1, with čl. 20 st. 7 (or st. 8). Conditions: use of goods of the business assets for non-business use
of the taxable person, staff or others, VAT on them deductible. -/
def serviceSupply : Norm Dealing Return :=
  { source := lawSrc "čl. 9 st. 1 tač. 1, čl. 20 st. 7"
    scope := fun s => s.businessAsset = true ∧ s.deductible = true ∧ s.act = .use ∧ s.purpose ≠ .business
    deontic := .duty fun s r => r.base = s.consideration ∨ r.base = s.marketValue }

/-- An excavator worth 60.000 KM, used for a weekend at the owner's house for 500 KM, the market price of such use. -/
def witness : Dealing :=
  { businessAsset := true, deductible := true, partsDeductible := true, act := .use, purpose := .ownerPrivate,
    purchasePrice := 6000000, consideration := 50000, marketValue := 50000 }

theorem clash {s : Dealing} (hc : s.purchasePrice ≠ s.consideration) (hm : s.purchasePrice ≠ s.marketValue) :
    Deontic.Clash goodsSupply.deontic serviceSupply.deontic s := by
  intro r ⟨h₁, h₂⟩
  have h₁ : r.base = s.purchasePrice := h₁
  rcases h₂ with h₂ | h₂
  · exact hc (h₁.symm.trans h₂)
  · exact hm (h₁.symm.trans h₂)

theorem collide : Collide goodsSupply serviceSupply witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, Or.inl rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩, clash (by decide) (by decide)⟩

/-- The witness in words: a building firm deducted the VAT on an excavator. Its owner uses it for a weekend at the
family house and pays the firm 500 KM, what such use costs on the market; similar machines cost 60.000 KM at that time.
Under čl. 5 st. 1 the private use is a supply of goods with a base of 60.000 KM; under čl. 9 st. 1 tač. 1 the same use
is a supply of services with a base of 500 KM. The conditions of the two rules cross: only čl. 5 reaches goods whose
parts alone carried deductible VAT, only čl. 9 the use by others. -/
theorem conflict : GenuineConflict goodsSupply serviceSupply :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := { witness with deductible := false }) ⟨rfl, Or.inr rfl, rfl, Or.inl rfl⟩
      (fun h => Bool.noConfusion h.2.1))
    (not_moreSpecific_of (t := { witness with purpose := .otherNonBusiness }) ⟨rfl, rfl, rfl, by decide⟩
      (fun h => h.2.2.2.elim Purpose.noConfusion Purpose.noConfusion))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ### The readings not taken -/

/-- Čl. 5 st. 1 with all its limbs: use or disposal, VAT on the goods or on their parts. -/
def goodsWhole : Norm Dealing Return :=
  { goodsSupply with
    scope := fun s => s.businessAsset = true ∧ (s.deductible = true ∨ s.partsDeductible = true) ∧
      (s.act = .disposal ∨ s.purpose ≠ .business) }

/-- Compared whole, čl. 9 tač. 1 is strictly narrower and prevails (*lex specialis*). -/
theorem settled_if_compared_whole : Settled serviceSupply goodsWhole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, Or.inl h.2.1, Or.inr h.2.2.2⟩,
      { witness with act := .disposal }, ⟨rfl, Or.inl rfl, Or.inl rfl⟩, fun h => Act.noConfusion h.2.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 9 tač. 1 read as giving way to čl. 5 because of čl. 8 st. 1 ('koji ne čini promet dobara iz čl. 4. - 7.'). -/
def serviceResidual : Norm Dealing Return :=
  { serviceSupply with yields := fun src => src = goodsSupply.source }

/-- If services are residual, čl. 5 prevails by the act's own words. -/
theorem settled_if_residual : Settled goodsSupply serviceResidual := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact (hp.2.2.1 { witness with purpose := .otherNonBusiness } ⟨rfl, rfl, rfl, by decide⟩).2.2.2.elim
      Purpose.noConfusion Purpose.noConfusion
  | posterior => exact hp.2.2.1 rfl
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨_, h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Rank.noConfusion h
    · exact h
  | express => exact hp.elim (fun h => h) (fun h => h.1)

/-- With both readings the rules point opposite ways: *specialis* to čl. 9, čl. 8 st. 1 to čl. 5. -/
theorem unsettled_if_both : ¬ Settled goodsWhole serviceResidual ∧ ¬ Settled serviceResidual goodsWhole :=
  ⟨fun h => h.2 .specialis ⟨rfl, rfl, fun _ h => ⟨h.1, Or.inl h.2.1, Or.inr h.2.2.2⟩,
      { witness with act := .disposal }, ⟨rfl, Or.inl rfl, Or.inl rfl⟩, fun h => Act.noConfusion h.2.2.1⟩,
    fun h => h.2 .express (Or.inl rfl)⟩

/-- Čl. 5 read as covering only disposal of the goods. -/
def goodsDisposal : Norm Dealing Return :=
  { goodsSupply with scope := fun s => s.businessAsset = true ∧ s.deductible = true ∧ s.act = .disposal }

/-- If čl. 5 means only the final taking of goods, no dealing falls under both. -/
theorem no_collision_if_only_disposal : ¬ GenuineConflict goodsDisposal serviceSupply := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact Act.noConfusion (ha.1.2.2.symm.trans hb.1.2.2.1)

end BihLaw.Findings.Bih3212
