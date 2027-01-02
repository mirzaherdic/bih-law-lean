import BihLaw.Defeasible

/-!
# BIH-4397: spa treatment for a demobilised veteran of Tuzlanski kanton who was not in hospital (**rejected**: the cantonal limit holds only where the right cannot be had on another ground)

Formalized in MH-3754.

* Cantonal law on supplementary rights (Cyrillic, 8/26) čl. 12 st. 3: 'Демобилисани бранилац … има право на медицинску рехабилитацију у бањско-климатском љечилишту искључиво као наставак болничког лијечења, **под условом да то право не
  може остварити по другом основу**.' St. 4: also where paralysis threatens or its effects are to be eased.
* čl. 13 st. 3: '… и под условом да право на медицинску рехабилитацију … не могу остварити путем Завода здравственог осигурања Тузланског кантона **или неком другом основу**, а што се доказује одговарајућом потврдом.'
* čl. 1 st. 5: the rights of the law are 'допунска, уз права' of, among others, the federal law on demobilised veterans; čl. 49 st. 1: they are not for persons who can have the same on another legal ground.
* FBiH Zakon o pravima demobiliziranih branilaca i članova njihovih porodica čl. 9 st. 1: 'Preporuku za banjsko i klimatsko liječenje … izdaje nadležni ljekar specijalista, a odluku donosi ljekarska komisija koju imenuje kantonalni organ
  uprave'; st. 2: the right is exercised through that body.

**The reading.** The federal law on demobilised veterans, which čl. 1 st. 5 names, is such another ground. Whoever has the right under its čl. 9 is outside čl. 12 st. 3, so no veteran stands under both norms (`not_genuine`). That
'други основ' takes in the federal law is an inference from čl. 1 st. 5, 13 st. 3 and 49 st. 1. Without the condition the pair would be a genuine conflict (`genuine_without_condition`). If čl. 9 only says who recommends and who decides and
leaves the conditions open, nothing collides either.
-/

namespace BihLaw.Findings.Bih4397

open BihLaw

/-- A request for spa treatment. -/
structure Request where
  /-- a demobilised veteran under both laws -/
  veteran : Bool
  /-- a specialist recommends the treatment (federal čl. 9 st. 1) -/
  recommended : Bool
  /-- the commission named by the cantonal body decides in favour (federal čl. 9 st. 1) -/
  commissionAgrees : Bool
  /-- the health insurance fund or some third ground gives the treatment (cantonal čl. 13 st. 3) -/
  insured : Bool
  /-- the treatment continues one in hospital (cantonal čl. 12 st. 3) -/
  afterHospital : Bool
  /-- paralysis threatens or its effects are to be eased (cantonal čl. 12 st. 4) -/
  paralysis : Bool
  deriving Repr

/-- Whether the treatment is given. -/
abbrev Given := Bool

/-- Federal čl. 9 st. 1, 2 (quoted above), read as giving the right on a recommendation and a favourable decision. -/
def federalRight : Norm Request Given :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica"
        gazette := "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26", article := "čl. 9 st. 1, 2" }
    scope := fun s => s.veteran = true ∧ s.recommended = true ∧ s.commissionAgrees = true
    deontic := .permission fun _ c => c = true }

/-- The right can be had on another ground: the federal law or insurance. -/
def OtherGround (s : Request) : Prop := federalRight.scope s ∨ s.insured = true

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Закон о допунским правима бранилаца и чланова њихових породица"
    gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article := "čl. 12 st. 3, 4" }

/-- Cantonal čl. 12 st. 3 without its condition on another ground: given only after hospital treatment, or in the cases of st. 4. -/
def limitAlone : Norm Request Given :=
  { source := cantonalSource
    scope := fun s => s.veteran = true
    deontic := .duty fun s c => c = true → s.afterHospital = true ∨ s.paralysis = true }

/-- Cantonal čl. 12 st. 3 as written (quoted above): only for whom the right cannot be had on another ground. -/
def cantonalLimit : Norm Request Given :=
  { limitAlone with scope := fun s => s.veteran = true ∧ ¬ OtherGround s }

/-- Who has the federal right is outside the cantonal limit. -/
theorem no_common_case (s : Request) : ¬ Collide federalRight cantonalLimit s :=
  fun hc => hc.2.1.1.2 (Or.inl hc.1.1)

theorem not_genuine : ¬ GenuineConflict federalRight cantonalLimit :=
  fun ⟨s, hg⟩ => no_common_case s hg.1

/-- Control: without the condition, a veteran with chronic arthritis who was not in hospital would have the treatment under the one law and be denied it under the other. -/
theorem genuine_without_condition : GenuineConflict federalRight limitAlone :=
  ⟨⟨true, true, true, false, false, false⟩, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      true, rfl, fun h => (h rfl).elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih4397
