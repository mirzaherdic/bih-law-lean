import BihLaw.Defeasible

/-!
# BIH-4367, cross-check (MH-3963)

A second formalization, written from the claim and the articles alone.

Srednjobosanski kanton refuses the permanent allowance to who owns certain property, and to who gave property away or
renounced it before the claim. The federal law gives the right under three conditions: incapacity for work, too little
income, nobody able to maintain. None is about property.
-/

namespace BihLaw.Findings.Bih4367CrossCheck

open BihLaw

def sbkAct : String := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodica s djecom"
def sbkGazette : String :=
  "Službene novine Srednjobosanskog kantona 10/05 (prečišćeni tekst), 2/06, 3/18, 9/22, 4/23, 9/25, 1/26, 4/26"
def fbihAct : String :=
  "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
def fbihGazette : String :=
  "Službene novine Federacije BiH 36/99, 54/04, 39/06, 14/09, 45/16, 40/18, 16/23"

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := sbkAct, gazette := sbkGazette, article }
def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := fbihAct, gazette := fbihGazette, article }

structure Case where
  /-- FBiH čl. 7 st. 4: who is no citizen of BiH has no right. -/
  citizenOfBiH : Bool
  /-- FBiH čl. 7 st. 1, SBK čl. 8: a final conviction for an offence against the constitutional order, humanity or
  international law. -/
  convicted : Bool
  /-- FBiH čl. 7 st. 2: 'isto pravo koristi ili može koristiti prema drugim propisima'. -/
  sameRightElsewhere : Bool
  /-- FBiH čl. 22 st. 2, SBK čl. 165: residence in a municipality of the canton. -/
  residesInCanton : Bool
  /-- FBiH čl. 11 st. 2, 12 st. 1: a state of social need in one of the nine groups. -/
  inSocialNeed : Bool
  /-- FBiH čl. 15 (the sixth group only): can secure the means of life on another basis. Asked of everyone here, which can
  only narrow the federal right. -/
  meansOnAnotherBasis : Bool
  /-- FBiH čl. 22 st. 1 item 1 with čl. 23 item 2: completed years of age ('starije od 65 godina'). -/
  age : Nat
  /-- FBiH čl. 23 items 1 and 3 to 7. -/
  otherIncapacityArt23 : Bool
  /-- SBK čl. 26 st. 2: the bearer of the family ('nosioci porodice'). Asked on the federal side too: čl. 22 gives the right
  to 'lica i porodice', and a person living alone is both. -/
  bearerOfFamily : Bool
  /-- FBiH čl. 22 st. 1 item 2; the amount and the receipts counted are the canton's (čl. 27 st. 1, SBK čl. 30, 31). -/
  sufficientIncome : Bool
  /-- FBiH čl. 22 st. 1 item 3, SBK čl. 32: a relative obliged to maintain and able to. -/
  relativeAbleToMaintain : Bool
  /-- SBK čl. 173 st. 1: owns movable or immovable property. Whether it is of the kind the paragraph means is an open term. -/
  ownsProperty : Bool
  /-- SBK čl. 173 st. 2: before the claim gave the property away, or renounced property or an inheritance, in favour of a
  relative or another person. -/
  gaveAwayProperty : Bool
  deriving Repr, DecidableEq

inductive Outcome where
  | receives
  | doesNotReceive
  deriving Repr, DecidableEq

/-- SBK čl. 173 st. 1: the property meant. The ministry lays down the criteria, which are not in the corpus. -/
def excessProperty : OpenTerm Case :=
  { term := "kojom može steći određenu imovinsku korist ili koja svojom veličinom nadilazi potrebe njegova domaćinstva"
    source := sbk "čl. 173 st. 1"
    decidedBy := "centar za socijalni rad, by the criteria of the ministry's instruction"
    why := "The law gives no measure of the needs of a household or of a gain; 'kriterije uputom propisuje resorno ministarstvo'." }

/-- FBiH čl. 22 st. 1: 'Pravo na stalnu novčanu i drugu materijalnu pomoć imaju lica i porodice, pod sljedećim uvjetima:
1) da su nesposobni za rad, odnosno spriječeni u ostvarivanju prava na rad, 2) da nemaju dovoljno prihoda za izdržavanje,
3) da nemaju članova porodice koji su po zakonu obavezni da ih izdržavaju ili ako ih imaju, da ta lica nisu u mogućnosti
da izvršavaju obavezu izdržavanja.' With čl. 7, 11, 12, 15, 22 st. 2 and 23.

