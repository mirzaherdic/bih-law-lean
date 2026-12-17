import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0505: heating oil traded uncoloured or used as motor fuel: excise 0,45 KM/l and motorway putarina 0,25 KM/l (Zakon o akcizama u BiH čl. 32 st. 2 and 4, čl. 37 with čl. 35 st. 2) vs excise 0,30 KM/l and 0,10 KM/l (Pravilnik o primjeni Zakona o akcizama u BiH čl. 54 st. 1 and 2)

Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22; the Parliamentary
Assembly's unofficial consolidated text of August 2022; no amending act after 50/22 in the gazette's act lists) and the
Governing Board of the Indirect Taxation Authority's Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini
(Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22; 50/09 with the eight amending
rulebooks applied in `corpus/`), adopted under čl. 43 of the law. No amending rulebook changed čl. 54 (the edits listed
in `meta.json` do not touch it): it is the 50/09 text. Formalized in MH-553.

Law čl. 32 st. 1: taxpayers must colour heating oil red with a marker before putting it on the market or importing it.
St. 2: 'Na lož-ulje koje je prometovano a nije obojeno crvenom bojom u skladu sa stavom (1) ovog člana bit će naplaćena
akciza u iznosu od 0,45 KM po litru i za njega se ne može ostvariti povrat.' St. 4: 'Ako se pri kontroli vozila na
motorni pogon … utvrdi da se ložulje koristi kao pogonsko gorivo, akciza će biti obračunata i naplaćena od vlasnika
predmetnog sredstva u iznosu od 0,45 KM po litru, na količinu koja odgovara zapremini rezervoara uvećanoj za deset
puta.' čl. 35 st. 2: putarina 'a) 0,15 KM po litru proizvoda … za puteve i b) 0,25 KM po litru proizvoda … za
izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva'. čl. 37 st. 1: trade contrary to čl. 32 and 33:
'obračunat će se putarina iz člana 35. stav (2) ovog zakona'; st. 2: heating oil found used as motor fuel: 'putarina iz
člana 35. stav (2) ovog zakona bit će obračunata i naplaćena od vlasnika predmetnog sredstva, na količinu koja odgovara
zapremini rezervoara uvećanoj za deset puta.'
Rulebook čl. 54 st. 1: heating oil put on the market not coloured under čl. 53: 'na utvrđenu količinu tako
prometovanog ulja za loženje naplatit će se od poreznog obveznika akciza u iznosu od 0,30 KM po litru i putarina u
iznosu od 0,15 KM po litru za puteve i 0,10 KM za izgradnju autoputeva'. St. 2: heating oil used as motor fuel:
'izvršiće se obračunavanje akcize u iznosu od 0,30 KM po litru, na količinu koja se dobije kada se utvrđena zapremina
rezervoara uveća za deset puta, a naplata tako obračunate akcize izvršit će se od vlasnika predmetnog prijevoznog
sredstva. Pored akcize na tako utvrđene količine ulja za loženje obračunat će se i naplatiti putarina u iznosu od 0,15
KM po litru za puteve i 0,10 KM za izgradnju autoputeva.' Rulebook čl. 66a (4/18) itself uses the law's 0,25 KM for
stocks held when 91/17 began to apply.

