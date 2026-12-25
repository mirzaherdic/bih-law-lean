import BihLaw.Patterns.Numeric

/-!
# BIH-1645: a building in Kanton 10 with a cantonal or municipal permit: the federal accessibility decree no longer applies to it (K10 Uredba 2/17 čl. 67) and its duties cover it (FBiH Uredba 48/09 čl. 5 st. 1, here with čl. 12 st. 3 tač. 5)

Formalized in MH-1217. This module also holds the buildings, sources and exemptions BIH-1646 to 1648 use.

**Kanton 10.** Uredba o osiguranju uvjeta i načina nesmetanog pristupa … (Narodne novine Hercegbosanske županije 2/17), made under
čl. 10 st. 6 and čl. 97 of the cantonal Zakon o građenju; in force 8. 3. 2017 (published 28. 2. 2017; čl. 68, the eighth day).
* čl. 1 st. 2: 'Ova Uredba odnosi se na građevine iz stavka 1. ovog članka za koju lokacijsku dozvolu, lokacijsku informaciju odnosno
  građevinsku dozvolu izdaje Ministarstvo … Hercegbosanske županije ili općinska služba …'
* čl. 67: 'Stupanjem na snagu ove Uredbe prestaje primjena Uredba o prostornim standardima … ("Službene novine Federacije BiH", broj
  48/09 i 99/14) na građevine iz članka 1. stavak (2) ove Uredbe.'

**Federation.** Uredba o prostornim standardima … (Službene novine Federacije BiH 48/09, 99/14), in force 4. 8. 2009.
* čl. 5 st. 1: 'Obaveze iz ove Uredbe odnose se na građevine javne i poslovne namjene, te na građevine stambene i stambeno-poslovne
  namjene.' St. 3: residential buildings with ten or more flats.
* čl. 12 st. 3 tač. 5: the lift must have 'vertikalnu preciznost zaustavljanja u odnosu na završnu površinu ploče etaže od max. ± 0,5 cm'.
  The list of the cantonal decree for lifts (čl. 12 st. 2, ten items) has no such item.

**The federal decree means these buildings too.** Čl. 5 has no exception for buildings under cantonal permits, names the buildings of
cantonal and local authorities (st. 2 tač. 4), and čl. 59 gives supervision to the cantonal inspection as well. The cantonal decree itself takes
it that the federal one applied until then: čl. 67 ends an application, and čl. 64 lets the permit be issued on a design made under it.

**Why čl. 67 does not settle the pair.** It names the federal act and sets it aside, so it is written as `overrides`. Such a clause orders
norms of its own legal order only; here a canton's by-law speaks of a by-law of the Federation. That is the case of a clause standing in the
other order's act (docs/method/conflicts.md, čl. 113 and collective agreements; BIH-0771, a cantonal law that ends the application of a
federal plan). The federal decree has no clause that gives way to cantonal rules: čl. 1 st. 2 speaks of conditions of a greater degree of
accessibility, and leaving a condition out is none.

**Competence, not decided.** The federal decree rests on a law on planning 'na nivou Federacije'; the Constitution of the Federation leaves the
cantons what is not expressly given to the Federation, with housing and local land use among it (čl. III.4). If the matter is the canton's, the
federal decree goes too far and čl. 67 only says so. The theorem says that the two texts order opposite things for one building; it does not say
which is unlawful. `no_collision_if_ended` shows that everything turns on this: were čl. 67 effective against the federal decree, nothing would
collide.
-/

namespace BihLaw.Findings.Bih1645

open BihLaw

/-! ## Shared with BIH-1646 to 1648 -/

inductive Use where
  /-- 'građevine javne i poslovne namjene' (čl. 5 st. 2 of each decree) -/
  | publicOrBusiness
  /-- 'građevine stambene i stambeno-poslovne namjene' (čl. 5 st. 3) -/
  | residential
  deriving DecidableEq, Repr

/-- A building in Kanton 10, designed after 8. 3. 2017. -/
structure Building where
  use : Use
  flats : Nat
  /-- The location permit, location information or building permit is issued by the cantonal ministry or a municipal office (K10 čl. 1
  st. 2). -/
  cantonalPermit : Bool
  /-- Reconstruction of a building of cultural heritage, the heritage institution consenting to a departure (čl. 52 of each decree). -/
  heritageDeparture : Bool
  /-- Protected nature whose aims the decree's conditions would endanger (čl. 53 of each). -/
  protectedNature : Bool
  /-- Reconstruction of a small venue for which the permit sets a departure (čl. 49 st. 4 of each). -/
  smallVenueDeparture : Bool
  deriving DecidableEq, Repr

def federalSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o prostornim standardima, urbanističko-tehničkim uvjetima i normativima za sprječavanje stvaranja arhitektonsko-urbanističkih prepreka za osobe sa umanjenim tjelesnim mogućnostima",
    gazette := "Službene novine Federacije BiH 48/09, 99/14", article }

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .bylaw,
    act := "Uredba o osiguranju uvjeta i načina nesmetanog pristupa, kretanja, boravka i rada osoba smanjenih tjelesnih mogućnosti i osobama smanjene pokretljivosti te uvjetima i načinu jednostavne prilagodbe građevina",
    gazette := "Narodne novine Hercegbosanske županije 2/17", article }

/-- The buildings čl. 5 of either decree covers: public and business ones, and residential ones from ten flats. -/
def Building.covered (b : Building) : Prop := b.use = .publicOrBusiness ∨ 10 ≤ b.flats

