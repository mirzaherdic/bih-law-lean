import BihLaw.Defeasible

/-!
# BIH-1988, cross-check: reallocation inside a court's budget on the court's request

Second formalization (MH-1770), made from the articles without sight of the first. "ZS": Zakon o sudovima u Federaciji BiH (38/05, in force
12. 7. 2005). "ZB": Zakon o budžetima u Federaciji BiH (102/13, in force 2. 1. 2014, applied from 1. 1. 2014).

* ZS čl. 71 st. 4: 'U toku budžetske godine sud može zahtijevati preraspodjelu novčanih sredstava u okviru različitih pozicija usvojenog budžeta, s tim
  da nijedna pozicija ne može biti smanjena za više od 10 % od odobrenog iznosa za tu poziciju.' St. 5: in writing to the ministry of justice, with a
  copy to the ministry of finance and the High Judicial and Prosecutorial Council.
* ZS čl. 71 st. 6: 'Ministarstvo pravde dužno je udovoljiti zahtjevu suda iz stava 4. ovog člana, te o izvršenoj preraspodjeli obavijestiti nadležno
  ministarstvo finansija i Visoko sudsko i tužilačko vijeće.'
* ZB čl. 59 st. 1: 'Preraspodjela sredstava na budžetskim stavkama na zahtjev budžetskog korisnika može se izvršiti najviše do 10% ukupno odobrenih
  rashoda i izdataka za tog budžetskog korisnika na osnovu rješenja ministra finansija.' St. 5: 'Budžetska sredstva ne mogu se preraspodijeliti, osim
  pod uvjetima i na način kako je utvrđeno ovim zakonom i zakonom o izvršavanju budžeta.'
* The clauses: ZB čl. 105 and ZS čl. 80 st. 2 (each puts its law before contrary laws).

**The collision.** ZS st. 6 does not wait for the minister of finance: the ministry of justice must grant the request and reports a reallocation already
made ('izvršenoj'). Where the minister has refused or not yet decided, it must carry out what ZB čl. 59 forbids. Where the minister has decided in
favour, both can be obeyed (`joint_if_minister_decides`).

**The clauses** (`docs/method/conflicts.md`, "Two laws that each claim priority"). Between the two laws only the later, ZB čl. 105, counts. It and *lex
posterior* point to the ZB. But a court is a budget user (ZB čl. 2 tač. 9: 'te ostali koji su u budžet uvršteni kao budžetski korisnici'), and ZS čl. 71
st. 4 and 6 govern only a court's request with no item cut by more than 10 %: strictly narrower than ZB čl. 59 st. 1, so *lex specialis* points to the
ZS. The rules point opposite ways: `conflict`. The 10 % per item keep the total within the 10 % of ZB čl. 59 st. 1, so the collision is about who
decides, not about the amount. The budget execution law for 2026 (6/26) čl. 18 st. 1 also asks for the minister's decision, and its clause (čl. 53) is
later too; it is no narrower, so it changes nothing here.
-/

namespace BihLaw.Findings.Bih1988CrossCheck

/-- A budget user that asks for a reallocation. -/
inductive User where
  | court
  | other
  deriving DecidableEq, Repr

/-- A budget user's written request, in the fiscal year, to move money between items of its own adopted budget. -/
structure Request where
  user : User
  /-- The largest cut of a single item, in per cent of the amount approved for it. -/
  maxItemCut : Nat
  /-- The total moved, in per cent of the user's approved expenditure. -/
  totalMoved : Nat
  /-- The minister of finance has issued a decision ('rješenje') for it. -/
  ministerDecision : Bool
  deriving Repr

/-- What is done with the request. -/
structure Handling where
  carriedOut : Bool
  /-- The ministry of finance and the High Judicial and Prosecutorial Council are told of the reallocation made. -/
  notified : Bool
  deriving Repr

