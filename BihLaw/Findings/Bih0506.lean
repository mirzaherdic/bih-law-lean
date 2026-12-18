import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0506: motorway putarina on motor petrol and diesel: 0,25 KM/l (Zakon o akcizama u BiH čl. 35 st. 2 tač. b, since 91/17) vs 0,10 KM/l (Pravilnik o primjeni Zakona o akcizama u BiH čl. 59 st. 2 tač. b)

Zakon o akcizama u Bosni i Hercegovini (Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22; the Parliamentary
Assembly's unofficial consolidated text of August 2022; no amending act after 50/22 in the gazette's act lists) and the
Governing Board of the Indirect Taxation Authority's Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini
(Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22; 50/09 with the eight amending
rulebooks applied in `corpus/`), adopted under čl. 43 of the law. The twin of BIH-0505 (`Bih0505.lean`), whose shape
this module follows. Formalized in MH-577.

Dates. Law čl. 35 is the text of the Zakon o izmjenama i dopunama Zakona o akcizama u BiH, Službeni glasnik BiH 91/17
(issue of 26.12.2017), čl. 7 ('Član 35. mijenja se i glasi: …'), read in MH-577 on the act's page on sluzbenilist.ba:
its čl. 10, 'stupa na snagu osmog dana od dana objavljivanja …, a primjenjivat će se od prvog radnog dana mjeseca koji
slijedi nakon njegovog stupanja na snagu', puts the 0,25 KM into force on 3.1.2018 and applies it from 1.2.2018. The
only later amending act, 50/22, changes čl. 22, 23 and adds čl. 46a (read on its act page): čl. 35 is untouched.
Rulebook čl. 59 st. 2 is the 50/09 text: the only amending edit to čl. 59 (48/12 čl. 18) deletes words in st. 1. So both
texts govern together from 1.2.2018 to this day. The rulebook's own čl. 66a (4/18) contrasts the 'cestarina za
izgradnju autocesta od 0,10 KM po litru obračunata prema ranije važećim propisima' (st. 2 tač. j) with the 0,25 KM
'obračunata u skladu sa Zakonom' 91/17 (tač. k), but čl. 59 was left as it was.

Law čl. 35 st. 1: 'Putarina kao vrsta indirektnog poreza plaća se na biogoriva i biotečnosti … i na naftne derivate iz
člana 5. stav (1) tač. a), b) i e) ovog zakona.' St. 2: 'Putarina iz stava (1) ovog člana plaća se u iznosu: a) 0,15 KM
po litru proizvoda, odnosno kilogramu tečnog naftnog plina za puteve i b) 0,25 KM po litru proizvoda, odnosno kilogramu
tečnog naftnog plina za izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva, od čega se 0,20 KM odnosi
na izgradnju autoputeva, a 0,05 za izgradnju i rekonstrukciju drugih puteva.' čl. 36 st. 1: no putarina on diesel used
by mines, thermal power plants and railways, in the quantity the Governing Board approves.
Rulebook čl. 59 st. 1: 'Putarina kao vrsta indirektnog poreza, plaća se na derivate nafte iz člana 3. i člana 4. ovog
Pravilnika.' (motor petrol; diesel and other gas oils). St. 2: 'Na derivate nafte iz stava (1) ovog člana putarina se
obračunava i plaća i to: a) putarina za puteve u iznosu od 0,15 KM po jednom litru i b) putarina za izgradnju
autoputeva u iznosu od 0,10 KM po jednom litru.' čl. 60 st. 1 repeats the law's exemption.

Modelling choices.
* Situation: a quantity, in litres at +15 °C (rulebook čl. 59 st. 3), of motor petrol or diesel/gas oil (law čl. 5 st. 1
  tač. a–b, rulebook čl. 3–4) on which putarina is assessed; whether it is diesel in the exempt quantity of law čl. 36
  st. 1. Conduct: the second component of the putarina assessed, in fening. LPG (per kilogram, law only) and biofuels
  are left out alike for both norms.
* The law's tač. b ('za izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva') and the rulebook's tač. b
  ('za izgradnju autoputeva') are the same component, the second beside the road part of 0,15 KM in both acts, as
  BIH-0505 reads them. Read instead as the law's motorway share of 0,20 KM, the rulebook's 0,10 KM still differs; the
  claim does not depend on which.
* Each provision fixes one amount per litre ('plaća se u iznosu', 'obračunava i plaća'): `exactly`. The road part
  (0,15 KM in both) is not modelled.
* The exemption of law čl. 36 st. 1 (rulebook čl. 60 st. 1) is an `Exception` of both norms.
* Bylaw against law, neither yields: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0506

open BihLaw BihLaw.Patterns

/-- A quantity of a petroleum derivative on which putarina is assessed. -/
structure Supply where
  /-- The product is motor petrol or diesel fuel / another gas oil (law čl. 5 st. 1 tač. a–b; rulebook čl. 3–4). -/
  petrolOrDiesel : Bool
  /-- The quantity, in litres at +15 °C (rulebook čl. 59 st. 3). -/
  litres : Nat
  /-- Diesel used by mines, thermal power plants or railways within the quantity the Governing Board approved (law
  čl. 36 st. 1, rulebook čl. 60 st. 1). -/
  exemptUse : Bool
  deriving Repr

