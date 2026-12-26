import BihLaw.Defects

/-!
# BIH-2316, cross-check (MH-2151)

Second formalization, written without reading `BihLaw.Findings.Bih2316` or the finding's explanation
(`docs/method/cross-check.md`), from the claim (the finding's `defect`) and the text in `corpus/`.

**The duty.** Zakon o federalnim upravnim pristojbama i Tarifi federalnih upravnih pristojbi čl. 17a: "Lica i organizacije koje ne
izvrše plaćanje federalne upravne takse za spise i radnje iz ovog zakona i Tarife bit će kažnjeni za porezni prekršaj koji je
propisan u čl. od 80. do 94. Zakona o Poreznoj upravi Federacije Bosne i Hercegovine." The payer: čl. 2; when the fee falls due:
čl. 3 and 4; no fee outside the Tariff: čl. 3 st. 2; exemptions: čl. 7, 8, 9.

**The articles it cites** (Zakon o Poreznoj upravi, with 44/22), each with the act it punishes:
čl. 80 general rules, no act and no amount; 81 "prekrši bilo koju proceduru registriranja"; 82 breach of čl. 14, "prilikom davanja
informacija o otvaranju računa"; 83 "ne odazove na uredno uručen poziv"; 84 "ne podnese poreznu prijavu"; 85 "u svojoj prijavi
prijavi poreznu obavezu koja manja od stvarne"; 86 "ne podnese obavijesnu prijavu"; 87 "ne podnese prijavu za porez po odbitku";
88 "ne pridržava procedura za vođenje knjiga i evidencija … i koje ne dostavi … porezne isprave"; 89 a payment organisation opening
accounts; 90 to 93 "(brisano)"; 94 "ne da ili odbije da da svoj identifikacioni broj". None punishes not paying. Čl. 94a and 94b
are outside 'od 80. do 94.' and are on an inspector's order and on čl. 66, not on paying a fee.

**What makes it impossible.** The duty is to punish *for the misdemeanour prescribed there*. Zakon o Poreznoj upravi čl. 80 st. 2:
"Nijedno lice podliježe kazni za porezni prekršaj osim onda kada je kazna za taj prekršaj propisana poreznim zakonima ili
podzakonskim aktima" (printed so; the sense is that nobody is punished without a prescribed penalty). Zakon o prekršajima čl. 4:
nobody may be punished "ako radnja … nije bila zakonom, ili na zakonu osnovanom propisu određena kao prekršaj i za koju … nije
propisana vrsta i visina sankcije". A penalty for not paying the fee thus needs an article of 80 to 94 that covers not paying.

**Reading.** The reference is read as to the articles in force when the fee is not paid: čl. 17a names the law without a gazette
number or a date, and čl. 80 st. 6 and 7 apply the law in force at the time of the act or a milder later one. The situations are
those after 44/22. Čl. 17a could be read as itself making non-payment a misdemeanour, but it sets no kind or amount of penalty,
and čl. 4 asks for both.
-/

namespace BihLaw.Findings.Bih2316CrossCheck

open BihLaw

/-- The act for which a person may be punished. -/
inductive Act where
  | registrationBreach | accountInformationBreach | ignoredSummons | taxReturnNotFiled | taxUnderreported
  | informationReturnNotFiled | withholdingReturnNotFiled | booksNotKept | accountOpenedWrongly
  | identificationNumberRefused
  /-- the federal administrative fee is not paid -/
  | feeNotPaid
  deriving DecidableEq, Repr

/-- The act each article of the Zakon o Poreznoj upravi, as amended by 44/22, makes a misdemeanour with a penalty. -/
def prescribed : Nat → Option Act
  | 81 => some .registrationBreach
  | 82 => some .accountInformationBreach
  | 83 => some .ignoredSummons
  | 84 => some .taxReturnNotFiled
  | 85 => some .taxUnderreported
  | 86 => some .informationReturnNotFiled
  | 87 => some .withholdingReturnNotFiled
  | 88 => some .booksNotKept
  | 89 => some .accountOpenedWrongly
  | 94 => some .identificationNumberRefused
  | _ => none -- 80: general rules; 90 to 93: deleted by 44/22

/-- A person at whose request a federal body acts, after 44/22 entered into force. -/
structure Situation where
  /-- a federal administrative body or a legal person with public powers under čl. 1 acts at the person's request (čl. 2) -/
  requestToFederalBody : Bool
  /-- the fee the Tariff sets, in fening (čl. 3 st. 2) -/
  tariffFee : Nat
  /-- what the person paid, in fening -/
  paid : Nat
  /-- the person is exempt (čl. 7, for the general fees; čl. 9, foreigners by reciprocity) -/
  personExempt : Bool
  /-- no fee is paid for the document or action (čl. 8) -/
  actExempt : Bool
  deriving DecidableEq, Repr

/-- What the authority does: under which article it punishes the person for not paying, `none` if it does not punish. -/
structure Conduct where
  punishedUnder : Option Nat
  deriving DecidableEq, Repr

def feeAct (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o federalnim upravnim pristojbama i Tarifi federalnih upravnih pristojbi"
    gazette := "Službene novine Federacije BiH 6/98, 8/00, 45/10, 43/13, 98/17", article }

/-- Čl. 17a is met when the person is punished under an article from 80 to 94 (čl. 17a) that prescribes a penalty for not
paying (Zakon o Poreznoj upravi čl. 80 st. 2, Zakon o prekršajima čl. 4). -/
def Punished (_ : Situation) (c : Conduct) : Prop :=
  ∃ n, c.punishedUnder = some n ∧ 80 ≤ n ∧ n ≤ 94 ∧ prescribed n = some .feeNotPaid

/-- Čl. 17a: whoever does not pay the fee the Tariff sets is punished; exemptions čl. 7 to 9. -/
def art17a : Norm Situation Conduct where
  source := feeAct "čl. 17a"
  scope s := s.requestToFederalBody = true ∧ s.paid < s.tariffFee
  exceptions :=
    [{ source := feeAct "čl. 7 i 9", holds := fun s => s.personExempt = true },
     { source := feeAct "čl. 8", holds := fun s => s.actExempt = true }]
  deontic := .duty Punished

/-- No article prescribes a penalty for not paying the fee. -/
theorem none_for_not_paying (n : Nat) : prescribed n ≠ some .feeNotPaid := by
  unfold prescribed
  split <;> simp

/-- In 2026 a company, not exempt, obtains a document from a federal ministry for which the Tariff sets a fee (here 5 KM, as Tar. br. 1
for a request) and does not pay it. -/
def witness : Situation :=
  { requestToFederalBody := true, tariffFee := 500, paid := 0, personExempt := false, actExempt := false }

/-- The company must be punished for the misdemeanour prescribed in čl. 80 to 94, and none of them prescribes one for not paying. -/
theorem defect : ImpossibleDuty art17a := by
  refine (impossibleDuty_iff (n := art17a) rfl).2 ⟨witness, ⟨?_, ?_⟩, ?_⟩
  · simp [art17a, witness]
  · simp [art17a, witness]
  · intro c ⟨n, _, _, _, h⟩
    exact none_for_not_paying n h

/-- The duty is impossible in every situation it governs, not only for the witness. -/
theorem impossible_everywhere (s : Situation) (h : art17a.applies s) : ImpossibleDutyAt art17a s :=
  ⟨h, fun _ ⟨n, _, _, _, hn⟩ => none_for_not_paying n hn⟩

end BihLaw.Findings.Bih2316CrossCheck
