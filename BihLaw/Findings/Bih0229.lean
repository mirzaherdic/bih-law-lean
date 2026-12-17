import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0229: fishpond as a cadastral culture: agricultural parcels classed as 'рибњак' (RS Pravilnik o katastarskom klasiranju i bonitiranju zemljišta čl. 15 st. 1 tač. 9, čl. 25 tač. 10) vs the closed list of nine cultures (Zakon o premjeru i katastru RS čl. 47 st. 2)

Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog
suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; the corpus's consolidation; čl. 47 st. 2 is as enacted in 6/12) and the
Pravilnik o katastarskom klasiranju i bonitiranju zemljišta (Službeni glasnik Republike Srpske 74/14, no amendments),
adopted by the director of the Uprava under the law's čl. 179 tač. e ('način i postupak katastarskog klasiranja i
bonitiranja zemljišta'). Read with the RS Zakon o poljoprivrednom zemljištu (93/06, 86/07, 14/10, 5/12, 58/19, U-8/19,
119/21, 106/22; the corpus's consolidation). Formalized in MH-482.

The law: 'Parcele poljoprivrednog i šumskog zemljišta svrstavaju se u sljedeće katastarske kulture: njiva, vrt,
voćnjak, vinograd, livada, pašnjak, šuma, trstik i močvara.' (čl. 47 st. 2). Classification is 'utvrđivanje katastarske
kulture i klase za parcele poljoprivrednog i šumskog zemljišta' (čl. 2 tač. lj).

The rulebook: 'Катастарска парцела пољопривредног и шумског земљишта, према начину коришћења, сврстава се у једну од
сљедећих култура: … 9) рибњак.' (čl. 15 st. 1), and 'култура рибњака је пољопривредна површина и у културу рибњака се
сврстава катастарска парцела под водом намијењена искључиво гајењу водених организама' (čl. 25 tač. 10).

Modelling choices.
* Situation: a cadastral parcel in a classification procedure, with its use as the rulebook's criteria name them
  (čl. 25 tač. 1–10), or barren land (čl. 32) or land for special purposes (čl. 33). One use per parcel: a parcel with
  several cultures above the minimum areas gets one culture per part (čl. 24), so a part is a parcel here. That
  restriction is in the situation type and holds for both norms alike.
* Conduct: the culture determined for the parcel. The rulebook's 'у једну од сљедећих култура' and the law's
  'utvrđivanje katastarske kulture' give one culture per parcel; 'trstik' and 'močvara' are kept apart (the rulebook
  defines them apart, čl. 25 tač. 8–9), which changes nothing here.
