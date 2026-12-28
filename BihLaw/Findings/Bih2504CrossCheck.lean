import BihLaw.Defeasible

/-!
# BIH-2504, cross-check (MH-2707)

Second formalization, written from the articles without opening the first one.

A cantonal or municipal court paid from the budget of the Bosansko-podrinjski kanton asks, during 2026, that
money be moved between positions of its own budget. The Federation's law on courts orders the ministry of justice
to do it and to tell the ministry of finance afterwards. The canton's law on the execution of the budget allows a
reallocation inside a budget user's budget only by a ruling of the Ministry of Finance, once a quarter, and more
often only with the consent of the Government of the canton.
-/

namespace BihLaw.Findings.Bih2504CrossCheck

/-- The courts the law on courts governs (FBiH law on courts čl. 1). -/
inductive Court where
  | opcinski
  | kantonalni
  | vrhovni
  deriving DecidableEq

/-- One position of the adopted budget from which money is taken, in KM. -/
structure Cut where
  approved : Nat
  taken : Nat

/-- A request to move money between positions of one court's budget, and what the financial authorities of the
canton have decided on it. -/
structure Request where
  /-- The requester, if it is a court of the Federation (`none`: another budget user, e.g. a school). -/
  court : Option Court
  /-- The requester is entered in the budget of the Bosansko-podrinjski kanton as a budget user. -/
  userOfCantonBudget : Bool
  /-- The fiscal year whose adopted budget is being executed. -/
  year : Nat
  /-- The money stays inside the requester's own adopted budget. -/
  withinOwnBudget : Bool
  /-- In writing, to the competent ministry of justice, with copies to the ministry of finance and the VSTV. -/
  submittedAsRequired : Bool
  /-- The positions that are lowered. -/
  cuts : List Cut
  /-- All expenditure approved for the user, in KM. -/
  approvedTotal : Nat
  /-- What is moved in this calendar year, this request included, in KM. -/
  movedInYear : Nat
  /-- The items are of the kinds, and the sums within the shares, of čl. 25 st. 3. -/
  kindsAndSharesKept : Bool
  /-- A reallocation for this user was already made in the current quarter. -/
  alreadyThisQuarter : Bool
  /-- The canton's Ministry of Finance issued a ruling on this reallocation. -/
  financeRuling : Bool
  /-- The Government of the canton consented to it. -/
  governmentConsent : Bool

/-- What is done on the request. -/
structure Handling where
  /-- The ministry of justice complies: the reallocation is carried out. -/
  carriedOut : Bool
  /-- The ministry of finance is told of the reallocation carried out. -/
  financeTold : Bool
  /-- The High Judicial and Prosecutorial Council is told of it. -/
  councilTold : Bool

def courtsLaw : String := "Zakon o sudovima u Federaciji Bosne i Hercegovine"

def executionLaw : String :=
  "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu"

/-- FBiH law on courts čl. 71.

* st. 4: "U toku budžetske godine sud može zahtijevati preraspodjelu novčanih sredstava u okviru različitih
  pozicija usvojenog budžeta, s tim da nijedna pozicija ne može biti smanjena za više od 10 % od odobrenog iznosa
  za tu poziciju." (`court`, `withinOwnBudget`, `cuts`)
* st. 5: "Zahtjev … podnosi se u pisanoj formi nadležnom ministarstvu pravde, uz dostavu primjerka zahtjeva
  nadležnom ministarstvu finansija i Visokom sudskom i tužilačkom vijeću." (`submittedAsRequired`)
* st. 6: "Ministarstvo pravde dužno je udovoljiti zahtjevu suda iz stava 4. ovog člana, te o izvršenoj
  preraspodjeli obavijestiti nadležno ministarstvo finansija i Visoko sudsko i tužilačko vijeće."

It makes no condition of a ruling or a consent. For cantonal and municipal courts the ministry is the canton's
(čl. 61 st. 2 tač. 6, which names čl. 71), and the canton pays them (čl. 68 st. 2). In force 12 July 2005 (čl. 81).
Čl. 80 st. 2: "U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj
Zakon." -/
def justiceMustComply : Norm Request Handling where
  source :=
    { jurisdiction := .fbih
      rank := .law
      act := courtsLaw
      gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21"
      article := "čl. 71 st. 4, 5, 6" }
  enacted := 20050712
  scope := fun r =>
    r.court.isSome = true ∧ r.withinOwnBudget = true ∧ r.submittedAsRequired = true ∧
      ∀ c ∈ r.cuts, 10 * c.taken ≤ c.approved
  overrides := fun src => src.rank = .law ∧ src.act ≠ courtsLaw
  deontic := .duty fun _ h => h.carriedOut = true ∧ h.financeTold = true ∧ h.councilTold = true

/-- What the canton's law asks for before money is moved inside one user's budget: a ruling of the Ministry of
Finance, at most 10 % in the calendar year, the kinds and shares of st. 3, and from the second time in a quarter
the consent of the Government. -/
def Authorised (r : Request) : Prop :=
  r.financeRuling = true ∧ 10 * r.movedInYear ≤ r.approvedTotal ∧ r.kindsAndSharesKept = true ∧
    (r.alreadyThisQuarter = true → r.governmentConsent = true)

