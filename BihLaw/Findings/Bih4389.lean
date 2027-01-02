import BihLaw.Defeasible

/-!
# BIH-4389: who returns the aid for an unemployed mother paid through the centre's unlawful procedure, Tuzlanski kanton

Formalized in MH-3752.

* "KZ": Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Tuzlanskog kantona 18/23, 7/24) čl. 102 st. 1: who was paid what they had no
  right to 'dužno je vratiti primljeni iznos, odnosno razliku'. St. 3: 'Ukoliko su korisniku priznata ili isplaćena primanja na koja nije imao pravo po ovom zakonu
  ili mu ne pripadaju u tom obimu zbog nezakonito provedenog postupka od strane centra za socijalni rad, a za koja korisnik nije znao ili nije bio dužan znati, povrat tog
  iznosa u budžet Kantona obavezan je izvršiti centar za socijalni rad koji je priznao navedena prava.'
* KZ čl. 74 b): the aid is one of the rights 'u smislu Federalnog zakona i ovog zakona'. Čl. 79 st. 1: it 'ostvaruje se na način i pod uslovima utvrđenim Zakonom o
  materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine'.
* "FZ": that law (52/22, 58/24) čl. 28 st. 1: 'Korisnik za kojega nadležni prvostepeni ili drugostepeni organ utvrdi da su mu isplaćena sredstva na koja nije imao pravo po
  ovom zakonu ili mu nisu pripadala u tom obimu, dužan je vratiti primljeni iznos, odnosno razliku između primljenog i stvarno pripadajućeg iznosa.' St. 2: the
  cantonal ministry sues for it. Čl. 29 st. 2: the canton's budget pays the aid.

**The readings taken.**
* KZ st. 3 puts the centre in the place of the beneficiary. It repeats the case of st. 1 and adds the beneficiary's good faith, which would mean nothing if the beneficiary owed the money all
  the same. An inference: if st. 3 only added a second debtor, nothing would collide (`no_collision_if_second_debtor`), unless the amount is due to the budget only once
  (`conflict_if_returned_once`).
* KZ čl. 79 st. 1 does not take in the return. It names the manner and conditions of exercising the right; FZ has the return in another chapter (IV, duties), and KZ čl. 102 st. 3 covers every benefit
  'po ovom zakonu'. In BIH-4391 the same words were read to bring in the amount and the payment of this aid, so the other answer is possible
  (`no_collision_if_reference`).

**Priority.** Two legal orders. FZ čl. 22 st. 3 applies cantonal rules beside the procedure law; it does not make čl. 28 give way.
-/

namespace BihLaw.Findings.Bih4389

open BihLaw

/-- A benefit paid under KZ. Money in fening. -/
structure Payment where
  /-- the aid for an unemployed mother (KZ čl. 79 st. 1, FZ čl. 10 st. 1 b) -/
  motherAid : Bool
  received : Nat
  /-- what the law gave the beneficiary; 0 without a right -/
  belongs : Nat
  /-- paid because the centre conducted the procedure unlawfully -/
  unlawfulProcedure : Bool
  knew : Bool
  hadToKnow : Bool
  /-- the first- or second-instance body established that the money was not due (FZ čl. 28 st. 1) -/
  established : Bool

/-- What is returned to the canton's budget, and by whom. -/
structure Return where
  byBeneficiary : Nat
  byCentre : Nat

def undue (p : Payment) : Nat := p.received - p.belongs

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Tuzlanskog kantona 18/23 – drugi prečišćeni tekst, 7/24", article := article }

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := article }

/-- KZ čl. 102 st. 3 (quoted above). Conditions: an undue amount, the centre's unlawful procedure, and a beneficiary who did not know or did not have to know (the
article's 'ili'). Compliant, on the reading taken: the centre returns the amount in the beneficiary's place. -/
def centreReturns : Norm Payment Return :=
  { source := cantonal "čl. 102 st. 3"
    scope := fun p => 0 < undue p ∧ p.unlawfulProcedure = true ∧ (p.knew = false ∨ p.hadToKnow = false)
    deontic := .duty fun p r => r.byCentre = undue p ∧ r.byBeneficiary = 0 }

/-- FZ čl. 28 st. 1 (quoted above). Conditions: a benefit of FZ, an undue amount, established by the body. Fault plays no part. Compliant: the beneficiary returns
it. -/
def beneficiaryReturns : Norm Payment Return :=
  { source := federal "čl. 28 st. 1"
    scope := fun p => p.motherAid = true ∧ 0 < undue p ∧ p.established = true
    deontic := .duty fun p r => r.byBeneficiary = undue p }

/-- Six months of 550 KM in 2025 to a mother who had no right to the aid. She gave true data; the centre skipped a check it had to make, and she could not know. The
centre has since established that the money was not due. -/
def witness : Payment := ⟨true, 330000, 0, true, false, false, true⟩

/-- The canton has the centre return the 3.300 KM and not the mother; the Federation has the mother return them. -/
theorem conflict : GenuineConflict centreReturns beneficiaryReturns :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, .inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
      fun r ⟨h1, h2⟩ => absurd (h1.2.symm.trans h2) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- KZ čl. 102 st. 3 as only adding the centre as a debtor. -/
def centreAlsoOwes : Norm Payment Return :=
  { centreReturns with deontic := .duty fun p r => r.byCentre = undue p }

/-- Control, the reading not taken: with the centre as a second debtor both can be obeyed, by paying the amount twice. -/
theorem no_collision_if_second_debtor (p : Payment) : ¬ Collide centreAlsoOwes beneficiaryReturns p :=
  fun ⟨_, _, h⟩ => h ⟨undue p, undue p⟩ ⟨rfl, rfl⟩

/-- If the budget may get the amount only once, the two collide on that reading too. -/
theorem conflict_if_returned_once :
    GenuineConflict { centreReturns with deontic := .duty fun p r => r.byCentre = undue p ∧ r.byCentre + r.byBeneficiary = undue p }
      beneficiaryReturns :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, .inl rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩,
      fun r ⟨⟨h1, h2⟩, h3⟩ => by
        have hu : undue witness = 330000 := rfl
        have h3' : r.byBeneficiary = undue witness := h3
        omega⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control, the reading not taken: KZ čl. 79 st. 1 leaves the return of this aid to the federal law too. -/
theorem no_collision_if_reference (p : Payment) :
    ¬ Collide { centreReturns with exceptions := [⟨cantonal "čl. 79 st. 1", fun p => p.motherAid = true⟩] } beneficiaryReturns p :=
  fun ⟨ha, hb, _⟩ => ha.2 _ (List.mem_singleton.2 rfl) hb.1.1

end BihLaw.Findings.Bih4389