* The law's list is read as closed: 'svrstavaju se u sljedeće katastarske kulture' names nine and adds no 'i druge',
  while the same law writes open lists so where it means them (čl. 2 tač. n: 'i ostala slična zemljišta', 'i drugi slični
  objekti').
* Which land the law's list reaches. The cadastre law does not define 'poljoprivredno zemljište'; its čl. 47 st. 1 ties
  classification to the fee for converting agricultural land, and its čl. 48 st. 2 refers to 'zakona kojim se uređuje
  poljoprivredno zemljište'. That law defines agricultural land as 'земљиште које се користи за пољопривредну производњу и
  земљиште које је одговарајућим планским актима намијењено за пољопривредну производњу' (čl. 2) and, since 58/19, no
  longer names fishponds in its list (čl. 3 st. 1). Land with the uses of the law's own nine cultures is agricultural or
  forest land on any reading (the law names them as its cultures). Whether a parcel used only for raising fish is used
  for 'пољопривредну производњу' is not settled by either law: 'пољопривредна производња' is undefined; čl. 36 st. 3
  counts 'објекти за гајење гљива, пужева и риба' among the 'објекти који су у функцији пољопривредне производње'. It is
  an `OpenTerm`, decided by the Uprava classifying the land (the Ministry where a culture is changed, ag-land law čl. 28),
  under court review. The theorem takes its determination for the witness as a hypothesis.
* The rulebook's scope has no such term: čl. 25 tač. 10 itself calls the fishpond 'пољопривредна површина', so for the
  rulebook every parcel under water intended only for raising aquatic organisms gets 'рибњак'.
* Priority: a bylaw against its law; neither yields to the other (no clause either way), and specialis and posterior do
  not reach across ranks: genuine (`unsettled_of_rank_ne`). *Lex superior* names the law to apply (`law_prevails`).
* If the term is determined the other way (fish farming is not agricultural production), the law's list does not reach
  the parcel and nothing collides there (`no_collision_if_not_agricultural`): the rulebook then only adds a culture for
  land outside the law's list. The finding's `explanation` weighs both readings.
-/

namespace BihLaw.Findings.Bih0229

/-- The use of a parcel, as the rulebook's criteria for the cultures (čl. 25), barren land (čl. 32) and land for special
purposes (čl. 33) name it. -/
inductive Use where
  /-- čl. 25 tač. 1: cereals, root crops, fodder, industrial, medicinal or spice plants, nurseries (њива). -/
  | fieldCrops
  /-- tač. 2: vegetables (врт). -/
  | vegetables
  /-- tač. 3: fruit trees (воћњак). -/
  | fruitTrees
  /-- tač. 4: vines (виноград). -/
  | vines
  /-- tač. 5: natural grass mown regularly (ливада). -/
  | mownGrass
  /-- tač. 6: grass only for grazing (пашњак). -/
  | grazing
  /-- tač. 7: forest trees (шума). -/
  | forest
  /-- tač. 8: threatened by water, only marsh plants (мочвара). -/
  | marshPlants
  /-- tač. 9: threatened by water, reed (трстик). -/
  | reed
  /-- tač. 10: 'под водом намијењена искључиво гајењу водених организама' (рибњак). -/
  | aquaculture
  /-- čl. 32: 'Површине које не могу да се користе за пољопривредну и шумску производњу'. -/
  | barren
  /-- čl. 33: 'Земљишта која служе за посебне намјене и због тога се не користе у пољопривреди и шумарству'. -/
  | specialPurpose
  deriving Repr, DecidableEq

/-- A cadastral parcel. -/
structure Parcel where
  /-- The parcel is being classified (law čl. 2 tač. lj; rulebook čl. 2 st. 1: 'послије завршеног премјера земљишта',
  and its maintenance, čl. 3). -/
  classified : Bool
  use : Use
  deriving Repr

/-- The culture determined for the parcel (law čl. 47 st. 2; rulebook čl. 15 st. 1, mark of čl. 35 st. 1). -/
inductive Culture where
  | njiva | vrt | vocnjak | vinograd | livada | pasnjak | suma | trstik | mocvara | ribnjak
  deriving Repr, DecidableEq

/-- The nine cultures of law čl. 47 st. 2. -/
def lawList : List Culture :=
  [.njiva, .vrt, .vocnjak, .vinograd, .livada, .pasnjak, .suma, .trstik, .mocvara]

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о катастарском класирању и бонитирању земљишта",
    gazette := "Službeni glasnik Republike Srpske 74/14", article }

def agLandSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о пољопривредном земљишту",
    gazette := "Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH (U-8/19), 119/21, 106/22",
    article }

/-- Zakon o poljoprivrednom zemljištu čl. 2: "“пољопривредно земљиште” јесте земљиште које се користи за пољопривредну
производњу …", read for the undefined 'poljoprivrednog … zemljišta' of the cadastre law's čl. 47 st. 2. Whether raising
fish is 'пољопривредна производња' neither law says. -/
def fishFarming : OpenTerm Parcel :=
  { term := "земљиште које се користи за пољопривредну производњу",
    source := agLandSource "čl. 2",
    decidedBy := "the Uprava classifying the land (the Ministry when it consents to a change of culture, čl. 28), under court review",
    why := "neither law defines 'пољопривредна производња'; čl. 36 st. 3 counts fish-farming facilities as agricultural, while 58/19 deleted 'рибњаци' from čl. 3 st. 1" }

/-- Land the law's own nine cultures name: agricultural or forest land on any reading. -/
def namedUse : Use → Bool
  | .fieldCrops | .vegetables | .fruitTrees | .vines | .mownGrass | .grazing | .forest
  | .marshPlants | .reed => true
  | _ => false

/-- 'Parcele poljoprivrednog i šumskog zemljišta' (law čl. 47 st. 2): the uses the law's cultures name, and a fishpond
if raising fish is determined to be agricultural production. Barren land and land for special purposes are not
(rulebook čl. 32 st. 1, čl. 33 st. 1, which say they are not used for agricultural or forest production). -/
def AgriculturalOrForest (p : Parcel) : Prop :=
  namedUse p.use = true ∨ (p.use = .aquaculture ∧ fishFarming.Holds p)