/-- The departures of čl. 49 st. 4, 52 and 53, the same in both decrees, for a situation that has a building. -/
def departures {S : Type} (src : String → Source) (b : S → Building) : List (Exception S) :=
  [{ source := src "čl. 49 st. 4", holds := fun s => (b s).smallVenueDeparture = true },
   { source := src "čl. 52", holds := fun s => (b s).heritageDeparture = true },
   { source := src "čl. 53", holds := fun s => (b s).protectedNature = true }]

theorem no_departure {S : Type} {src : String → Source} {b : S → Building} {s : S}
    (h₁ : (b s).smallVenueDeparture = false) (h₂ : (b s).heritageDeparture = false) (h₃ : (b s).protectedNature = false) :
    ∀ e ∈ departures src b, ¬ e.holds s := by
  intro e he h
  simp only [departures, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact Bool.noConfusion (h₁.symm.trans h)
  · exact Bool.noConfusion (h₂.symm.trans h)
  · exact Bool.noConfusion (h₃.symm.trans h)

/-- K10 čl. 67 as an exception of a federal norm: the reading on which the canton can end the federal decree's application. -/
def ended {S : Type} (b : S → Building) : Exception S :=
  { source := cantonSrc "čl. 67", holds := fun s => (b s).cantonalPermit = true }

/-- A federal norm on that reading. -/
def ifEnded {S C : Type} (b : S → Building) (n : Norm S C) : Norm S C :=
  { n with exceptions := ended b :: n.exceptions }

/-- On that reading a federal norm collides with no norm that governs only buildings under cantonal or municipal permits. -/
theorem no_collision_of_ended {S C : Type} {b : S → Building} {a n : Norm S C}
    (ha : ∀ s, a.scope s → (b s).cantonalPermit = true) (s : S) : ¬ Collide a (ifEnded b n) s :=
  fun h => h.2.1.2 _ (List.Mem.head _) (ha s h.1.1)

/-- A municipal school in Livno, built on a municipal permit; no ground for a departure. -/
def school : Building :=
  { use := .publicOrBusiness, flats := 0, cantonalPermit := true, heritageDeparture := false, protectedNature := false,
    smallVenueDeparture := false }

/-! ## The finding -/

/-- The lift of the building, as designed and built. -/
structure Lift where
  /-- Difference between the cabin floor and the landing when it stops, in millimetres. -/
  stopMm : Nat
  /-- All other conditions of the federal decree are met. -/
  otherFederal : Bool
  /-- All conditions of the cantonal decree are met. -/
  cantonal : Bool
  deriving DecidableEq, Repr

/-- K10 čl. 67 with čl. 1 st. 2 (quoted above). Conditions encoded: a building of čl. 5, the permit cantonal or municipal. Content: the
federal decree does not apply, so a lift that meets the cantonal decree may be built, whatever the federal conditions. `overrides`: the
clause names the federal decree. Exceptions: čl. 49 st. 4, 52, 53 of the cantonal decree, whose buildings need not meet it in full (added in
MH-1497). -/
def federalEnded : Norm Building Lift :=
  { source := cantonSrc "čl. 67"
    enacted := 20170308
    scope := fun b => b.covered ∧ b.cantonalPermit = true
    exceptions := departures cantonSrc id
    overrides := fun src => src.act = (federalSrc "").act
    deontic := .permission fun _ l => l.cantonal = true }

/-- FBiH čl. 5 st. 1 with čl. 12 st. 3 tač. 5 (quoted above). Conditions encoded: a building of čl. 5. Exceptions: čl. 49 st. 4, 52, 53.
Compliant: the lift stops within 5 mm of the floor, and the other federal conditions are met. -/
def federalDuty : Norm Building Lift :=
  { source := federalSrc "čl. 5 st. 1"
    enacted := 20090804
    scope := Building.covered
    exceptions := departures federalSrc id
    deontic := .duty fun _ l => l.stopMm ≤ 5 ∧ l.otherFederal = true }

theorem collide : Collide federalEnded federalDuty school :=
  ⟨⟨⟨Or.inl rfl, rfl⟩, no_departure rfl rfl rfl⟩, ⟨Or.inl rfl, no_departure rfl rfl rfl⟩,
    ⟨10, true, true⟩, rfl, fun h => absurd h.1 (by decide)⟩

/-- Witness: a school in Livno, built on a municipal permit, has a lift that meets the cantonal decree and stops 1 cm off the floor. By
čl. 67 the federal decree does not apply to the building and the lift may be built so; by the federal decree its conditions bind every
public building and allow 0,5 cm. Two legal orders; a clause of one does not set aside the act of the other. -/
theorem conflict : GenuineConflict federalEnded federalDuty :=
  ⟨school, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not decided: if the canton can end the application of the federal decree, nothing collides. -/
theorem no_collision_if_ended (b : Building) : ¬ Collide federalEnded (ifEnded id federalDuty) b :=
  no_collision_of_ended (a := federalEnded) (n := federalDuty) (fun _ h => h.2) b

/-- Buildings whose permits the federal ministry issues are outside čl. 67. -/
theorem no_collision_federal_permit (b : Building) (h : b.cantonalPermit = false) : ¬ Collide federalEnded federalDuty b :=
  fun hc => Bool.noConfusion (h.symm.trans hc.1.1.2)

end BihLaw.Findings.Bih1645