Modelling choices.
* Situation: a finding of UIO's control about heating oil (EL or LS, law čl. 5 tač. d): either it was put on the market
  without the red colour and marker (with the quantity so traded, in litres), or it was found used as motor fuel (with
  the vehicle's tank volume, in litres). Conduct: UIO's assessment: the excise and the motorway part of the putarina,
  in fening.
* Each provision fixes one amount per litre of one base, which both acts define alike (the quantity traded; ten times
  the tank volume): `exactly`. The road part of the putarina, 0,15 KM/l, is the same in both and not modelled.
* The law's 0,25 KM 'za izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva' (čl. 35 st. 2 tač. b) and
  the rulebook's 0,10 KM 'za izgradnju autoputeva' are the same component: the second of the two parts of the putarina,
  each act listing only the road part beside it.
* Whether the law's 0,45 KM in čl. 32 dates from 49/09 or from a later amending act cannot be told from the
  consolidation; the conflict is claimed for the texts as they stand since 91/17 (the motorway putarina) and in 2026.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0505

open BihLaw BihLaw.Patterns

/-- A finding of UIO's control about heating oil. -/
structure Control where
  /-- Heating oil was put on the market without the red colour and marker (law čl. 32 st. 1, rulebook čl. 53). -/
  tradedUncoloured : Bool
  /-- The quantity so traded, in litres. -/
  tradedLitres : Nat
  /-- Heating oil was found used as motor fuel of a vehicle, vessel or other means of transport or motor. -/
  usedAsMotorFuel : Bool
  /-- The tank volume of that vehicle, in litres. -/
  tankLitres : Nat
  deriving Repr

/-- UIO's assessment. -/
structure Assessment where
  /-- The excise assessed. -/
  excise : Qty .fening
  /-- The motorway part of the putarina assessed. -/
  motorwayToll : Qty .fening
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

/-- An amount per litre ("u iznosu od 0,45 KM po litru") on a quantity of litres, in fening. -/
def perLitre (rate : Qty .fening) (litres : Nat) : Qty .fening := ⟨rate.val * litres⟩

/-- The base for heating oil used as motor fuel: ten times the tank volume (law čl. 32 st. 4, 37 st. 2; rulebook čl. 54
st. 2). -/
def motorFuelBase (c : Control) : Nat := c.tankLitres * 10

/-- Law čl. 32 st. 2: "Na lož-ulje koje je prometovano a nije obojeno crvenom bojom u skladu sa stavom (1) ovog člana
bit će naplaćena akciza u iznosu od 0,45 KM po litru …"

Conditions encoded: heating oil traded uncoloured. Fixed: excise of 45 fening per litre traded. -/
def lawExciseUncoloured : Norm Control Assessment :=
  { source := lawSrc "čl. 32 st. 2"
    scope := fun c => c.tradedUncoloured = true
    deontic := .duty fun c a => a.excise = perLitre (km 0 45) c.tradedLitres }

/-- Rulebook čl. 54 st. 1: "… na utvrđenu količinu tako prometovanog ulja za loženje naplatit će se od poreznog
obveznika akciza u iznosu od 0,30 KM po litru …"

Conditions encoded: heating oil traded uncoloured. Fixed: excise of 30 fening per litre traded. -/
def rulebookExciseUncoloured : Norm Control Assessment :=
  { source := rulebookSrc "čl. 54 st. 1"
    scope := fun c => c.tradedUncoloured = true
    deontic := .duty fun c a => a.excise = perLitre (km 0 30) c.tradedLitres }

/-- Law čl. 32 st. 4: "… utvrdi da se ložulje koristi kao pogonsko gorivo, akciza će biti obračunata i naplaćena od
vlasnika predmetnog sredstva u iznosu od 0,45 KM po litru, na količinu koja odgovara zapremini rezervoara uvećanoj za
deset puta."

Conditions encoded: heating oil found used as motor fuel. Fixed: excise of 45 fening per litre of ten tank volumes. -/
def lawExciseMotorFuel : Norm Control Assessment :=
  { source := lawSrc "čl. 32 st. 4"
    scope := fun c => c.usedAsMotorFuel = true
    deontic := .duty fun c a => a.excise = perLitre (km 0 45) (motorFuelBase c) }

/-- Rulebook čl. 54 st. 2: "… da se isto koristi kao pogonsko gorivo …, u tom slučaju izvršiće se obračunavanje akcize
u iznosu od 0,30 KM po litru, na količinu koja se dobije kada se utvrđena zapremina rezervoara uveća za deset puta …"

Conditions encoded: heating oil found used as motor fuel. Fixed: excise of 30 fening per litre of ten tank volumes. -/
def rulebookExciseMotorFuel : Norm Control Assessment :=
  { source := rulebookSrc "čl. 54 st. 2"
    scope := fun c => c.usedAsMotorFuel = true
    deontic := .duty fun c a => a.excise = perLitre (km 0 30) (motorFuelBase c) }

/-- Law čl. 37 st. 2 with čl. 35 st. 2 tač. b: "… utvrdi da se lož- ulje koristi kao pogonsko gorivo, putarina iz
člana 35. stav (2) ovog zakona bit će obračunata i naplaćena od vlasnika predmetnog sredstva, na količinu koja odgovara
zapremini rezervoara uvećanoj za deset puta."; "b) 0,25 KM po litru proizvoda … za izgradnju autoputeva i za izgradnju
i rekonstrukciju drugih puteva".

