import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0753: a municipality of Bosansko-podrinjski kanton may decide not to adopt its spatial plan (BPK Zakon o prostornom uređenju i građenju čl. 27 st. 2) vs the municipal spatial plan is mandatory and adopted by the municipal council (FBiH Zakon o prostornom planiranju i korištenju zemljišta čl. 7 tač. 4, čl. 16 st. 3)

Canton: Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog
kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26; the amending laws after 7/13
applied in `corpus/`). Federation: Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i
Hercegovine (Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24; amendments applied in
`corpus/`). Formalized in MH-772.

Why the federal duty reaches the municipalities, although čl. 1 st. 1 speaks of planning 'na nivou Federacije'.
* čl. 7 lists what must be adopted and names, in tač. 4, 'za općine (osim za općine koje ulaze u sastav gradova) - Prostorni
  plan općine'. čl. 6 st. 2 has the municipal plan among the act's planning documents, čl. 15 its basis and content.
* čl. 16 st. 1 and 3 name the body that adopts it: 'donosi ga općinsko vijeće'.
* The Uredba o jedinstvenoj metodologiji za izradu planskih dokumenata (Službene novine Federacije BiH 63/04, 50/07, 84/10)
  governs planning documents 'na svim nivoima prostornog planiranja u Federaciji' (čl. 1), the municipal plan in čl. 40–44.
A reading of the act that leaves municipalities out would leave tač. 4 without a case.

Why a decision under BPK čl. 27 st. 2 is not itself the adoption of a municipal plan. BPK čl. 185 st. 1 calls the decisions
of čl. 24 st. 2 and čl. 27 st. 2 together decisions 'o prenošenju nadležnosti za izradu svojih prostornih planova na Kanton'.
* A transfer of the making ('izrada') alone is the case of čl. 24 st. 2; the plan is still a municipal plan, adopted by the
  representative body (čl. 35 st. 1). It does not collide (`no_collision_transfer`).
* čl. 27 st. 2 goes further in its own words: the municipalities 'neće donositi prostorne planove općina', and parts of the
  cantonal plan apply 'kao prostorni planovi općina'. The cantonal plan is adopted by the Assembly (čl. 30 st. 1). So,
  whatever čl. 185 st. 1 calls the decision, no council adopts a municipal plan, which is what FBiH čl. 7 tač. 4 and čl. 16
  st. 3 require.

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them (`unsettled_of_order_ne`).
* Neither text yields. FBiH čl. 16 st. 4 leaves to cantonal law 'pribavljanje saglasnosti … kao i ostala pitanja vezana za
  donošenje Prostornog plana općine': questions of how the plan is adopted, not whether it is, which čl. 7 has settled. FBiH
  čl. 116a obliges the cantonal assemblies to harmonise their laws and does not say which norm applies until they do.
* Within the BPK act čl. 27 st. 2 is an exception from čl. 24 st. 1 tač. c (čl. 185 st. 1 treats it so). The FBiH act has
  no such exception.

Modelling choices.
* 'Obzirom na veličinu teritorije' gives the ground of the decision without a measure; it is an open term.
* čl. 185 st. 1 has the councils take the decision within three months of the act's entry into force. čl. 27 st. 2 has no time
  limit of its own, and the text does not say what a late decision is worth, so the permission is modelled only for a decision
  taken in time. Its effect (no municipal plan) lasts.
* The federal act sets no time limit for a first municipal plan. The conduct is therefore the course a council settles on, not
  a delay in adopting.
-/

namespace BihLaw.Findings.Bih0753

open BihLaw

/-- Kinds of local government units in the Canton. -/
inductive Unit where
  /-- Općina. -/
  | municipality
  /-- Grad. -/
  | city
  deriving DecidableEq, Repr

/-- A local government unit of the Canton whose council settles how its territory gets a spatial plan. -/
structure LocalUnit where
  unit : Unit
  /-- The municipality is part of a city (FBiH čl. 7 tač. 4, 'općine koje ulaze u sastav gradova'). -/
  partOfCity : Bool
  /-- The council decides within the three months of BPK čl. 185 st. 1. -/
  decidesInTime : Bool
  deriving Repr

/-- The course the council settles on. -/
inductive Course where
  /-- It has a municipal spatial plan made and adopts it. -/
  | ownPlan
  /-- It transfers the making of the plan to the Canton (BPK čl. 24 st. 2) and adopts the municipal plan so made. -/
  | makingTransferred
  /-- It decides not to adopt a municipal plan; the parts of the cantonal plan apply instead (BPK čl. 27 st. 2). -/
  | noMunicipalPlan
  deriving DecidableEq, Repr

