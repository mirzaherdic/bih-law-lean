import BihLaw.Defeasible

/-!
# BIH-1988: reallocation inside a court's budget: the Ministry of Justice must grant the court's request (FBiH courts law čl. 71 st. 6) vs only on a decision of the minister of finance (FBiH budget law čl. 59 st. 1 and 5)

Formalized in MH-1429. "S": Zakon o sudovima u Federaciji Bosne i Hercegovine (38/05 … 85/21; čl. 71 is that of 38/05). "B": Zakon o
budžetima u Federaciji Bosne i Hercegovine (102/13 … 6/26; čl. 59 and 105 are those of 102/13).

* S čl. 71 st. 4: 'U toku budžetske godine sud može zahtijevati preraspodjelu novčanih sredstava u okviru različitih pozicija usvojenog
  budžeta, s tim da nijedna pozicija ne može biti smanjena za više od 10 % od odobrenog iznosa za tu poziciju.'
* S čl. 71 st. 5: the request goes in writing to the ministry of justice, with a copy to the ministry of finance and the High Judicial and
  Prosecutorial Council.
* S čl. 71 st. 6: 'Ministarstvo pravde dužno je udovoljiti zahtjevu suda iz stava 4. ovog člana, te o izvršenoj preraspodjeli obavijestiti
  nadležno ministarstvo finansija i Visoko sudsko i tužilačko vijeće.'
* B čl. 59 st. 1: 'Preraspodjela sredstava na budžetskim stavkama na zahtjev budžetskog korisnika može se izvršiti najviše do 10% ukupno
  odobrenih rashoda i izdataka za tog budžetskog korisnika na osnovu rješenja ministra finansija.'
* B čl. 59 st. 5: 'Budžetska sredstva ne mogu se preraspodijeliti, osim pod uvjetima i na način kako je utvrđeno ovim zakonom i zakonom o
  izvršavanju budžeta.'

