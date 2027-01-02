import BihLaw.Defects

/-!
# BIH-2133, cross-check (MH-3085): the amount of the care allowance 'za osobe iz prethodnog stava'

Written from the claim and the articles, before the first module was opened. Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i
zaštiti porodice sa djecom, Službene novine Kantona Sarajevo 38/14 (official consolidated text), 38/16 to 13/25, čl. 27:

* st. 1: 'Osobe iz člana 26. stav 1. Federalnog zakona ostvaruju pravo na novčanu naknadu za pomoć i njegu od strane druge osobe, pod
  uvjetom da im ukupni prihodi po članu domaćinstva … mjesečno ne prelazi iznos 40% prosječne plaće.'
* st. 2 (38/16 čl. 8, which replaced a paragraph on who establishes the need): 'Pravo na novčanu naknadu za pomoć i njegu od strane druge
  osobe ne mogu ostvariti osobe koje su smještene u ustanove socijalne zaštite.'
* st. 3: 'Za osobe iz prethodnog stava visina novčane naknade utvrđuje se u iznosu 15% prosječne plaće.'

Federal law (36/99 … 16/23) čl. 26 st. 1: persons over 65, 'stara i nemoćna lica', who need help because of lasting changes in their health.

**The reading.** 'Prethodni stav' is the paragraph just before, st. 2; the paragraphs carry no numbers and the act also writes 'stav 1. ovog člana'
when it means another. 'Visina novčane naknade' is the amount of an allowance the person has: an amount is fixed for a right, and st. 3 gives none.

**'Ostvariti'** covers having the right as well as acquiring it: čl. 13 st. 6 speaks of 'dalje ostvarivanje prava' and ends the right when the
conditions are gone. So someone placed after the allowance was granted does not keep it (`live_if_only_acquiring` is the other reading).
-/

namespace BihLaw.Findings.Bih2133CrossCheck

/-- A person in a given month. Amounts are in fening. -/
structure Person where
  /-- over 65 (Federal law čl. 26 st. 1) -/
  over65 : Bool
  /-- old and infirm, in need of another's care because of lasting changes in health (the same) -/
  needsCare : Bool
  /-- income per member of the household, without that of čl. 9 tač. 6 -/
  income : Nat
  /-- the average pay of čl. 13 -/
  averagePay : Nat
  /-- placed in an institution of social protection this month -/
  placed : Bool
  /-- the allowance was granted before the placement -/
  grantedBefore : Bool

/-- Čl. 27 st. 1. -/
def par1 (s : Person) : Prop :=
  s.over65 = true ∧ s.needsCare = true ∧ 100 * s.income ≤ 40 * s.averagePay

/-- The persons st. 2 names. -/
def par2 (s : Person) : Prop := s.placed = true

/-- The right to the allowance: st. 1, without those st. 2 shuts out. -/
def HasAllowance (s : Person) : Prop := par1 s ∧ ¬ par2 s

def source : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
    article := "čl. 27 st. 3" }

/-- Čl. 27 st. 3, given the persons its reference names and who has an allowance. Content: the allowance is 15 % of the average pay. -/
def amount (referred has : Person → Prop) : Norm Person Nat :=
  { source := source
    scope := fun s => referred s ∧ has s
    deontic := .duty fun s paid => 100 * paid = 15 * s.averagePay }

/-- **BIH-2133.** Nobody is a person of st. 2 and has an allowance whose amount could be fixed. -/
theorem defect : DeadRule (amount par2 HasAllowance) :=
  fun _ h => h.2.2 h.1

/-- An old and infirm person at home, income 200 KM, average pay 800 KM. -/
def atHome : Person := ⟨true, true, 20000, 80000, false, false⟩

/-- Control: were the reference to st. 1, the rule would live. So the reference is what kills it. -/
theorem live_if_first_paragraph : ¬ DeadRule (amount par1 HasAllowance) :=
  not_deadRule_of_scope (s := atHome) ⟨⟨rfl, rfl, by decide⟩, ⟨rfl, rfl, by decide⟩, by simp [par2, atHome]⟩

/-- Reading not taken: st. 2 only stops a placed person from acquiring the right, and one granted before goes on. -/
def HasIfOnlyAcquiring (s : Person) : Prop := par1 s ∧ (par2 s → s.grantedBefore = true)

/-- Control: on that reading the rule would fix the amount for those alone who were placed after the grant. -/
theorem live_if_only_acquiring : ¬ DeadRule (amount par2 HasIfOnlyAcquiring) :=
  not_deadRule_of_scope (s := ⟨true, true, 20000, 80000, true, true⟩) ⟨rfl, ⟨rfl, rfl, by decide⟩, fun _ => rfl⟩

/-- The persons st. 1 entitles are left without an amount by st. 3. -/
theorem entitled_not_reached (s : Person) (h : HasAllowance s) : ¬ (amount par2 HasAllowance).scope s :=
  fun hs => h.2 hs.1

end BihLaw.Findings.Bih2133CrossCheck
