import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1311, cross-check (MH-1281)

Second formalization, written without reading `BihLaw.Findings.Bih1311` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1281 and the texts in `corpus/`.

**The texts.**

* ZDK Zakon o plaćama i naknadama policijskih službenika (13/17, 4/22, 4/24, 16/25) čl. 6 st. 3: "Osnovna plaća policijskog
  službenika ne može biti manja od 70% od prosječne neto plaće isplaćene u Federaciji Bosne i Hercegovine … prema posljednjem
  objavljenom statističkom podatku." St. 4: where base times coefficient gives less, "policijskom službeniku će se isplatiti
  plaća u iznosu iz stava (3) ovog člana". St. 5: part-time pay is in proportion to the time worked.
* FBiH Zakon o plaćama i naknadama policijskih službenika (45/10) čl. 33 st. 1: "Kanton će svojim propisom uz saglasnost
  sindikata propisati koeficijente za radna mjesta, s tim da osnovna plaća za ista ili slična radna mjesta u kantonu ne može
  prijeći 90% od plaće za takva radna mjesta na federalnom nivou."
* The same law, čl. 6 st. 3 and 4: the same 70% floor for federal officers; čl. 31 st. 1: the cantonal rule is to "biti
  usklađen sa … čl. 6., 7. i 9. ovog zakona".

**Readings.**

* The limit of čl. 33 st. 1 is on the basic salary, not only on the coefficients: so a salary raised to the floor
  by st. 4, whatever the coefficient, is still under it.
* 'Plaća za takva radna mjesta na federalnom nivou' may be the basic salary or the salary with supplements (čl. 7 st. 2). The
  field `federalnaPlata` is whichever is meant; in the witness no supplement is due, so the two are one amount.
* The federal salary itself cannot be under 70% of the average (federal čl. 6 st. 3), so the clash needs a federal salary
  from 70% to under 77,78% (7/9) of the average. The witness respects this (`witness_lawful`), and `collide_iff` gives the range.
* The federal law itself wants the floor in the cantonal rule (čl. 31 st. 1 with čl. 6 st. 3). No provision says that čl. 33
  st. 1 then gives way, or that the floor does; `federal_floor_conflict` shows the federal rules clash there too.
-/

namespace BihLaw.Findings.Bih1311CrossCheck

open BihLaw

/-- The monthly pay of a police officer is determined. Amounts are net, in fening. -/
structure Situation where
  /-- employed in the Police Administration of the ZDK Ministry of the Interior (ZDK čl. 2 tač. a) -/
  policijskiSluzbenikZDK : Bool
  punoRadnoVrijeme : Bool
  /-- the federal level has the same post -/
  istoRadnoMjesto : Bool
  /-- the federal level has a similar post -/
  slicnoRadnoMjesto : Bool
  /-- the salary for that post at the federal level -/
  federalnaPlata : Nat
  /-- the average net salary paid in the Federation, last published -/
  prosjecnaNetoPlata : Nat
  deriving Repr, DecidableEq

/-- The conduct is the basic monthly salary given to the officer, in fening. ZDK čl. 6 st. 3 and 4: at least 70% of the average
net salary, for an officer of the canton who works full time (st. 2 and 5). -/
def pod : Norm Situation Nat where
  source :=
    { jurisdiction := .canton "Zeničko-dobojski", rank := .law
      act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona"
      gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article := "čl. 6 st. 3; čl. 6 st. 4" }
  enacted := 20171208
  scope s := s.policijskiSluzbenikZDK = true ∧ s.punoRadnoVrijeme = true
  deontic := .duty fun s c => 70 * s.prosjecnaNetoPlata ≤ 100 * c

/-- FBiH čl. 33 st. 1: at most 90% of the federal salary, for a post in the canton the same as or similar to a federal one. -/
def plafon : Norm Situation Nat where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 45/10", article := "čl. 33 st. 1" }
  enacted := 20100730
  scope s := s.policijskiSluzbenikZDK = true ∧ (s.istoRadnoMjesto = true ∨ s.slicnoRadnoMjesto = true)
  deontic := .duty fun s c => 100 * c ≤ 90 * s.federalnaPlata