**The collision.** The two ceilings of 10 % (of the position; of the user's total) can be kept together. What cannot is the case in which the
minister of finance does not give the decision. B leaves it to the minister ('može se izvršiti … na osnovu rješenja', after the reasons are shown,
st. 4), while S leaves nobody a choice: the ministry of justice 'dužno je udovoljiti', and the ministry of finance only learns of the
request and then of the reallocation as carried out. If the minister of finance gives the decision, both are honoured
(`meet_if_minister_decides`).

**The budget execution law.** B čl. 59 st. 5 also lets reallocation follow the yearly budget execution law. Its
terms are an exception in the model, and the witness is a case for which it has none. (The laws for 2025, čl. 17, and 2026, čl. 18, in the corpus since
MH-1843, ask for the minister's decision too and have no terms for courts.) If it lets courts reallocate without the minister,
nothing collides in that year (`apart_if_execution_law_allows`).

**Priority** (corrected in MH-1770 to `docs/method/conflicts.md`, "Two laws that each claim priority"). B čl. 105 ('… primjenjivat će se ovaj
zakon') and S čl. 80 st. 2 ('U slučaju da je ovaj Zakon u suprotnosti sa drugim zakonima u Federaciji primjenjivat će se ovaj Zakon') each claim
priority; between these two laws only the later clause, B's, counts. B is also the later law. But S čl. 71 is strictly narrower: a court is a budget
user, and S speaks of courts' requests only. *Lex specialis* points to S, *lex posterior* and the clause to B, so nothing decides.
-/

namespace BihLaw.Findings.Bih1988

/-- A request, during the budget year, to move money between positions of one user's adopted budget. Amounts in KM. -/
structure Request where
  /-- The user is a court (else another budget user). -/
  court : Bool
  /-- The request was filed in writing with the ministry of justice, with the copies of S čl. 71 st. 5. -/
  properlyFiled : Bool
  /-- The amount approved for the position to be lowered. -/
  position : Nat
  /-- The total approved for the user. -/
  total : Nat
  /-- The amount to be moved. -/
  amount : Nat
  /-- The minister of finance has given the decision ('rješenje') for it. -/
  ministerDecided : Bool
  /-- The budget execution law of the year lets this reallocation go on other terms (B čl. 59 st. 5). -/
  executionLawAllows : Bool
  deriving Repr

/-- Whether the reallocation is carried out. -/
inductive Outcome where
  | carriedOut
  | notCarriedOut
  deriving DecidableEq, Repr

/-- S čl. 71 st. 6 with st. 4 and 5 (quoted above). Conditions: a court's request, properly filed, that lowers no position by more than 10 %.
Compliant: it is granted and carried out. S čl. 80 st. 2 gives it priority over other laws, but not over B, whose own clause is later. -/
def grantRequest : Norm Request Outcome :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o sudovima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 71 st. 6" }
    enacted := 20050712
    scope := fun s => s.court = true ∧ s.properlyFiled = true ∧ 10 * s.amount ≤ s.position
    overrides := fun src => src.act ≠ "Zakon o sudovima u Federaciji Bosne i Hercegovine" ∧
      src.act ≠ "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    deontic := .duty fun _ o => o = .carriedOut }

/-- B čl. 59 st. 5 with st. 1 (quoted above). It binds every reallocation on a budget user's request, courts included. Compliant: carried out
only on the minister's decision and up to 10 % of the user's total. Exception (st. 5): the terms of the budget execution law. B
čl. 105 gives it priority over other laws. -/
def onlyOnMinistersDecision : Norm Request Outcome :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
        article := "čl. 59 st. 1, 5" }
    enacted := 20140102
    scope := fun _ => True
    exceptions := [
      { source :=
          { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
            gazette := "Službene novine Federacije BiH 102/13", article := "čl. 59 st. 5 ('i zakonom o izvršavanju budžeta')" }
        holds := fun s => s.executionLawAllows = true }]
    overrides := fun src => src.act ≠ "Zakon o budžetima u Federaciji Bosne i Hercegovine"
    deontic := .duty fun s o => o = .carriedOut → s.ministerDecided = true ∧ 10 * s.amount ≤ s.total }

/-- The Supreme Court asks to move 5.000 KM, 5 % of a position of 100.000 KM, in a budget of 5.000.000 KM. The minister of finance refuses the
decision, and the budget execution law has no terms of its own for the case. -/
def witness : Request :=
  { court := true, properlyFiled := true, position := 100000, total := 5000000, amount := 5000, ministerDecided := false,
    executionLawAllows := false }

/-- *Lex specialis* points to the courts law: the budget law also governs the requests of other users. -/
theorem special_courts_law : PrevailsBy .specialis grantRequest onlyOnMinistersDecision :=
  ⟨rfl, rfl, fun _ _ => trivial, { witness with court := false }, trivial, fun h => Bool.noConfusion h.1⟩

/-- B čl. 105 points to the budget law. -/
theorem clause_for_budget_law : PrevailsBy .express onlyOnMinistersDecision grantRequest :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

theorem unsettled : ¬ Settled grantRequest onlyOnMinistersDecision ∧ ¬ Settled onlyOnMinistersDecision grantRequest :=
  ⟨fun h => h.2 .express clause_for_budget_law, fun h => h.2 .specialis special_courts_law⟩

theorem witness_governed : onlyOnMinistersDecision.applies witness := by
  refine ⟨trivial, fun e he => ?_⟩
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-- The court's request must be granted and carried out (S čl. 71 st. 6); without the finance minister's decision no reallocation may be
carried out (B čl. 59 st. 1, 5). The courts law is the special one, the budget law the later one with the clause that counts. -/
theorem conflict : GenuineConflict grantRequest onlyOnMinistersDecision :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, witness_governed,
    fun _ ⟨h1, h2⟩ => Bool.noConfusion (h2 h1).1⟩, unsettled⟩

/-- Control: with the minister's decision, and within both ceilings, carrying the reallocation out honours both. -/
theorem meet_if_minister_decides (s : Request) (h : s.ministerDecided = true) (ht : 10 * s.amount ≤ s.total) :
    ¬ Collide grantRequest onlyOnMinistersDecision s :=
  fun ⟨_, _, hc⟩ => hc .carriedOut ⟨rfl, fun _ => ⟨h, ht⟩⟩

/-- Control: where the budget execution law lets the reallocation go on its own terms, the prohibition does not govern. -/
theorem apart_if_execution_law_allows (s : Request) (h : s.executionLawAllows = true) :
    ¬ Collide grantRequest onlyOnMinistersDecision s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

end BihLaw.Findings.Bih1988
