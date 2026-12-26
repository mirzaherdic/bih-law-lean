import BihLaw.Defeasible

/-!
# BIH-0868, cross-check (MH-1798)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A scientific institute that is a research unit of a university. The law of Kanton 10 (Hercegbosanska županija) lets its founding act make it a
legal person; the state framework law says that the units of a higher education institution have no legal personality
independent of the institution once a year has passed since its entry into force.
-/

namespace BihLaw.Findings.Bih0868CrossCheck

/-- 'Visokoškolske ustanove … su univerziteti i visoke škole' (framework law čl. 10 st. 1; cantonal law čl. 10 st. 1). -/
inductive Institution where
  | university
  | college
  deriving DecidableEq

/-- Kinds of unit: 'fakulteti, instituti, centri, akademije ili škole' (framework law čl. 20 st. 1); 'fakulteti,
akademije, visoke škole i znanstvenoistraživački instituti' (cantonal law čl. 64 st. 1). -/
inductive UnitKind where
  | faculty
  | academy
  | school
  | centre
  | institute
  deriving DecidableEq

/-- A body whose legal status is to be settled on a given day. -/
structure Unit where
  institution : Institution
  /-- It belongs to the organisational structure of the institution ('jedinice' of the framework law čl. 20 st. 1,
  'ustrojbena jedinica sveučilišta' of the cantonal law čl. 65 st. 3), and is not a separate body the institution founded. -/
  withinInstitution : Bool
  kind : UnitKind
  /-- 'obavlja fundamentalna, primijenjena i razvojna istraživanja' (cantonal law čl. 65 st. 3) -/
  doesResearch : Bool
  /-- It or its institution is a theological faculty, school or academy (framework law čl. 65, cantonal law čl. 163). -/
  theological : Bool
  /-- cantonal law čl. 1 and čl. 2 st. 1: the institution works in the canton, or the canton is its founder or co-founder -/
  underCantonalLaw : Bool
  /-- cantonal law čl. 157 st. 6: the co-founders of the university agreed that other laws apply to it -/
  otherLawAgreed : Bool
  /-- the day, `YYYYMMDD` -/
  day : Nat

/-- The standing of a unit in legal transactions. -/
inductive Standing where
  | none
  /-- some powers in legal transactions as a part of the institution (cantonal law čl. 68), without personality of its own -/
  | throughInstitution
  /-- 'status pravne osobe': a legal person, a subject of law beside the institution -/
  | legalPerson
  deriving DecidableEq

/-- The status given to the unit and whether the founding act gives it. -/
structure Conduct where
  standing : Standing
  byFoundingAct : Bool

