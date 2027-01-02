import BihLaw.Defeasible

/-!
# BIH-2139, cross-check (MH-3085): a benefit paid without a right and without fault of the person paid

Written from the claim and the articles, before the first module was opened.

* **Canton**: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, Službene novine Kantona Sarajevo 38/14 (official
  consolidated text), 38/16 to 13/25, čl. 13a st. 3: 'Osobe iz stava 1. ovog člana, odnosno osoba koja je preuzimala isplatu novčanih primanja u ime
  korisnika, a na koje korisnik nije imao pravo, dužne su vratiti primljeni iznos, …' St. 1 names the 'korisnik prava iz socijalne zaštite i zaštite porodice
  sa djecom, odnosno staratelj ili punomoćnik korisnika'. No fault, and no limit to a reason.
* **Federation**: law 14/09 čl. 25: 'Lice kojem je isplaćeno novčano primanje prema ovom Zakonu a na koje nije imalo pravo, dužno je vratiti primljeni iznos ako
  je: 1. na osnovu netačnih podataka za koje je znalo ili moralo znati da su netačni, ili je na drugi protivpravni način ostvarilo novčano primanje koje mu …
  ne pripada ili … u većem iznosu …; 2. ostvarilo novčano primanje zato što nije prijavilo nastale promjene …, a znalo je ili moralo znati za te promjene;
  3. primilo novčani iznos veći od iznosa koji mu je određen rješenjem.'

**One situation.** 'Prema ovom Zakonu' is the law of 1999 that 14/09 amends; 14/09 itself gives no benefit. Its čl. 19 st. 1 tač. 1 and čl. 21 give the permanent cash aid,
the care allowance and other material aid; čl. 19 st. 2 leaves the amounts, conditions and procedure to the canton 'ukoliko to nije uređeno ovim zakonom'.
The canton's law carries out these rights (čl. 1: 'na osnovu prava … utvrđenih' by the Federal law), so a permanent aid paid in Sarajevo falls under both.

**The permission is read from the list.** Čl. 25 says when the money is owed back, not that it may otherwise be kept. I read the list as closed: 'ako je' with three numbered cases, two of which ask for what the
person knew or had to know, would say nothing if every sum paid without a right were owed back. Where the Federal legislator wants that, it writes it without a list (law 52/22
čl. 28 st. 1; law 60/23 čl. 48 st. 1). This is an inference: `no_collision_if_silent` is the other reading.

**Priority.** Two legal orders. The canton's law does not give way: its čl. 2 calls in the Federal law only for what it does not regulate. Čl. 19 st. 2 limits what a canton may regulate; it speaks
for the unlawfulness of čl. 13a st. 3 in these cases, and is not a clause of the cantonal norm.
-/

namespace BihLaw.Findings.Bih2139CrossCheck

/-- The benefit paid. -/
inductive Benefit where
  /-- stalna novčana pomoć, novčana naknada za pomoć i njegu, druga materijalna pomoć: Federal law čl. 21, cantonal law čl. 18 to 34 -/
  | socialFederal
  /-- benefits of social protection or of families with children that only the canton gives (e.g. čl. 23, 141) -/
  | cantonalOnly
  deriving DecidableEq

/-- Who received the money. -/
inductive Payee where
  | beneficiary
  | guardian
  | proxy
  /-- another who took over the payment in the beneficiary's name -/
  | collector
  deriving DecidableEq

structure Payment where
  inSarajevo : Bool
  benefit : Benefit
  payee : Payee
  /-- the beneficiary had a right to the sum -/
  hadRight : Bool
  /-- čl. 25 item 1: inaccurate data on which it was obtained -/
  inaccurateData : Bool
  knewDataInaccurate : Bool
  /-- item 1: obtained in another unlawful way -/
  otherUnlawfulWay : Bool
  /-- item 2: obtained because a change was not reported -/
  unreportedChange : Bool
  knewOfChange : Bool
  /-- item 3 -/
  paid : Nat
  setByDecision : Nat

