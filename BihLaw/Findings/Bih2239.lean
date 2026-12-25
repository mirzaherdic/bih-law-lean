import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2239: a company's representative deceives a bank and gets a loan of over 50 000 KM that is lost: one to ten years (čl. 251 st. 3) vs two to ten (čl. 268 st. 3)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1611.

The law: 'Ko kao zastupnik ili predstavnik pravne osobe s ciljem pribavljanja protupravne imovinske koristi toj ili drugoj pravnoj osobi, upotrebom
nenaplativih akceptnih naloga, čekova za koje zna da nemaju pokriće ili na drugi način dovede nekoga u zabludu ili ga održava u zabludi i time ga
navede da na štetu svoje ili tuđe imovine što učini ili ne učini …' (čl. 251 st. 1); over 10 000 KM of gain or damage one to eight years (st. 2);
'Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist ili je prouzrokovana šteta koja prelazi 50.000 KM, učinitelj će se
kazniti kaznom zatvora od jedne do deset godina.' (st. 3). 'Ko s ciljem da za sebe ili drugog pribavi kredit, … davatelju kredita … dade neistinite
ili nepotpune podatke o imovinskom stanju ili druge podatke značajne za dobijanje kredita …' (čl. 268 st. 1); a loan over 10 000 KM one to five years
(st. 2); 'Ako je krivičnim djelom iz stava 1. ovog člana pribavljen kredit … u vrijednosti koja prelazi 50.000 KM, učinitelj će se kazniti kaznom
zatvora od dvije do deset godina.' (st. 3). The schedule `fbih-kz-268` found the pair.

Modelling choices.
* Situation: one deception by false data, with three separate amounts: the loan obtained (čl. 268), the unlawful gain and the damage (čl. 251). Čl. 268
  also takes subsidies and other benefits; here a benefit is always a loan.
* Is the loan the gain or the damage in its full amount? The finding does not need it. Čl. 251 st. 3 asks for a gain 'ili' a damage over 50 000 KM, and
  the witness is a loan the company cannot repay: the lender loses the 60 000 KM, so the damage alone exceeds the amount. Where the loan is repaid there may be no
  damage, and then čl. 251 st. 3 may not apply; that case is not claimed (`repaid_loan_outside_251_3`).
* The paragraph for the higher amount takes the case from the lower one of its article: st. 3 is written as an exception of st. 2.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: čl. 51 st. 1 tač. c brings
  the floor of two years down to six months and tač. d the one of one year to three. The field `mitigated` carries it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person deceives
  the same lender by the same data about the same loan, and the harm is the money lent. Čl. 268 names nothing in this act that čl. 251 leaves out.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do); the conditions cross, so specialis does not order them either.
-/

namespace BihLaw.Findings.Bih2239

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- One deception by false data. Amounts in KM. -/
structure Case where
  /-- The offender acts as agent or representative of a legal person, for an unlawful gain of that or another legal person (čl. 251 st. 1). -/
  representativeForGain : Bool
  /-- The deceived person was led to act to the harm of their own or another's property (čl. 251 st. 1). -/
  ledToHarm : Bool
  /-- The false data were given to a lender, to obtain a loan (čl. 268 st. 1). -/
  dataForLoan : Bool
  /-- The loan obtained (čl. 268 st. 2, 3). -/
  loan : Nat
  /-- The unlawful property gain obtained (čl. 251 st. 2, 3). -/
  gain : Nat
  /-- The damage caused (čl. 251 st. 2, 3). -/
  damage : Nat
  /-- The court finds particularly mitigating circumstances (čl. 50). -/
  mitigated : Bool
  deriving Repr

/-- The offence of čl. 251 st. 1 with a gain or damage over `x`. -/
def FraudOver (x : Nat) (s : Case) : Prop :=
  s.representativeForGain = true ∧ s.ledToHarm = true ∧ (x < s.gain ∨ x < s.damage)

/-- The offence of čl. 268 st. 1 with a loan over `x`. -/
def LoanOver (x : Nat) (s : Case) : Prop := s.dataForLoan = true ∧ x < s.loan

