import BihLaw.Defeasible

/-!
# BIH-3490, blind cross-check (MH-2552)

Independent second formalization, from the claim and the corpus text only. Čl. 274 st. 2 (using a loan, subsidy or other benefit for another purpose) and
čl. 248 st. 1 tač. 5 (a responsible person using earmarked funds against their purpose) both punish the manager who spends the company's subsidy on
something else. Čl. 52 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. The witness sentence breaks a
ceiling, so mitigation (čl. 53, 54) does not matter.
-/

namespace BihLaw.Findings.Bih3490CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for one offence: 'kazna zatvora' in full months, and whether a 'novčana kazna' is imposed beside it. A fine
as the only punishment is lawful under neither article. -/
structure Sentence where
  months : Nat
  fine : Bool
  deriving DecidableEq

/-- Prison between two limits. A band that lays down no fine leaves `fine` open, because čl. 44 st. 5 allows one for offences 'iz
koristoljublja'. A missing lower limit is three months (čl. 46 st. 1). -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := lo ≤ p.months ∧ p.months ≤ hi

/-- '… i novčanom kaznom': both punishments. -/
def PrisonAndFine (lo hi : Nat) (p : Sentence) : Prop := Prison lo hi p ∧ p.fine = true

/-- The money used. -/
inductive Funds where
  /-- 'dobijeni kredit, investiciona sredstva, subvenciju ili neku drugu pogodnost', approved for a purpose -/
  | approvedBenefit
  /-- other 'namjenska sredstva', such as money the company's own act or a law sets aside for a purpose -/
  | otherEarmarked
  | free
  deriving DecidableEq

/-- To whom the benefit was approved. -/
inductive Recipient where
  | userThemselves
  /-- the legal person for which the user acts -/
  | legalPersonOfUser
  | nobody
  deriving DecidableEq

/-- One person's use of one sum of money. -/
structure Situation where
  /-- 'odgovorno lice u privrednom društvu ili drugom subjektu privrednog poslovanja' -/
  responsiblePerson : Bool
  funds : Funds
  recipient : Recipient
  /-- the user disposes of the money ('sa kojima raspolaže') -/
  disposes : Bool
  /-- used for another purpose than the one approved or set -/
  otherPurpose : Bool
  /-- 'u namjeri pribavljanja protivpravne imovinske koristi za svoje ili drugo pravno lice' -/
  aimsAtUnlawfulGainOfLegalPerson : Bool

/-- 'znatna imovinska korist' or 'znatna šteta' (čl. 248 st. 2). -/
def considerable : OpenTerm Situation :=
  { term := "znatna imovinska korist … znatna šteta", source := kz "čl. 248 st. 2", decidedBy := "krivični sud"
    why := "The code gives no amounts for čl. 248 st. 2, while čl. 249 st. 2 and čl. 274 st. 3 give amounts." }

/-- Čl. 248: 'od šest mjeseci do pet godina i novčanom kaznom' (st. 1), or 'od jedne do deset godina i novčanom kaznom' where the gain or the
damage is considerable (st. 2). -/
def BusinessBand (s : Situation) (p : Sentence) : Prop :=
  (¬ considerable.Holds s → PrisonAndFine 6 60 p) ∧ (considerable.Holds s → PrisonAndFine 12 120 p)

/-- Čl. 248 st. 1 tač. 5: 'Odgovorno lice u privrednom društvu ili drugom subjektu privrednog poslovanja koje u namjeri pribavljanja
protivpravne imovinske koristi za svoje ili drugo pravno lice: … 5) namjenska sredstva sa kojima raspolaže koristi suprotno njihovoj namjeni'. -/
def earmarkedFunds : Norm Situation Sentence where
  source := kz "čl. 248 st. 1 tač. 5, st. 2, čl. 52 st. 1"
  scope s := s.responsiblePerson = true ∧ s.aimsAtUnlawfulGainOfLegalPerson = true ∧ s.funds ≠ .free ∧ s.disposes = true ∧
    s.otherPurpose = true
  deontic := .permission BusinessBand

/-- Two readings of 'od one koja mu je odobrena' (čl. 274 st. 2). -/
inductive Reading where
  /-- also whoever uses, for a legal person, the benefit approved to it -/
  | alsoForLegalPerson
  /-- only the person to whom the benefit was approved -/
  | recipientOnly
  deriving DecidableEq