/-- What the person does with the sum received. -/
structure Conduct where
  returned : Nat

/-- The three cases of čl. 25 ('knew' stands for 'znalo ili moralo znati'). -/
def owedBack (s : Payment) : Prop :=
  (s.inaccurateData = true ∧ s.knewDataInaccurate = true ∨ s.otherUnlawfulWay = true) ∨
    (s.unreportedChange = true ∧ s.knewOfChange = true) ∨
    s.setByDecision < s.paid

/-- Čl. 13a st. 3 with st. 1. Every payee of the model is named there, and every benefit. -/
def cantonReturn : Norm Payment Conduct :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law
        act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
        gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
        article := "čl. 13a st. 3" }
    enacted := 20160930
    scope := fun s => s.inSarajevo = true ∧ s.hadRight = false
    deontic := .duty fun s c => c.returned = s.paid }

/-- 14/09 čl. 25 read as a closed list: a person ('lice kojem je isplaćeno', here the beneficiary) paid a benefit of the Federal law without a right, outside the three
cases, owes nothing back and may keep it. -/
def federalKeep : Norm Payment Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law
        act := "Zakon o izmjenama i dopunama Zakona o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"
        gazette := "Službene novine Federacije BiH 14/09"
        article := "čl. 25" }
    enacted := 20090312
    scope := fun s => s.benefit = .socialFederal ∧ s.payee = .beneficiary ∧ s.hadRight = false ∧ ¬ owedBack s
    deontic := .permission fun _ c => c.returned = 0 }

/-- A permanent cash aid of 240 KM granted by a decision of the centre, which counted the household's income wrongly; the data were right, nothing had changed, and the sum paid is the one
the decision set. -/
def witness : Payment :=
  { inSarajevo := true, benefit := .socialFederal, payee := .beneficiary, hadRight := false
    inaccurateData := false, knewDataInaccurate := false, otherUnlawfulWay := false
    unreportedChange := false, knewOfChange := false, paid := 24000, setByDecision := 24000 }

theorem witness_not_owed : ¬ owedBack witness := by
  simp [owedBack, witness]

theorem collide : Collide federalKeep cantonReturn witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, witness_not_owed⟩,
   Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
   ⟨0⟩, rfl, by simp [witness]⟩

/-- **BIH-2139.** The sum was paid without a right, so the canton's law wants all of it back. It is a benefit of the Federal law and none of the three cases of čl. 25 is met, so there it is not
owed back. Two legal orders, and neither law gives way. -/
theorem conflict : GenuineConflict federalKeep cantonReturn :=
  ⟨witness, collide, unsettled_of_order_ne (by simp [federalKeep, cantonReturn]) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- In the three cases the permission is gone and both laws ask for the return. -/
theorem no_collision_if_owed (s : Payment) (h : owedBack s) : ¬ Collide federalKeep cantonReturn s :=
  fun hc => hc.1.1.2.2.2 h

/-- Nor for a benefit only the canton gives. -/
theorem no_collision_if_cantonal (s : Payment) (h : s.benefit = .cantonalOnly) : ¬ Collide federalKeep cantonReturn s := by
  intro hc
  have := hc.1.1.1
  rw [h] at this
  cases this

/-- The reading not taken: čl. 25 only orders the return in its three cases and leaves the others to other rules. -/
def federalReturnOnly : Norm Payment Conduct :=
  { federalKeep with
    scope := fun s => s.benefit = .socialFederal ∧ s.payee = .beneficiary ∧ s.hadRight = false ∧ owedBack s
    deontic := .duty fun s c => c.returned = s.paid }

/-- On that reading nothing collides: the canton would only add cases. -/
theorem no_collision_if_silent : ¬ GenuineConflict federalReturnOnly cantonReturn :=
  fun ⟨s, hc, _⟩ => hc.2.2 ⟨s.paid⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2139CrossCheck
