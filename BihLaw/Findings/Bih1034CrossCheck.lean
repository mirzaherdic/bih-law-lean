import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1034, cross-check (MH-1213)

Second formalization, written without reading `BihLaw.Findings.Bih1034` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07):

* čl. 34 st. 1: "Stručni aktivi formiraju se od stručnih radnika po uzrasnim grupama u kojima se realizira
  odgojnoobrazovni proces."
* čl. 34 st. 3: "Stručnim aktivom rukovodi predsjednik aktiva kojeg biraju članovi aktiva."
* čl. 3: the authorities competent for education, the cantons' among them, "odnosno ustanove koje su, prema
  važećim zakonima u Bosni i Hercegovini, registrirane za pružanje usluga u oblasti predškolskog odgoja i
  obrazovanja, obavezni su primjenjivati i poštivati principe i norme utvrđene ovim zakonom". So the norm binds
  the registered institution itself, not only the cantonal legislator. čl. 53 st. 2 extends the act to private
  institutions.
* čl. 51: the cantons "obavezni su donijeti svoje zakone i uskladiti ih s ovim zakonom" within six months.
* čl. 35 leaves the cantonal laws the competences of bodies and the management procedures in general; it does not
  say that čl. 34 gives way to them. `yields` stays empty.

**Cantonal law.** Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde (Službene novine
Bosansko-podrinjskog kantona Goražde 15/09, 7/14; the amendments of 7/14 do not touch čl. 53):

* čl. 1 st. 1: it regulates preschool education "na području Bosansko–podrinjskog kantona Goražde".
* čl. 53 st. 1: expert groups are formed as in the state act.
* čl. 53 st. 3: "Stručnim aktivom rukovodi rukovodilac odgojno-obrazovnog procesa."
* čl. 53 st. 4: where, for the size of the institution, no expert groups exist, the expert council does their
  work. The condition that a group exists is therefore part of both scopes.
* čl. 3 and čl. 54 name the Okvirni zakon, but no clause says that čl. 53 gives way to it.

The cantonal law does not define 'rukovodilac odgojno-obrazovnog procesa' and names the office nowhere else (čl. 57
and 61 speak of the director). Whoever holds it, holds it apart from any vote of the group: no article lets the
members elect that person. The norm is formalized for an institution that has one.

**The conduct** is who heads the group. Both provisions name one head ('rukovodi' with one subject), so complying
means that this person, and nobody else, heads it.

**What does not collide.** Where the members happen to elect the very person who heads the educational process,
one conduct honours both (`compatible_when_elected`). The conflict is in the other case, where they elect another
member; the state norm leaves them that choice.
-/

namespace BihLaw.Findings.Bih1034CrossCheck

open BihLaw

/-- An expert group whose members have chosen their chair. Persons are numbered. -/
structure Situation where
  /-- a preschool institution registered in BiH (Okvirni zakon čl. 3) -/
  registered : Bool
  /-- the institution works in Bosansko-podrinjski kanton Goražde (cantonal law čl. 1 st. 1) -/
  inCanton : Bool
  /-- an expert group of professional staff is formed in it (state čl. 34 st. 1; cantonal čl. 53 st. 1 and 4) -/
  groupFormed : Bool
  /-- the institution has a head of the educational process (cantonal čl. 53 st. 3) -/
  hasProcessHead : Bool
  /-- that head -/
  processHead : Nat
  /-- the person the members of the group elected as chair (state čl. 34 st. 3) -/
  electedChair : Nat
  deriving Repr, DecidableEq

/-- Who heads the expert group. -/
structure Conduct where
  heads : Nat → Prop

/-- `p`, and nobody else, heads the group. -/
def HeadedBy (c : Conduct) (p : Nat) : Prop := ∀ q, c.heads q ↔ q = p

/-- Okvirni zakon čl. 34 st. 3: "Stručnim aktivom rukovodi predsjednik aktiva kojeg biraju članovi aktiva."
Conditions: a registered preschool institution (čl. 3) in which an expert group is formed (čl. 34 st. 1). In force
since the day after publication on 20 November 2007 (čl. 55). -/
def electedChairHeads : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .state, rank := .law,
        act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
        gazette := "Službeni glasnik BiH 88/07", article := "čl. 34 st. 3" }
    enacted := 20071121
    scope := fun s => s.registered = true ∧ s.groupFormed = true
    deontic := .duty fun s c => HeadedBy c s.electedChair }

/-- Cantonal law čl. 53 st. 3: "Stručnim aktivom rukovodi rukovodilac odgojno-obrazovnog procesa." Conditions: a
registered preschool institution of the canton (čl. 1, 21) in which an expert group is formed (čl. 53 st. 1 and 4) and
which has a head of the educational process. In force since the day after publication on 29 December 2009
(čl. 79). -/
def processHeadHeads : Norm Situation Conduct :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 15/09, 7/14",
        article := "čl. 53 st. 3" }
    enacted := 20091230
    scope := fun s => s.registered = true ∧ s.inCanton = true ∧ s.groupFormed = true ∧ s.hasProcessHead = true
    deontic := .duty fun s c => HeadedBy c s.processHead }

/-- The witness: a registered preschool institution in Goražde with an expert group; person 1 heads the educational
process, and the members elected person 2 as their chair. -/
def witness : Situation :=
  { registered := true, inCanton := true, groupFormed := true, hasProcessHead := true,
    processHead := 1, electedChair := 2 }

/-- The two duties clash wherever the members elected somebody other than the head of the process. -/
theorem clash_of_ne {s : Situation} (h : s.processHead ≠ s.electedChair) :
    Deontic.Clash processHeadHeads.deontic electedChairHeads.deontic s := by
  intro c ⟨hp, he⟩
  exact h ((he s.processHead).1 ((hp s.processHead).2 rfl))

/-- The limit of the conflict: where the members elected the head of the process, one conduct honours both. -/
theorem compatible_when_elected {s : Situation} (h : s.processHead = s.electedChair) :
    ∃ c : Conduct, HeadedBy c s.processHead ∧ HeadedBy c s.electedChair :=
  ⟨⟨fun q => q = s.processHead⟩, fun _ => Iff.rfl, fun q => by rw [← h]⟩

/-- A registered preschool institution in Goražde, with an expert group whose members elected as chair a colleague who
is not the head of the educational process. It falls under the cantonal provision (an institution of the canton, a
group formed, a head of the process) and under the state one (a registered institution, a group formed). The cantonal
law puts the head of the process at the head of the group, the state law the elected chair. The laws are of
different legal orders and neither yields: genuine. -/
theorem conflict : GenuineConflict processHeadHeads electedChairHeads :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, rfl, rfl⟩, by intro e he; cases he⟩, ⟨⟨rfl, rfl⟩, by intro e he; cases he⟩,
      clash_of_ne (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1034CrossCheck
