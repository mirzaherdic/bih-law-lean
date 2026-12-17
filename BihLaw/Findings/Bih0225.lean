import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0225: usurped agricultural land at the exposure of cadastral data: entered as property of the local self-government unit (RS cadastre rulebook čl. 49 st. 1 tač. б) vs as property of Republika Srpska (Zakon o premjeru i katastru RS čl. 85b st. 1 tač. b)

Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog
suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23; not an official consolidated text, the corpus's consolidation).
čl. 85b was inserted by 110/16; 62/18 (after U-6/17) deleted its st. 1 tač. v and st. 3 and left tač. b as read here.

Правилник о начину оснивања и одржавања катастра непокретности Републике Српске (Službeni glasnik Republike Srpske
11/14, 25/14, 31/15), made by the director of the Republic Administration with the Government's consent under the
law's čl. 179 tač. ž (its preamble); čl. 49 is the 25/14 text (25/14 čl. 2 replaced the article). Formalized in MH-140.

Law čl. 85b st. 1: 'Kada se u postupku izlaganja podataka za neku nepokretnost utvrdi da predstavlja uzurpaciju
društvene, odnosno državne svojine, Komisija izlaže podatke o nepokretnosti i utvrđuje pravo na toj nepokretnosti na
sljedeći način: … b) poljoprivredno zemljište, ako je na terenu označeno i snimljeno kao parcela, upisuje se u
privremeni list nepokretnosti kao svojina Republike Srpske, s tim da se u privremenom listu nepokretnosti upisuje
zabilježba o uzurpantu tog zemljišta i pokrenutom upravnom postupku …'.

Rulebook čl. 49 st. 1: the same lead-in ('Када се у поступку излагања података за неку непокретност утврди да
представља узурпацију друштвене, односно државне својине, Комисија ће изложити податке о непокретности и утврдити право
на тој непокретности на сљедећи начин:') and 'б) пољопривредно земљиште, ако је на терену означено и снимљено као
парцела, уписаће се у привремени лист непокретности као својина јединице локалне самоуправе, с тим да се …
уписује забиљежба о узурпанту тог земљишта и покренутом управном поступку …'.

Modelling choices.
* Situation: a real property whose data the exposure commission exposes in the procedure for establishing the cadastre
  (law čl. 71 st. 4, čl. 86), with the three facts both texts name: a usurpation of social or state property is found,
  the property is agricultural land, and it is marked on the ground and surveyed as a parcel. Tač. a (land declared
  forest land) is a different class; the witness is not forest land.
* Conduct: the owner the commission enters in the temporary property sheet (privremeni list nepokretnosti), which is
  part of its decision (law čl. 86 st. 2). The note on the usurper and the administrative procedure is the same in both
  texts and is not modelled. The sheet names one owner of the parcel: Republika Srpska and a local self-government
  unit are different legal persons, and neither text speaks of joint property in this case (the rulebook's tač. в,
  joint property with the usurper for unmarked land, is another class and has no counterpart in the law since 62/18).
* No priority clause: neither provision yields to the other. Law čl. 179a st. 2 (110/16) keeps earlier bylaws only
  'ukoliko nisu u suprotnosti sa ovim zakonom', and 90/23 čl. 179v st. 3 keeps existing bylaws in application 'do
  usklađivanja'; neither lets the bylaw prevail over the law, and the second keeps the rulebook governing, so both
  norms govern today.
* Who owns state agricultural land is also a matter of the RS law on agricultural land, which is not in `corpus/`;
  the finding rests on the two texts quoted, each of which fixes the owner to be entered.
-/

namespace BihLaw.Findings.Bih0225

