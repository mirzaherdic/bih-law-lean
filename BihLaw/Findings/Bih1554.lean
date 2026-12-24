import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1554 (rejected): overtime 'na osnovu pismene ili usmene naredbe' (KU čl. 8 tač. i) vs an order in the form of a decision (KS 38/18 čl. 96 st. 1)

Formalized in MH-1079. Acts: Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona
Sarajevo 13/26; "KU"); Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; "38/18").

* KU čl. 8: 'Pojedini pojmovi, u smislu odredbi ovog Kolektivnog ugovora, imaju sljedeće značenje: … i) "prekovremeni rad" je rad koji policijski
  službenik izvrši van redovnog radnog vremena na osnovu pismene ili usmene naredbe policijskog komesara ili ovlaštenog rukovodioca …'
* KU čl. 15 st. 2: 'Ako uposlenik ostvari višak radnih sati u odnosu na mjesečni fond radnih sati …, istom pripada pravo na slobodne dane … u roku ne
  dužem od dva mjeseca …' St. 3: if they are not made possible, 'isplatiti novčana naknada propisana za prekovremeni rad'.
* KU čl. 15 st. 4: 'Kada je prekovremni rad policijskog službenika uveden na osnovu rješenja o uvođenju prekovremnog rada …, naknada se ostvaruje
  isključivo u skladu sa članom 37.'
* 38/18 čl. 96 st. 1: 'U slučaju da je potrebno obaviti hitan posao …, izdat će se naredba policijskim službenicima za prekovremeni rad u formi rješenja.'
* 38/18 čl. 94 st. 3: 'Ako policijski službenik ostvari višak radnih sati …, a prekovremeni rad nije uveden u skladu sa članom 96. ovog zakona, istom
  pripada pravo na slobodne sate … u roku ne dužem od dva mjeseca …'

**Rejected.** Čl. 8 tač. i says what a word means in the agreement. It allows nobody to order anything, and what follows from the word stands in čl. 15
and 37. There the agreement sorts the hours as the law does: with a decision, pay; without one, free time within two months. The law, too, has a rule for
hours worked without a decision, so describing such work is not permitting the order. The head who orders by word of mouth breaks čl. 96 and no
provision of the agreement excuses it.

* `not_genuine_form`, `not_genuine_consequence`: the agreement's rules collide neither with čl. 96 st. 1 nor with čl. 94 st. 3.
* `not_genuine_if_paid`: also if čl. 37 gave pay for hours ordered orally, for čl. 94 st. 3 gives free time and does not say that nothing else is due.
* `genuine_if_permission`: the reading not followed, čl. 8 tač. i as leave to order orally, would collide with čl. 96 st. 1.

Conduct: the form of the order and what the officer gets for the hours. The payment of čl. 15 st. 3 follows only a breach of st. 2 and is not modelled.
-/

namespace BihLaw.Findings.Bih1554

/-- Work of a Kanton Sarajevo police officer outside regular hours. -/
structure Work where
  /-- 'potrebno obaviti hitan posao ili zadatak do određenog roka ili u određenom vremenskom periodu' (38/18 čl. 96 st. 1) -/
  urgentTask : Bool
  /-- 'višak radnih sati u odnosu na mjesečni fond radnih sati' (38/18 čl. 94 st. 3; KU čl. 15 st. 2) -/
  surplusHours : Bool
  deriving Repr

inductive Form where
  | decision
  | otherWritten
  | oral
  deriving DecidableEq, Repr

structure Handling where
  form : Form
  /-- free time for the hours within two months -/
  freeTime : Bool
  /-- pay under KU čl. 37 -/
  pay : Bool
  deriving DecidableEq, Repr

def agreementSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw,
    act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article }

/-- KU čl. 15 st. 2 and 4 with čl. 8 tač. i (quoted above). Condition: surplus hours. Overtime introduced by a decision is paid; other hours give
free time. -/
def agreement : Norm Work Handling :=
  { source := agreementSource "čl. 15 st. 2, 4"
    enacted := 20260325
    scope := fun w => w.surplusHours = true
    deontic := .duty fun _ h => (h.form = .decision → h.pay = true) ∧ (h.form ≠ .decision → h.freeTime = true) }

/-- 38/18 čl. 96 st. 1 (quoted above). Condition: an urgent task. The order is a decision. -/
def lawForm : Norm Work Handling :=
  { source := lawSource "čl. 96 st. 1"
    enacted := 20180921
    scope := fun w => w.urgentTask = true
    deontic := .duty fun _ h => h.form = .decision }

/-- 38/18 čl. 94 st. 3 (quoted above). Condition: surplus hours. Not introduced under čl. 96, they give free time. -/
def lawFreeTime : Norm Work Handling :=
  { source := lawSource "čl. 94 st. 3"
    enacted := 20180921
    scope := fun w => w.surplusHours = true
    deontic := .duty fun _ h => h.form ≠ .decision → h.freeTime = true }

/-- The agreement's rules and the form the law orders can be met together in every case. -/
theorem not_genuine_form : ¬ GenuineConflict agreement lawForm := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨.decision, false, true⟩ ⟨⟨fun _ => rfl, fun hn => absurd rfl hn⟩, rfl⟩

/-- Whatever the form of the order was, one treatment of the hours meets both acts. -/
theorem consequences_agree (w : Work) (f : Form) :
    ∃ h : Handling, h.form = f ∧ (∀ p, agreement.deontic = .duty p → p w h) ∧ (∀ p, lawFreeTime.deontic = .duty p → p w h) := by
  refine ⟨⟨f, true, true⟩, rfl, ?_, ?_⟩
  · intro p hp
    cases hp
    exact ⟨fun _ => rfl, fun _ => rfl⟩
  · intro p hp
    cases hp
    exact fun _ => rfl

theorem not_genuine_consequence : ¬ GenuineConflict agreement lawFreeTime := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨.oral, true, true⟩ ⟨⟨fun _ => rfl, fun _ => rfl⟩, fun _ => rfl⟩

/-! ## The readings not followed -/

/-- The agreement if čl. 37 st. 1 tač. a gave pay for all overtime of čl. 8 tač. i, whatever the form of the order. -/
def agreementPaid : Norm Work Handling :=
  { agreement with
    source := agreementSource "čl. 37 st. 1 tač. a"
    deontic := .duty fun _ h => h.pay = true }

theorem not_genuine_if_paid : ¬ GenuineConflict agreementPaid lawFreeTime := by
  intro ⟨_, ⟨_, _, h⟩, _⟩
  exact h ⟨.oral, true, true⟩ ⟨rfl, fun _ => rfl⟩

/-- Čl. 8 tač. i if it were leave to order overtime in any form. -/
def agreementPermission : Norm Work Handling :=
  { source := agreementSource "čl. 8 tač. i"
    enacted := 20260325
    scope := fun _ => True
    deontic := .permission fun _ _ => True }

/-- Then an oral order for an urgent task would be allowed by the agreement and not by the law. The rejection rests on čl. 8 being a definition. -/
theorem genuine_if_permission : GenuineConflict agreementPermission lawForm :=
  ⟨⟨true, true⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    ⟨.oral, false, false⟩, trivial, fun h => Form.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1554