def courtsAct : String := "Zakon o sudovima u Federaciji Bosne i Hercegovine"
def budgetAct : String := "Zakon o budžetima u Federaciji Bosne i Hercegovine"

/-- ZS čl. 71 st. 6 with st. 4 (quoted above). Conditions: a court's request, no item cut by more than 10 %. Compliant: the reallocation is made and
reported. ZS čl. 80 st. 2 puts it before other laws, but not before the ZB, whose own clause is later. -/
def courtsLaw : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := courtsAct,
        gazette := "Službene novine Federacije BiH 38/05, 22/06, 63/10, 72/10 (ispravka), 7/13, 52/14, 85/21", article := "čl. 71 st. 6, čl. 71 st. 4" }
    enacted := 20050712
    scope := fun s => s.user = .court ∧ s.maxItemCut ≤ 10
    overrides := fun src => src.act ≠ courtsAct ∧ src.act ≠ budgetAct
    deontic := .duty fun _ c => c.carriedOut = true ∧ c.notified = true }

/-- ZB čl. 59 st. 1 and 5 (quoted above). Condition: a budget user's request for a reallocation on its items (the situation type). Compliant: it is made
only on a decision of the minister of finance and up to 10 % of the user's total. ZB čl. 105 puts it before contrary laws. -/
def budgetLaw : Norm Request Handling :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := budgetAct,
        gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
        article := "čl. 59 st. 1, čl. 59 st. 5" }
    enacted := 20140102
    scope := fun _ => True
    overrides := fun src => src.act ≠ budgetAct
    deontic := .duty fun s c => c.carriedOut = true → s.ministerDecision = true ∧ s.totalMoved ≤ 10 }

/-- The Supreme Court of the Federation asks to move 5 % of one item to another; the minister of finance has issued no decision. -/
def witness : Request := { user := .court, maxItemCut := 5, totalMoved := 1, ministerDecision := false }

theorem collision : Collide courtsLaw budgetLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h1, h2⟩
  exact Bool.noConfusion (h2 h1.1).1

/-- A court's request is one of a budget user; the ZB also governs the requests of all others. -/
theorem special : PrevailsBy .specialis courtsLaw budgetLaw :=
  ⟨rfl, rfl, fun _ _ => trivial, { witness with user := .other }, trivial, fun h => User.noConfusion h.1⟩

theorem later : PrevailsBy .posterior budgetLaw courtsLaw :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem later_clause : PrevailsBy .express budgetLaw courtsLaw :=
  Or.inr ⟨by show _ ≠ _; decide, rfl, rfl⟩

/-- Witness: the Supreme Court's request above. The ministry of justice must carry it out (ZS čl. 71 st. 6), and it may not be carried out without the
minister of finance (ZB čl. 59 st. 1, 5). The ZS is the special law, the ZB the later one with the clause that counts. -/
theorem conflict : GenuineConflict courtsLaw budgetLaw :=
  ⟨witness, collision, unsettled_specialis_posterior special later⟩

/-! ## Controls -/

/-- The conflict does not rest on the clauses: it stands with none, and with both at full strength. -/
theorem genuine_whatever_the_clauses (ov ov' : Source → Prop) :
    GenuineConflict { courtsLaw with overrides := ov } { budgetLaw with overrides := ov' } :=
  ⟨witness, collision, unsettled_specialis_posterior (a := { courtsLaw with overrides := ov })
    (b := { budgetLaw with overrides := ov' }) special later⟩

/-- Where the minister of finance has decided in favour, both laws can be obeyed. -/
theorem joint_if_minister_decides (s : Request) (h : s.ministerDecision = true) (ht : s.totalMoved ≤ 10) :
    ¬ Collide courtsLaw budgetLaw s :=
  fun hc => hc.2.2 ⟨true, true⟩ ⟨⟨rfl, rfl⟩, fun _ => ⟨h, ht⟩⟩

end BihLaw.Findings.Bih1988CrossCheck
