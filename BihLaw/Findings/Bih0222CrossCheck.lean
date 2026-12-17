import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0222, cross-check (MH-465)

Second formalization, written without reading `BihLaw.Findings.Bih0222` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim in MH-465 and the text in
`corpus/rs/zakon-o-stvarnim-pravima/` and
`corpus/rs/pravilnik-o-postupku-javnog-konkursa-za-raspolaganje-nepokretnostima-u-svojini-republike-srpske-i-jedinica-lokalne-samouprave/`.

**The law.** Закон о стварним правима (Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka),
58/09, 95/11, 60/15, 18/16, 107/19, 1/21, 119/21, 21/26), čl. 348 as it stands (st. 2 replaced by
95/11, st. 7–11 inserted by 60/15):

* st. 1: "Непокретностима у својини Републике и јединица локалне самоуправе, као и са правом
  грађења може се располагати само на основу јавног конкурса и уз накнаду утврђену по тржишној
  цијени, ако посебним законом није другачије одређено."
* st. 3: "Продаја, односно оптерећење правом грађења непокретности у својини Републике и јединица
  локалне самоуправе се изузетно може извршити непосредном погодбом за потребе изградње:" a) military
  and Republic bodies' buildings, b) diplomatic and UN buildings, c) communal infrastructure, d)
  religious communities' buildings, e) "ради обликовања грађевинске честице".
* st. 5: "Правни послови закључени супротно одредбама овог члана ништавни су."
* Exceptions elsewhere: st. 4 (direct exchange; another conduct, not modelled), st. 6 (transactions
  between the Republic and local self-government units), st. 7 (below market price or free, for an
  investment project of special importance), čl. 348a (a building right without compensation for
  disaster relief and the housing of listed groups).

**The bylaw.** Правилник о поступку јавног конкурса за располагање непокретностима у својини
Републике Српске и јединица локалне самоуправе (Službeni glasnik Republike Srpske 20/12), of the
director of the Republic Administration for Geodetic and Property Affairs under čl. 348 (st. 2):

* čl. 2–4: disposal is sale or encumbrance with a building right; it "врши се усменим јавним
  надметањем – лицитацијом".
* čl. 12 st. 1–2: a failed auction is repeated; if the repeated auction fails too, the public
  bidding "је безуспјешно".
* čl. 12 st. 3: "У случају из става 2. овог члана продаја, односно оптерећење правом грађења може се
  извршити непосредном погодбом, с тим што цијена … не може бити нижа од тржишне цијене те
  непокретности."
* čl. 15 st. 1–2: an auction needs at least two participants; "Ако се на лицитацију јави само један
  учесник, Комисија може приступити поступку продаје, односно оптерећења правом грађења непокретности
  непосредном погодбом, под условом да цијена не може бити нижа од почетне цијене објављене у огласу
  о лицитацији" (the starting price of a sale "не може бити нижа од тржишне вриједности", čl. 7 tač. б).

**The collision.** A municipality sells a building plot it owns, for a private residential building
(none of the purposes of čl. 348 st. 3). No special law applies, the buyer is neither the Republic
nor another local unit, no investment project of special interest was declared. The auction and the
repeated auction fail. The bylaw allows the sale by direct agreement at not less than the market
price (čl. 12 st. 3); the law allows disposal only by public competition, direct agreement only for
the five purposes, and makes a contrary transaction null (čl. 348 st. 1, 3, 5). A law and its bylaw,
neither yielding: genuine (`conflict`); the law is applied (`law_prevails`). The single-bidder case of
čl. 15 st. 2 collides the same way (`conflict_single_bidder`).

**Readings.**