def cantonArt (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Narodne novine Hercegbosanske županije 9/09", article }

def frameworkArt (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

/-- čl. 65 st. 5: 'Znanstveni institut može imati status pravne osobe što se utvrđuje osnivačkim aktom.' The institute
is that of st. 3: a research 'ustrojbena jedinica sveučilišta'. St. 4 ('Ustrojbene jedinice ne mogu imati status
pravne osobe') is the general rule from which st. 5 takes the institute. In force from 28. 11. 2009 (čl. 169: the
eighth day after publication on 20. 11. 2009).
Exceptions: čl. 163 ('Odredbe ovog Zakona ne odnose se na teološke fakultete, visoke teološke škole i …
akademije'); čl. 157 st. 6 (the co-founders 'mogu sporazumom odrediti koji će se zakonski propisi primjenjivati'). -/
def instituteMayBeLegalPerson : Norm Unit Conduct :=
  { source := cantonArt "čl. 65 st. 5 (with st. 3)"
    enacted := 20091128
    scope := fun s => s.underCantonalLaw = true ∧ s.institution = .university ∧ s.withinInstitution = true ∧
      s.kind = .institute ∧ s.doesResearch = true ∧ 20091128 ≤ s.day
    exceptions :=
      [ { source := cantonArt "čl. 163", holds := fun s => s.theological = true },
        { source := cantonArt "čl. 157 st. 6", holds := fun s => s.otherLawAgreed = true } ]
    deontic := .permission fun _ c => c.standing = .legalPerson ∧ c.byFoundingAct = true }

/-- čl. 20 st. 1: the structure within the institution consists of 'jedinice koje mogu biti fakulteti, instituti,
centri, akademije ili škole'. St. 2: 'godinu dana nakon stupanja na snagu ovog zakona, takve jedinice neće imati
pravni subjektivitet nezavisno od ustanove'. Published on 7. 8. 2007 and in force on the eighth day (čl. 66), so the
rule binds from 15. 8. 2008. The second sentence of st. 2 lets faculties that already were legal persons stay so 'u
prijelaznom periodu', which ends the day the rule begins: no exception after it. The article names no kind of unit
that escapes, and has no 'osim ako zakonom nije drugačije propisano' (čl. 19 st. 1 has it, for the institution itself).
Čl. 63 st. 1 has the cantonal laws brought into line with it, so it binds the canton's law. Exception: čl. 65. -/
def unitsHaveNoPersonality : Norm Unit Conduct :=
  { source := frameworkArt "čl. 20 st. 2 (with st. 1 and čl. 63 st. 1)"
    enacted := 20070815
    scope := fun s => s.withinInstitution = true ∧ 20080815 ≤ s.day
    exceptions := [ { source := frameworkArt "čl. 65", holds := fun s => s.theological = true } ]
    deontic := .duty fun _ c => c.standing ≠ .legalPerson }

/-- A research institute, a unit of a university of which the canton is a co-founder, on 1 March 2010. -/
def researchInstitute : Unit :=
  { institution := .university, withinInstitution := true, kind := .institute, doesResearch := true,
    theological := false, underCantonalLaw := true, otherLawAgreed := false, day := 20100301 }

/-- The founding act makes the institute a legal person: the cantonal law allows it, the framework law does not. It is
a unit within the university (cantonal st. 3), an institute is a unit the framework law names, and the year has passed.
Two legal orders, and neither law yields to the other: not settled. -/
theorem conflict : GenuineConflict instituteMayBeLegalPerson unitsHaveNoPersonality := by
  refine ⟨researchInstitute, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨.legalPerson, true⟩, ⟨rfl, rfl⟩, fun h => h rfl⟩, ?_⟩
  · exact ⟨rfl, rfl, rfl, rfl, rfl, by decide⟩
  · simp [instituteMayBeLegalPerson, researchInstitute]
  · exact ⟨rfl, by decide⟩
  · simp [unitsHaveNoPersonality, researchInstitute]
  · exact unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-! ## Controls -/

/-- The collision is not confined to the witness: the cantonal permission never governs without the framework
prohibition, for the cantonal law came after the year of transition. -/
theorem always_under_framework (s : Unit) (h : instituteMayBeLegalPerson.applies s) :
    unitsHaveNoPersonality.applies s := by
  obtain ⟨⟨_, _, hw, _, _, hd⟩, he⟩ := h
  refine ⟨⟨hw, Nat.le_trans (by decide) hd⟩, ?_⟩
  intro e hm
  simp only [unitsHaveNoPersonality, List.mem_singleton] at hm
  subst hm
  exact he { source := cantonArt "čl. 163", holds := fun s => s.theological = true }
    (by simp [instituteMayBeLegalPerson])

/-- An institute founded as a separate legal person outside the university's structure (framework law čl. 14 st. 2:
'osnivanju drugih pravnih lica') is not a unit, and neither norm governs it. If st. 5 meant only such institutes
nothing would collide, but st. 3 defines the institute as a unit of the university. -/
theorem separate_body_free (s : Unit) (h : s.withinInstitution = false) :
    ¬ instituteMayBeLegalPerson.applies s ∧ ¬ unitsHaveNoPersonality.applies s :=
  ⟨fun ha => by have := ha.1.2.2.1; simp [h] at this, fun ha => by have := ha.1.1; simp [h] at this⟩

end BihLaw.Findings.Bih0868CrossCheck
