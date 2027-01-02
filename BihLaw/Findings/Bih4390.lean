import BihLaw.Defeasible

/-!
# BIH-4390: returning a permanent allowance paid without a right, with no fault of the beneficiary and no breach by the centre, Tuzlanski kanton

Formalized in MH-3752, on the reading of BIH-2139 (Kanton Sarajevo, certified).

* "14/09": the FBiH law amending the law on the basics of social protection (Službene novine Federacije BiH 14/09), its own čl. 25: 'Lice kojem je isplaćeno novčano primanje
  prema ovom Zakonu a na koje nije imalo pravo, dužno je vratiti primljeni iznos ako je: 1. na osnovu netačnih podataka za koje je znalo ili moralo znati da su netačni, ili je na
  drugi protivpravni način ostvarilo novčano primanje koje mu, prema ovom Zakonu, ne pripada ili je ostvarilo novčano primanje u većem iznosu nego što mu
  pripada; 2. ostvarilo novčano primanje zato što nije prijavilo nastale promjene …, a znalo je ili moralo znati za te promjene; 3. primilo novčani iznos veći od iznosa koji mu
  je određen rješenjem.'
* "KZ": Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Tuzlanskog kantona 18/23, 7/24) čl. 102 st. 1: 'Lice odnosno domaćinstvo
  kojem su isplaćena primanja na koja nije imalo pravo po ovom zakonu ili mu nije pripadala u tom obimu, dužno je vratiti primljeni iznos, odnosno razliku'. St. 3: where the
  centre's unlawful procedure caused the payment and the beneficiary did not know or have to know, the centre returns it.
* KZ čl. 11: the permanent allowance is exercised 'na način i pod uslovima utvrđenim Federalnim zakonom i ovim zakonom'.

**The reading of čl. 25: a closed list.** It has no 'samo'. It starts from every benefit paid without a right and then asks for one of three cases; if all had to be returned, the cases, and the
knowledge items 1 and 2 ask for, would say nothing. Where the Federation wants everything back it writes no cases (60/23 čl. 48 st. 1, 52/22 čl. 28 st. 1). If čl. 25 only ordered the
return in its cases, nothing would collide (`no_collision_if_not_closed`).

**KZ st. 3** is an exception of st. 1, so the conflict is narrower than in Kanton Sarajevo: it needs a payment without the centre's breach.

**KZ čl. 11** sends to both laws at once and so does not choose between them; if it gave way to the federal rule on the return, nothing would collide (`no_collision_if_reference`).

**Priority.** Two legal orders and no clause by which one yields. The canton regulates what is 'ukoliko to nije uređeno ovim zakonom' (36/99 čl. 19 st. 2): that says which norm to apply and does not
settle the pair.
-/

namespace BihLaw.Findings.Bih4390

open BihLaw

/-- A monthly benefit paid in Tuzlanski kanton to the beneficiary. Money in fening. -/
structure Payment where
  /-- a right of the federal law of 1999 as amended by 14/09, not one only the canton gives (its čl. 19 st. 3) -/
  underFederalLaw : Bool
  received : Nat
  /-- what the law gives the person for that month; 0 without a right -/
  belongs : Nat
  /-- what the decision under which it was paid set -/
  setByDecision : Nat
  /-- 14/09 čl. 25 item 1: wrong data the person knew or had to know were wrong -/
  knowinglyWrongData : Bool
  /-- item 1: another unlawful way -/
  otherUnlawfulWay : Bool
  /-- item 2: a change the person knew or had to know of was not reported -/
  knownChangeNotReported : Bool
  /-- KZ čl. 102 st. 3: paid because of the centre's unlawful procedure -/
  centreUnlawful : Bool
  /-- KZ čl. 102 st. 3: the beneficiary knew, and had to know -/
  knew : Bool
  hadToKnow : Bool

inductive Act where
  | giveBack
  | keep
  deriving DecidableEq, Repr

def Undue (p : Payment) : Prop := p.belongs < p.received

