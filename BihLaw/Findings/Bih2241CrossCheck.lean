import BihLaw.Defeasible

/-!
# BIH-2241, blind cross-check (MH-1948)

Independent second formalization, from the claim and the corpus text only. Čl. 247 st. 1 tač. c (abuse of powers in business) and
čl. 275 (improper allocation of a legal person's funds) both punish the responsible person who spends the company's money on other
things and so leaves its tax unpaid: six months to five years, and a fine or up to three years. The court must keep to the band of
the offence (čl. 49 st. 1). Mitigation (čl. 50, 51) lowers floors only and is not needed.

Who is 'po poreznom zakonodavstvu u Federaciji naročito odgovorna' is read from the Zakon o Poreznoj upravi Federacije Bosne i
Hercegovine (Službene novine Federacije BiH 33/02, 28/04, 57/09, 40/10, 27/12, 7/13, 71/14, 91/15, 44/22): čl. 29 st. 1 makes the
director, and the person 'ovlašteno da raspolaže sredstvima ili odobrava trošenje sredstava', answer for tax the legal person does not
pay over, and čl. 30 st. 1 for its other taxes once they had a payment order and then 'odobrilo trošenje sredstava … u neke druge
svrhe'. These are the acts of čl. 275.
-/

namespace BihLaw.Findings.Bih2241CrossCheck

/-- The sentence for the one offence. A fine added as 'sporedna kazna' (čl. 41 st. 2) changes neither band. -/
inductive Penalty where
  /-- 'novčana kazna' as the main punishment -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- One tax obligation of one legal person, and what one person in it did. -/
structure Situation where
  /-- 'odgovorna osoba u pravnoj osobi' (čl. 2 st. 6: entrusted with applying the law or with managing the property) -/
  responsiblePerson : Bool
  /-- 's ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu' -/
  aimGainForCompany : Bool
  /-- director, or authorised to dispose of or to approve the spending of its funds (Zakon o Poreznoj upravi čl. 29 st. 1) -/
  directorOrApprovesSpending : Bool
  /-- the legal person did not withhold, collect or pay over a tax as it had to (čl. 29 st. 1) -/
  taxNotPaidOver : Bool
  /-- the person had received the payment order and approved the other spending after it (čl. 30 st. 1) -/
  hadPaymentOrder : Bool
  /-- the obligation is laid down by law -/
  chargeLaidDownByLaw : Bool
  /-- approved the use of the legal person's funds 'u druge svrhe, a ne za plaćanje porezne obaveze' -/
  approvedOtherUse : Bool
  /-- 'time prouzrokovana nesposobnost pravne osobe za blagovremeno podmirenje porezne obaveze' -/
  causedInability : Bool
  /-- the due obligation is not paid, by the person's intent -/
  withheld : Bool
  /-- the gain obtained, in KM -/
  gain : Nat

/-- 'po poreznom zakonodavstvu u Federaciji naročito odgovorna za porezne obaveze pravne osobe' (Zakon o Poreznoj upravi čl. 29, 30). -/
def SpeciallyResponsible (s : Situation) : Prop :=
  s.directorOrApprovesSpending = true ∧ (s.taxNotPaidOver = true ∨ s.hadPaymentOrder = true)

/-- Čl. 247 st. 1: 'kaznom zatvora od šest mjeseci do pet godina'. -/
def AbuseBand : Penalty → Prop
  | .fine => False
  | .prison m => 6 ≤ m ∧ m ≤ 60

/-- Čl. 247 st. 1 tač. c: 'Odgovorna osoba u pravnoj osobi koja s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu
… uskrati plaćanje poreznih i drugih fiskalnih obaveza utvrđenih zakonom'. No lowest amount and no particular way of withholding.
A gain over 200.000 KM falls under st. 2, with its own band. -/
def abuse : Norm Situation Penalty where
  source := kz "čl. 247 st. 1 tač. c, čl. 49 st. 1"
  scope s := s.responsiblePerson = true ∧ s.aimGainForCompany = true ∧ s.withheld = true ∧ s.chargeLaidDownByLaw = true
  exceptions := [{ source := kz "čl. 247 st. 2", holds := fun s => 200000 < s.gain }]
  deontic := .permission fun _ p => AbuseBand p

/-- Čl. 275: 'novčanom kaznom ili kaznom zatvora do tri godine'. -/
def AllocationBand : Penalty → Prop
  | .fine => True
  | .prison m => m ≤ 36

/-- Čl. 275: 'Odgovorna osoba u pravnoj osobi koja je po poreznom zakonodavstvu u Federaciji naročito odgovorna za porezne obaveze
pravne osobe, a koja je odobrila izdvajanje sredstava pravne osobe u druge svrhe, a ne za plaćanje porezne obaveze pravne osobe, pa je
time prouzrokovana nesposobnost pravne osobe za blagovremeno podmirenje porezne obaveze'. No aim of gain is named. -/
def allocation : Norm Situation Penalty where
  source := kz "čl. 275, čl. 49 st. 1"
  scope s := s.responsiblePerson = true ∧ SpeciallyResponsible s ∧ s.approvedOtherUse = true ∧ s.causedInability = true
  deontic := .duty fun _ p => AllocationBand p

/-- The director of a company receives the order to pay its profit tax. So that the company keeps the use of the money, they spend all
of it on goods for the company, which then cannot pay the tax, as they intended. -/
def witness : Situation :=
  { responsiblePerson := true, aimGainForCompany := true, directorOrApprovesSpending := true, taxNotPaidOver := false
    hadPaymentOrder := true, chargeLaidDownByLaw := true, approvedOtherUse := true, causedInability := true
    withheld := true, gain := 60000 }

/-- Only čl. 247: the money lies on the account and the tax is not paid. -/
def moneyKept : Situation := { witness with approvedOtherUse := false, causedInability := false }

/-- Only čl. 275: the money goes to a friend of the director, with no aim of gain for the company. -/
def givenAway : Situation := { witness with aimGainForCompany := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled abuse allocation ∧ ¬ Settled allocation abuse :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := moneyKept)
      (by simp [abuse, SpeciallyResponsible, moneyKept, witness]) (by simp [allocation, SpeciallyResponsible, moneyKept, witness]))
    (not_moreSpecific_of (t := givenAway)
      (by simp [allocation, SpeciallyResponsible, givenAway, witness]) (by simp [abuse, SpeciallyResponsible, givenAway, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director withholds a tax laid down by law for the company's unlawful gain (čl. 247 st. 1 tač. c), and does it by approving
another use of the money that leaves the company unable to pay in time (čl. 275). A sentence of four years lies in the band of
čl. 247 st. 1 and above the ceiling of čl. 275. -/
theorem conflict : GenuineConflict abuse allocation := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 48, ?_, ?_⟩, unsettled⟩
  · simp [abuse, SpeciallyResponsible, witness]
  · simp [abuse, witness]
  · simp [allocation, SpeciallyResponsible, witness]
  · simp [allocation, witness]
  · simp [AbuseBand, AllocationBand]
  · simp [AbuseBand, AllocationBand]

/-- Control: were the one act two offences ('više krivičnih djela', čl. 54 st. 1), the court would fix a sentence for each in
its own band, and a pair of sentences honours both. The finding rests on their being one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Penalty, AbuseBand a ∧ AllocationBand b :=
  ⟨.prison 48, .fine, by simp [AbuseBand], by simp [AllocationBand]⟩

end BihLaw.Findings.Bih2241CrossCheck
