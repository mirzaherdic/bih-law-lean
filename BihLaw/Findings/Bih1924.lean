import BihLaw.Defeasible

/-!
# BIH-1924: the heading of acts of city and municipal bodies in Zapadnohercegovački kanton: fixed content (FBiH Pravilnik o kancelarijskom poslovanju čl. 51 st. 1) vs the head decides what it contains (ŽZH Pravilnik o uredskom poslovanju čl. 60 st. 2)

Formalized in MH-1399. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

Modelling choices.
* Situation: an official act of an administrative body. Conduct: the data its heading contains.
* The cantonal power is a choice of data ('koje podatke treba sadržavati'). St. 1 of the same article fixes the heading of cantonal bodies, with the State, the
  Federation and the canton in it, and st. 2 leaves city and municipal bodies out of that list. So the freedom covers those names too.
* Limit of that freedom: st. 3 has every heading carry the number of the act.
* Both rulebooks give way to 'posebni propisi' on the parts of an act (federal čl. 5 and 50, cantonal čl. 58). Neither rulebook is one for the other: each is the
  general regulation of the same matter.
* The head can meet both rules by choosing the federal list. The conflict is that the cantonal rule allows what the federal one forbids. If the power were only
  one to add data to that list, nothing would collide (`no_collision_if_power_only_adds`); st. 2 has no such words.
* Whether the Federation may prescribe the office work of cantonal and municipal bodies is the doubt of BIH-1455; it is not modelled. Cantonal čl. 108 ends
  the application of other office-work regulations in the canton; a cantonal minister cannot do that to a federal one, so it decides nothing here.
-/

namespace BihLaw.Findings.Bih1924

open BihLaw

inductive Level where
  | canton
  | city
  | municipality
  deriving DecidableEq, Repr

/-- An official act of an administrative body in the canton. -/
structure Act where
  level : Level
  /-- a special regulation decides otherwise on the parts of such an act -/
  specialRegulation : Bool
  deriving Repr

/-- What the heading contains. -/
structure Heading where
  state : Bool
  federation : Bool
  canton : Bool
  /-- the name of the city or municipality -/
  localUnit : Bool
  body : Bool
  number : Bool
  date : Bool
  seat : Bool
  deriving DecidableEq, Repr

/-- The federal list for city and municipal bodies. -/
def Heading.Full (h : Heading) : Prop :=
  h.state = true ∧ h.federation = true ∧ h.canton = true ∧ h.localUnit = true ∧ h.body = true ∧ h.number = true ∧
    h.date = true ∧ h.seat = true

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 51 st. 1 tač. a: "Zaglavlje službenog akta sadrži podatke koji se pišu jedan ispod drugog, i to: … za gradske organe … Bosna i Hercegovina,
Federacija Bosne i Hercegovine, naziv kantona, naziv grada, puni naziv gradskog organa …, broj akta, datum donošenja akta i njegovo sjedište; za općinske
organe …" (the same with 'naziv općine'). Exception, čl. 5: "Ako posebnim propisima nije drukčije određeno". -/
def fbihHeading : Norm Act Heading :=
  { source := fbih "čl. 51 st. 1"
    enacted := 20191228
    scope := fun a => a.level = .city ∨ a.level = .municipality
    exceptions := [{ source := fbih "čl. 5", holds := fun a => a.specialRegulation = true }]
    deontic := .duty fun _ h => h.Full }

/-- Cantonal čl. 60 st. 2: "Rukovoditelj gradskog i općinskog tijela uprave i upravne organizacije … odlukom određuje koje podatke treba sadržavati zaglavlje
akta tih obveznika vođenja uredskog poslovanja." St. 3: "broj akta sadrži sljedeće podatke" (the number stands in every heading).
Exception, čl. 58: "Ako posebnim propisima nije drukčije određeno". -/
def headDecides : Norm Act Heading :=
  { source := canton "čl. 60 st. 2, 3"
    enacted := 20210214
    scope := fun a => a.level = .city ∨ a.level = .municipality
    exceptions := [{ source := canton "čl. 58", holds := fun a => a.specialRegulation = true }]
    deontic := .permission fun _ h => h.number = true }

/-- The federal list without the name of the canton. -/
def withoutCanton : Heading := ⟨true, true, false, true, true, true, true, true⟩

theorem collide {a : Act} (hl : a.level = .city ∨ a.level = .municipality) (hs : a.specialRegulation = false) :
    Collide fbihHeading headDecides a := by
  refine ⟨⟨hl, ?_⟩, ⟨hl, ?_⟩, withoutCanton, rfl, fun h => Bool.false_ne_true h.2.2.1⟩
  · simp [fbihHeading, hs]
  · simp [headDecides, hs]

def witness : Act := { level := .municipality, specialRegulation := false }

/-- The witness in words: the head of a municipal service decides that its acts carry every item of the federal list but the name of the canton. No special
regulation speaks of their heading. The cantonal rulebook leaves that choice to the head; under the federal one the heading lacks a required item. The rulebooks
belong to two legal orders and neither yields to the other. -/
theorem conflict : GenuineConflict fbihHeading headDecides :=
  ⟨witness, collide (Or.inr rfl) rfl, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Acts of cantonal bodies are outside st. 2. -/
theorem no_collision_canton {a : Act} (h : a.level = .canton) : ¬ Collide fbihHeading headDecides a := by
  intro hc
  rcases hc.1.1 with h' | h' <;> exact Level.noConfusion (h.symm.trans h')

/-- The reading not taken: the head may only add data to the federal list. -/
def headAdds : Norm Act Heading := { headDecides with deontic := .permission fun _ h => h.Full }

theorem no_collision_if_power_only_adds (a : Act) : ¬ Collide fbihHeading headAdds a :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp

end BihLaw.Findings.Bih1924
