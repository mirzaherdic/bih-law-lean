import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3536: a representative of a company deceives a bank and so obtains a loan of up to 10,000 KM for it: one to five years (RS čl. 272a st. 1) vs up to three years (čl. 274 st. 1)

Krivični zakonik Republike Srpske (64/17 to 78/26, composed from the gazettes in corpus/; no official consolidated text). Formalized in MH-2468.

Modelling choices.
* Bands: a range is read as in BIH-0096, a permission to impose any sentence within it and a duty to stay within it. Čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison is three months at the least (čl. 46 st. 1).
* Mitigation (čl. 53, 54) lowers floors only. One act is no continued offence (čl. 57).
* Situation: one deception by false data, for a loan. Čl. 274 also takes investment funds, subsidies and other benefits; here the benefit is a loan. Čl. 274 st. 3 takes amounts over
  10,000 KM (one to five years) and over 50,000 KM (two to ten): an exception of st. 1.
* Is the loan obtained a further harm outside čl. 274 st. 1, which is complete with the false statement? Read: no. St. 3 grades 'djelo iz stava 1' by the amount obtained and
  begins only above 10,000 KM, so the article itself leaves a smaller loan obtained to st. 1.
* Čl. 272a needs harm to property: the witness is a loan that is not repaid. A loan repaid is not claimed.
* 'Velika imovinska korist' and 'znatna šteta' (čl. 272a st. 2: two to ten years) are open terms without an amount. The result does not depend on them: the witness sentence of four years
  lies in the range of st. 1 and in that of st. 2. Both are written in one norm, whose range follows the court's answer.
* Priority: one act; no clause; the conditions cross (a supplier deceived; a private borrower), so specialis does not order them. The same pair of the FBiH code is BIH-2239.
* One offence described twice, or two? Čl. 56 st. 1 has a sentence fixed for each of 'više krivičnih djela' and does not say when one act is several. By the test of
  `docs/method/conflicts.md` ("Two penalty bands for one act") there is one: the same person deceives the same lender by the same data about the same loan, and the harm is the money lent. Were they two, nothing would collide: `no_collision_if_two`.
-/

namespace BihLaw.Findings.Bih3536

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23",
    article }

/-- Conduct: the punishment fixed for the act: prison in months (0: none), and whether a fine is imposed. -/
structure Punishment where
  prison : Nat
  fine : Bool

/-- One deception by false data. -/
structure Case where
  /-- Done in business, for an unlawful gain of the legal person the offender represents, or of another legal person (čl. 272a st. 1). -/
  businessForGain : Bool
  /-- Someone is misled, or kept misled, and so led to act to the harm of their own or another's property (čl. 272a st. 1). -/
  ledToHarm : Bool
  /-- False or incomplete data that matter for a loan are given to the lender, to obtain it for oneself or another (čl. 274 st. 1). -/
  dataForLoan : Bool
  /-- The loan obtained, in KM (čl. 274 st. 3). -/
  loan : Nat

/-- 'Velika imovinska korist' (čl. 272a st. 2). -/
def greatGain : OpenTerm Case :=
  { term := "velika imovinska korist", source := kzSource "čl. 272a st. 2", decidedBy := "the criminal court"
    why := "the code gives no amount" }

/-- 'Znatna šteta' (čl. 272a st. 2). -/
def considerableDamage : OpenTerm Case :=
  { term := "znatna šteta", source := kzSource "čl. 272a st. 2", decidedBy := "the criminal court"
    why := "the code gives no amount" }

/-- The graver form of čl. 272a st. 2. -/
def Graver (s : Case) : Prop := greatGain.Holds s ∨ considerableDamage.Holds s

/-- Čl. 272a st. 1: 'Ko u privrednom poslovanju u namjeri pribavljanja protivpravne imovinske koristi pravnom licu koje zastupa ili nekom drugom pravnom licu, lažnim prikazivanjem ili
prikrivanjem činjenica, dovede nekoga u zabludu ili ga održava u zabludi i time ga navede da na štetu svoje ili tuđe imovine nešto učini ili ne učini, kazniće se kaznom zatvora od jedne
do pet godina i novčanom kaznom.' St. 2, for a great gain or considerable damage: 'od dvije do deset godina i novčanom kaznom'. -/
def fraud : Norm Case Punishment :=
  { source := kzSource "čl. 272a st. 1, 2"
    scope := fun s => s.businessForGain = true ∧ s.ledToHarm = true
    deontic := .permission fun s p => p.fine = true ∧
      (¬ Graver s → 12 ≤ p.prison ∧ p.prison ≤ 60) ∧ (Graver s → 24 ≤ p.prison ∧ p.prison ≤ 120) }

/-- Čl. 274 st. 1: 'Ko u namjeri da za sebe ili drugog dobije kredit, … davaocu kredita … da neistinite ili nepotpune podatke o imovinskom stanju ili druge podatke značajne za dobijanje
kredita …, kazniće se kaznom zatvora do tri godine i novčanom kaznom.' Exception, st. 3: 'Ko djelom iz stava 1. ovog člana dobije sredstva u iznosu koji prelazi 10.000 KM …'. -/
def loanDeceit : Norm Case Punishment :=
  { source := kzSource "čl. 274 st. 1"
    scope := fun s => s.dataForLoan = true
    exceptions := [{ source := kzSource "čl. 274 st. 3", holds := fun s => 10000 < s.loan }]
    deontic := .duty fun _ p => p.fine = true ∧ 3 ≤ p.prison ∧ p.prison ≤ 36 }

/-- Witness: a director shows a bank false accounts of the company; the bank lends the company 8,000 KM and never gets them back. -/
def witness : Case := { businessForGain := true, ledToHarm := true, dataForLoan := true, loan := 8000 }

/-- A supplier deceived, no loan: čl. 272a only. -/
def deceivedSupplier : Case := { witness with dataForLoan := false, loan := 0 }

/-- A private person who lies about their income for a loan: čl. 274 only. -/
def privateBorrower : Case := { witness with businessForGain := false }

theorem not_excepted : ∀ e ∈ loanDeceit.exceptions, ¬ e.holds witness := by
  intro e he h
  cases List.mem_singleton.1 he
  exact absurd h (by decide)

/-- The witness in words: a director, for the company's unlawful gain, shows a bank false accounts; the bank lends the company 8,000 KM and loses them. That is fraud in business (čl. 272a) and
deception in obtaining a loan not over 10,000 KM (čl. 274 st. 1). Four years of prison with a fine are allowed by the first, whether or not the court holds the damage considerable, and above the
three years of the second. One act, no clause on priority, and each article has cases the other lacks. -/
theorem conflict : GenuineConflict fraud loanDeceit :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨rfl, not_excepted⟩,
      ⟨48, true⟩, ⟨rfl, fun _ => by decide, fun _ => by decide⟩, fun h => absurd h.2.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := deceivedSupplier) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := privateBorrower) rfl (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Above 10,000 KM čl. 274 st. 1 gives way to st. 3; that case is not claimed. -/
theorem larger_loan_outside (s : Case) (h : 10000 < s.loan) : ¬ Collide fraud loanDeceit s :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.2 rfl, h⟩

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno
utvrditi kazne za svako od tih djela …'. -/

/-- A norm bounding only the sentence fixed for its own offence; `own` tells which of the two offences that is. -/
def ifTwo (own : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .duty f => .duty fun s c => c.1 = own → f s c.2
      | .permission p => .permission fun s c => c.1 = own ∧ p s c.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true fraud) (ifTwo false loanDeceit) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3536
