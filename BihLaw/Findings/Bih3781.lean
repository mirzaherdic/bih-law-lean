import BihLaw.Defeasible

/-!
# BIH-3781: signatures of a party with a member in a body of BiH that stands for the Presidency (Izborni zakon BiH čl. 4.5 st. 1, 2, čl. 4.4 st. 5 tač. 1): no conflict on either reading

Rejected in MH-2477. Text: Izborni zakon Bosne i Hercegovine, technical consolidated text of May 2024.
* čl. 4.4 st. 5: 'Da bi se ovjerila za učešće na izborima, politička stranka ili nezavisni kandidat mora podnijeti … prijavu …, koja sadrži najmanje: 1. pet hiljada
  (5.000) potpisa birača … za izbore za članove Predsjedništva Bosne i Hercegovine'.
* čl. 4.5 st. 1: 'Politička stranka čiji član je nosilac mandata u istom organu za koji politička stranka podnosi prijavu … oslobođena je obaveze prikupljanja
  potpisa iz člana 4.4 ovog zakona, osim za izbore za članove Predsjedništva Bosne i Hercegovine.'
* čl. 4.5 st. 2: 'Politička stranka oslobođena je obaveze prikupljanja potpisa iz člana 4.4 ovog zakona i u slučaju kada se podnosi prijava … za organ koji je na
  istom ili nižem nivou od organa u kojem član političke stranke ima mandat.'

**The proviso of st. 1 reaches st. 2** (`not_genuine`). A party with a member in the Presidency has a member in a body of the same level as the Presidency, so the
words of st. 2 cover every case that the proviso of st. 1 keeps under the duty (`proviso_would_be_empty`). If st. 2 took no account of it, the proviso would
decide nothing. St. 2 goes on from st. 1 ('i u slučaju kada'), and both are one release from one duty. This is an inference, no clause of st. 2.

**On the other reading nothing collides either** (`not_genuine_if_released`). If st. 2 stands without the proviso, it is a release in express words from 'obaveze
… iz člana 4.4', an exception of that duty. The proviso of st. 1 only limits what st. 1 gives; it lays down no duty for the cases of st. 2.

A collision is left only if the duty and the release are put side by side without either link (`collision_side_by_side`, control).
-/

namespace BihLaw.Findings.Bih3781

open BihLaw

inductive Body where
  | presidency
  | houseOfRepresentatives
  /-- a body of an entity, a canton or a municipality -/
  | lower
  deriving DecidableEq, Repr

/-- The level of authority: that of BiH, or a lower one. -/
def Body.level : Body → Nat
  | .presidency => 1
  | .houseOfRepresentatives => 1
  | .lower => 0

/-- A political party's application to stand. -/
structure Application where
  /-- The body for which it applies. -/
  seeks : Body
  /-- The bodies in which a member of the party holds a mandate. -/
  memberIn : List Body
  deriving Repr

/-- The number of signatures filed. -/
abbrev Signatures := Nat

def source (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := article }

/-- The case of st. 2: a body of the same or a lower level than one where a member holds a mandate. -/
def SameOrLower (a : Application) : Prop := ∃ b ∈ a.memberIn, a.seeks.level ≤ b.level

/-- čl. 4.5 st. 1: 'osim za izbore za članove Predsjedništva'. -/
def proviso : Exception Application :=
  { source := source "čl. 4.5 st. 1", holds := fun a => a.seeks = .presidency }

/-- čl. 4.5 st. 2 by its own words: no signatures are needed. -/
def releaseByWords : Norm Application Signatures :=
  { source := source "čl. 4.5 st. 2"
    scope := SameOrLower
    deontic := .permission fun _ _ => True }

/-- čl. 4.5 st. 2 with the proviso of st. 1. -/
def release : Norm Application Signatures := { releaseByWords with exceptions := [proviso] }

/-- čl. 4.4 st. 5 tač. 1 (quoted above). -/
def signatures : Norm Application Signatures :=
  { source := source "čl. 4.4 st. 5 tač. 1"
    scope := fun a => a.seeks = .presidency
    deontic := .duty fun _ n => 5000 ≤ n }

/-- Every case the proviso of st. 1 keeps under the duty (a member in the same body, the Presidency) falls under the words of st. 2. -/
theorem proviso_would_be_empty (a : Application) (hs : a.seeks = .presidency) (hm : a.seeks ∈ a.memberIn) : releaseByWords.scope a :=
  have _ := hs
  ⟨a.seeks, hm, Nat.le_refl _⟩

/-- With the proviso the release does not reach the Presidency, and the signatures are needed. -/
theorem not_genuine : ¬ GenuineConflict release signatures :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => ha.2 proviso (List.Mem.head _) hb.1

/-- čl. 4.5 st. 2 as an exception of the duty: 'oslobođena je obaveze … iz člana 4.4'. -/
def released : Exception Application := { source := source "čl. 4.5 st. 2", holds := SameOrLower }

/-- Without the proviso the release takes the case out of the duty. -/
theorem not_genuine_if_released : ¬ GenuineConflict releaseByWords { signatures with exceptions := [released] } :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 released (List.Mem.head _) ha.1

/-- Control: the two put side by side, with neither link, for a party with a member in the House of Representatives. -/
theorem collision_side_by_side : GenuineConflict releaseByWords signatures :=
  ⟨⟨.presidency, [.houseOfRepresentatives]⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨_, List.Mem.head _, Nat.le_refl _⟩, Norm.applies_of_no_exceptions rfl rfl, 0, trivial, fun h => absurd h (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.lower, [.lower]⟩) ⟨_, List.Mem.head _, Nat.le_refl _⟩ (fun h => Body.noConfusion h))
      (not_moreSpecific_of (t := ⟨.presidency, []⟩) rfl (fun ⟨_, h, _⟩ => by cases h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3781