Conditions encoded: heating oil found used as motor fuel. Fixed: motorway putarina of 25 fening per litre of ten tank
volumes. -/
def lawTollMotorFuel : Norm Control Assessment :=
  { source := lawSrc "čl. 37 st. 2"
    scope := fun c => c.usedAsMotorFuel = true
    deontic := .duty fun c a => a.motorwayToll = perLitre (km 0 25) (motorFuelBase c) }

/-- Rulebook čl. 54 st. 2, second sentence: "Pored akcize na tako utvrđene količine ulja za loženje obračunat će se i
naplatiti putarina u iznosu od 0,15 KM po litru za puteve i 0,10 KM za izgradnju autoputeva."

Conditions encoded: heating oil found used as motor fuel. Fixed: motorway putarina of 10 fening per litre of ten tank
volumes. -/
def rulebookTollMotorFuel : Norm Control Assessment :=
  { source := rulebookSrc "čl. 54 st. 2"
    scope := fun c => c.usedAsMotorFuel = true
    deontic := .duty fun c a => a.motorwayToll = perLitre (km 0 10) (motorFuelBase c) }

/-- Witness: 10.000 l of heating oil put on the market uncoloured. -/
def witness : Control := { tradedUncoloured := true, tradedLitres := 10000, usedAsMotorFuel := false, tankLitres := 0 }

/-- Witness for the motor-fuel case: heating oil found in the 60 l tank of a lorry. -/
def lorry : Control := { tradedUncoloured := false, tradedLitres := 0, usedAsMotorFuel := true, tankLitres := 60 }

theorem collide : Collide rulebookExciseUncoloured lawExciseUncoloured witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun a ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩

/-- The witness in words: in 2026 UIO finds that a taxpayer put 10.000 l of heating oil EL on the market without the
red colour and marker. Law čl. 32 st. 2 fixes the excise at 0,45 KM per litre, 4.500,00 KM; rulebook čl. 54 st. 1 at
0,30 KM per litre, 3.000,00 KM. The assessment fixes one amount: no assessment honours both. The rulebook is a bylaw of
the law and neither yields, so no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookExciseUncoloured lawExciseUncoloured :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The motor-fuel case: heating oil in the 60 l tank of a lorry gives a base of 600 l; excise 270,00 KM under the law,
180,00 KM under the rulebook. -/
theorem conflict_motorFuel : GenuineConflict rulebookExciseMotorFuel lawExciseMotorFuel :=
  ⟨lorry, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun a ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The motorway putarina in the motor-fuel case: 150,00 KM under the law (0,25 KM/l), 60,00 KM under the rulebook
(0,10 KM/l). -/
theorem conflict_putarina : GenuineConflict rulebookTollMotorFuel lawTollMotorFuel :=
  ⟨lorry, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun a ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the two excise rules for uncoloured trade agree only where nothing was traded (no excise at all). -/
theorem collide_uncoloured_iff (c : Control) :
    Collide rulebookExciseUncoloured lawExciseUncoloured c ↔ c.tradedUncoloured = true ∧ 0 < c.tradedLitres := by
  constructor
  · intro ⟨⟨h, _⟩, _, hc⟩
    refine ⟨h, ?_⟩
    apply Classical.byContradiction
    intro hz
    have hz' : c.tradedLitres = 0 := by omega
    apply hc ⟨⟨0⟩, ⟨0⟩⟩
    show _ = _ ∧ _ = _
    simp [perLitre, hz', km]
  · intro ⟨h, hp⟩
    refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h, ?_⟩
    intro a ⟨h₁, h₂⟩
    have e₁ : a.excise.val = 30 * c.tradedLitres := by rw [show a.excise = _ from h₁]; simp [perLitre, km]
    have e₂ : a.excise.val = 45 * c.tradedLitres := by rw [show a.excise = _ from h₂]; simp [perLitre, km]
    omega

end BihLaw.Findings.Bih0505
