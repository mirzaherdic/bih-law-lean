import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0225, cross-check (MH-465)

Second formalization, written without reading `BihLaw.Findings.Bih0225` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-465 and the text in
`corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske/` and
`corpus/rs/pravilnik-o-nacinu-osnivanja-i-odrzavanja-katastra-nepokretnosti-republike-srpske/`.

**The law.** Zakon o premjeru i katastru Republike Srpske (Službeni glasnik Republike Srpske 6/12,
110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23); čl. 85b inserted by
110/16, its tač. v and st. 3 removed by U-6/17 (22/18) and 62/18:

* čl. 85b st. 1: "Kada se u postupku izlaganja podataka za neku nepokretnost utvrdi da predstavlja
  uzurpaciju društvene, odnosno državne svojine, Komisija izlaže podatke o nepokretnosti i utvrđuje
  pravo na toj nepokretnosti na sljedeći način: … b) poljoprivredno zemljište, ako je na terenu
  označeno i snimljeno kao parcela, upisuje se u privremeni list nepokretnosti kao svojina Republike
  Srpske, s tim da se … upisuje zabilježba o uzurpantu …"
* čl. 179a st. 2 (110/16): "Do usklađivanja podzakonskih akata sa ovim zakonom primjenjivaće se propisi
  doneseni na osnovu važećeg Zakona, ukoliko nisu u suprotnosti sa ovim zakonom."
* čl. 179v st. 3 (90/23): "Do usklađivanja podzakonskih akata iz čl. 179, 179a. i 179b. sa odredbama
  ovog zakona primjenjivaće se važeći podzakonski akti."

**The bylaw.** Правилник о начину оснивања и одржавања катастра непокретности Републике Српске
(Službeni glasnik Republike Srpske 11/14, 25/14, 31/15), of the director of the Administration under
čl. 179 tač. ž of the law (6/12); čl. 49 replaced by 25/14 and not touched since:

* čl. 49 st. 1: "Када се у поступку излагања података за неку непокретност утврди да представља
  узурпацију друштвене, односно државне својине, Комисија ће изложити податке о непокретности и
  утврдити право на тој непокретности на сљедећи начин: … б) пољопривредно земљиште, ако је на терену
  означено и снимљено као парцела, уписаће се у привремени лист непокретности као својина јединице
  локалне самоуправе, с тим да се у привременом листу непокретности уписује забиљежба о узурпанту …"

**The collision.** In the exposure of cadastral data, the Commission finds that a parcel of
agricultural land, marked on the ground and surveyed as a parcel, is a usurpation of social or state
property. The law: entered in the temporary property sheet as property of Republika Srpska. The
bylaw: as property of the local self-government unit. One entry names one owner; no entry honours
both. A law and its bylaw: genuine (`conflict`); the law is applied (`law_prevails`).

**Readings.**

* *The same case, word for word.* The two provisions have the same conditions ("utvrdi da predstavlja
  uzurpaciju društvene, odnosno državne svojine", "poljoprivredno zemljište, ako je na terenu označeno
  i snimljeno kao parcela") and differ only in the owner entered. 110/16 wrote čl. 85b after the bylaw
  (25/14) and changed tač. b to the Republic; the bylaw was not brought in line.
* *Both are duties of the Commission* ("upisuje se"; "уписаће се"); the entry names one owner, so an
  entry for the Republic and one for the local unit exclude each other.
* *The transitional clauses.* čl. 179a st. 2 keeps the bylaws adopted under the law "ukoliko nisu u
  suprotnosti sa ovim zakonom"; it restates *lex superior* for those bylaws and does not make the
  bylaw's provision say that it gives way (as 'ako zakonom nije drugačije određeno' in the bylaw itself
  would). It is not encoded as a `yields` clause: a bylaw that keeps a contrary provision after its law
  changed is the defect this project records (docs/method.md: superior decides but does not settle).
  čl. 179v st. 3 (90/23, the later clause) keeps "važeći podzakonski akti" with no such qualifier.
  `settled_if_yields` proves that if the clause were read as an express `yields` of the bylaw, the
  collision would be settled; the comparison says which reading the first module took.
* Both govern since 110/16 inserted čl. 85b (and after U-6/17 and 62/18 removed its tač. v); not dated
  in Lean. The bylaw (11/14 in force 1 March 2014) is earlier than 110/16; *posterior* does not reach
  across ranks.
