import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0813: building ban adopted with the decision to make a planning document: lasts until the document is adopted (ŽZH Zakon o prostornom uređenju čl. 12 st. 1–3, čl. 37 st. 4) vs at most two years (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 23 st. 4)

Županija Zapadnohercegovačka: Zakon o prostornom uređenju (ZPU, Narodne novine Županije Zapadnohercegovačke 7/24, 23/25).
Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (Službene novine
Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24). Amendments applied in `corpus/`, no official
consolidations. Formalized in MH-809; the twin of BIH-0767 (Srednjobosanski kanton, three years).

Why FBiH čl. 23 st. 4 reaches the documents of the Županija and its municipalities, although čl. 1 st. 1 speaks of planning 'na
nivou Federacije': st. 4 speaks to the 'zakonodavna tijela iz stava 1. ovog člana', and st. 1 names 'Parlament, zakonodavno
tijelo kantona ili općinsko vijeće'; st. 6, by contrast, limits itself to documents 'od značaja za Federaciju'.

Why no reconciling rule decides: the norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them
(`unsettled_of_order_ne`), and neither text yields. FBiH čl. 116a obliges the cantonal assemblies to harmonise their laws; it
does not say which norm applies until they do.

Modelling choices.
* The situation: a request for building works in an area under a ban, at one moment. The conduct: whether the authority applies
  the ban to it.
