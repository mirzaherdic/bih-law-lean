import BihLaw.Defects

/-!
# BIH-2316: whoever does not pay a federal administrative fee is to be punished for the tax misdemeanour prescribed in čl. 80 to 94 of the Zakon o Poreznoj upravi, where none is on not paying (FBiH Zakon o federalnim upravnim pristojbama čl. 17a)

FBiH Zakon o federalnim upravnim pristojbama i Tarifi (6/98, 8/00, 45/10, 43/13, 98/17), "F":
* čl. 17a (added by 43/13): 'Lica i organizacije koje ne izvrše plaćanje federalne upravne takse za spise i radnje iz ovog zakona i Tarife bit će kažnjeni za porezni
  prekršaj koji je propisan u čl. od 80. do 94. Zakona o Poreznoj upravi Federacije Bosne i Hercegovine.' It sets no fine of its own.
* čl. 3 st. 2: no fee may be charged that the Tariff does not set; čl. 7 to 9: persons and matters free of it.

FBiH Zakon o Poreznoj upravi (33/02 to 44/22), "ZPU", čl. 80 to 94 in force:
* čl. 80, general: st. 1, a tax misdemeanour is an act 'za koje je predviđena određena kazna'; st. 2, 'Nijedno lice podliježe kazni za porezni prekršaj osim onda kada
  je kazna za taj prekršaj propisana poreznim zakonima ili podzakonskim aktima.' It prescribes no fine.
* čl. 81 registration; 82 informing of accounts; 83 not answering a summons; 84 not filing a return; 85 declaring less than the true obligation; 86 not filing an
  information return; 87 not filing a return for tax withheld; 88 books and records; 89 payment organisations opening accounts; 94 withholding the identification
  number. Čl. 90 to 93: '(brisano)' (44/22). Čl. 94a and 94b (orders and findings of an inspector) are outside the range.

FBiH Zakon o prekršajima (63/14, 19/25) čl. 4: nobody may be punished for an act that is not a misdemeanour by law or for which 'nije propisana vrsta i visina sankcije'.

**Whose duty.** A penal item asks nothing of the offender (MH-908, BIH-1012); it tells the body that punishes what to do ('bit će kažnjeni'). In BIH-1012 that body could
comply, because the item itself printed the fine. Čl. 17a prints none: it has the person punished for an offence prescribed elsewhere, and there is none. **Why no
dead rule:** the condition, not paying the fee, is met every day; the consequence is what cannot be carried out.

**The reading.** 'Za porezni prekršaj koji je propisan u' is read as written: the punishment is for an offence prescribed in the range, so it must be the one the person
committed by not paying. On the reading **not** taken, that čl. 17a itself makes not paying an offence and only borrows a fine from the range, any fine there would do
(`meetable_if_any_fine_may_be_borrowed`); but the fines differ by act and nothing says which one applies, so ZP čl. 4 would still not be met.
-/

namespace BihLaw.Findings.Bih2316

open BihLaw

/-- The acts and omissions a fine can be for. -/
inductive Act where
  | notPaying
  | registration | accountInformation | summonsIgnored | returnNotFiled | underDeclared | informationReturnNotFiled
  | withholdingReturnNotFiled | booksAndRecords | accountOpenedUnlawfully | taxNumberWithheld
  deriving DecidableEq, Repr

/-- The misdemeanours čl. 80 to 94 ZPU prescribe with a fine, by article, as in force since 44/22. -/
def range : List (Nat × Act) :=
  [(81, .registration), (82, .accountInformation), (83, .summonsIgnored), (84, .returnNotFiled), (85, .underDeclared),
   (86, .informationReturnNotFiled), (87, .withholdingReturnNotFiled), (88, .booksAndRecords), (89, .accountOpenedUnlawfully),
   (94, .taxNumberWithheld)]

/-- A person at whose request a federal body acted. -/
structure Payer where
  /-- The body is one the law governs (F čl. 1). -/
  federalBody : Bool
  /-- The Tariff sets a fee for the document or act (F čl. 3 st. 2). -/
  feeInTariff : Bool
  /-- The person or the matter is free of the fee (F čl. 7, 8, 9). -/
  exempt : Bool
  /-- The fee was due and was paid. -/
  paid : Bool
  deriving DecidableEq, Repr

/-- A punishment: the article it is based on and the act it is for. -/
structure Punishment where
  article : Nat
  forAct : Act
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o federalnim upravnim pristojbama i Tarifi federalnih upravnih pristojbi",
    gazette := "Službene novine Federacije BiH 6/98, 8/00, 45/10, 43/13, 98/17", article }

/-- F čl. 17a as a function of the misdemeanours the cited range holds. Conditions: a body the law governs, a fee in the Tariff, not paid. Exceptions: čl. 7, 8, 9.
Compliant: the person is punished for not paying, as an offence the range prescribes (ZPU čl. 80 st. 2: no punishment otherwise). -/
def punish (offences : List (Nat × Act)) : Norm Payer Punishment :=
  { source := src "čl. 17a"
    scope := fun s => s.federalBody = true ∧ s.feeInTariff = true ∧ s.paid = false
    exceptions := [⟨src "čl. 7, 8, 9", fun s => s.exempt = true⟩]
    deontic := .duty fun _ p => p.forAct = .notPaying ∧ (p.article, p.forAct) ∈ offences }

def witness : Payer := { federalBody := true, feeInTariff := true, exempt := false, paid := false }

theorem witness_applies (offences : List (Nat × Act)) : (punish offences).applies witness :=
  ⟨⟨rfl, rfl, rfl⟩, by simp [punish, witness]⟩

/-- No article of the range is on not paying. -/
theorem none_on_not_paying (a : Nat) : (a, Act.notPaying) ∉ range := by
  simp [range]

/-- Witness: a company obtains in 2026 a document of a federal ministry for which the Tariff sets a fee, and does not pay. Čl. 17a has it punished for the misdemeanour
prescribed in čl. 80 to 94 ZPU; none of them is on not paying, so no punishment is the one commanded. -/
theorem defect : ImpossibleDuty (punish range) := by
  refine ⟨witness, witness_applies range, ?_⟩
  intro p ⟨h, hm⟩
  rw [h] at hm
  exact none_on_not_paying p.article hm

/-- Control: had the range an article on not paying, the command could be carried out wherever it governs. -/
theorem meetable_with_an_offence_of_not_paying (a : Nat) : ¬ ImpossibleDuty (punish ((a, .notPaying) :: range)) :=
  not_impossibleDuty_of_meetable (n := punish ((a, .notPaying) :: range)) rfl fun _ _ => ⟨⟨a, .notPaying⟩, rfl, List.mem_cons_self ..⟩

/-- Čl. 17a on the reading **not** taken: not paying is itself the offence, and any fine of the range may be borrowed for it. -/
def punishByBorrowing : Norm Payer Punishment :=
  { punish range with deontic := .duty fun _ p => p.forAct = .notPaying ∧ ∃ act, (p.article, act) ∈ range }

/-- On that reading the command could be carried out, with the fine of čl. 81, say, as well as with any other. -/
theorem meetable_if_any_fine_may_be_borrowed : ¬ ImpossibleDuty punishByBorrowing :=
  not_impossibleDuty_of_meetable (n := punishByBorrowing) rfl
    fun _ _ => ⟨⟨81, .notPaying⟩, rfl, .registration, by simp [range]⟩

end BihLaw.Findings.Bih2316