/-- Law čl. 47 st. 2: "Parcele poljoprivrednog i šumskog zemljišta svrstavaju se u sljedeće katastarske kulture: njiva,
vrt, voćnjak, vinograd, livada, pašnjak, šuma, trstik i močvara." With čl. 2 tač. lj: "„katastarsko klasiranje
zemljišta” je utvrđivanje katastarske kulture i klase za parcele poljoprivrednog i šumskog zemljišta …".

Conditions encoded: the parcel is being classified; it is a parcel of agricultural or forest land (`AgriculturalOrForest`,
with the open term for a fishpond). Compliant: one of the nine cultures (a closed list). -/
def lawList_duty : Norm Parcel Culture :=
  { source := lawSource "čl. 47 st. 2"
    scope := fun p => p.classified = true ∧ AgriculturalOrForest p
    deontic := .duty fun _ c => c ∈ lawList }

/-- Rulebook čl. 15 st. 1: "Катастарска парцела пољопривредног и шумског земљишта, према начину коришћења, сврстава се у
једну од сљедећих култура: … 9) рибњак." čl. 25 tač. 10: "култура рибњака је пољопривредна површина и у културу рибњака
се сврстава катастарска парцела под водом намијењена искључиво гајењу водених организама". čl. 15 st. 2: barren land
and land for special purposes get no culture.

Conditions encoded: the parcel is being classified; it is under water and intended only for raising aquatic organisms
(which the rulebook itself calls agricultural, and which is neither barren nor special-purpose land). Compliant: the
culture 'рибњак'. -/
def ribnjak_duty : Norm Parcel Culture :=
  { source := rulebookSource "čl. 15 st. 1 tač. 9, čl. 25 tač. 10"
    scope := fun p => p.classified = true ∧ p.use = .aquaculture
    deontic := .duty fun _ c => c = .ribnjak }

/-- Witness: in a cadastral municipality classified after its survey, a carp pond: a parcel under water used only for
raising fish. -/
def witness : Parcel := { classified := true, use := .aquaculture }

theorem ribnjak_not_listed : Culture.ribnjak ∉ lawList := by decide

theorem collide (h : Determined [fishFarming] witness) : Collide ribnjak_duty lawList_duty witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, h fishFarming (List.Mem.head _)⟩⟩,
    fun _ ⟨hr, hl⟩ => ribnjak_not_listed (hr ▸ hl)⟩

/-- The witness in words: a parcel under water used only for raising fish is classified. The rulebook (čl. 15 st. 1
tač. 9, čl. 25 tač. 10) requires the culture 'рибњак'. If raising fish is agricultural production, the parcel is
agricultural land in the sense of the law on agricultural land (čl. 2), to which the cadastre law's undefined term
points (čl. 47 st. 1, čl. 48 st. 2), and the law's čl. 47 st. 2 requires one of its nine cultures, among which 'рибњак' is
not. The parcel gets one culture, so no classification honours both. The rulebook is a bylaw of the law, neither yields
to the other, and specialis and posterior do not reach across ranks: the collision is genuine, if the term is so
determined. -/
theorem conflict (h : Determined [fishFarming] witness) : GenuineConflict ribnjak_duty lawList_duty :=
  ⟨witness, collide h, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- If raising fish is determined not to be agricultural production, the law's list does not reach a fishpond, and
nothing collides there: the rulebook only adds a culture for land outside the law's list. -/
theorem no_collision_if_not_agricultural (p : Parcel) (hu : p.use = .aquaculture) (hn : ¬ fishFarming.Holds p) :
    ¬ Collide ribnjak_duty lawList_duty p := by
  intro ⟨_, ⟨⟨_, hag⟩, _⟩, _⟩
  rcases hag with hnamed | ⟨_, ht⟩
  · rw [hu] at hnamed; exact Bool.noConfusion hnamed
  · exact hn ht

/-- The rulebook's 'рибњак' reaches no parcel with another use, so the two collide only on fishponds. -/
theorem collide_only_on_fishponds (p : Parcel) (h : Collide ribnjak_duty lawList_duty p) : p.use = .aquaculture :=
  h.1.1.2

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (p : Parcel) (ha : lawList_duty.applies p) (hb : ribnjak_duty.applies p) :
    Prevails lawList_duty ribnjak_duty p :=
  (superior_beats_posterior (a := lawList_duty) (b := ribnjak_duty) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0229