/-- The three cases of 14/09 čl. 25. The last words of item 1 are written as standing alone, as in BIH-2139: the reading that makes more persons return. They concern a person to
whom some amount belongs. -/
def ReturnCase (p : Payment) : Prop :=
  p.knowinglyWrongData = true ∨ p.otherUnlawfulWay = true ∨ (0 < p.belongs ∧ p.belongs < p.received) ∨
    p.knownChangeNotReported = true ∨ p.setByDecision < p.received

def federal : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o izmjenama i dopunama Zakona o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
    gazette := "Službene novine Federacije BiH 14/09", article := "čl. 25" }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

/-- 14/09 čl. 25 (quoted above), what the closed list says of the other cases: the money may be kept. Conditions: a benefit of the federal law, paid without a right, none
of the three cases. -/
def mayKeep : Norm Payment Act :=
  { source := federal
    scope := fun p => p.underFederalLaw = true ∧ Undue p ∧ ¬ ReturnCase p
    deontic := .permission fun _ a => a = .keep }

/-- 14/09 čl. 25 in its own words: a duty to return in the three cases. -/
def returnInCases : Norm Payment Act :=
  { source := federal
    scope := fun p => p.underFederalLaw = true ∧ Undue p ∧ ReturnCase p
    deontic := .duty fun _ a => a = .giveBack }

/-- KZ čl. 102 st. 1 (quoted above). Condition: paid without a right, wholly or in part. Exception: st. 3. Compliant: the amount is given back. -/
def returnAlways : Norm Payment Act :=
  { source := cantonal "čl. 102 st. 1"
    scope := Undue
    exceptions := [⟨cantonal "čl. 102 st. 3", fun p => p.centreUnlawful = true ∧ (p.knew = false ∨ p.hadToKnow = false)⟩]
    deontic := .duty fun _ a => a = .giveBack }

/-- A permanent allowance of 200 KM for a month of 2025, as the decision set it. The person gave true data and reported every change. Later a brother able to maintain the person
turns up, of whom neither the person nor the centre, which made every prescribed check, knew. So there was no right. -/
def witness : Payment := ⟨true, 20000, 0, 20000, false, false, false, false, false, false⟩

/-- None of the three federal cases holds, so on the closed list the person may keep the money; the centre broke no rule, so the canton's st. 3 does not help and st. 1 has it
returned. -/
theorem conflict : GenuineConflict mayKeep returnAlways := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by simp [Undue, witness], by simp [ReturnCase, witness]⟩,
      ⟨by simp [returnAlways, Undue, witness], ?_⟩, .keep, rfl, fun h => Act.noConfusion h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h.1

/-- Control, the reading not taken: if čl. 25 only ordered the return in its cases, nobody would be told two things. -/
theorem no_collision_if_not_closed (p : Payment) : ¬ Collide returnInCases returnAlways p :=
  fun ⟨_, _, h⟩ => h .giveBack ⟨rfl, rfl⟩

/-- Control: after the centre's unlawful procedure a beneficiary in good faith returns nothing under either law. -/
theorem no_collision_after_centres_breach (p : Payment) (h : p.centreUnlawful = true) (hk : p.knew = false) : ¬ Collide mayKeep returnAlways p :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h, .inl hk⟩

/-- Control: for a right only the canton gives nothing collides. -/
theorem no_collision_for_cantonal_right (p : Payment) (h : p.underFederalLaw = false) : ¬ Collide mayKeep returnAlways p :=
  fun ⟨ha, _, _⟩ => Bool.noConfusion (h.symm.trans ha.1.1)

/-- Control, a reading not taken: KZ čl. 11 leaves the return of a federal benefit to the federal law. -/
theorem no_collision_if_reference (p : Payment) :
    ¬ Collide mayKeep { returnAlways with exceptions := [⟨cantonal "čl. 11", fun p => p.underFederalLaw = true⟩] } p :=
  fun ⟨ha, hb, _⟩ => hb.2 _ (List.mem_singleton.2 rfl) ha.1.1

end BihLaw.Findings.Bih4390