/-- A real property whose data are exposed in the procedure for establishing the cadastre of real property. -/
structure Parcel where
  /-- In the exposure procedure it is found that the property is a usurpation of social or state property ('утврди
  да представља узурпацију друштвене, односно државне својине'). -/
  usurpation : Bool
  /-- The property is agricultural land ('poljoprivredno zemljište'). -/
  agricultural : Bool
  /-- It is marked on the ground and surveyed as a parcel ('ako je na terenu označeno i snimljeno kao parcela'). -/
  markedAndSurveyed : Bool
  deriving Repr

/-- Whom the commission enters as owner in the temporary property sheet. -/
inductive Owner where
  | republikaSrpska
  | localUnit
  | other
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15", article }

/-- The facts both provisions require, read alike in both: the exposure finds a usurpation of social or state
property on agricultural land marked on the ground and surveyed as a parcel. -/
def usurpedFarmParcel (p : Parcel) : Prop :=
  p.usurpation = true ∧ p.agricultural = true ∧ p.markedAndSurveyed = true

/-- Law čl. 85b st. 1 tač. b: "poljoprivredno zemljište, ako je na terenu označeno i snimljeno kao parcela, upisuje se
u privremeni list nepokretnosti kao svojina Republike Srpske", under the lead-in "Kada se u postupku izlaganja podataka
za neku nepokretnost utvrdi da predstavlja uzurpaciju društvene, odnosno državne svojine, Komisija izlaže podatke o
nepokretnosti i utvrđuje pravo na toj nepokretnosti na sljedeći način".

Conditions encoded: a usurpation of social or state property found in the exposure; agricultural land; marked and
surveyed as a parcel. Compliant: Republika Srpska entered as owner. -/
def lawRepublic : Norm Parcel Owner :=
  { source := lawSource "čl. 85b st. 1 tač. b"
    scope := usurpedFarmParcel
    deontic := .duty fun _ o => o = .republikaSrpska }

/-- Rulebook čl. 49 st. 1 tač. б: "пољопривредно земљиште, ако је на терену означено и снимљено као парцела, уписаће
се у привремени лист непокретности као својина јединице локалне самоуправе", under the lead-in "Када се у поступку
излагања података за неку непокретност утврди да представља узурпацију друштвене, односно државне својине, Комисија
ће изложити податке о непокретности и утврдити право на тој непокретности на сљедећи начин".

Conditions encoded: the same three. Compliant: the local self-government unit entered as owner. -/
def rulebookLocalUnit : Norm Parcel Owner :=
  { source := rulebookSource "čl. 49 st. 1 tač. б"
    scope := usurpedFarmParcel
    deontic := .duty fun _ o => o = .localUnit }

/-- Witness: in the exposure for a cadastral municipality the commission finds that a field, marked on the ground and
surveyed as a parcel, is a usurpation of state property. -/
def witness : Parcel := { usurpation := true, agricultural := true, markedAndSurveyed := true }

theorem collide : Collide rulebookLocalUnit lawRepublic witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    fun _ ⟨h₁, h₂⟩ => Owner.noConfusion (h₁.symm.trans h₂)⟩

/-- The two norms govern exactly the same parcels, and collide on every one of them. -/
theorem collide_iff (p : Parcel) : Collide rulebookLocalUnit lawRepublic p ↔ usurpedFarmParcel p := by
  constructor
  · intro ⟨⟨h, _⟩, _⟩
    exact h
  · intro h
    exact ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
      fun _ ⟨h₁, h₂⟩ => Owner.noConfusion (h₁.symm.trans h₂)⟩

/-- The witness in words: during the exposure of cadastral data the commission finds that a surveyed agricultural
parcel, marked on the ground, is a usurpation of state property. Law čl. 85b st. 1 tač. b requires it to enter the
parcel in the temporary property sheet as property of Republika Srpska; rulebook čl. 49 st. 1 tač. б requires it to
enter it as property of the local self-government unit. The sheet names one owner, so no entry honours both. The
rulebook is a bylaw of the law; neither yields to the other, and specialis and posterior do not reach across ranks: the
collision is genuine. -/
theorem conflict : GenuineConflict rulebookLocalUnit lawRepublic :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (p : Parcel) (ha : lawRepublic.applies p) (hb : rulebookLocalUnit.applies p) :
    Prevails lawRepublic rulebookLocalUnit p :=
  (superior_beats_posterior (a := lawRepublic) (b := rulebookLocalUnit) rfl (by decide)
    (fun h => h) (fun h => h) ha hb).2

end BihLaw.Findings.Bih0225
