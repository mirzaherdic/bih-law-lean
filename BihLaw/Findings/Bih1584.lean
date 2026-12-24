import BihLaw.Defeasible

/-!
# BIH-1584: an earmarked donation the Zapadnohercegovački kanton budget did not plan, paid out without a decision of the Government

Formalized in MH-1110.

Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu (Narodne novine ŽZH 28/25, 14/26; "ZIP"):
* čl. 26 st. 1: 'U slučaju ostvarenja namjenskih donacija i transfera koji nisu planirani u Proračunu, realizaciju transfera u cjelokupnom iznosu
  će izvršiti Ministarstvo financija, u skladu sa utvrđenom namjenom i definiranim korisnikom od strane uplatitelja sredstava, povećanjem rashoda
  u Proračunu za tu namjenu, a po zahtjevu korisnika i priloženom potrebnom dokumentacijom.'
* čl. 26 st. 4: aid and donations paid in but planned too low may be spent above the plan 'prema odlukama Vlade na prijedlog proračunskog
  korisnika'.
* čl. 43 st. 1: donations and grants not planned 'namjenski će se usmjeravati odlukom nadležnog ministarstva'; st. 2: the Ministry of Finance
  balances the user's revenue and expenditure at its request.
* čl. 63 st. 1: 'U slučaju da drugi zakoni i propisi sadrže odredbe o načinu izvršavanja Proračuna i pravima i obvezama korisnika proračunskih
  sredstava, koje su u suprotnosti s ovim Zakonom, primjenjivat će se odredbe ovog Zakona.'

Zakon o proračunima u Županiji Zapadnohercegovačkoj (30/20, 41/23, 12/25, 8/26; "ZP"):
* čl. 47 st. 2: 'Uplaćene i / ili prenesene pomoći, donacije, … koja su doznačena na JRR mogu se izvršavati do visine uplaćenih, odnosno
  prenesenih sredstava, po odlukama Vlade, a na prijedlog proračunskog korisnika.'
* čl. 102: 'U slučaju da su odredbe drugih zakona i propisa u suprotnosti s ovim Zakonom, primjenjivat će se ovaj Zakon.'

Zakon o budžetima u Federaciji BiH (102/13 … 6/26) čl. 49 st. 2: the same rule; čl. 66 applies čl. 46 to 65 'shodno' to the cantons' budgets.

**Čl. 26 st. 1 does without the Government.** It lists what the payment needs (the payer's purpose and user, the user's request, the documents)
and says the Ministry 'će izvršiti'. St. 4 of the same article asks for the Government's decision, for donations planned too low; čl. 43 st. 1
gives the direction of unplanned ones to the competent ministry. On the reading that st. 1 only names who carries out the payment, with the
Government's decision still needed, nothing collides (`compatible_if_decision_needed`).

**The case.** The Government has refused the user's proposal, which 'mogu se izvršavati … po odlukama Vlade' lets it do. While it has not yet
decided, the Ministry could wait, as čl. 26 st. 1 sets no time limit; after a refusal it cannot meet both. Where the Government approves, both
are met (`compatible_if_approved`).

**Priority (the same in BIH-1582, 1584 and 1587).** Each law says that it applies where another law is contrary to it. Both clauses are encoded as
`overrides`, both reach this pair (the payment is a matter of executing the budget), and they point opposite ways. So nothing is settled,
although ZIP is also the later and the narrower law. If čl. 102 is read as not reaching a later budget execution law, ZIP prevails and there is
no defect between the two cantonal laws (`settled_if_102_stops`); the pair with the FBiH law remains (`conflict_fbih`).

Modelling choices. Situation: one payment received for one user of the canton's budget. Conduct: the amount the Ministry pays out of it, in KM.
-/

namespace BihLaw.Findings.Bih1584

open BihLaw

/-- Money received for a budget user of the canton. -/
structure Receipt where
  fiscalYear : Nat
  /-- an earmarked donation or transfer -/
  earmarkedDonation : Bool
  /-- planned in the budget -/
  planned : Bool
  /-- the payer has set the purpose and the user -/
  purposeAndUserSet : Bool
  /-- directed by a decision of the competent ministry (ZIP čl. 43 st. 1) -/
  directedByMinistry : Bool
  /-- the user's request, with the documents needed -/
  requestWithDocuments : Bool
  /-- on the Single Treasury Account (JRR) -/
  onTreasuryAccount : Bool
  /-- the Government has decided, on the user's proposal, that it be spent -/
  governmentApproved : Bool
  /-- KM -/
  received : Nat

def order : Jurisdiction := .canton "Zapadnohercegovački"
def zipAct : String := "Zakon o izvršavanju Proračuna Županije Zapadnohercegovačke za 2026. godinu"
def zpAct : String := "Zakon o proračunima u Županiji Zapadnohercegovačkoj"

/-- ZIP čl. 26 st. 1 with čl. 43 st. 1, 63 st. 1 and 65 (quoted above).

