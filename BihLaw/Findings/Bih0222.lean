import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0222: disposal of Republic and municipal immovables: direct agreement allowed after a failed repeated auction or with a single bidder (RS tender rulebook 20/12 čl. 12 st. 3, čl. 15 st. 2) vs disposal only by public competition, direct agreement only for five listed building purposes (RS Zakon o stvarnim pravima čl. 348 st. 1, 3, 5)

Закон о стварним правима (RS; Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16
(Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26; not an official
consolidated text, the corpus's consolidation). čl. 348 st. 1, 3 and 5 are the 124/08 text: 95/11 replaced st. 2, 60/15
added st. 7–11, no later act touched them.

Правилник о поступку јавног конкурса за располагање непокретностима у својини Републике Српске и јединица локалне
самоуправе (Službeni glasnik Republike Srpske 20/12, no amending act), made by the director of the Republic Administration
for Geodetic and Property Affairs under ZSP čl. 348 (its preamble; st. 2: 'Правилник о поступку јавног конкурса из
става 1. овог члана донијеће директор Републичке управе …'). Formalized in MH-140.

ZSP čl. 348 st. 1: 'Непокретностима у својини Републике и јединица локалне самоуправе, као и са правом грађења може се
располагати само на основу јавног конкурса и уз накнаду утврђену по тржишној цијени, ако посебним законом није другачије
одређено.' St. 3: 'Продаја, односно оптерећење правом грађења непокретности у својини Републике и јединица локалне
самоуправе се изузетно може извршити непосредном погодбом за потребе изградње: а) војних објеката …, б) објеката за
потребе страних дипломатских и конзуларних представништава …, в) објеката комуналне инфраструктуре, г) објеката вјерских
заједница, д) ради обликовања грађевинске честице.' St. 5: 'Правни послови закључени супротно одредбама овог члана
ништавни су.'

Rulebook čl. 12: '(1) Ако не успије прва лицитација, лицитација се понавља. (2) Ако не успије ни поновљена лицитација,
сматра се да је јавно надметање безуспјешно. (3) У случају из става 2. овог члана продаја, односно оптерећење правом
грађења може се извршити непосредном погодбом, с тим што цијена … не може бити нижа од тржишне цијене те непокретности.'
čl. 15: '(1) Лицитација се може одржати само ако у њој учествују најмање два учесника. (2) Ако се на лицитацију јави само
један учесник, Комисија може приступити поступку продаје, односно оптерећења правом грађења непокретности непосредном
погодбом, под условом да цијена не може бити нижа од почетне цијене објављене у огласу о лицитацији.'

Modelling choices.
* Situation: a sale of, or a building right on, an immovable owned by Republika Srpska or a local self-government unit
  (rulebook čl. 2: 'располагањем … подразумијева се продаја, односно оптерећење правом грађења'), with the facts the
  texts test: the purpose is one of st. 3 а)–д); the transaction is between the Republic and a local unit in their
  citizens' interest (st. 6); the alienation is for an investment project of special importance (st. 7); the repeated
  auction failed (rulebook čl. 12 st. 2); a single bidder came to the auction (čl. 15 st. 2). An exchange (st. 4) is
  another transaction and is left out; so are the legal persons of rulebook čl. 3 st. 2.
* Conduct: how the immovable is disposed of: through the public competition (the auction the rulebook governs, čl. 4)
  or by direct agreement ('непосредна погодба'). Both texts require at least the market price (the rulebook's čl. 15
  st. 2 the advertised starting price, itself not below market value, čl. 7 tač. б); the price is not modelled, the
  witness sells at market price.
* 'само на основу јавног конкурса' is read with st. 3: a direct agreement is a disposal outside the competition, which
  the law allows only 'изузетно' for the listed purposes, and st. 5 makes any other disposal null. A direct agreement
  after a competition that failed is not 'on the basis of' it: the competition produced no buyer, and the rulebook itself
  says the auction cannot be held with one participant (čl. 15 st. 1), so its direct agreement replaces the auction.
  St. 3 is written into the law's compliance (the conduct it makes lawful), st. 6 and st. 7 as `Exception`s (they take
  cases out of st. 1).
* St. 1 yields to 'посебни закон' (`yields`: a law other than the ZSP); a rulebook is not a law, so the clause does not
  reach it. No special law allowing such a direct agreement is in `corpus/`. The rulebook has no clause deferring to the
  law on this point.
-/

namespace BihLaw.Findings.Bih0222

