import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0229, cross-check (MH-487)

Second formalization, written without reading `BihLaw.Findings.Bih0229` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-487 and the text in
`corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/`,
`corpus/rs/pravilnik-o-katastarskom-klasiranju-i-bonitiranju-zemljista/` and
`corpus/rs/zakon-o-poljoprivrednom-zemljistu/`.

**The law.** Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12,
110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23):

* čl. 2 tač. lj: "„katastarsko klasiranje zemljišta” je utvrđivanje katastarske kulture i klase za
  parcele poljoprivrednog i šumskog zemljišta u okviru jedne katastarske opštine u odnosu na katastarski
  srez".
* čl. 47 st. 1: "Katastarsko klasiranje zemljišta vrši se na osnovu prirodnih i ekonomskih uslova
  proizvodnje postojeće kulture na zemljištu i služi za utvrđivanje naknade za pretvaranje poljoprivrednog
  zemljišta u nepoljoprivredne svrhe, kao i za druge naknade koje su utvrđene posebnim zakonima." (110/16)
* čl. 47 st. 2 (unchanged since 6/12): "Parcele poljoprivrednog i šumskog zemljišta svrstavaju se u
  sljedeće katastarske kulture: njiva, vrt, voćnjak, vinograd, livada, pašnjak, šuma, trstik i močvara."
* čl. 179 tač. e: the Director of the Administration prescribes "način i postupak katastarskog
  klasiranja i bonitiranja zemljišta" (the rulebook's legal basis, its preamble).

The law nowhere else names a culture, and no other article adds to the list or lets a bylaw add to it.

**The bylaw.** Правилник о катастарском класирању и бонитирању земљишта (Službeni glasnik Republike
Srpske 74/14; no amendment found, meta.json):

* čl. 2 st. 1: "Катастарско класирање земљишта је одређивање катастарске културе и катастарске класе
  … сваке парцеле пољопривредног и шумског земљишта, у оквиру једне катастарске општине, у односу на
  катастарски срез, послије завршеног премјера земљишта."
* čl. 15 st. 1: "Катастарска парцела пољопривредног и шумског земљишта, према начину коришћења,
  сврстава се у једну од сљедећих култура: 1) њива, … 8) трстик и мочвара, 9) рибњак."
* čl. 15 st. 2: "Неплодне површине и земљишта посебне намјене не сврставају се ни у једну културу из
  става 1. овог члана." (an exception, with čl. 32 and 33 listing them)
* čl. 25 tač. 10: "култура рибњака је пољопривредна површина и у културу рибњака се сврстава катастарска
  парцела под водом намијењена искључиво гајењу водених организама".
* čl. 57: "Поступци класирања земљишта започети прије ступања на снагу овог правилника окончаће се
  према тада важећим прописима." (an exception)
* čl. 59: in force on the eighth day after publication (22 August 2014, so 30 August 2014).

**Agricultural land.** The cadastre law does not define "poljoprivredno zemljište". Its čl. 47 st. 1
ties the classification to the fee for converting agricultural land, which the Закон о пољопривредном
земљишту (Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH
(U-8/19), 119/21, 106/22) governs, so the term is read with that law:

* čl. 2: "“пољопривредно земљиште” јесте земљиште које се користи за пољопривредну производњу и
  земљиште које је одговарајућим планским актима намијењено за пољопривредну производњу".
* čl. 36 st. 3: "Под пољопривредним објектима … подразумијевају се објекти који су у функцији
  пољопривредне производње, … стаје за гајење стоке, објекти за гајење гљива, пужева и риба."

**The collision.** A parcel of a cadastral municipality, after the survey, is a pond under water used
only for farming fish (a carp pond); it is neither barren land nor land for a special purpose, and its
classification began after the rulebook entered into force. The rulebook: the Administration classes it
in the culture 'рибњак'. The law: a parcel of agricultural land is classed in one of njiva, vrt, voćnjak,
vinograd, livada, pašnjak, šuma, trstik, močvara, and 'ribnjak' is none of them. No culture honours both:
a duty conflict between a law and its bylaw, so genuine (`conflict`); the law is applied
(`law_prevails`). It is not a corner case: every parcel the rulebook's fishpond rule governs is a
collision (`collide_wherever_bylaw_applies`).

**Readings.**