/-- The putarina assessed. -/
structure Assessment where
  /-- The second component of the putarina (motorways; in the law also other roads' construction). -/
  motorwayToll : Qty .fening
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

/-- An amount per litre on a quantity of litres, in fening. -/
def perLitre (rate : Qty .fening) (litres : Nat) : Qty .fening := ⟨rate.val * litres⟩

/-- Law čl. 36 st. 1: "Putarina se ne plaća na dizel-gorivo koje se koristi za potrebe rudnika, termoelektrana i
željeznica (za pogon šinskih vozila), u količini koju odobri Upravni odbor …" -/
def lawExempt : Exception Supply :=
  { source := lawSrc "čl. 36 st. 1", holds := fun s => s.exemptUse = true }

/-- Rulebook čl. 60 st. 1: the same exemption ("Oslobađanje od plaćanja putarine iz člana 36. stav (1) Zakona …"). -/
def rulebookExempt : Exception Supply :=
  { source := rulebookSrc "čl. 60 st. 1", holds := fun s => s.exemptUse = true }

/-- Law čl. 35 st. 2 tač. b (91/17): "Putarina iz stava (1) ovog člana plaća se u iznosu: … b) 0,25 KM po litru
proizvoda … za izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva …"

Conditions encoded: motor petrol or diesel (st. 1 with čl. 5 st. 1 tač. a–b). Exception: čl. 36 st. 1. Fixed: 25 fening
per litre. -/
def lawToll : Norm Supply Assessment :=
  { source := lawSrc "čl. 35 st. 2 tač. b"
    scope := fun s => s.petrolOrDiesel = true
    exceptions := [lawExempt]
    deontic := .duty fun s a => a.motorwayToll = perLitre (km 0 25) s.litres }

/-- Rulebook čl. 59 st. 2 tač. b: "Na derivate nafte iz stava (1) ovog člana putarina se obračunava i plaća i to: …
b) putarina za izgradnju autoputeva u iznosu od 0,10 KM po jednom litru."

Conditions encoded: motor petrol or diesel (st. 1 with čl. 3–4). Exception: čl. 60 st. 1. Fixed: 10 fening per
litre. -/
def rulebookToll : Norm Supply Assessment :=
  { source := rulebookSrc "čl. 59 st. 2 tač. b"
    scope := fun s => s.petrolOrDiesel = true
    exceptions := [rulebookExempt]
    deontic := .duty fun s a => a.motorwayToll = perLitre (km 0 10) s.litres }

/-- Witness: 1.000 l of Eurodiesel, sold to a filling station, not for an exempt use. -/
def witness : Supply := { petrolOrDiesel := true, litres := 1000, exemptUse := false }

theorem applies_of_not_exempt {n : Norm Supply Assessment} (s : Supply) (hs : n.scope s)
    (he : ∀ e ∈ n.exceptions, e.holds s → s.exemptUse = true) (hx : s.exemptUse = false) : n.applies s :=
  ⟨hs, fun e hm h => by rw [he e hm h] at hx; exact Bool.noConfusion hx⟩

theorem lawToll_applies (s : Supply) (hp : s.petrolOrDiesel = true) (hx : s.exemptUse = false) :
    lawToll.applies s :=
  applies_of_not_exempt s hp (by intro e hm h; simp [lawToll] at hm; subst hm; exact h) hx

theorem rulebookToll_applies (s : Supply) (hp : s.petrolOrDiesel = true) (hx : s.exemptUse = false) :
    rulebookToll.applies s :=
  applies_of_not_exempt s hp (by intro e hm h; simp [rulebookToll] at hm; subst hm; exact h) hx

theorem collide : Collide rulebookToll lawToll witness :=
  ⟨rulebookToll_applies witness rfl rfl, lawToll_applies witness rfl rfl,
    fun a ⟨h₁, h₂⟩ => absurd (h₁.symm.trans h₂) (by decide)⟩

/-- The witness in words: in 2026 a refinery in BiH sells 1.000 l of Eurodiesel to a filling station (no exempt use)
and must compute the putarina on its invoice and return. Law čl. 35 st. 2 tač. b fixes the second component at
0,25 KM per litre, 250,00 KM; rulebook čl. 59 st. 2 tač. b at 0,10 KM per litre, 100,00 KM. One amount is assessed: no
assessment honours both. The rulebook is a bylaw of the law and neither yields, so no reconciling rule decides
(*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookToll lawToll :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: the two rules collide exactly for a positive quantity of motor petrol or diesel outside the exempt use;
for exempt diesel neither governs, and on zero litres both fix zero. -/
theorem collide_iff (s : Supply) :
    Collide rulebookToll lawToll s ↔ s.petrolOrDiesel = true ∧ s.exemptUse = false ∧ 0 < s.litres := by
  constructor
  · intro ⟨⟨hp, hex⟩, _, hc⟩
    have hx : s.exemptUse = false := by
      cases h : s.exemptUse
      · rfl
      · exact absurd h (hex rulebookExempt (by simp [rulebookToll]))
    refine ⟨hp, hx, ?_⟩
    apply Classical.byContradiction
    intro hz
    have hz' : s.litres = 0 := by omega
    apply hc ⟨⟨0⟩⟩
    show _ = _ ∧ _ = _
    simp [perLitre, hz', km]
  · intro ⟨hp, hx, hl⟩
    refine ⟨rulebookToll_applies s hp hx, lawToll_applies s hp hx, ?_⟩
    intro a ⟨h₁, h₂⟩
    have e₁ : a.motorwayToll.val = 10 * s.litres := by
      rw [show a.motorwayToll = _ from h₁]; simp [perLitre, km]
    have e₂ : a.motorwayToll.val = 25 * s.litres := by
      rw [show a.motorwayToll = _ from h₂]; simp [perLitre, km]
    omega

/-- Control: diesel in the exempt quantity of law čl. 36 st. 1 is under neither rule. -/
theorem no_collision_if_exempt (s : Supply) (h : s.exemptUse = true) : ¬ Collide rulebookToll lawToll s :=
  not_collide_of_defeated_right ⟨lawExempt, by simp [lawToll], h⟩

end BihLaw.Findings.Bih0506
