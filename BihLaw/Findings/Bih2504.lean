import BihLaw.Defeasible

/-!
# BIH-2504: a second reallocation in one quarter inside the budget of a court of the Bosansko-podrinjski kanton

Formalized in MH-1866.

"S": Zakon o sudovima u Federaciji Bosne i Hercegovine (38/05 … 85/21):
* čl. 71 st. 4: 'U toku budžetske godine sud može zahtijevati preraspodjelu novčanih sredstava u okviru različitih pozicija usvojenog budžeta, s
  tim da nijedna pozicija ne može biti smanjena za više od 10 % od odobrenog iznosa za tu poziciju.'
* čl. 71 st. 5: the request goes in writing to the ministry of justice, with a copy to the ministry of finance and the High Judicial and
  Prosecutorial Council.
* čl. 71 st. 6: 'Ministarstvo pravde dužno je udovoljiti zahtjevu suda iz stava 4. ovog člana, te o izvršenoj preraspodjeli obavijestiti nadležno
  ministarstvo finansija i Visoko sudsko i tužilačko vijeće.'
* čl. 68 st. 2: the cantons finance the cantonal and municipal courts; st. 4: each court's money is shown separately in the budgets.

"E": Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu (13/25, 1/26):
* čl. 25 st. 1: 'Министарство за финансије једном квартално може на захтјев буџетског корисника донијети рјешење о прерасподјели расхода и
  издатака у оквиру буџета одобреног за буџетског корисника, а највише до 10% у току једне календарске године, на начин како је то прописано овим
  Законом односно Законом о буџетима у Федерацији Босне и Херцеговине.'
* čl. 25 st. 2: 'Изузетно, у случају потребе за прерасподјелом средстава унутар буџетског корисника у већем броју од једном квартално, на приједлог
  Министарства за финансије, сагласност даје Влада Кантона.'
* čl. 25 st. 3: up to 10% of each of two groups of budget items. Čl. 5 st. 1: budget users are also 'остали који су у Буџет уврштени'; no court is excepted.
The federal budgets law, to which st. 1 refers, says that money may not be reallocated 'osim pod uvjetima i na način kako je utvrđeno ovim
zakonom i zakonom o izvršavanju budžeta' (čl. 59 st. 5, for cantons through čl. 66). So the terms of E are the only way.

**The collision.** The ceilings can be kept together. What cannot is the case in which the Ministry of Finance gives no decision or, for a second request in
a quarter, the Government no consent: S leaves nobody a choice, E leaves it to them. If they agree, both are honoured (`meet_if_agreed`).

**Priority.** S is federal and E cantonal: neither *lex specialis* or *posterior* nor E čl. 82 reaches across legal orders, and S čl. 80 st. 4 orders the
cantons to align their laws with it. E is not carried by the federal budgets law either: between that law and S čl. 71 st. 6 no rule decides
(BIH-1988, certified). That is the difference from BIH-2505, where the budgets law prevails over S čl. 71 st. 2 (BIH-1987).

Situation: a request, during 2026, to move money between items of one user's budget, with the documents of E čl. 25 st. 6.
-/

namespace BihLaw.Findings.Bih2504

/-- Amounts in KM. -/
structure Request where
  /-- The user is a cantonal or municipal court of the canton, entered in the budget (else another budget user). -/
  court : Bool
  /-- Filed in writing with the ministry of justice, with the copies of S čl. 71 st. 5. -/
  properlyFiled : Bool
  /-- The amount approved for the item to be lowered. -/
  position : Nat
  /-- The amount to be moved. -/
  amount : Nat
  /-- The total approved for the user, and what was moved in it this year, this request included. -/
  total : Nat
  movedThisYear : Nat
  /-- The same for the group of items (E čl. 25 st. 3). -/
  group : Nat
  movedInGroup : Nat
  /-- The user's money was already reallocated in this quarter. -/
  alreadyThisQuarter : Bool
  /-- The Ministry of Finance has given the decision ('рјешење') for it. -/
  financeDecided : Bool
  /-- The Government of the canton has given its consent. -/
  governmentConsented : Bool
  deriving Repr

/-- Whether the reallocation is carried out. -/
inductive Outcome where
  | carriedOut
  | notCarriedOut
  deriving DecidableEq, Repr

/-- S čl. 71 st. 6 with st. 4 and 5 (quoted above). Conditions: a court's request, properly filed, that lowers no item by more than 10 %.
Compliant: it is granted and carried out. -/
def grantRequest : Norm Request Outcome :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 71 st. 6" }
    enacted := 20050712
    scope := fun s => s.court = true ∧ s.properlyFiled = true ∧ 10 * s.amount ≤ s.position
    overrides := fun src => src.act ≠ "Zakon o sudovima u Federaciji Bosne i Hercegovine"
    deontic := .duty fun _ o => o = .carriedOut }

/-- E's terms for a reallocation inside a user's budget. -/
def TermsMet (s : Request) : Prop :=
  s.financeDecided = true ∧ (s.alreadyThisQuarter = true → s.governmentConsented = true) ∧
    10 * s.movedThisYear ≤ s.total ∧ 10 * s.movedInGroup ≤ s.group

/-- E čl. 25 st. 1 to 3 (quoted above). Condition: a budget user's request (the situation type), courts included. Compliant: carried out only on the
Ministry of Finance's decision, a second time in a quarter only with the Government's consent, and within the ceilings. -/
def onlyOnTerms : Norm Request Outcome :=
  { source :=
      { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
        act := "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu",
        gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/25, 1/26", article := "čl. 25 st. 1, 2" }
    enacted := 20251229
    scope := fun _ => True
    overrides := fun src => src.act ≠ "Zakon o izvršenju Budžeta Bosansko-podrinjskog kantona Goražde za 2026. godinu"
    deontic := .duty fun s o => o = .carriedOut → TermsMet s }

/-- The municipal court in Goražde asks a second time in one quarter to move 5.000 KM, 5 % of an item of 100.000 KM, in a budget of 2.000.000 KM; with the
first time 10.000 KM. The Government gives no consent. -/
def witness : Request :=
  { court := true, properlyFiled := true, position := 100000, amount := 5000, total := 2000000, movedThisYear := 10000, group := 1500000,
    movedInGroup := 10000, alreadyThisQuarter := true, financeDecided := false, governmentConsented := false }

/-- The court's request must be granted and carried out (S čl. 71 st. 6); without the Government's consent, and without a decision of the Ministry of
Finance, no second reallocation in the quarter may be carried out (E čl. 25 st. 1, 2). A federal law and a cantonal one: no rule reconciles them. -/
theorem conflict : GenuineConflict grantRequest onlyOnTerms :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial,
      fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2 h1).1⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The missing consent alone is enough: with the Ministry of Finance's decision the second request still collides. -/
theorem collision_without_consent : Collide grantRequest onlyOnTerms { witness with financeDecided := true } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion ((h2 h1).2.1 rfl)⟩

/-- So does a first request the Ministry of Finance refuses. -/
theorem collision_first_request : Collide grantRequest onlyOnTerms { witness with alreadyThisQuarter := false } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2 h1).1⟩

/-- Control: where E's terms are met, carrying the reallocation out honours both. -/
theorem meet_if_agreed (s : Request) (h : TermsMet s) : ¬ Collide grantRequest onlyOnTerms s :=
  fun ⟨_, _, hc⟩ => hc .carriedOut ⟨rfl, fun _ => h⟩

end BihLaw.Findings.Bih2504
