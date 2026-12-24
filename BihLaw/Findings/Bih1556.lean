import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1556 (rejected): costs of the arbitration council on the employer (KU čl. 54 st. 7) vs each side its own costs, the Ministry those of an arbitrator from the List (ZM čl. 5)

Formalized in MH-1079. Acts: Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona
Sarajevo 13/26; "KU"); FBiH Zakon o mirnom rješavanju radnih sporova (Službene novine Federacije BiH 49/21; "ZM").

* KU čl. 54 st. 2: the council has an odd number of members; each side chooses the same number, and one is chosen by agreement 'iz reda istaknutih, naučnih i
  stručnih ličnosti'. St. 4: 'Listu arbitara iz stava (2) ovog člana utvrđuju potpisnici Kolektivnog ugovora'. St. 7: 'Troškovi za rad Arbitražnog
  vijeća padaju na teret poslodavca.'
* ZM čl. 5: 'Svaka strana u individualnom, odnosno kolektivnom sporu snosi svoje troškove nastale u postupku mirenja, odnosno arbitraže osim troškova
  miritelja, odnosno arbitra sa Liste, koju utvrđuje, u skladu sa ovim zakonom, federalni ministar …, čije troškove snosi Federalno ministarstvo …'
* ZM čl. 2: 'd) arbitrom se smatra lice koje kao član arbitražnog vijeća donosi odluku …'; 'h) arbitražno vijeće je tijelo koje se osniva u skladu sa ovim
  zakonom …'. Čl. 18 st. 2, 3: every arbitrator is from the List, the third named by the federal minister, who forms the council.
* FBiH Zakon o radu čl. 141 st. 2: an agreement regulates 'sastav i način postupanja tijela ovlaštenih za mirno rješavanje kolektivnih radnih sporova';
  ZM čl. 1 st. 1 applies 'ako drugim zakonom nije drugačije određeno'.

**Rejected.**
* *Two councils.* 'Arbitar' and 'arbitražno vijeće' in ZM are those of a council formed under ZM. The council of KU čl. 54 is formed by the parties, from
  their own list. ZM čl. 5 divides the costs of the first, KU čl. 54 st. 7 those of the second (`not_genuine`). BIH-1534 (MH-1061) reads the scope
  of ZM in the same way: an arbitration outside that law is not bound by it.
* *Two costs.* Also if čl. 5 reached every arbitration, 'svoje troškove' are what a side spends on its own part (representation, evidence). ZM names the cost
  of the council apart: 'troškove za rad arbitra' (čl. 18 st. 11), 'troškove za rad člana mirovnog vijeća' (čl. 9 st. 7). KU čl. 54 st. 7 speaks of
  the council's work and leaves each side its own costs (`not_genuine_if_wider`, for arbitrators who are not on the federal List).
* ZM čl. 33 applies ZM to a council for a canton until the canton regulates it. That concerns councils formed under ZM and does not turn the parties' own
  council into one.
Controls: `genuine_if_wider_listed` (čl. 5 reaching every arbitration, and a member who happens to be on the federal List) and `genuine_if_fee_is_own`
(čl. 5 reaching every arbitration and the fee of the arbitrator a side chose being that side's 'own' cost) show which readings would bring the pair back.
-/

namespace BihLaw.Findings.Bih1556

inductive Council where
  /-- Formed by the federal minister from the List (ZM čl. 2 tač. h, 18 st. 2 and 3). -/
  | underFederalLaw
  /-- Formed by the parties from their own list (KU čl. 54 st. 2 and 4). -/
  | underAgreement
  deriving DecidableEq, Repr

/-- The arbitration of a collective dispute between the Government of Kanton Sarajevo and the police union. -/
structure Arbitration where
  council : Council
  /-- the arbitrator the union chose is a person on the federal List -/
  unionArbitratorListed : Bool
  deriving Repr

inductive Payer where
  | employer
  | union
  | ministry
  deriving DecidableEq, Repr

/-- Who pays what. -/
structure Costs where
  /-- the union's own expenses: representation, evidence -/
  unionExpenses : Payer
  /-- the employer's own expenses -/
  employerExpenses : Payer
  /-- the work of the arbitrator the union chose -/
  unionArbitrator : Payer
  deriving DecidableEq, Repr

/-- KU čl. 54 st. 7 (quoted above). Condition: a council of čl. 54. The employer bears the costs of its work. -/
def agreementCosts : Norm Arbitration Costs :=
  { source := { jurisdiction := .canton "Sarajevo", rank := .bylaw,
                act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
                gazette := "Službene novine Kantona Sarajevo 13/26", article := "čl. 54 st. 7" }
    enacted := 20260325
    scope := fun a => a.council = .underAgreement
    deontic := .duty fun _ c => c.unionArbitrator = .employer }

def ownExpenses (c : Costs) : Prop := c.unionExpenses = .union ∧ c.employerExpenses = .employer

/-- ZM čl. 5 (quoted above) with čl. 2 tač. d and h. Condition: a council formed under ZM. Each side bears its own expenses, the Ministry the
cost of an arbitrator from the List. -/
def federalCosts : Norm Arbitration Costs :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova",
                gazette := "Službene novine Federacije BiH 49/21", article := "čl. 5" }
    enacted := 20210701
    scope := fun a => a.council = .underFederalLaw
    deontic := .duty fun a c => ownExpenses c ∧ (a.unionArbitratorListed = true → c.unionArbitrator = .ministry) }

/-- No arbitration falls under both rules. -/
theorem not_genuine : ¬ GenuineConflict agreementCosts federalCosts := by
  intro ⟨_, ⟨ha, hb, _⟩, _⟩
  exact Council.noConfusion (ha.1.symm.trans hb.1)

/-! ## The readings not followed -/

/-- ZM čl. 5 if it reached every arbitration of a labour dispute. -/
def federalWider : Norm Arbitration Costs := { federalCosts with scope := fun _ => True }

/-- Even then nothing collides over an arbitrator who is not on the federal List: 'own costs' and the costs of the council's work are different. -/
theorem not_genuine_if_wider (a : Arbitration) (h : a.unionArbitratorListed = false) : ¬ GenuineConflictAt agreementCosts federalWider a := by
  intro ⟨⟨_, _, hc⟩, _⟩
  refine hc ⟨.union, .employer, .employer⟩ ⟨rfl, ⟨rfl, rfl⟩, fun h' => ?_⟩
  rw [h] at h'
  exact absurd h' (by decide)

/-- With a member from the federal List the wider čl. 5 would put the fee on the Ministry, the agreement on the employer. -/
theorem genuine_if_wider_listed : GenuineConflict agreementCosts federalWider := by
  refine ⟨⟨.underAgreement, true⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h, _, h'⟩
  exact Payer.noConfusion (h.symm.trans (h' rfl))

/-- The wider čl. 5 if the fee of an arbitrator not on the List were an 'own' cost of the side that chose the arbitrator: the candidate's reading. -/
def federalFeeOwn : Norm Arbitration Costs :=
  { federalWider with
    deontic := .duty fun a c => ownExpenses c ∧ c.unionArbitrator = if a.unionArbitratorListed then .ministry else .union }

theorem genuine_if_fee_is_own : GenuineConflict agreementCosts federalFeeOwn := by
  refine ⟨⟨.underAgreement, false⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h, _, h'⟩
  exact Payer.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih1556
