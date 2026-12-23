import BihLaw.Defects

/-!
# BIH-1012 (rejected): the ZDK police commissioner fined for not adopting the act of čl. 30 is no impossible duty: a penal item sanctions a duty, it does not state one

Rejected in MH-908. What is wrong with the item is recorded as a dead rule, BIH-1632 (`BihLaw/Findings/Bih1632.lean`).

Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 13/17,
4/22, 4/24, 16/25; amendments applied in `corpus/`).

* čl. 33 (part VII, 'KAZNENE ODREDBE', title 'Kazne za prekršaje'): 'Novčanom kaznom u iznosu od 500,00 KM do 2.000,00 KM bit će
  kažnjen za prekršaj policijski komesar ako: … e) ako ne donese pravilnik o plaćama i naknadama (član 30.).'
* čl. 30: 'Vlada Kantona će na prijedlog Ministarstva donijeti uredbu o uslovima, kriterijima i načinu ostvarivanja naknada i
  drugih materijalnih prava utvrđenih ovim zakonom u roku od 60 dana od dana stupanja na snagu ovog zakona.'

**The decision.** The candidate read tač. e as a duty of the commissioner to adopt the act. The act does not write it so. Items
a, b, c and d each cite the article where the duty stands ('(član 7. stav (1))', 'u skladu sa članom 10.', '(član 12.
stav (2))', 'suprotno članu 14. do 29.'), and tač. e does the same: '(član 30.)'. The duties are in those articles; čl. 33 says
who is fined for breaching them. So does the
Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 13: an offence is committed when the offender 'radio ili bio
dužan raditi'; the duty to act comes first. The project reads penal items with the article they cite (BIH-0578, BIH-0625, BIH-0675). So there
are two norms: čl. 30, a duty of the Government, which it could meet (`art30_meetable`), and tač. e, a rule on a fine,
which asks nothing of the commissioner and can be applied wherever its conditions hold (`not_defect`).

`impossible_if_a_duty` keeps the other reading in view: were tač. e itself a duty of the commissioner, no conduct would meet it.
The rejection rests on the reading, not on the possibility of complying.
-/

namespace BihLaw.Findings.Bih1012

/-- Who may adopt an act. -/
inductive Body where
  | government
  | policeCommissioner
  | minister
  deriving Repr, DecidableEq

/-- The adoption of an act on allowances: who adopts it, whether the Ministry proposed it, and the day, counted from the
law's entry into force (8. 12. 2017). -/
structure Adoption where
  adoptedBy : Body
  proposedByMinistry : Bool
  day : Nat
  deriving Repr

/-- What čl. 30 asks for: the Government adopts it, on the Ministry's proposal, within 60 days. -/
def Adoption.isActOfArt30 (a : Adoption) : Prop :=
  a.adoptedBy = .government ∧ a.proposedByMinistry = true ∧ a.day ≤ 60

/-- The situation of a body under the pay law: whether an act of čl. 30 has been adopted. -/
structure Situation where
  body : Body
  adopted : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/17, 4/22, 4/24, 16/25", article }

/-- čl. 30 (quoted above). Conditions encoded: the addressee is the Government. Compliant: the act of čl. 30 is adopted. -/
def art30 : Norm Situation Adoption :=
  { source := src "čl. 30"
    enacted := 20171208
    scope := fun s => s.body = .government
    deontic := .duty fun _ a => a.isActOfArt30 }

/-- čl. 33 tač. e as the rule on a fine it is written as. Conditions encoded, on the words alone, the widest scope: the person
is the police commissioner and the act has not been adopted. Conduct: whether the person is fined ('bit će kažnjen'). -/
def penalItem : Norm Situation Bool :=
  { source := src "čl. 33 tač. e"
    enacted := 20220205
    scope := fun s => s.body = .policeCommissioner ∧ s.adopted = false
    deontic := .duty fun _ fined => fined = true }

/-- The rejection: tač. e, a rule on a fine, is no impossible duty. -/
theorem not_defect : ¬ ImpossibleDuty penalItem :=
  not_impossibleDuty_of_meetable (n := penalItem) rfl fun _ _ => ⟨true, rfl⟩

/-- The duty the item cites is no impossible duty either: the Government could adopt the decree on the 60th day. -/
theorem art30_meetable : ¬ ImpossibleDuty art30 :=
  not_impossibleDuty_of_meetable (n := art30) rfl
    fun _ _ => ⟨⟨.government, true, 60⟩, rfl, rfl, Nat.le_refl 60⟩

/-- The reading not taken: tač. e as a duty of the commissioner to adopt the act of čl. 30 himself. -/
def itemAsDuty : Norm Situation Adoption :=
  { source := src "čl. 33 tač. e"
    enacted := 20220205
    scope := fun s => s.body = .policeCommissioner ∧ s.adopted = false
    deontic := .duty fun s a => a.adoptedBy = s.body ∧ a.isActOfArt30 }

/-- On that reading no conduct complies: what the commissioner adopts is not the Government's decree. -/
theorem impossible_if_a_duty : ImpossibleDuty itemAsDuty :=
  (impossibleDuty_iff (n := itemAsDuty) rfl).2
    ⟨⟨.policeCommissioner, false⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Body.noConfusion (h.1.symm.trans h.2.1)⟩

end BihLaw.Findings.Bih1012