/-- A sale of, or a building right on, an immovable, as the owner sets about disposing of it. -/
structure Disposal where
  /-- The immovable is owned by Republika Srpska or a local self-government unit, and the transaction is its sale or
  its burdening with a building right ('продаја, односно оптерећење правом грађења непокретности у својини Републике и
  јединица локалне самоуправе'). -/
  publicImmovableSale : Bool
  /-- It is for one of the building purposes of ZSP čl. 348 st. 3 а)–д). -/
  listedPurpose : Bool
  /-- The Republic and a local self-government unit conclude it with each other in the interest of their citizens'
  general and social progress (ZSP čl. 348 st. 6). -/
  betweenPublicOwners : Bool
  /-- The immovable is alienated for an investment project of special importance for regional or local economic
  development (ZSP čl. 348 st. 7, on the decision of st. 9). -/
  investmentProject : Bool
  /-- The first and the repeated auction failed (rulebook čl. 12 st. 1–2). -/
  repeatedAuctionFailed : Bool
  /-- Only one participant came to the auction (rulebook čl. 15 st. 2). -/
  singleBidder : Bool
  deriving Repr

/-- How the immovable is disposed of. -/
inductive Mode where
  /-- Through the public competition (the oral public auction of rulebook čl. 4). -/
  | publicCompetition
  /-- By direct agreement ('непосредном погодбом'). -/
  | directAgreement
  deriving Repr, DecidableEq

def zspAct : String := "Закон о стварним правима"

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := zspAct,
    gazette := "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
    article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о поступку јавног конкурса за располагање непокретностима у својини Републике Српске и јединица локалне самоуправе",
    gazette := "Službeni glasnik Republike Srpske 20/12", article }

/-- ZSP čl. 348 st. 1: "Непокретностима у својини Републике и јединица локалне самоуправе, као и са правом грађења
може се располагати само на основу јавног конкурса и уз накнаду утврђену по тржишној цијени, ако посебним законом није
другачије одређено.", with st. 3 ("се изузетно може извршити непосредном погодбом за потребе изградње: а) … д)") and
st. 5 ("Правни послови закључени супротно одредбама овог члана ништавни су.").

