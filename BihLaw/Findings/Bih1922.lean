import BihLaw.Defeasible

/-!
# BIH-1922 (rejected): the cover of a secret file in Zapadnohercegovački kanton: marked red for every level of secrecy (FBiH Pravilnik o kancelarijskom poslovanju čl. 40 st. 3 tač. e) vs red, yellow, blue or grey by level (ŽZH Pravilnik o uredskom poslovanju čl. 53 st. 6)

Formalized in MH-1398. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

**Why it is rejected: the two marks are in different places and one cover can carry both.**
* The federal mark is a strip 2 cm wide along the left edge: "uz lijevu ivicu omota imaju odgovarajuću boju omota širine dva cm" (čl. 40 st. 4). It
  tells the register in which the file is entered; red is the register of acts marked secret.
* The cantonal mark is a band 3 cm wide on the front, "mjereno od vanjskih ivica prema unutrašnjosti omota" (čl. 53 st. 6). It tells the level of secrecy.
  The canton uses the 2 cm strip along the left edge as well, for its other covers (st. 4), in other words and with another width: it treats the two
  as different marks. For secret files it says nothing about the strip.
* The cover is a folded sheet (federal form 7 has a front and a 'prva unutrašnja strana'), so its left edge is the fold and the outer edges are the
  other three. The form shows no colour. Neither rulebook says that its colour is the only one on the cover.
A cover with a red strip at the fold and, for 'tajno', a yellow band along the outer edges meets both (`both_honoured`).

**The reading not taken.** If the cantonal band also ran along the left edge, or each colour had to be the only one on the cover, a file marked 'tajno'
would have to be red and yellow in one place (`conflict_if_one_colour`). The words 'lijeva ivica' and 'vanjske ivice' do not say so.
-/

namespace BihLaw.Findings.Bih1922

open BihLaw

/-- The levels of cantonal čl. 53 st. 6. -/
inductive Level where
  | vrloTajno
  | tajno
  | povjerljivo
  | interno
  deriving Repr, DecidableEq

inductive Colour where
  | red
  | yellow
  | blue
  | grey
  deriving Repr, DecidableEq

/-- The two marks on the cover. -/
structure Cover where
  /-- the 2 cm strip along the left edge -/
  leftStrip : Colour
  /-- the 3 cm band on the front, from the outer edges inwards -/
  outerBand : Colour
  deriving Repr

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Cantonal čl. 53 st. 6: "a) stupanj tajnosti “vrlo tajno” - crvena; b) stupanj tajnosti “tajno” - žuta; c) stupanj tajnosti “povjerljivo” -
plava; d) stupanj tajnosti “interno” - siva." -/
def levelColour : Level → Colour
  | .vrloTajno => .red
  | .tajno => .yellow
  | .povjerljivo => .blue
  | .interno => .grey

/-- Federal čl. 40 st. 3 tač. e with st. 4: "u omot označen crvenom bojom ulažu se predmeti i akti koji su zavedeni u djelovodnik za akte sa oznakom
tajnosti". The situation is a file so entered, with its level. -/
def fbihRed : Norm Level Cover :=
  { source := fbih "čl. 40 st. 3 tač. e, st. 4"
    enacted := 20191228
    scope := fun _ => True
    deontic := .duty fun _ c => c.leftStrip = .red }

/-- Cantonal čl. 53 st. 6: "Prednja strana omota za predmete koji su upisani u djelovodnik za povjerljivu i strogo povjerljivu poštu ima odgovarajuću
boju širine tri cm mjereno od vanjskih ivica prema unutrašnjosti omota". The register is read as the one of čl. 14, the only one for secret files. -/
def cantonByLevel : Norm Level Cover :=
  { source := canton "čl. 53 st. 6"
    enacted := 20210214
    scope := fun _ => True
    deontic := .duty fun l c => c.outerBand = levelColour l }

/-- For every level one cover meets both rules. -/
theorem both_honoured (l : Level) : ∃ c : Cover, c.leftStrip = .red ∧ c.outerBand = levelColour l :=
  ⟨⟨.red, levelColour l⟩, rfl, rfl⟩

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict fbihRed cantonByLevel :=
  fun ⟨l, hc, _⟩ => hc.2.2 ⟨.red, levelColour l⟩ ⟨rfl, rfl⟩

/-- The reading not taken: each rule fixes the one colour of the cover. -/
def fbihOnlyRed : Norm Level Cover :=
  { fbihRed with deontic := .duty fun _ c => c.leftStrip = .red ∧ c.outerBand = .red }

theorem conflict_if_one_colour : GenuineConflict fbihOnlyRed cantonByLevel := by
  refine ⟨.tajno, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  exact Colour.noConfusion (h1.2.symm.trans h2)

end BihLaw.Findings.Bih1922