* Time is counted by the month since the ban's adoption in which the moment falls: months 1 to 24 make up two years. The ban is
  adopted with the decision to make the document under both laws ('prilikom donošenja odluka o pristupanju izradi', 'Donošenjem
  odluke o pristupanju izradi'), so one count is enough.
* Čl. 12 is the general rule for every document of čl. 15; čl. 37 st. 4 repeats it for detailed plans ('u skladu s odredbama
  članka 12.'). One norm holds both.
* Čl. 12 st. 2 and 3 not only let the ban be applied but require it ('ne dozvoljava nikakva izgradnja', 'traje do'). The finding
  uses the permission this contains; `conflict_as_duty` proves the same for the duty.
* 'zahvata … u svrhu sigurnosti i zadovoljenja osnovnih životnih potreba stanovništva' (čl. 12 st. 2) is a fact of the works; the
  witness, an office building, is not one (a family's own home might be argued to be).
* The federal norm is read narrowly, so as not to invent overlap: only the documents FBiH čl. 6 st. 2 names too, and only the
  bodies čl. 23 st. 1 names ('općinsko vijeće'; whether a 'gradsko vijeće' is meant as well is left open).
* 'kada je to neophodno za …' (čl. 12 st. 1) is for the assembly or council to judge: the open term `necessary` (made one in the
  cross-check, MH-1142; it was a plain fact before), a hypothesis of the conflict theorems.
* Whether a council may adopt a second ban after the first has ended is not modelled.
-/

namespace BihLaw.Findings.Bih0813

open BihLaw

/-- The body that adopts the document and the ban (ZPU čl. 12 st. 1, čl. 37 st. 1). -/
inductive Adopter where
  /-- Skupština Županije. -/
  | assembly
  /-- općinsko vijeće. -/
  | municipalCouncil
  /-- gradsko vijeće. -/
  | cityCouncil
  deriving DecidableEq, Repr

/-- The planning documents of ZPU čl. 15. -/
inductive Document where
  | countyPlan
  | cityPlan
  | municipalPlan
  | countySpecialAreaPlan
  | localSpecialAreaPlan
  | urbanPlan
  | zoningPlan
  | regulationPlan
  | urbanProject
  deriving DecidableEq, Repr

/-- The documents that FBiH čl. 6 st. 2 names as planning documents too: "prostorni plan kantona", "prostorni plan općine",
"urbanistički plan", "zoning plan", "regulacioni planovi", "urbanistički projekti". The plan of a city and the plans of
special-purpose areas are left out: the federal list has no such plan under that name. -/
def Document.inFederalList : Document → Prop
  | .countyPlan | .municipalPlan | .urbanPlan | .zoningPlan | .regulationPlan | .urbanProject => True
  | .cityPlan | .countySpecialAreaPlan | .localSpecialAreaPlan => False

/-- A request for building works in an area under a building ban in the Županija, at one moment. -/
structure Request where
  adopter : Adopter
  document : Document
  /-- The ban was adopted with the decision to make, amend or supplement the document ('prilikom donošenja odluka o
  pristupanju izradi, izmjeni ili dopuni'). -/
  banWithDecision : Bool
  /-- The document has been adopted by now. -/
  documentAdopted : Bool
  /-- The month since the ban's adoption in which the moment falls (the first is 1). -/
  monthSinceBan : Nat
  /-- The body gave its ban a shorter term, and that term has run out. -/
  ownTermEnded : Bool
  /-- Works 'u svrhu sigurnosti i zadovoljenja osnovnih životnih potreba stanovništva'. -/
  safetyOrBasicNeeds : Bool
  deriving Repr

/-- What the authority does with the request. -/
structure Handling where
  /-- It applies the ban and allows no building. -/
  banApplied : Bool
  deriving DecidableEq, Repr

def zpu : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o prostornom uređenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article := "čl. 12 st. 3" }

/-- The condition of ZPU čl. 12 st. 1 that the body adopting the ban determines. -/
def necessary : OpenTerm Request :=
  { term := "kada je to neophodno za budući razvoj naselja, izgradnju prometnica, uređenje voda, zaštitu prirodnog i graditeljskog nasljeđa i slično"
    source := { zpu with article := "čl. 12 st. 1" }
    decidedBy := "Skupština Županije, odnosno vijeće jedinice lokalne samouprave"
    why := "whether a ban is necessary for the area's future development is the judgement of the body that adopts it" }

/-- The conditions of ZPU čl. 12 st. 1–3: a ban adopted with the decision to make, amend or supplement a planning document,
where necessary for a purpose of st. 1; the document not yet adopted; the ban's own shorter term, if any, not ended; works that
st. 2 does not except. -/
def BanLasts (s : Request) : Prop :=
  s.banWithDecision = true ∧ necessary.Holds s ∧ s.documentAdopted = false ∧ s.ownTermEnded = false ∧
    s.safetyOrBasicNeeds = false

/-- ZPU čl. 12 st. 1: "Skupština Županije, odnosno vijeće jedinice lokalne samouprave mogu zabraniti građenje na određenim
dijelovima područja kada je to neophodno za budući razvoj naselja, izgradnju prometnica, uređenje voda, zaštitu prirodnog i
graditeljskog nasljeđa i slično, prilikom donošenja odluka o pristupanju izradi, izmjeni ili dopuni dokumenata prostornog
uređenja." St. 2: "Zabranom građenja na područjima iz stavka (1) ovog članka se ne dozvoljava nikakva izgradnja, osim zahvata u
prostoru koji se izvode u svrhu sigurnosti i zadovoljenja osnovnih životnih potreba stanovništva." St. 3: "Zabrana građenja iz
stavka (1) ovog članka traje do usvajanja odgovarajućeg dokumenta prostornog uređenja." Čl. 37 st. 4: "Odluka o zabrani građenja
primjenjuje se do donošenja detaljnog plana prostornog uređenja."

Conditions encoded: `BanLasts`. Allowed: applying the ban, however old it is. -/
def banUntilAdoption : Norm Request Handling :=
  ({ source := zpu
     applies := BanLasts
     allows := fun _ c => c.banApplied = true } : Permission Request Handling).toNorm

/-- The same provision read as the duty its words also express ("ne dozvoljava nikakva izgradnja"): the ban must be applied. -/
def banUntilAdoptionDuty : Norm Request Handling :=
  { source := zpu, scope := BanLasts, deontic := .duty fun _ c => c.banApplied = true }

/-- FBiH čl. 23 st. 4: "Donošenjem odluke o pristupanju izradi planskog dokumenta zakonodavna tijela iz stava 1. ovog člana, po
potrebi, donose i odluku o zabrani građenja na prostoru ili dijelu prostora za koji se plan izrađuje. Odluka o zabrani građenja
primjenjuje se do donošenja planskog dokumenta a najduže u trajanju od dvije godine." St. 1: "Odluku o pristupanju izradi
planskog dokumenta donosi Parlament, zakonodavno tijelo kantona ili općinsko vijeće." St. 5: "Izmjena planskog dokumenta vrši
se po postupku i na način predviđen za izradu i donošenje tog dokumenta."

Conditions encoded: a ban adopted with the decision to make (or, by st. 5, amend) a planning document of čl. 6 st. 2, by a body
of st. 1. Compliant: the ban is applied only while the document is not adopted and at most two years. -/
def banTwoYears : Norm Request Handling :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 23 st. 4" }
    scope := fun s => s.banWithDecision = true ∧ s.document.inFederalList ∧ s.adopter ≠ .cityCouncil
    deontic := .duty fun s c => c.banApplied = true → s.documentAdopted = false ∧ s.monthSinceBan ≤ 24 }

/-- Every case under both norms in which the ban is more than two years old is a collision. -/
theorem collide_of (s : Request) (h : BanLasts s) (hf : banTwoYears.scope s) (hb : 24 < s.monthSinceBan) :
    Collide banUntilAdoption banTwoYears s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl hf,
    ⟨⟨true⟩, rfl, fun hc => Nat.not_lt.mpr (hc rfl).2 hb⟩⟩

/-- Witness: a new office building in the 26th month after the municipal council's decision and ban, the regulation plan not adopted. -/
def witness : Request :=
  { adopter := .municipalCouncil, document := .regulationPlan, banWithDecision := true,
    documentAdopted := false, monthSinceBan := 26, ownTermEnded := false, safetyOrBasicNeeds := false }

/-- The witness in words: a municipal council in the Županija decided to make a regulation plan and, with that decision, banned
building in its area because the settlement's future development needs it, without setting a term. In the 26th month the plan is
not adopted, and an owner asks to build an office building. Under ZPU čl. 12 st. 3 and čl. 37 st. 4 the ban lasts until the plan is
adopted, so the authority may refuse. FBiH čl. 23 st. 4 lets the ban be applied for two years at most, so it may no longer stop
the owner. The norms are of two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict (h : necessary.Holds witness) : GenuineConflict banUntilAdoption banTwoYears :=
  ⟨witness, collide_of witness ⟨rfl, h, rfl, rfl, rfl⟩ ⟨rfl, trivial, by decide⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Read as a duty to apply the ban, the cantonal provision conflicts with the federal one in the same situation: no handling
honours both. -/
theorem conflict_as_duty (h : necessary.Holds witness) : GenuineConflict banUntilAdoptionDuty banTwoYears :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, trivial, by decide⟩,
      fun _ ⟨ha, hb⟩ => absurd (hb ha).2 (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in the ban's first two years the two laws agree. -/
theorem no_collision_first_two_years (s : Request) (h : s.monthSinceBan ≤ 24) :
    ¬ Collide banUntilAdoption banTwoYears s :=
  fun ⟨⟨⟨_, _, hp, _⟩, _⟩, _, _, _, hn⟩ => hn (fun _ => ⟨hp, h⟩)

/-- Control: once the ban's own shorter term has ended, the cantonal norm no longer applies. -/
theorem no_collision_own_term_ended (s : Request) (h : s.ownTermEnded = true) :
    ¬ Collide banUntilAdoption banTwoYears s := by
  intro ⟨⟨⟨_, _, _, ht, _⟩, _⟩, _⟩
  rw [h] at ht
  exact Bool.noConfusion ht

end BihLaw.Findings.Bih0813