/-- Bosansko-podrinjski kanton, law on the execution of the 2026 budget, čl. 25.

* st. 1: "Министарство за финансије једном квартално може на захтјев буџетског корисника донијети рјешење о
  прерасподјели расхода и издатака у оквиру буџета одобреног за буџетског корисника, а највише до 10% у току једне
  календарске године, …"
* st. 2: "Изузетно, у случају потребе за прерасподјелом средстава унутар буџетског корисника у већем броју од
  једном квартално, на приједлог Министарства за финансије, сагласност даје Влада Кантона."

Budget users are also "остали који су у Буџет уврштени као буџетски корисници" (čl. 5 st. 1), and the law is for the
fiscal year 2026 (čl. 4 st. 2). That there is no other way is said by the Federation's budget law, čl. 59 st. 5
("Budžetska sredstva ne mogu se preraspodijeliti, osim pod uvjetima i na način kako je utvrđeno ovim zakonom i
zakonom o izvršavanju budžeta"), which čl. 66 extends to the budgets of cantons. In force 29 December 2025 (čl. 83).
Čl. 82: "У случају да су одредбе других закона и прописа у супротности са овим Законом, примјењиваће се овај
Закон." -/
def onlyByFinanceRuling : Norm Request Handling where
  source :=
    { jurisdiction := .canton "Bosansko-podrinjski"
      rank := .law
      act := executionLaw
      gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26"
      article := "čl. 25 st. 1, 2" }
  enacted := 20251229
  scope := fun r => r.userOfCantonBudget = true ∧ r.year = 2026 ∧ r.withinOwnBudget = true
  overrides := fun src => src.act ≠ executionLaw
  deontic := .duty fun r h => h.carriedOut = true → Authorised r

/-- In every case both articles govern, they collide as soon as the canton's conditions are not met. -/
theorem collide_of_unauthorised {r : Request} (ha : justiceMustComply.scope r)
    (hb : onlyByFinanceRuling.scope r) (hn : ¬ Authorised r) :
    Collide justiceMustComply onlyByFinanceRuling r :=
  ⟨Norm.applies_of_no_exceptions rfl ha, Norm.applies_of_no_exceptions rfl hb,
    fun _ h => hn (h.2 h.1.1)⟩

/-- The two norms are of different legal orders and neither gives way to the other. Each law's clause that it
prevails (čl. 80 st. 2; čl. 82) is in `overrides`, and neither settles the pair. -/
theorem unsettled :
    ¬ Settled justiceMustComply onlyByFinanceRuling ∧ ¬ Settled onlyByFinanceRuling justiceMustComply :=
  unsettled_of_order_ne (by simp [justiceMustComply, onlyByFinanceRuling]) (fun h => h) (fun h => h)

/-- The municipal court asks in 2026, for the first time in the quarter, to move 500 KM from a position of
10 000 KM; its whole budget is 100 000 KM. The Ministry of Finance has issued no ruling. -/
def firstRequest : Request where
  court := some .opcinski
  userOfCantonBudget := true
  year := 2026
  withinOwnBudget := true
  submittedAsRequired := true
  cuts := [⟨10000, 500⟩]
  approvedTotal := 100000
  movedInYear := 500
  kindsAndSharesKept := true
  alreadyThisQuarter := false
  financeRuling := false
  governmentConsent := false

/-- The same court's second request in the quarter: the Ministry of Finance is for it, the Government has not
consented. -/
def secondRequest : Request :=
  { firstRequest with movedInYear := 1000, alreadyThisQuarter := true, financeRuling := true }

/-- **The conflict.** Witness: `firstRequest`. The request meets čl. 71 st. 4 and 5, so the ministry of justice must
carry the reallocation out and then inform. The court is a budget user of the canton and the money stays in its
budget, so without a ruling of the Ministry of Finance the reallocation may not be carried out. No handling of the
request honours both. -/
theorem conflict : GenuineConflict justiceMustComply onlyByFinanceRuling :=
  ⟨firstRequest,
    collide_of_unauthorised (by simp [justiceMustComply, firstRequest])
      (by simp [onlyByFinanceRuling, firstRequest]) (by simp [Authorised, firstRequest]),
    unsettled⟩

/-- The conflict of st. 2: a second request in the quarter, without the Government's consent. -/
theorem conflict_second_in_quarter :
    GenuineConflictAt justiceMustComply onlyByFinanceRuling secondRequest :=
  ⟨collide_of_unauthorised (by simp [justiceMustComply, secondRequest, firstRequest])
      (by simp [onlyByFinanceRuling, secondRequest, firstRequest])
      (by simp [Authorised, secondRequest, firstRequest]),
    unsettled⟩

/-- Control: where the financial authorities have authorised the reallocation, both laws can be kept. -/
theorem no_collision_if_authorised {r : Request} (h : Authorised r) :
    ¬ Collide justiceMustComply onlyByFinanceRuling r :=
  fun hc => hc.2.2 ⟨true, true, true⟩ ⟨⟨rfl, rfl, rfl⟩, fun _ => h⟩

end BihLaw.Findings.Bih2504CrossCheck