* *"svrstavaju se u sljedeće katastarske kulture" is a closed list and binds the classifier.* The
  sentence gives no 'i druge' and no power to add (compare 'и друго' closing the rulebook's own lists
  in čl. 32); čl. 179 tač. e lets the Director prescribe the manner and procedure of classification,
  not further cultures. The indicative 'svrstavaju se' is read as the rule the classifying body follows
  (as the rulebook's 'сврстава се' is), so compliance with the law is a culture from the list.
* *"trstik i močvara"* is read as two cultures (the rulebook's čl. 25 tač. 8 and 9 define them apart;
  its čl. 15 prints them as one item). Read as one, nothing changes: 'рибњак' is in neither.
* *A fishpond is agricultural land.* Through ZPZ čl. 2: land used for agricultural production; and
  fish farming is agricultural production, since čl. 36 st. 3 counts fish-farming buildings among the
  buildings "у функцији пољопривредне производње". Encoded as `agriculturalProduction` (fish farming
  or other agricultural production) and used alike in both norms; the rulebook itself says the culture
  is "пољопривредна површина" (čl. 25 tač. 10), so it reads the term no narrower. ZPZ čl. 3 st. 1, which
  lists fields to pastures "као и друго земљиште које се по својим природним и економским особинама
  може најрационалније користити за пољопривредну производњу", would make a fishpond agricultural land
  only through that open clause; this module does not take that route (čl. 2 already decides it for
  land in use), and says so here rather than hiding it in a `Bool`.
* *Fish, not other aquatic organisms.* The rulebook speaks of "водених организама" generally; the
  witness farms fish, the case ZPZ čl. 36 st. 3 names. For other organisms the agricultural reading is
  less clear, so `agriculturalProduction` counts only fish farming besides other production.
* *Barren land and land for special purposes* (čl. 15 st. 2, čl. 32, 33: e.g. 'вјештачко језеро') are
  an exception to the rulebook's norm. A pond used for fish farming is used in agriculture, which
  special-purpose land by čl. 33 st. 1 is not ("због тога се не користе у пољопривреди"); the witness
  is neither.
* *Dates.* The law's čl. 47 st. 2 has read so since 6/12 (in force 3 February 2012); the rulebook since
  30 August 2014. Both govern now; the witness is a classification begun after 30 August 2014 (čl. 57).
  Not dated in Lean.
-/

namespace BihLaw.Findings.Bih0229CrossCheck

open BihLaw

/-- The cadastral cultures the two texts name, and no culture at all. -/
inductive Culture where
  | njiva
  | vrt
  | vocnjak
  | vinograd
  | livada
  | pasnjak
  | suma
  | trstik
  | mocvara
  | ribnjak
  /-- no culture (barren land, land for special purposes: rulebook čl. 15 st. 2) -/
  | noCulture
  deriving Repr, DecidableEq

/-- Law čl. 47 st. 2: njiva, vrt, voćnjak, vinograd, livada, pašnjak, šuma, trstik i močvara. -/
def Culture.inLawList : Culture → Bool
  | .njiva | .vrt | .vocnjak | .vinograd | .livada | .pasnjak | .suma | .trstik | .mocvara => true
  | .ribnjak | .noCulture => false

/-- A parcel whose culture the Administration determines. -/
structure Parcel where
  /-- a cadastral classification (or its maintenance) of the parcel within a cadastral municipality,
  after the survey (law čl. 2 tač. lj, rulebook čl. 2 st. 1, čl. 3) -/
  classification : Bool
  /-- fish are farmed on it (ZPZ čl. 36 st. 3) -/
  fishFarming : Bool
  /-- it is used for agricultural production other than fish farming -/
  otherAgriculturalUse : Bool
  /-- planning acts designate it for agricultural production (ZPZ čl. 2) -/
  plannedForAgriculture : Bool
  /-- it is forest land -/
  forestLand : Bool
  /-- it is under water -/
  underWater : Bool
  /-- it is intended exclusively for farming aquatic organisms (rulebook čl. 25 tač. 10) -/
  onlyAquaticFarming : Bool
  /-- barren land or land for special purposes (rulebook čl. 15 st. 2, čl. 32, 33) -/
  barrenOrSpecialPurpose : Bool
  /-- the classification began before the rulebook entered into force (rulebook čl. 57) -/
  begunBeforeRulebook : Bool
  deriving Repr, DecidableEq

/-- ZPZ čl. 2, with fish farming counted as agricultural production (čl. 36 st. 3). -/
def Parcel.agriculturalLand (p : Parcel) : Prop :=
  p.fishFarming = true ∨ p.otherAgriculturalUse = true ∨ p.plannedForAgriculture = true

/-- "parcele poljoprivrednog i šumskog zemljišta" / "парцела пољопривредног и шумског земљишта". -/
def Parcel.agriOrForest (p : Parcel) : Prop :=
  p.agriculturalLand ∨ p.forestLand = true

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о катастарском класирању и бонитирању земљишта",
    gazette := "Službeni glasnik Republike Srpske 74/14", article }

/-- Law čl. 47 st. 2, with čl. 2 tač. lj. "Parcele poljoprivrednog i šumskog zemljišta svrstavaju se
u sljedeće katastarske kulture: njiva, vrt, voćnjak, vinograd, livada, pašnjak, šuma, trstik i
močvara." Conditions: a classification of a parcel of agricultural or forest land. Complying: a
culture of the list. -/
def lawList : Norm Parcel Culture :=
  { source := zpk "čl. 47 st. 2"
    enacted := 20120203
    scope := fun p => p.classification = true ∧ p.agriOrForest
    deontic := .duty fun _ c => c.inLawList = true }