/-- A full-time 'policajac' of the canton, a post the federal level has too (coefficient 2,70 in both laws), without
supplements; the federal salary for it is 1.050,00 KM and the average net salary 1.500,00 KM. -/
def svjedok : Situation := ⟨true, true, true, false, 105000, 150000⟩

/-- The witness's federal salary keeps the federal law's own floor of 70% of the average (čl. 6 st. 3). -/
theorem witness_lawful : 70 * svjedok.prosjecnaNetoPlata ≤ 100 * svjedok.federalnaPlata := by decide

/-- The canton must pay the witness at least 1.050,00 KM; the federal law allows at most 945,00 KM. No clause orders the two
laws, which are of different legal orders. -/
theorem conflict : GenuineConflict pod plafon := by
  refine ⟨svjedok, ⟨⟨⟨rfl, rfl⟩, by intro e he; cases he⟩,
      ⟨⟨rfl, Or.inl rfl⟩, by intro e he; cases he⟩, ?_⟩,
    unsettled_of_order_ne (by decide) id id⟩
  intro c ⟨h1, h2⟩
  have h1' : 70 * 150000 ≤ 100 * c := h1
  have h2' : 100 * c ≤ 90 * 105000 := h2
  omega

/-- When the average is a multiple of 10 fening (so that the floor is a whole amount), the floor is above the ceiling exactly when the federal
salary is under 7/9 of the average. -/
theorem collide_iff (s : Situation) (hs : pod.scope s ∧ plafon.scope s)
    (hp : 10 ∣ s.prosjecnaNetoPlata) :
    Collide pod plafon s ↔ 9 * s.federalnaPlata < 7 * s.prosjecnaNetoPlata := by
  obtain ⟨k, hk⟩ := hp
  constructor
  · intro ⟨_, _, h⟩
    apply Classical.byContradiction
    intro hn
    refine h (7 * k) ⟨?_, ?_⟩
    · show 70 * s.prosjecnaNetoPlata ≤ 100 * (7 * k)
      omega
    · show 100 * (7 * k) ≤ 90 * s.federalnaPlata
      omega
  · intro h
    refine ⟨⟨hs.1, by intro e he; cases he⟩, ⟨hs.2, by intro e he; cases he⟩, ?_⟩
    intro c ⟨h1, h2⟩
    have h1' : 70 * s.prosjecnaNetoPlata ≤ 100 * c := h1
    have h2' : 100 * c ≤ 90 * s.federalnaPlata := h2
    omega

/-- The federal floor as čl. 31 st. 1 extends it to the cantonal rule ('usklađen sa … čl. 6.'). -/
def federalniPod : Norm Situation Nat :=
  { pod with
    source := { plafon.source with article := "čl. 31 st. 1; čl. 6 st. 3" }
    enacted := 20100730 }

/-- The federal law's own two demands on the cantonal rule clash in the same case, and neither is the special one: the
ceiling covers part-time officers too, the floor also posts with no federal counterpart. (Note added after the comparison: this
side result reads 'usklađen sa … čl. 6.' as binding the canton to the 70% itself, which BIH-1310 and BIH-1742 treat as an open
term. `conflict` does not use it.) -/
theorem federal_floor_conflict : GenuineConflict federalniPod plafon := by
  refine ⟨svjedok, ⟨⟨⟨rfl, rfl⟩, by intro e he; cases he⟩,
      ⟨⟨rfl, Or.inl rfl⟩, by intro e he; cases he⟩, ?_⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := (⟨true, true, false, false, 0, 0⟩ : Situation)) ⟨rfl, rfl⟩ ?_)
      (not_moreSpecific_of (t := (⟨true, false, true, false, 0, 0⟩ : Situation)) ⟨rfl, Or.inl rfl⟩ ?_)
      (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  · intro c ⟨h1, h2⟩
    have h1' : 70 * 150000 ≤ 100 * c := h1
    have h2' : 100 * c ≤ 90 * 105000 := h2
    omega
  · intro h
    rcases h.2 with h | h <;> cases h
  · intro h
    cases h.2

end BihLaw.Findings.Bih1311CrossCheck
