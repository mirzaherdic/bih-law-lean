import BihLaw.Defeasible

/-!
# BIH-4301: monthly allowance paid without a right: return of the whole amount (čl. 40 st. 15) vs at most the last three years (čl. 52 st. 1, 2), Unsko-sanski kanton

Law: Zakon o dopunskim pravima branilaca i članova njihovih porodica (Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23,
15/25, 13/26), consolidated by the project, not an official text. Formalized in MH-3740.

Proved on a reading the text leaves open. Both articles stood in 31/20. The theorem compares the amounts for a person who owes a return under both
articles; the authority's own error (čl. 52 st. 4), from which the finding started, needs a further reading and is `genuine_by_error`.

The readings, each a control:
* Čl. 40 st. 15, which repeats the first words of čl. 52 st. 1, states the principle and čl. 52 says how it is carried out: nothing collides
  (`no_collision_if_principle`).
* Čl. 52 for the allowance alone is narrower, by its grounds, and prevails (`settled_if_cap_for_allowance`).
* Čl. 52 as one rule on every undue payment of the law: čl. 40 st. 15 is narrower and prevails (`settled_if_art52_on_all`).
* For the error: if čl. 52 st. 4 only adds a debtor, nothing collides (`no_collision_if_second_debtor`).
No words choose between them.
-/

namespace BihLaw.Findings.Bih4301

/-- A provision of the cantonal law on the supplementary rights of veterans. -/
def lawSrc (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica",
    gazette := "Službeni glasnik Unsko-sanskog kantona 31/20, 9/23, 27/23, 15/25, 13/26", article }

inductive Benefit where
  /-- 'mjesečna novčana naknada' of čl. 40 -/
  | allowance
  | other
  deriving DecidableEq, Repr

/-- A cash benefit of this law paid to someone who had no right to it. Amounts in KM. -/
structure Payment where
  benefit : Benefit
  /-- All that was paid. -/
  total : Nat
  /-- What was paid in the three years before the last payment. -/
  lastThreeYears : Nat
  /-- A ground of čl. 52 st. 1: data known to be wrong, a change not reported, or more than the decision set. -/
  ground : Bool
  /-- 'greška organa koji je vodio postupak' (čl. 52 st. 4) -/
  authorityError : Bool
  deriving Repr

/-- What is paid back, by whom, in KM. -/
structure Repayment where
  byRecipient : Nat
  byAuthority : Nat
  deriving Repr

/-- Čl. 40 st. 15: "Lice kome je isplaćeno novčano primanje prema ovom članu, a za koje nije imao pravo, dužano je vratiti primljeni iznos." -/
def fullReturn (es : List (Exception Payment)) : Norm Payment Repayment :=
  { source := lawSrc "čl. 40 st. 15", scope := fun s => s.benefit = .allowance, exceptions := es
    deontic := .duty fun s c => c.byRecipient = s.total }

/-- Čl. 52 st. 1: "Lice kome je isplaćeno novčano primanje prema ovom Zakonu, na koje nije imalo pravo, dužno je vratiti primljeni iznos: a) ako je na
osnovu netačnih podataka za koje je znalo ili je moralo znati da su netačni …"; st. 2: "Lice iz stava (1) ovog člana dužno je vratiti novčano
primanje …, a najviše u iznosu primljenom za posljednje tri godine računajući od posljednje isplate …" -/
def cappedReturn (scope : Payment → Prop) : Norm Payment Repayment :=
  { source := lawSrc "čl. 52 st. 1 i 2", scope, deontic := .duty fun s c => c.byRecipient = s.lastThreeYears }

def OnGround (s : Payment) : Prop := s.ground = true

/-- 200 KM a month for 60 months; 36 of them are the last three years. -/
def witness : Payment := ⟨.allowance, 12000, 7200, true, false⟩

/-- The witness in words: a demobilised veteran with 40 months of service drew 5 KM for each, 200 KM a month, from 2022 to 2026, having given false
data on their income. Čl. 40 st. 15 asks for the 12.000 KM received, čl. 52 st. 2 for at most the 7.200 KM of the last three years. Čl. 40 st. 15 also covers
an allowance paid without any such ground and čl. 52 also every other benefit, so neither is the narrower rule. -/
theorem conflict : GenuineConflict (fullReturn []) (cappedReturn OnGround) :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => absurd (Eq.trans (Eq.symm h.1) h.2) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.allowance, 12000, 7200, false, true⟩) rfl (by intro h; cases h))
      (not_moreSpecific_of (t := ⟨.other, 12000, 7200, true, false⟩) rfl (by intro h; cases h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The authority's own error -/

/-- Čl. 52 st. 4: "Ukoliko je nepravilna isplata nastala kao posljedica greške organa koji je vodio postupak, isti organ je dužan nadoknaditi
nepravilno isplaćena sredstva." `content` says what this leaves to the recipient. -/
def authorityPays (content : Payment → Repayment → Prop) : Norm Payment Repayment :=
  { source := lawSrc "čl. 52 st. 4", scope := fun s => s.authorityError = true
    deontic := .duty fun s c => c.byAuthority = s.total ∧ content s c }

/-- If the authority pays in the recipient's place, the two collide for an allowance granted because the office miscounted the months of service. -/
theorem genuine_by_error : GenuineConflict (fullReturn []) (authorityPays fun _ c => c.byRecipient = 0) :=
  ⟨⟨.allowance, 12000, 7200, false, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => absurd (Eq.trans (Eq.symm h.1) h.2.2) (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := witness) rfl (by intro h; cases h))
      (not_moreSpecific_of (t := ⟨.other, 12000, 7200, false, true⟩) rfl (by intro h; cases h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- If it only adds a debtor, both can be met. -/
theorem no_collision_if_second_debtor (s : Payment) :
    ¬ Collide (fullReturn []) (authorityPays fun _ _ => True) s :=
  fun h => h.2.2 ⟨s.total, s.total⟩ ⟨rfl, rfl, trivial⟩

/-! ## Controls -/

/-- Where everything was paid within three years, both ask for the same. -/
theorem no_collision_within_three_years (s : Payment) (h : s.lastThreeYears = s.total) :
    ¬ Collide (fullReturn []) (cappedReturn OnGround) s :=
  fun hc => hc.2.2 ⟨s.total, 0⟩ ⟨rfl, Eq.symm h⟩

/-- Čl. 52 as the article that carries out the principle of čl. 40 st. 15. -/
def carriedOut : Exception Payment := { source := lawSrc "čl. 52", holds := OnGround }

theorem no_collision_if_principle (s : Payment) : ¬ Collide (fullReturn [carriedOut]) (cappedReturn OnGround) s :=
  fun hc => hc.1.2 carriedOut (List.Mem.head _) hc.2.1.1

/-- Čl. 52 compared for the allowance alone is narrower, by its grounds. -/
theorem settled_if_cap_for_allowance :
    Settled (cappedReturn fun s => s.benefit = .allowance ∧ OnGround s) (fullReturn []) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, ⟨.allowance, 12000, 7200, false, true⟩, rfl, fun h => absurd h.2 (by intro h; cases h)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 52 as one rule on all undue payments: on a ground at most three years, otherwise nothing from the recipient. -/
def art52Whole : Norm Payment Repayment :=
  { source := lawSrc "čl. 52", scope := fun _ => True
    deontic := .duty fun s c => c.byRecipient = if s.ground then s.lastThreeYears else 0 }

theorem settled_if_art52_on_all : Settled (fullReturn []) art52Whole :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨.other, 12000, 7200, true, false⟩, trivial, by intro h; cases h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4301