-/

namespace BihLaw.Findings.Bih0225CrossCheck

open BihLaw

/-- An immovable in the exposure of cadastral data. -/
structure Parcel where
  /-- in the procedure of exposure of data ("u postupku izlaganja podataka") -/
  exposure : Bool
  /-- found to be a usurpation of social or state property -/
  usurpation : Bool
  /-- agricultural land -/
  agricultural : Bool
  /-- marked on the ground and surveyed as a parcel -/
  markedAndSurveyed : Bool
  deriving Repr, DecidableEq

/-- Who is entered as owner in the temporary property sheet. -/
inductive Owner where
  | republic
  | localUnit
  | other
  deriving Repr, DecidableEq

structure Entry where
  owner : Owner
  deriving Repr, DecidableEq

def zpk (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o premjeru i katastru Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, 95/19 (Odluka Ustavnog suda), 90/23",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15", article }

/-- The conditions both provisions write. -/
def usurpedFarmland (p : Parcel) : Prop :=
  p.exposure = true ∧ p.usurpation = true ∧ p.agricultural = true ∧ p.markedAndSurveyed = true

/-- Law čl. 85b st. 1 tač. b. Duty: "upisuje se u privremeni list nepokretnosti kao svojina Republike
Srpske". -/
def lawRepublic : Norm Parcel Entry :=
  { source := zpk "čl. 85b st. 1 tač. b"
    enacted := 20120203
    scope := usurpedFarmland
    deontic := .duty fun _ e => e.owner = .republic }

/-- Bylaw čl. 49 st. 1 tač. б. Duty: "уписаће се у привремени лист непокретности као својина
јединице локалне самоуправе". -/
def bylawLocalUnit : Norm Parcel Entry :=
  { source := pravilnik "čl. 49 st. 1 tač. б"
    enacted := 20140301
    scope := usurpedFarmland
    deontic := .duty fun _ e => e.owner = .localUnit }

def witness : Parcel :=
  { exposure := true, usurpation := true, agricultural := true, markedAndSurveyed := true }

theorem unsettled : ¬ Settled lawRepublic bylawLocalUnit ∧ ¬ Settled bylawLocalUnit lawRepublic :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Every case of either provision is a collision: they have the same conditions. -/
theorem collide_of (p : Parcel) (h : usurpedFarmland p) : Collide lawRepublic bylawLocalUnit p :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    fun e ⟨ha, hb⟩ => by
      have ha' : e.owner = .republic := ha
      have hb' : e.owner = .localUnit := hb
      rw [ha'] at hb'
      cases hb'⟩

theorem collide : Collide lawRepublic bylawLocalUnit witness :=
  collide_of witness ⟨rfl, rfl, rfl, rfl⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawRepublic bylawLocalUnit witness :=
  (superior_beats_posterior (a := lawRepublic) (b := bylawLocalUnit) rfl (by decide)
    (fun h => h) (fun h => h) collide.1 collide.2.1).2

/-- Usurped agricultural land, marked on the ground and surveyed as a parcel, found in the exposure
of cadastral data: the law enters it as property of Republika Srpska (čl. 85b st. 1 tač. b), the
bylaw as property of the local self-government unit (čl. 49 st. 1 tač. б). -/
theorem conflict : GenuineConflict lawRepublic bylawLocalUnit :=
  ⟨witness, collide, unsettled⟩

/-- The bylaw's provision as it would read if čl. 179a st. 2 were encoded as an express `yields`
clause towards the law (the reading this module does not take). -/
def bylawYielding : Norm Parcel Entry :=
  { bylawLocalUnit with
    yields := fun src => src.rank = .law ∧ src.act = "Zakon o premjeru i katastru Republike Srpske" }

/-- The other reading of čl. 179a st. 2: had it been encoded as the bylaw's express `yields` to the
law, the law would prevail by `express` and the collision would be settled, not genuine. -/
theorem settled_if_yields : Settled lawRepublic bylawYielding := by
  have hne : bylawYielding.source.rank ≠ lawRepublic.source.rank := by decide
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hne hp.2.1
  | posterior => exact hne hp.2.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · cases h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

end BihLaw.Findings.Bih0225CrossCheck
