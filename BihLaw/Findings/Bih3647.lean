import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3647: a company's representative deceives a bank and gets a loan of over 50 000 KM that is lost: one to ten years (čl. 245 st. 3) vs two to ten (čl. 262 st. 3)

Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; the consolidated text with
both later acts applied in corpus/). Formalized in MH-2651. The FBiH twin is BIH-2239; the Brčko text was read on its own.

The law: 'Ko kao zastupnik ili predstavnik pravnog lica, s ciljem pribavljanja protivpravne imovinske koristi tom ili drugom pravnom licu,
upotrebom nenaplativih akceptnih naloga, čekova za koje zna da nemaju pokriće ili na drugi način, dovede nekoga u zabludu ili ga održava u
zabludi i time ga navede da na štetu svoje ili tuđe imovine što učini ili ne učini …' (čl. 245 st. 1); 'Ako je krivičnim djelom iz stava 1
ovoga člana pribavljena imovinska korist ili je prouzrokovana šteta koja prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od jedne do
deset godina.' (st. 3). 'Ko s ciljem da za sebe ili drugoga pribavi kredit, … davaocu kredita … da neistinite ili nepotpune podatke o imovinskom
stanju ili druge podatke značajne za dobijanje kredita …' (čl. 262 st. 1); 'Ako je krivičnim djelom iz stava 1 ovoga člana pribavljen kredit … u
vrijednosti koja prelazi 50.000 KM, učinilac će se kazniti kaznom zatvora od dvije do deset godina.' (st. 3).

Modelling choices.
* Situation: one deception by false data, with three separate amounts: the loan or benefit obtained (čl. 262), the unlawful gain and the
  damage (čl. 245).
* Is the loan the gain in its full amount? The finding does not need it: čl. 245 st. 3 asks for a gain 'ili' a damage over 50 000 KM, and the
  witness is a loan the company cannot repay, so the lender's damage alone exceeds the amount. Where the loan is repaid čl. 245 st. 3 may not
  apply; that case is not claimed (`repaid_loan_outside_245_3`).
* The paragraph for the higher amount takes the case from the lower one of its article: st. 3 is written as an exception of st. 2.
* Conduct: the punishment the court determines for the act. A statutory range bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one range
  is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping ranges would not collide.
* Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* Mitigation (čl. 50, 51 st. 1) brings the floor of two years down to six months (tač. c) and that of one year to three (tač. d). It needs a
  ground (čl. 50); the field `mitigated` carries it and the witness has none.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one
  act is several. The test is in `docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act". Here there is one:
  the same person deceives the same lender by the same data about the same loan, and the harm is the money lent.
  Were they two, each range would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 213, 264
  and 309 do); specialis: the conditions cross (a representative and harm to property; a loan).
-/

namespace BihLaw.Findings.Bih3647

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- One deception by false data. Amounts in KM. -/
structure Case where
  /-- The offender acts as agent or representative of a legal person (čl. 245 st. 1). -/
  representative : Bool
  /-- The aim is an unlawful property gain for that or another legal person (čl. 245 st. 1). -/
  aimsAtCompanyGain : Bool
  /-- By the deception someone is led to act to the harm of their own or another's property (čl. 245 st. 1). -/
  ledToHarm : Bool
  /-- False or incomplete data that matter for the loan or benefit were given to the lender or whoever approves the benefit, to obtain it (čl. 262 st. 1). -/
  dataForLoan : Bool
  /-- The loan or benefit obtained (čl. 262 st. 2, 3). -/
  loan : Nat
  /-- The unlawful property gain obtained (čl. 245 st. 2, 3). -/
  gain : Nat
  /-- The damage caused (čl. 245 st. 2, 3). -/
  damage : Nat
  /-- The court finds particularly mitigating circumstances (čl. 50 tač. b). -/
  mitigated : Bool
  deriving Repr

/-- The offence of čl. 245 st. 1 with a gain or damage over `x`. -/
def FraudOver (x : Nat) (s : Case) : Prop :=
  s.representative = true ∧ s.aimsAtCompanyGain = true ∧ s.ledToHarm = true ∧ (x < s.gain ∨ x < s.damage)

/-- The offence of čl. 262 st. 1 with a loan or benefit over `x`. -/
def LoanOver (x : Nat) (s : Case) : Prop := s.dataForLoan = true ∧ x < s.loan

/-- Čl. 245 st. 3 with st. 1, quoted above. The court may impose one to ten years. -/
def fraud3 : Norm Case Punishment :=
  { source := kzSource "čl. 245 st. 1, 3"
    scope := FraudOver 50000
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

/-- Čl. 262 st. 3 with st. 1, quoted above. The court must stay within two to ten years; with mitigation the floor is six months (čl. 51 st. 1 tač. c). -/
def loan3 : Norm Case Punishment :=
  { source := kzSource "čl. 262 st. 1, 3"
    scope := LoanOver 50000
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 6 else 24) 120 p }

/-- Witness: a director shows a bank false accounts of an insolvent company; the bank lends 60 000 KM and loses them. -/
def witness : Case :=
  { representative := true, aimsAtCompanyGain := true, ledToHarm := true, dataForLoan := true, loan := 60000, gain := 0, damage := 60000, mitigated := false }

/-- A supplier deceived with uncovered cheques, no loan: čl. 245 only. -/
def deceivedSupplier : Case := { witness with dataForLoan := false, loan := 0 }

/-- A private person who lies about their income for a loan: čl. 262 only. -/
def privateBorrower : Case := { witness with representative := false }

theorem collide : Collide fraud3 loan3 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, .inr (by decide)⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩,
    .prison 18, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: the director of an insolvent company shows a bank false accounts, for the company's unlawful gain; the bank lends it
60 000 KM and never sees them again. There are no mitigating circumstances. As representative they deceived the bank and caused a damage over
50 000 KM (čl. 245 st. 3), and by false data to a lender obtained a loan over 50 000 KM (čl. 262 st. 3). A sentence of 18 months is allowed by the
first and below the floor of the second. One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict fraud3 loan3 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := deceivedSupplier) ⟨rfl, rfl, rfl, .inr (by decide)⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := privateBorrower) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- A loan repaid in full, no gain or damage found: čl. 245 st. 3 does not apply. -/
theorem repaid_loan_outside_245_3 : ¬ fraud3.applies { witness with damage := 0 } := by
  intro h
  rcases h.1.2.2.2 with h | h <;> exact absurd h (by decide)

/-! ## Between 10 000 and 50 000 KM the order turns round

Čl. 245 st. 2: '… koja prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do osam godina.' Čl. 262 st. 2: '… u vrijednosti koja
prelazi 10.000 KM, učinilac će se kazniti kaznom zatvora od jedne do pet godina.' The sentence is above a ceiling, so mitigation does not matter. -/

/-- Čl. 245 st. 2; over 50 000 KM st. 3 takes its place. -/
def fraud2 : Norm Case Punishment :=
  { source := kzSource "čl. 245 st. 1, 2"
    scope := FraudOver 10000
    exceptions := [{ source := kzSource "čl. 245 st. 3", holds := FraudOver 50000 }]
    deontic := .permission fun _ p => prisonFromTo 12 96 p }

/-- Čl. 262 st. 2; over 50 000 KM st. 3 takes its place. With mitigation the floor is three months (čl. 51 st. 1 tač. d). -/
def loan2 : Norm Case Punishment :=
  { source := kzSource "čl. 262 st. 1, 2"
    scope := LoanOver 10000
    exceptions := [{ source := kzSource "čl. 262 st. 3", holds := LoanOver 50000 }]
    deontic := .duty fun s p => prisonFromTo (if s.mitigated then 3 else 12) 60 p }

/-- The same deception with a loan of 40 000 KM. -/
def smallerLoan : Case := { witness with loan := 40000, damage := 40000 }

/-- Seven years are allowed by čl. 245 st. 2 and above the ceiling of čl. 262 st. 2. -/
theorem conflict_smaller_loan : GenuineConflict fraud2 loan2 := by
  refine ⟨smallerLoan, ⟨⟨⟨rfl, rfl, rfl, .inr (by decide)⟩, ?_⟩, ⟨⟨rfl, by decide⟩, ?_⟩,
      .prison 84, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := deceivedSupplier) ⟨rfl, rfl, rfl, .inr (by decide)⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := privateBorrower) ⟨rfl, by decide⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · intro e he h
    cases List.mem_singleton.1 he
    rcases h.2.2.2 with h | h <;> exact absurd h (by decide)
  · intro e he h
    cases List.mem_singleton.1 he
    exact absurd h.2 (by decide)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 245 st. 3. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The range of čl. 245 st. 3, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := fraud3.source
    scope := fraud3.scope
    exceptions := fraud3.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 12 120 f.punishment }

/-- The range of čl. 262 st. 3, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := loan3.source
    scope := loan3.scope
    exceptions := loan3.exceptions
    deontic := .duty fun s f => f.first = false → prisonFromTo (if s.mitigated then 6 else 24) 120 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3647
