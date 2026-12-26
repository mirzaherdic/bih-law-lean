import BihLaw.Defeasible

/-!
# BIH-1924, second formalization (MH-1743): what the heading of a municipal act contains

Written without sight of the first module. Read in `corpus/`: the federal Pravilnik o kancelarijskom poslovanju (96/19, 91/23), čl. 1–5, 50, 51, 97–100; the cantonal
Pravilnik (1/21), čl. 1–5, 58–60, 105–109; the two laws on the organisation of the administration.

**Both rulebooks bind the same bodies.** The federal one is made under čl. 153 of the federal Zakon o organizaciji organa uprave (35/05), which
names cantonal, municipal and city bodies, and čl. 145 st. 3 of that law orders office work to be kept as that rulebook lays down. The cantonal
one is made under čl. 131 st. 4 of the canton's law (9/06, 6/20) and has no clause that gives way to federal rules or claims priority. Two legal
orders, so neither *lex posterior* nor *lex specialis* orders them.
-/

namespace BihLaw.Findings.Bih1924CrossCheck

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 96/19, 91/23"
    article := article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := article }

/-- Whose act it is. -/
inductive Level where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq

/-- The kind of body. City and municipal bodies of administration are their services (federal law čl. 49 st. 1, 50 st. 1; cantonal law
čl. 45 st. 1, 46 st. 1). -/
inductive Body where
  /-- organ uprave, služba za upravu / tijelo uprave -/
  | administration
  /-- upravna organizacija -/
  | organisation
  /-- javno poduzeće -/
  | publicEnterprise
  /-- pravno lice sa javnim ovlaštenjima -/
  | withPublicPowers
  /-- the council, the mayor and their services: in čl. 1 of the federal rulebook and čl. 2 of the cantonal one, not in čl. 60 st. 2 -/
  | legislativeOrExecutive
  deriving DecidableEq

/-- An official act being written. -/
structure Act where
  inCanton : Bool
  level : Level
  body : Body
  /-- a special regulation lays down other parts for this act (čl. 5 and 50: 'Ako posebnim propisima nije drugačije određeno') -/
  specialRegulation : Bool

/-- The data čl. 51 st. 1 tač. a lists for a city or municipal act. -/
inductive Datum where
  | bih
  | federation
  | canton
  | cityOrMunicipality
  | bodyName
  | actNumber
  | date
  | seat
  deriving DecidableEq

/-- What the head's decision puts in the heading. -/
abbrev Heading := Datum → Bool

/-- Čl. 51 st. 1 tač. a, third and fourth lines: "Zaglavlje službenog akta sadrži podatke koji se pišu jedan ispod drugog, i to: … za gradske
organe iz člana 1. ovog pravilnika - Bosna i Hercegovina, Federacija Bosne i Hercegovine, naziv kantona, naziv grada, puni naziv gradskog
organa …, broj akta, datum donošenja akta i njegovo sjedište; za općinske organe … naziv općine, puni naziv općinskog organa …".
The exception is the opening of čl. 5 and 50. It speaks of special regulations on the parts of an act; a general rulebook on the same office
work is not read as one (`settled_if_special_regulation` gives the other reading). -/
def fixedHeading : Norm Act Heading :=
  { source := federal "čl. 51 st. 1"
    enacted := 20191228
    scope := fun s => s.level = .city ∨ s.level = .municipal
    exceptions := [{ source := federal "čl. 50", holds := fun s => s.specialRegulation = true }]
    deontic := .duty fun _ h => ∀ d, h d = true }

/-- Čl. 60 st. 2: "Rukovoditelj gradskog i općinskog tijela uprave i upravne organizacije, gradskog i općinskog javnog poduzeća i pravne osobe s
javnim ovlastima odlukom određuje koje podatke treba sadržavati zaglavlje akta tih obveznika vođenja uredskog poslovanja." St. 3 takes the act
number for granted, so only headings with the number are counted as allowed. The exception is čl. 58, worded like the federal čl. 50. -/
def headDecides : Norm Act Heading :=
  { source := cantonal "čl. 60 st. 2"
    enacted := 20210214
    scope := fun s => s.inCanton = true ∧ (s.level = .city ∨ s.level = .municipal) ∧ s.body ≠ .legislativeOrExecutive
    exceptions := [{ source := cantonal "čl. 58", holds := fun s => s.specialRegulation = true }]
    deontic := .permission fun _ h => h .actNumber = true }

/-- A letter of a municipal service for administration in the canton. -/
def witness : Act := { inCanton := true, level := .municipal, body := .administration, specialRegulation := false }

/-- The head's decision leaves out the name of the canton. -/
def withoutCanton : Heading := fun d => d != .canton

theorem fixedHeading_applies : fixedHeading.applies witness :=
  ⟨Or.inr rfl, by simp [fixedHeading, witness]⟩

theorem headDecides_applies : headDecides.applies witness :=
  ⟨⟨rfl, Or.inr rfl, by decide⟩, by simp [headDecides, witness]⟩

/-- **Fixed heading against the head's choice.** The head of a municipal service decides that its letters carry no name of the canton: čl. 60
st. 2 leaves that to the head, and čl. 51 st. 1 lists the canton's name among the data the heading contains. -/
theorem conflict : GenuineConflict headDecides fixedHeading :=
  ⟨witness, ⟨headDecides_applies, fixedHeading_applies, withoutCanton, rfl, fun h => absurd (h .canton) (by decide)⟩,
    unsettled_of_order_ne (by simp [headDecides, fixedHeading, cantonal, federal]) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- A decision that takes over the whole federal list honours both. -/
theorem full_list_honours_both : ∃ h : Heading, h .actNumber = true ∧ ∀ d, h d = true :=
  ⟨fun _ => true, rfl, fun _ => rfl⟩

/-- Nothing collides for cantonal bodies here: čl. 60 st. 2 is not about them. -/
theorem none_for_cantonal_bodies (s : Act) (hs : s.level = .cantonal) : ¬ Collide headDecides fixedHeading s := by
  intro h
  rcases h.2.1.1 with h | h <;> rw [hs] at h <;> cases h

/-- The reading not taken: if the cantonal rulebook were itself a 'special regulation' of čl. 5 and 50, the federal list would give way. -/
theorem settled_if_special_regulation :
    Settled headDecides { fixedHeading with yields := fun src => src.jurisdiction = .canton "Zapadnohercegovački" } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact absurd h.1 (by simp [SameOrder, headDecides, fixedHeading, cantonal, federal])
  | posterior => exact absurd h.1 (by simp [SameOrder, headDecides, fixedHeading, cantonal, federal])
  | superior => exact h.2 rfl
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih1924CrossCheck