* *A direct agreement after a failed public competition is not disposal "на основу јавног
  конкурса".* The law opposes the two: disposal "само на основу јавног конкурса" (st. 1), and
  "изузетно … непосредном погодбом" only "за потребе изградње" of the five listed kinds (st. 3). A
  failed competition produced no buyer; the agreement that follows is the direct agreement st. 3
  limits. The bylaw itself names the same pair in čl. 6 ("непосредном погодбом … у складу са чланом
  348. ст. 3. и 4. Закона"), so it does not treat a direct agreement as part of the competition.
* *čl. 12 st. 3 and čl. 15 st. 2 are not limited to the five purposes.* Neither names them; for the
  five purposes the law allows a direct agreement from the start, so a reading limiting them to those
  purposes would leave them no effect.
* *The price.* Both bylaw permissions keep at least the market price (čl. 12 st. 3 directly; čl. 15
  st. 2 through the starting price, not below market value for a sale, čl. 7 tač. б). The collision is
  in the way of disposal, not the price: the law's market-price condition is met.
* *"ако посебним законом није другачије одређено"* names a law; the bylaw is not one, so it is an
  `Exception` (a special law applies), not a `yields` towards the bylaw.
* The law is the earlier act (124/08 in force 4 January 2009; the bylaw 20/12 in force 14 March 2012),
  but *posterior* does not reach across ranks. Both govern since 14 March 2012; not dated in Lean.
-/

namespace BihLaw.Findings.Bih0222CrossCheck

open BihLaw

/-- A disposal of an immovable. -/
structure Disposal where
  /-- the immovable is owned by the Republic or a local self-government unit -/
  publicOwner : Bool
  /-- the disposal is a sale or an encumbrance with a building right -/
  saleOrBuildingRight : Bool
  /-- the auction and the repeated auction failed (bylaw čl. 12 st. 1–2) -/
  repeatedAuctionFailed : Bool
  /-- only one participant applied for the auction (bylaw čl. 15 st. 2) -/
  singleBidder : Bool
  /-- for building one of the five kinds of čl. 348 st. 3 tač. a–d, or to shape a building plot
  (tač. d) -/
  listedPurpose : Bool
  /-- a special law provides otherwise (čl. 348 st. 1) -/
  specialLaw : Bool
  /-- a transaction between the Republic and a local self-government unit (čl. 348 st. 6) -/
  betweenPublicOwners : Bool
  /-- for an investment project of special importance, decided under čl. 348 st. 7 and 9 -/
  investmentProject : Bool
  /-- a building right without compensation under čl. 348a -/
  freeBuildingRight : Bool
  deriving Repr, DecidableEq

/-- How it is done. -/
structure Way where
  /-- by direct agreement (not on the basis of a public competition) -/
  directAgreement : Bool
  /-- for at least the market price -/
  atLeastMarketPrice : Bool
  deriving Repr, DecidableEq

def zsp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о стварним правима",
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку јавног конкурса за располагање непокретностима у својини Републике Српске и јединица локалне самоуправе",
    gazette := "Službeni glasnik Republike Srpske 20/12", article }

/-- Law čl. 348 st. 1, 3 and 5. Conditions: an immovable owned by the Republic or a local unit, a
sale or an encumbrance with a building right. Duty: on the basis of a public competition, or by
direct agreement only for a purpose of st. 3, and at least for the market price; a contrary
transaction is null. Exceptions: a special law (st. 1), transactions between the Republic and local
units (st. 6), an investment project (st. 7), a free building right (čl. 348a). -/
def lawOnlyCompetition : Norm Disposal Way :=
  { source := zsp "čl. 348 st. 1; čl. 348 st. 3; čl. 348 st. 5"
    enacted := 20090104
    scope := fun s => s.publicOwner = true ∧ s.saleOrBuildingRight = true
    exceptions := [
      { source := zsp "čl. 348 st. 1", holds := fun s => s.specialLaw = true },
      { source := zsp "čl. 348 st. 6", holds := fun s => s.betweenPublicOwners = true },
      { source := zsp "čl. 348 st. 7", holds := fun s => s.investmentProject = true },
      { source := zsp "čl. 348a", holds := fun s => s.freeBuildingRight = true }]
    deontic := .duty fun s c =>
      (c.directAgreement = false ∨ s.listedPurpose = true) ∧ c.atLeastMarketPrice = true }

/-- Bylaw čl. 12 st. 3 with st. 2. Conditions: a sale or building right of an immovable owned by the
Republic or a local unit (čl. 2–3), the repeated auction failed. Permission: direct agreement, the
price not below the market price. -/
def bylawAfterFailedAuction : Norm Disposal Way :=
  { source := pravilnik "čl. 12 st. 3; čl. 12 st. 2"
    enacted := 20120314
    scope := fun s => s.publicOwner = true ∧ s.saleOrBuildingRight = true ∧
      s.repeatedAuctionFailed = true
    deontic := .permission fun _ c => c.directAgreement = true ∧ c.atLeastMarketPrice = true }