Čl. 19 st. 2 leaves to the canton 'uvjeti i postupak za sticanje tih prava …, ukoliko to nije uređeno ovim zakonom'. The
conditions of this right are laid down in čl. 22, so the clause leaves no room for another; `yields` stays empty. -/
def federalRight : Norm Case Outcome :=
  { source := fbih "čl. 22 st. 1; čl. 19 st. 2"
    scope := fun s =>
      s.citizenOfBiH = true ∧ s.convicted = false ∧ s.sameRightElsewhere = false ∧ s.residesInCanton = true ∧
      s.inSocialNeed = true ∧ s.meansOnAnotherBasis = false ∧ s.bearerOfFamily = true ∧
      (65 < s.age ∨ s.otherIncapacityArt23 = true) ∧
      s.sufficientIncome = false ∧ s.relativeAbleToMaintain = false
    deontic := .permission fun _ c => c = .receives }

/-- SBK čl. 173 st. 1: 'Za ostvarivanje prava na stalnu novčanu pomoć, … korisnik ne može biti vlasnik pokretne ili
nepokretne imovine kojom može steći određenu imovinsku korist ili koja svojom veličinom nadilazi potrebe njegova
domaćinstva …'; st. 2: 'Lice ne može biti nosilac nekog od oblika socijalne zaštite za čije se sticanje prava uzimaju
prihodi, … ako je prije podnošenja zahtjeva … poklonilo svoju imovinu ili se odreklo prava na imovinu ili na naslijeđe u
korist nekog od srodnika ili drugog lica.' Income is asked for the permanent allowance (čl. 26 st. 1 item 2, čl. 30), so
st. 2 governs it. Both paragraphs govern every claim in the canton. -/
def propertyBar : Norm Case Outcome :=
  { source := sbk "čl. 173 st. 1, 2"
    scope := fun s => s.residesInCanton = true
    deontic := .duty fun s c =>
      c = .receives → ¬ (s.ownsProperty = true ∧ excessProperty.Holds s) ∧ s.gaveAwayProperty = false }

/-- A widow of 70 who lives alone, without income or relatives obliged to maintain her. -/
def donor : Case :=
  { citizenOfBiH := true, convicted := false, sameRightElsewhere := false, residesInCanton := true, inSocialNeed := true,
    meansOnAnotherBasis := false, age := 70, otherIncapacityArt23 := false, bearerOfFamily := true,
    sufficientIncome := false, relativeAbleToMaintain := false, ownsProperty := false, gaveAwayProperty := true }

/-- The same widow, who gave nothing away and owns property. -/
def owner : Case := { donor with ownsProperty := true, gaveAwayProperty := false }

theorem unsettled : ¬ Settled federalRight propertyBar ∧ ¬ Settled propertyBar federalRight :=
  unsettled_of_order_ne (by simp [federalRight, propertyBar, sbk, fbih]) (fun h => h) (fun h => h)

/-- The witness: a widow of 70 in Travnik, alone and without income, gave a field to a nephew years ago. She meets the three
federal conditions, and čl. 173 st. 2 shuts her out for good. No open term is needed. -/
theorem conflict : GenuineConflict federalRight propertyBar := by
  refine ⟨donor, ⟨?_, ?_, .receives, rfl, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [federalRight, donor])
  · exact Norm.applies_of_no_exceptions rfl (by simp [propertyBar, donor])
  · intro h
    have := (h rfl).2
    simp [donor] at this

/-- The first limb of the claim: the owner, if the centre finds that the property is of the kind čl. 173 st. 1 means. -/
theorem conflict_owner (h : excessProperty.Holds owner) : GenuineConflictAt federalRight propertyBar owner := by
  refine ⟨⟨?_, ?_, .receives, rfl, ?_⟩, unsettled⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [federalRight, owner, donor])
  · exact Norm.applies_of_no_exceptions rfl (by simp [propertyBar, owner, donor])
  · intro hd
    exact (hd rfl).1 ⟨rfl, h⟩

/-- Control: who owns nothing and gave nothing away meets no collision. -/
theorem no_collision_without_property (s : Case) (ho : s.ownsProperty = false) (hg : s.gaveAwayProperty = false) :
    ¬ Collide federalRight propertyBar s := by
  rintro ⟨_, _, c, _, hn⟩
  exact hn fun _ => ⟨fun h => by simp [ho] at h, hg⟩

/-- Control, the reading not taken: if čl. 19 st. 2 let the canton add conditions to those of čl. 22, the federal norm would
give way and the pair would be settled. -/
theorem settled_if_canton_may_add :
    Settled propertyBar { federalRight with yields := fun src => src.act = sbkAct } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, propertyBar, federalRight, sbk, fbih])
  | posterior => exact absurd hp.1 (by simp [SameOrder, propertyBar, federalRight, sbk, fbih])
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by simp [SameOrder, propertyBar, federalRight, sbk, fbih])
    · exact absurd h (by simp [federalRight, fbih])
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4367CrossCheck