/-- Čl. 251 st. 3 with st. 1, quoted above. The court may impose one to ten years. -/
def fraud3 : Norm Case Punishment :=
  { source := kzSource "čl. 251 st. 1, 3"
    scope := FraudOver 50000
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 268 st. 3 with st. 1, quoted above. The court must stay within two to ten years; with mitigation the floor is six months (čl. 51 st. 1 tač. c). -/
def loan3 : Norm Case Punishment :=
  { source := kzSource "čl. 268 st. 1, 3"
    scope := LoanOver 50000
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 6 else 24) 120 p }

/-- Witness: a director shows a bank false accounts of an insolvent company; the bank lends 60 000 KM and loses them. -/
def witness : Case :=
  { representativeForGain := true, ledToHarm := true, dataForLoan := true, loan := 60000, gain := 0, damage := 60000, mitigated := false }

/-- A supplier deceived with uncovered cheques, no loan: čl. 251 only. -/
def deceivedSupplier : Case := { witness with dataForLoan := false, loan := 0 }

/-- A private person who lies about their income for a loan: čl. 268 only. -/
def privateBorrower : Case := { witness with representativeForGain := false }

theorem collide : Collide fraud3 loan3 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr (by decide)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    .prison 18, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: the director of an insolvent company shows a bank false accounts, for the company's unlawful gain; the bank lends the company
60 000 KM and never sees them again. There are no mitigating circumstances. The director deceived the bank as representative and caused a damage over
50 000 KM (čl. 251 st. 3), and by false data to a lender obtained a loan over 50 000 KM (čl. 268 st. 3). A sentence of 18 months is allowed by the first
and below the floor of the second. One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict fraud3 loan3 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := deceivedSupplier) ⟨rfl, rfl, Or.inr (by decide)⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := privateBorrower) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A loan repaid in full, no gain or damage found: čl. 251 st. 3 does not apply. -/
theorem repaid_loan_outside_251_3 : ¬ fraud3.applies { witness with damage := 0 } := by
  intro h
  rcases h.1.2.2 with h | h <;> exact absurd h (by decide)

/-! ## Between 10 000 and 50 000 KM the order turns round

Čl. 251 st. 2: 'Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist ili je prouzrokovana šteta koja prelazi 10.000 KM, učinitelj će se
kazniti kaznom zatvora od jedne do osam godina.' Čl. 268 st. 2: '… u vrijednosti koja prelazi 10.000 KM, … od jedne do pet godina.' The sentence is above a ceiling,
so mitigation does not matter. -/

/-- Čl. 251 st. 2; over 50 000 KM st. 3 takes its place. -/
def fraud2 : Norm Case Punishment :=
  { source := kzSource "čl. 251 st. 1, 2"
    scope := FraudOver 10000
    exceptions := [{ source := kzSource "čl. 251 st. 3", holds := FraudOver 50000 }]
    deontic := .permission fun _ p => prisonFromTo 12 96 p }

/-- Čl. 268 st. 2; over 50 000 KM st. 3 takes its place. With mitigation the floor is three months (čl. 51 st. 1 tač. d). -/
def loan2 : Norm Case Punishment :=
  { source := kzSource "čl. 268 st. 1, 2"
    scope := LoanOver 10000
    exceptions := [{ source := kzSource "čl. 268 st. 3", holds := LoanOver 50000 }]
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 3 else 12) 60 p }

/-- The same deception with a loan of 40 000 KM. -/
def smallerLoan : Case := { witness with loan := 40000, damage := 40000 }

/-- Seven years are allowed by čl. 251 st. 2 and above the ceiling of čl. 268 st. 2. -/
theorem conflict_smaller_loan : GenuineConflict fraud2 loan2 := by
  refine ⟨smallerLoan, ⟨⟨⟨rfl, rfl, Or.inr (by decide)⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩,
      .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := deceivedSupplier) ⟨rfl, rfl, Or.inr (by decide)⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := privateBorrower) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he h
    cases List.mem_singleton.1 he
    rcases h.2.2 with h | h <;> exact absurd h (by decide)
  · intro e he h
    cases List.mem_singleton.1 he
    exact absurd h.2 (by decide)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 251 st. 3. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 251 st. 3, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := fraud3.source
    scope := fraud3.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 120 f.punishment }

/-- The band of čl. 268 st. 3, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := loan3.source
    scope := loan3.scope
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 6 else 24) 120 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2239
