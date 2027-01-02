import BihLaw.Defects

/-!
# BIH-4467 (rejected): payments to beneficiaries with residence abroad, Županija Zapadnohercegovačka

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (Narodne novine Županije Zapadnohercegovačke 16/01 to 8/26):

* Čl. 132 st. 1: 'Prava utvrđena ovim zakonom, ostvaruju i koriste državljani Bosne i Hercegovine sa prebivalištem u Županiji (u daljnjem tekstu: korisnik),
  ako ovim Zakonom nije drukčije uređeno.'
* Čl. 156: 'Sve isplate po ovom zakonu obavlja centar za socijalni rad po službenoj dužnosti. Iznimno, novčana primanja korisnicima sa prebivalištem u
  inozemstvu isplate obavlja Ministarstvo.'
* Čl. 161: 'Novčana primanja utvrđena na osnovu ovog Zakona za civilne žrtve rata isplaćuju se u mjesečnim iznosima i to unazad.'
* Čl. 164 st. 2: half of the payments is withheld during custody; 'Zadržana polovina primanja isplatit će se korisniku ako kazneni postupak bude pravomoćnom
  odlukom obustavljen …'.

**The reading taken.** The two conditions of residence belong to two times. Čl. 132 says who has the right, for the month for which an amount is due; čl. 156
st. 2 says who pays, by where the person lives when it is paid. The law itself parts the two: amounts are paid in arrears (čl. 161), and a withheld half may
be paid long after (čl. 164 st. 2). So a beneficiary who moves abroad before the payment is a case of the rule (`live`). This is an inference, no clause says it.

**The other reading** is the control `dead_if_same_day`: both conditions on the day of payment. Even then the rule has cases if čl. 156 st. 2 is itself a
provision by which 'ovim Zakonom … drukčije uređeno' is (`live_if_proviso`).
-/

namespace BihLaw.Findings.Bih4467

open BihLaw

/-- Where a person has the one residence ('prebivalište'). -/
inductive Place where
  | canton
  | elsewhereInBiH
  | abroad
  deriving DecidableEq, Repr

/-- One monthly amount under chapter III, to be paid to a person. -/
structure Payment where
  citizenOfBiH : Bool
  /-- residence in the month for which the amount is due -/
  residenceWhenDue : Place
  /-- residence on the day of payment -/
  residenceWhenPaid : Place
  deriving Repr, DecidableEq

/-- Who makes the payment. -/
inductive Payer where
  | centre
  | ministry
  deriving DecidableEq, Repr

/-- Čl. 156 st. 2, given a reading of 'korisnik' (čl. 132 st. 1). Conditions: a cash payment (every `Payment` is one) to a beneficiary with residence abroad
when it is paid. Compliant: the Ministry pays. -/
def paidByMinistry (beneficiary : Payment → Prop) : Norm Payment Payer :=
  { source :=
      { jurisdiction := .canton "Zapadnohercegovački", rank := .law
        act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
        gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26"
        article := "čl. 156 st. 2" }
    scope := fun p => beneficiary p ∧ p.residenceWhenPaid = .abroad
    deontic := .duty fun _ payer => payer = .ministry }

/-- Čl. 132 st. 1 as read here: a citizen of BiH with residence in the canton in the month for which the amount is due. -/
def beneficiaryWhenDue (p : Payment) : Prop := p.citizenOfBiH = true ∧ p.residenceWhenDue = .canton

/-- The allowance for March of a civilian victim of war who lived in Grude until 31 March, moved to Split and is paid in April. -/
def witness : Payment := { citizenOfBiH := true, residenceWhenDue := .canton, residenceWhenPaid := .abroad }

/-- The rejection: the rule has cases. -/
theorem live : ¬ DeadRule (paidByMinistry beneficiaryWhenDue) :=
  not_deadRule_of_scope (s := witness) ⟨⟨rfl, rfl⟩, rfl⟩

/-! ## Controls: both conditions on the day of payment -/

/-- Čl. 132 st. 1 tested on the day of payment, its proviso left out. -/
def beneficiaryWhenPaid (p : Payment) : Prop := p.citizenOfBiH = true ∧ p.residenceWhenPaid = .canton

/-- Then no one is a beneficiary and lives abroad: the candidate as it was filed. -/
theorem dead_if_same_day : DeadRule (paidByMinistry beneficiaryWhenPaid) :=
  fun _ ⟨⟨_, hc⟩, ha⟩ => Place.noConfusion (hc.symm.trans ha)

/-- The same with the proviso, if čl. 156 st. 2 is a different rule on residence for those who live abroad. -/
def beneficiaryWithProviso (p : Payment) : Prop :=
  p.citizenOfBiH = true ∧ (p.residenceWhenPaid = .canton ∨ p.residenceWhenPaid = .abroad)

theorem live_if_proviso : ¬ DeadRule (paidByMinistry beneficiaryWithProviso) :=
  not_deadRule_of_scope (s := witness) ⟨⟨rfl, .inr rfl⟩, rfl⟩

end BihLaw.Findings.Bih4467