/-- Čl. 274 st. 2: 'Kaznom iz stava 1. ovoga člana [do tri godine i novčanom kaznom] kazniće se i ko dobijeni kredit, investiciona sredstva,
subvenciju ili neku drugu pogodnost iskoristi za drugu namjenu od one koja mu je odobrena.' No aim is asked for. St. 3 grades only the
offence of st. 1. -/
def misusedBenefit (r : Reading) : Norm Situation Sentence where
  source := kz "čl. 274 st. 1, 2, čl. 52 st. 1"
  scope s := s.funds = .approvedBenefit ∧ s.otherPurpose = true ∧
    (s.recipient = .userThemselves ∨ (r = .alsoForLegalPerson ∧ s.recipient = .legalPersonOfUser))
  deontic := .duty fun _ => PrisonAndFine 3 36

/-- The director of a company spends a subsidy approved to it for new machines on its old debts, so that the company keeps money it has
no right to use so. -/
def witness : Situation :=
  { responsiblePerson := true, funds := .approvedBenefit, recipient := .legalPersonOfUser, disposes := true, otherPurpose := true
    aimsAtUnlawfulGainOfLegalPerson := true }

/-- Only čl. 248: earmarked money that nobody approved as a benefit. -/
def ownReserve : Situation := { witness with funds := .otherEarmarked, recipient := .nobody }

/-- Only čl. 274: a farmer spends their own subsidy on something else. -/
def farmer : Situation :=
  { witness with responsiblePerson := false, recipient := .userThemselves, aimsAtUnlawfulGainOfLegalPerson := false }

/-- The conditions cross on both readings, and no clause on priority orders the two articles. -/
theorem unsettled (r : Reading) :
    ¬ Settled earmarkedFunds (misusedBenefit r) ∧ ¬ Settled (misusedBenefit r) earmarkedFunds :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := ownReserve)
      (by simp [earmarkedFunds, ownReserve, witness]) (by simp [misusedBenefit, ownReserve]))
    (not_moreSpecific_of (t := farmer)
      (by simp [misusedBenefit, farmer, witness]) (by simp [earmarkedFunds, farmer]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The director of `witness` is a responsible person who uses earmarked money of the company against its purpose for the company's unlawful gain
(čl. 248 st. 1 tač. 5), and uses a subsidy for another purpose than the approved one (čl. 274 st. 2). Four years of prison and a fine is
within čl. 248 whether or not the gain is considerable, and above the three years of čl. 274. -/
theorem conflict : GenuineConflict earmarkedFunds (misusedBenefit .alsoForLegalPerson) := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨48, true⟩, ?_, ?_⟩, unsettled _⟩
  · simp [earmarkedFunds, witness]
  · simp [earmarkedFunds]
  · simp [misusedBenefit, witness]
  · simp [misusedBenefit]
  · exact ⟨fun _ => by simp [PrisonAndFine, Prison], fun _ => by simp [PrisonAndFine, Prison]⟩
  · simp [PrisonAndFine, Prison]

/-- Control: if čl. 274 st. 2 reached only the person to whom the benefit was itself approved, the director who spends the company's subsidy would
fall under čl. 248 alone. Then nobody would answer under čl. 274 st. 2 for loans and subsidies of companies, although st. 1 has them in mind
('za sebe ili drugog'). -/
theorem no_collision_if_recipient_only (s : Situation) (h : s.recipient ≠ .userThemselves) :
    ¬ Collide earmarkedFunds (misusedBenefit .recipientOnly) s := by
  intro hc
  rcases hc.2.1.1.2.2 with h' | ⟨h', _⟩
  · exact h h'
  · cases h'

/-- Control: were the one act two offences ('više krivičnih djela', čl. 56 st. 1), each would have its own sentence. -/
theorem no_collision_if_two : ∃ a b : Sentence, BusinessBand witness a ∧ PrisonAndFine 3 36 b :=
  ⟨⟨48, true⟩, ⟨24, true⟩, ⟨fun _ => by simp [PrisonAndFine, Prison], fun _ => by simp [PrisonAndFine, Prison]⟩,
    by simp [PrisonAndFine, Prison]⟩

end BihLaw.Findings.Bih3490CrossCheck