Conditions encoded: a sale of, or a building right on, an immovable of the Republic or a local unit. Compliant: the
public competition, or a direct agreement for a purpose of st. 3. Exceptions: st. 6 ("Одредбе става 1. овог члана не
односе се на правне послове које међусобно закључују Република и јединице локалне самоуправе, ако је то у интересу и
циљу општег и социјалног напретка њених грађана") and st. 7 ("Изузетно од става 1. овог члана, непокретности … могу се
отуђити испод тржишне цијене или без накнаде, а у циљу реализације инвестиционог пројекта од посебног значаја …").
Yields to a special law ("ако посебним законом није другачије одређено"). -/
def lawCompetition : Norm Disposal Mode :=
  { source := lawSource "čl. 348 st. 1, 3, 5"
    scope := fun d => d.publicImmovableSale = true
    exceptions :=
      [{ source := lawSource "čl. 348 st. 6", holds := fun d => d.betweenPublicOwners = true },
       { source := lawSource "čl. 348 st. 7", holds := fun d => d.investmentProject = true }]
    yields := fun src => src.rank = .law ∧ src.act ≠ zspAct
    deontic := .duty fun d m => m = .publicCompetition ∨ (m = .directAgreement ∧ d.listedPurpose = true) }

/-- Rulebook čl. 12 st. 3: "У случају из става 2. овог члана продаја, односно оптерећење правом грађења може се
извршити непосредном погодбом, с тим што цијена непокретности која се продаје, односно која се оптерећује правом
грађења не може бити нижа од тржишне цијене те непокретности.", with st. 2 ("Ако не успије ни поновљена лицитација,
сматра се да је јавно надметање безуспјешно.").

Conditions encoded: a sale of, or a building right on, an immovable of the Republic or a local unit (čl. 2, 3 st. 1);
the repeated auction failed. Allows: a direct agreement. No purpose is required. -/
def rulebookAfterFailure : Norm Disposal Mode :=
  { source := rulebookSource "čl. 12 st. 3"
    scope := fun d => d.publicImmovableSale = true ∧ d.repeatedAuctionFailed = true
    deontic := .permission fun _ m => m = .directAgreement }

/-- Rulebook čl. 15 st. 2: "Ако се на лицитацију јави само један учесник, Комисија може приступити поступку продаје,
односно оптерећења правом грађења непокретности непосредном погодбом, под условом да цијена не може бити нижа од
почетне цијене објављене у огласу о лицитацији."

Conditions encoded: a sale of, or a building right on, an immovable of the Republic or a local unit; a single
participant came to the auction. Allows: a direct agreement. -/
def rulebookSingleBidder : Norm Disposal Mode :=
  { source := rulebookSource "čl. 15 st. 2"
    scope := fun d => d.publicImmovableSale = true ∧ d.singleBidder = true
    deontic := .permission fun _ m => m = .directAgreement }

/-- Witness: a municipality offers for sale a business building it owns; the auction and the repeated auction fail for
lack of bidders. It is not for any purpose of st. 3, nor a transaction with the Republic, nor an investment project. -/
def witness : Disposal :=
  { publicImmovableSale := true, listedPurpose := false, betweenPublicOwners := false, investmentProject := false,
    repeatedAuctionFailed := true, singleBidder := false }

/-- The law governs the witness: its condition holds and neither st. 6 nor st. 7 does. -/
theorem law_applies_witness : lawCompetition.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp [lawCompetition] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion

/-- A direct agreement is not compliant with the law where the purpose is not one of st. 3. -/
theorem direct_unlawful (d : Disposal) (hp : d.listedPurpose = false) :
    ¬ (Mode.directAgreement = .publicCompetition ∨ (Mode.directAgreement = .directAgreement ∧ d.listedPurpose = true)) := by
  intro h
  cases h with
  | inl h => exact Mode.noConfusion h
  | inr h => rw [hp] at h; exact Bool.noConfusion h.2

theorem collide : Collide rulebookAfterFailure lawCompetition witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, law_applies_witness,
    ⟨.directAgreement, rfl, direct_unlawful witness rfl⟩⟩

/-- The rulebook's sources are not a law, so the law's clause for a special law does not reach them. -/
theorem law_not_yields_rulebook (a : String) : ¬ lawCompetition.yields (rulebookSource a) :=
  fun h => Rank.noConfusion h.1

/-- The witness in words: a municipality offers for sale a business building it owns, by public auction; neither the
auction nor the repeated auction finds a buyer. It then sells the building by direct agreement, at market price, to a
private company for its offices, a purpose not listed in ZSP čl. 348 st. 3, in no transaction with the Republic and for
no investment project of st. 7. Rulebook čl. 12 st. 3 allows the direct agreement. ZSP čl. 348 allows disposal only
through the public competition and a direct agreement only for the listed purposes, and makes the contract null
(st. 5). The rulebook allows what the law forbids. The rulebook is a bylaw of the law; the law's clause for a special
law does not reach a rulebook, the rulebook yields to nothing, and specialis and posterior do not reach across ranks:
the collision is genuine. -/
theorem conflict : GenuineConflict rulebookAfterFailure lawCompetition :=
  ⟨witness, collide,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (law_not_yields_rulebook _)⟩

/-- The single-bidder case: a single participant comes to the auction of the same building, and the commission sells it
to him by direct agreement at the advertised starting price (rulebook čl. 15 st. 2). -/
def witnessSingleBidder : Disposal := { witness with repeatedAuctionFailed := false, singleBidder := true }

theorem conflict_single_bidder : GenuineConflict rulebookSingleBidder lawCompetition := by
  refine ⟨witnessSingleBidder, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, ?_⟩,
    ⟨.directAgreement, rfl, direct_unlawful witnessSingleBidder rfl⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (law_not_yields_rulebook _)⟩
  intro e he
  simp [lawCompetition] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion

/-- *Lex superior* decides which to apply: the law over the rulebook, wherever both govern. -/
theorem law_prevails (d : Disposal) (ha : lawCompetition.applies d) (hb : rulebookAfterFailure.applies d) :
    Prevails lawCompetition rulebookAfterFailure d :=
  (superior_beats_posterior (a := lawCompetition) (b := rulebookAfterFailure) rfl (by decide)
    (law_not_yields_rulebook _) (fun h => h) ha hb).2

/-- Control: for a purpose of st. 3 the law allows a direct agreement too, and nothing collides. -/
theorem no_collision_listed_purpose (d : Disposal) (hp : d.listedPurpose = true) :
    ¬ Collide rulebookAfterFailure lawCompetition d := by
  intro ⟨_, _, c, hc, hn⟩
  subst hc
  exact hn (Or.inr ⟨rfl, hp⟩)

end BihLaw.Findings.Bih0222