/-- The municipal council adopts a municipal spatial plan. -/
def Course.councilAdopts : Course → Bool
  | .noMunicipalPlan => false
  | _ => true

def bpkSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article := article }

/-- BPK čl. 27 st. 2: the ground on which the municipality decides, 'obzirom na veličinu teritorije'. -/
def territorySize : OpenTerm LocalUnit :=
  { term := "obzirom na veličinu teritorije"
    source := bpkSource "čl. 27 st. 2"
    decidedBy := "the municipal council that takes the decision, under court review"
    why := "the act does not say what size of territory justifies having no municipal plan" }

/-- BPK čl. 27 st. 2: "Također, općine u sastavu Kantona mogu donijeti odluku da, obzirom na veličinu teritorije, neće
donositi prostorne planove općina, te da će se Prostorni plan Kantona, tačnije njegovi dijelovi koji pokrivaju područja općina
u sastavu Kantona, primjenjivati kao prostorni planovi općina." čl. 185 st. 1: "U slučajevima definisanim članom 24. stav (2)
i članom 27. stav (2), općinska vijeća moraju donijeti odgovarajuću odluku … u roku od 3 mjeseca …"

Conditions encoded: a municipality of the Canton; the size of its territory as the ground (open term); the decision taken
within the time limit of čl. 185 st. 1. Allowed: not to adopt a municipal plan. -/
def mayDecline : Norm LocalUnit Course :=
  ({ source := bpkSource "čl. 27 st. 2"
     applies := fun s => s.unit = .municipality ∧ territorySize.Holds s ∧ s.decidesInTime = true
     allows := fun _ c => c = .noMunicipalPlan } : Permission LocalUnit Course).toNorm

/-- FBiH čl. 7: "Obavezno je donošenje sljedećih planskih dokumenata: … 4) za općine (osim za općine koje ulaze u sastav
gradova) - Prostorni plan općine". čl. 16 st. 3: "Prostorni plan općine je dugoročni plan a donosi ga općinsko vijeće …"

Conditions encoded: a municipality; not part of a city (the article's own bracket). Compliant: a course in which the municipal
council adopts a municipal plan, whoever makes it. -/
def mustAdopt : Norm LocalUnit Course :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 2/06, 72/07, 32/08, 4/10, 13/10, 45/10, 85/21, 92/21, 72/24",
                article := "čl. 7 tač. 4" }
    scope := fun s => s.unit = .municipality ∧ s.partOfCity = false
    deontic := .duty fun _ c => c.councilAdopts = true }

/-- Every case of BPK čl. 27 st. 2 in a municipality that is not part of a city is a collision. -/
theorem collide_of (s : LocalUnit) (h : mayDecline.scope s) (hc : s.partOfCity = false) :
    Collide mayDecline mustAdopt s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, hc⟩,
    ⟨.noMunicipalPlan, rfl, fun e => Bool.noConfusion e⟩⟩

/-- Witness: a municipality of the Canton outside any city, whose council decides in time. -/
def witness : LocalUnit :=
  { unit := .municipality, partOfCity := false, decidesInTime := true }

/-- The witness in words: the council of a small municipality of the Canton that is not part of a city (such as Foča-Ustikolina,
named in BPK čl. 135 st. 1) decides within the time limit of čl. 185 st. 1 that, given the size of its territory, it will not
adopt a municipal spatial plan and the parts of the cantonal plan covering it apply instead. BPK čl. 27 st. 2 allows that. FBiH
čl. 7 tač. 4 makes the municipal plan mandatory for each such municipality, and čl. 16 st. 3 has its council adopt it, so the
council may not settle on having none. The norms are of two legal orders and neither yields, so no reconciling rule decides. -/
theorem conflict (h : Determined [territorySize] witness) : GenuineConflict mayDecline mustAdopt :=
  ⟨witness, collide_of witness ⟨rfl, h _ (List.mem_singleton.mpr rfl), rfl⟩ rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a municipality that is part of a city needs no municipal plan under the federal act either. -/
theorem no_collision_part_of_city (s : LocalUnit) (h : s.partOfCity = true) : ¬ Collide mayDecline mustAdopt s := by
  intro ⟨_, ⟨⟨_, hc⟩, _⟩, _⟩
  rw [h] at hc
  exact Bool.noConfusion hc

/-- Control: transferring only the making of the plan (BPK čl. 24 st. 2) complies with the federal duty. -/
theorem no_collision_transfer : Course.councilAdopts .makingTransferred = true := rfl

end BihLaw.Findings.Bih0753