Conditions: the fiscal year 2026; an earmarked donation or transfer received and not planned; purpose and user set by the payer; directed by the
competent ministry; the user's request with the documents. Compliant: paid out in full. -/
def zip : Norm Receipt Nat :=
  { source := { jurisdiction := order, rank := .law, act := zipAct,
                gazette := "Narodne novine Županije Zapadnohercegovačke 28/25, 14/26", article := "čl. 26 st. 1" }
    enacted := 20251223
    scope := fun r => r.fiscalYear = 2026 ∧ r.earmarkedDonation = true ∧ r.planned = false ∧ r.purposeAndUserSet = true ∧
      r.directedByMinistry = true ∧ r.requestWithDocuments = true ∧ r.onTreasuryAccount = true
    overrides := fun src => src.act ≠ zipAct
    deontic := .duty fun r paid => paid = r.received }

/-- Not more than was received, and nothing without the Government's decision. -/
def ByDecision (r : Receipt) (paid : Nat) : Prop := paid ≤ r.received ∧ (0 < paid → r.governmentApproved = true)

/-- ZP čl. 47 st. 2 with čl. 102 (quoted above).

Conditions: a donation or transfer paid in, on the Single Treasury Account; planned or not, as the article does not distinguish. -/
def zp : Norm Receipt Nat :=
  { source := { jurisdiction := order, rank := .law, act := zpAct,
                gazette := "Narodne novine Županije Zapadnohercegovačke 30/20, 41/23, 12/25, 8/26", article := "čl. 47 st. 2" }
    enacted := 20240101
    scope := fun r => r.earmarkedDonation = true ∧ r.onTreasuryAccount = true
    overrides := fun src => src.act ≠ zpAct
    deontic := .duty ByDecision }

/-- The FBiH budget law čl. 49 st. 2, applied to the cantons by čl. 66: the same conditions and content. -/
def fbih : Norm Receipt Nat :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
                article := "čl. 49 st. 2, čl. 66" }
    enacted := 20220401
    scope := fun r => r.earmarkedDonation = true ∧ r.onTreasuryAccount = true
    deontic := .duty ByDecision }

/-- 20.000 KM given for one school's equipment, not planned; everything ZIP asks for is there; the Government has refused. -/
def witness : Receipt :=
  { fiscalYear := 2026, earmarkedDonation := true, planned := false, purposeAndUserSet := true, directedByMinistry := true,
    requestWithDocuments := true, onTreasuryAccount := true, governmentApproved := false, received := 20000 }

theorem zip_applies : zip.applies witness := Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩

theorem clash : Deontic.Clash zip.deontic (.duty ByDecision) witness := by
  intro paid ⟨hfull, _, happroved⟩
  have hfull : paid = 20000 := hfull
  exact Bool.noConfusion (happroved (by omega))

theorem acts_ne : zipAct ≠ zpAct := by decide

/-- Each law's clause puts that law first. -/
theorem unsettled : ¬ Settled zip zp ∧ ¬ Settled zp zip :=
  ⟨fun h => h.2 .express (Or.inr ⟨acts_ne, rfl, rfl⟩), fun h => h.2 .express (Or.inr ⟨Ne.symm acts_ne, rfl, rfl⟩)⟩

/-- A donor pays 20.000 KM for a school's equipment, which the 2026 budget did not plan; the ministry has directed it, the school has asked for it with
the documents, and the Government has refused to let it be spent. ZIP has the Ministry of Finance pay all of it, ZP nothing. -/
theorem conflict : GenuineConflict zip zp :=
  ⟨witness, ⟨zip_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash⟩, unsettled⟩

/-- The same payment against the FBiH budget law: another legal order, so no rule reconciles the two. -/
theorem conflict_fbih : GenuineConflict zip fbih :=
  ⟨witness, ⟨zip_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, clash⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: with the Government's approval, paying in full meets both. -/
theorem compatible_if_approved (r : Receipt) (h : r.governmentApproved = true) : ¬ Collide zip zp r :=
  fun hc => hc.2.2 r.received ⟨rfl, Nat.le_refl _, fun _ => h⟩

/-- The other reading of čl. 26 st. 1: the Ministry pays once the Government has decided. -/
def zipAfterDecision : Norm Receipt Nat :=
  { zip with scope := fun r => zip.scope r ∧ r.governmentApproved = true }

theorem compatible_if_decision_needed (r : Receipt) : ¬ Collide zipAfterDecision zp r :=
  fun hc => hc.2.2 r.received ⟨rfl, Nat.le_refl _, fun _ => hc.1.1.2⟩

/-- A donation of 2027: only ZP governs. -/
def later : Receipt := { witness with fiscalYear := 2027 }

/-- Control, the other reading of ZP čl. 102 (it does not reach a later budget execution law): ZIP is settled over ZP. -/
theorem settled_if_102_stops : Settled zip { zp with overrides := fun _ => False } := by
  refine ⟨⟨.express, rfl, Or.inr ⟨Ne.symm acts_ne, rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 later ⟨rfl, rfl⟩).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact Nat.lt_irrefl _ h
    · exact Jurisdiction.noConfusion h
    · exact h

end BihLaw.Findings.Bih1584