/-- Rulebook čl. 15 st. 1 tač. 9 with čl. 25 tač. 10. "Катастарска парцела пољопривредног и шумског
земљишта, према начину коришћења, сврстава се у једну од сљедећих култура: … 9) рибњак." / "у
културу рибњака се сврстава катастарска парцела под водом намијењена искључиво гајењу водених
организама". Conditions: a classification of a parcel of agricultural or forest land, under water,
intended only for farming aquatic organisms. Exceptions: čl. 15 st. 2 (barren and special-purpose
land), čl. 57 (procedures begun before it). Complying: 'рибњак'. -/
def bylawRibnjak : Norm Parcel Culture :=
  { source := pravilnik "čl. 15 st. 1 tač. 9, čl. 25 tač. 10"
    enacted := 20140830
    scope := fun p => p.classification = true ∧ p.agriOrForest ∧ p.underWater = true ∧
      p.onlyAquaticFarming = true
    exceptions :=
      [ { source := pravilnik "čl. 15 st. 2", holds := fun p => p.barrenOrSpecialPurpose = true },
        { source := pravilnik "čl. 57", holds := fun p => p.begunBeforeRulebook = true } ]
    deontic := .duty fun _ c => c = .ribnjak }

/-- A carp pond: classified after the survey, under water, used only for farming fish, not barren or
for a special purpose, its classification begun after 30 August 2014. -/
def witness : Parcel :=
  { classification := true, fishFarming := true, otherAgriculturalUse := false,
    plannedForAgriculture := false, forestLand := false, underWater := true,
    onlyAquaticFarming := true, barrenOrSpecialPurpose := false, begunBeforeRulebook := false }

theorem bylaw_applies : bylawRibnjak.applies witness := by
  refine ⟨⟨rfl, Or.inl (Or.inl rfl), rfl, rfl⟩, ?_⟩
  intro e he
  simp [bylawRibnjak] at he
  rcases he with rfl | rfl <;> simp [witness]

theorem law_applies : lawList.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl (Or.inl rfl)⟩

/-- Wherever the rulebook's fishpond rule governs a parcel, the law governs it too and no culture
honours both. -/
theorem collide_wherever_bylaw_applies (p : Parcel) (h : bylawRibnjak.applies p) :
    Collide bylawRibnjak lawList p :=
  ⟨h, Norm.applies_of_no_exceptions rfl ⟨h.1.1, h.1.2.1⟩,
    fun c ⟨hb, hl⟩ => by
      have hb' : c = .ribnjak := hb
      subst hb'
      cases hl⟩

theorem collide : Collide bylawRibnjak lawList witness :=
  collide_wherever_bylaw_applies witness bylaw_applies

theorem unsettled : ¬ Settled bylawRibnjak lawList ∧ ¬ Settled lawList bylawRibnjak :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawList bylawRibnjak witness :=
  (superior_beats_posterior (a := lawList) (b := bylawRibnjak) rfl (by decide)
    (fun h => h) (fun h => h) law_applies bylaw_applies).2

/-- A pond in a cadastral municipality, classified after the survey and after the rulebook entered
into force, is under water and used only for farming fish; it is neither barren land nor land for a
special purpose. It is agricultural land (ZPZ čl. 2: used for agricultural production, which fish
farming is by čl. 36 st. 3). The rulebook classes it as 'рибњак' (čl. 15 st. 1 tač. 9, čl. 25 tač. 10);
the law allows only njiva, vrt, voćnjak, vinograd, livada, pašnjak, šuma, trstik or močvara for a parcel
of agricultural land (čl. 47 st. 2). -/
theorem conflict : GenuineConflict bylawRibnjak lawList :=
  ⟨witness, collide, unsettled⟩

/-- Control: the rulebook's exception for barren and special-purpose land (čl. 15 st. 2) removes the
collision. -/
theorem no_collision_if_special_purpose (p : Parcel) (h : p.barrenOrSpecialPurpose = true) :
    ¬ Collide bylawRibnjak lawList p := by
  intro ⟨⟨_, hx⟩, _⟩
  exact hx _ (List.Mem.head _) h

/-- Control: a parcel that is not under water is outside the fishpond rule, so no collision. -/
theorem no_collision_if_dry (p : Parcel) (h : p.underWater = false) :
    ¬ Collide bylawRibnjak lawList p := by
  intro ⟨⟨⟨_, _, hw, _⟩, _⟩, _⟩
  rw [h] at hw
  cases hw

end BihLaw.Findings.Bih0229CrossCheck
