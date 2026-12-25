import BihLaw.Defeasible

/-!
# BIH-1927: the internal delivery book in Zapadnohercegovački kanton: one for each organisational unit (FBiH Pravilnik o kancelarijskom poslovanju čl. 45 st. 3) vs may be one for all units (ŽZH Pravilnik o uredskom poslovanju čl. 16 st. 1)

Formalized in MH-1399. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: a body and the number of its units (or working bodies, or posts where there are no units) to which post is delivered and for which its head decided
  that internal delivery books are kept. Conduct: which book each unit's post is entered in.
* 'Koja se vodi za svaku organizacionu jedinicu' is one book for each. The cantonal rule uses the same words for exactly that and sets them against 'jedna za sve'.
* Federal čl. 45 st. 4 has the head decide for which units the books are kept ('za koje će se organizacione jedinice … voditi interne dostavne knjige'). It is a
  choice of units, not of one book for several; the cantonal čl. 16 st. 2 repeats the sentence beside a separate rule on one book. So it does not
  soften st. 3 for the units chosen. On the other reading nothing collides (`no_collision_if_head_may_join`).
* With one unit the two rules agree (`collide_iff`).
* Whether the Federation may prescribe the office work of cantonal and municipal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends
  the application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1927

open BihLaw

structure Body where
  /-- units post is delivered to, for which the head decided that books are kept -/
  units : Nat
  deriving Repr

/-- The book (by number) in which the post of each unit is entered. -/
abbrev Books := Nat → Nat

/-- Each unit has its own book. -/
def OnePerUnit (b : Body) (k : Books) : Prop := ∀ i j, i < b.units → j < b.units → i ≠ j → k i ≠ k j

/-- One book serves every unit. -/
def OneForAll (b : Body) (k : Books) : Prop := ∀ i j, i < b.units → j < b.units → k i = k j

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 45 st. 3: "Dostavljanje predmeta i akata u rad vrši se putem interne dostavne knjige, koja se vodi za svaku organizacionu jedinicu odnosno radno tijelo
ili radno mjesto kojima se pošta dostavlja u rad." -/
def fbihPerUnit : Norm Body Books :=
  { source := fbih "čl. 45 st. 3"
    enacted := 20191228
    scope := fun b => 0 < b.units
    deontic := .duty OnePerUnit }

/-- Cantonal čl. 16 st. 1: "Dostavljanje predmeta i akata u rad vrši se putem interne dostavne knjige, koja može biti jedna za sve ustrojbene jedinice ili radna mjesta
kojima se pošta dostavlja u rad, a može se voditi i za svaku ustrojbenu jedinicu ili radno mjesto kojima se pošta dostavlja u rad." -/
def cantonOneOrEach : Norm Body Books :=
  { source := canton "čl. 16 st. 1"
    enacted := 20210214
    scope := fun b => 0 < b.units
    deontic := .permission fun b k => OneForAll b k ∨ OnePerUnit b k }

/-- The rules collide exactly in bodies with two or more such units. -/
theorem collide_iff (b : Body) : Collide fbihPerUnit cantonOneOrEach b ↔ 2 ≤ b.units := by
  constructor
  · intro ⟨_, _, k, _, hn⟩
    apply Classical.byContradiction
    intro hlt
    exact hn fun i j hi hj hij => absurd (show i = j by omega) hij
  · intro h
    have h0 : 0 < b.units := by omega
    refine ⟨Norm.applies_of_no_exceptions rfl h0, Norm.applies_of_no_exceptions rfl h0, fun _ => 0, Or.inl fun _ _ _ _ => rfl, ?_⟩
    intro hf
    exact hf 0 1 (by omega) (by omega) (by decide) rfl

/-- The witness in words: a cantonal ministry with four sectors keeps one internal delivery book for all of them. The cantonal rulebook allows it; the federal one
has a book kept for each sector. The rulebooks belong to two legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict fbihPerUnit cantonOneOrEach :=
  ⟨⟨4⟩, (collide_iff _).mpr (by decide), unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The reading not taken: under federal čl. 45 st. 4 the head may also choose one book for several units. -/
def fbihHeadMayJoin : Norm Body Books := { fbihPerUnit with deontic := .duty fun b k => OnePerUnit b k ∨ OneForAll b k }

theorem no_collision_if_head_may_join (b : Body) : ¬ Collide fbihHeadMayJoin cantonOneOrEach b :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp.symm

end BihLaw.Findings.Bih1927