/-- Bylaw čl. 15 st. 2 with st. 1. Conditions: a sale or building right of an immovable owned by the
Republic or a local unit, a single participant. Permission: direct agreement, the price not below
the starting price (not below market value, čl. 7 tač. б). -/
def bylawSingleBidder : Norm Disposal Way :=
  { source := pravilnik "čl. 15 st. 2; čl. 15 st. 1"
    enacted := 20120314
    scope := fun s => s.publicOwner = true ∧ s.saleOrBuildingRight = true ∧ s.singleBidder = true
    deontic := .permission fun _ c => c.directAgreement = true ∧ c.atLeastMarketPrice = true }

/-- The witness: a municipality's building plot sold for a private residential building after the
repeated auction failed; no exception of the law applies. -/
def witness : Disposal :=
  { publicOwner := true, saleOrBuildingRight := true, repeatedAuctionFailed := true,
    singleBidder := false, listedPurpose := false, specialLaw := false,
    betweenPublicOwners := false, investmentProject := false, freeBuildingRight := false }

/-- The same sale where a single participant applied. -/
def witnessSingle : Disposal :=
  { witness with repeatedAuctionFailed := false, singleBidder := true }

theorem law_applies (s : Disposal) (h1 : s.publicOwner = true) (h2 : s.saleOrBuildingRight = true)
    (h3 : s.specialLaw = false) (h4 : s.betweenPublicOwners = false)
    (h5 : s.investmentProject = false) (h6 : s.freeBuildingRight = false) :
    lawOnlyCompetition.applies s := by
  refine ⟨⟨h1, h2⟩, ?_⟩
  intro e he hs
  simp only [lawOnlyCompetition, List.mem_cons, List.mem_singleton, List.not_mem_nil,
    or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact absurd (h3 ▸ hs : false = true) (by decide)
  · exact absurd (h4 ▸ hs : false = true) (by decide)
  · exact absurd (h5 ▸ hs : false = true) (by decide)
  · exact absurd (h6 ▸ hs : false = true) (by decide)

theorem unsettled : ¬ Settled bylawAfterFailedAuction lawOnlyCompetition ∧
    ¬ Settled lawOnlyCompetition bylawAfterFailedAuction :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

theorem collide : Collide bylawAfterFailedAuction lawOnlyCompetition witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    law_applies witness rfl rfl rfl rfl rfl rfl,
    ⟨⟨true, true⟩, ⟨rfl, rfl⟩, fun ⟨h, _⟩ => by cases h with
      | inl h => cases h
      | inr h => cases h⟩⟩

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails lawOnlyCompetition bylawAfterFailedAuction witness :=
  (superior_beats_posterior (a := lawOnlyCompetition) (b := bylawAfterFailedAuction) rfl
    (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- A municipality's plot, to be sold for a private residential building, after the auction and the
repeated auction failed: the bylaw allows the sale by direct agreement at the market price (čl. 12
st. 3); the law allows disposal only by public competition, direct agreement only for the purposes of
st. 3, and makes a contrary sale null (čl. 348 st. 1, 3, 5). -/
theorem conflict : GenuineConflict bylawAfterFailedAuction lawOnlyCompetition :=
  ⟨witness, collide, unsettled⟩

/-- The single-bidder case (bylaw čl. 15 st. 2) against the same law. -/
theorem conflict_single_bidder : GenuineConflict bylawSingleBidder lawOnlyCompetition :=
  ⟨witnessSingle,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
      law_applies witnessSingle rfl rfl rfl rfl rfl rfl,
      ⟨⟨true, true⟩, ⟨rfl, rfl⟩, fun ⟨h, _⟩ => by cases h with
        | inl h => cases h
        | inr h => cases h⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for a purpose of čl. 348 st. 3 the law allows the direct agreement too, and there is no
collision. -/
theorem no_collision_for_listed_purpose (s : Disposal) (h : s.listedPurpose = true) :
    ¬ Collide bylawAfterFailedAuction lawOnlyCompetition s := by
  intro ⟨_, _, c, ⟨_, hp⟩, hn⟩
  exact hn ⟨Or.inr h, hp⟩

end BihLaw.Findings.Bih0222CrossCheck
