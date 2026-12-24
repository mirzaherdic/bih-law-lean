import BihLaw.Defeasible

/-!
# BIH-0853, cross-check (MH-1155)

Written from the claim and the text in `corpus/` alone. Zakon o policijskim službenicima Kantona Sarajevo
(Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26), čl. 97 st. 2: the length of a police officer's
paid annual leave by length of service. Neighbouring rows both name the year at which they meet.

Readings, stated:

* 'od tri do pet godina' includes both ends. The act marks an exclusive end with another word in the same list
  ('preko 25 godina', tač. i), and no paragraph says to which row a shared year belongs.
* 'utvrđuje se kako slijedi … 21 radni dan' fixes the length: it is neither a floor nor a ceiling (those are in
  st. 1, 'najmanje 20, a najviše 30 radnih dana').
* The Kolektivni ugovor (13/26) čl. 3 st. 3 ('primjenjuje se najpovoljnije pravo') chooses between a right as
  regulated by the labour law, other regulations, collective agreements, the contract and individual acts. Both
  rows here are one provision of one law, and the agreement (čl. 14) has no table of its own to compare. It is
  also below the law, and čl. 93 of the law lets agreements apply only 'ukoliko nije drugačije određeno ovim
  zakonom'. So it is not encoded as an exception or a priority clause.
-/

namespace BihLaw.Findings.Bih0853CrossCheck

open BihLaw

/-- Who the law governs. Čl. 2 st. 1 and 2: officers employed in the Uprava policije and authorised to use police
powers. Čl. 2 st. 3: also officers temporarily transferred to another police body 'u mjeri u kojoj to nije
regulisano drugim zakonima'. Čl. 2a st. 6: 'Na pripadnike pomoćne policije primjenjuju se odredbe ovog zakona.' -/
inductive Person where
  | officer
  | transferredOfficer (regulatedByOtherLaw : Bool)
  | auxiliary
  | other
  deriving DecidableEq, Repr

def Person.Governed : Person → Prop
  | .officer => True
  | .transferredOfficer regulated => regulated = false
  | .auxiliary => True
  | .other => False

/-- 'Radni staž' to the day: completed months, and days beyond the last completed month. -/
structure Service where
  months : Nat
  extraDays : Nat
  deriving DecidableEq, Repr

/-- 'od m …': at least `m` months. -/
def Service.From (t : Service) (m : Nat) : Prop := m ≤ t.months

/-- '… do m': at most `m` months, the last day included. -/
def Service.UpTo (t : Service) (m : Nat) : Prop := t.months < m ∨ (t.months = m ∧ t.extraDays = 0)

/-- One person's leave for one calendar year; `service` is the length of service by which it is determined. -/
structure Leave where
  person : Person
  service : Service

/-- 38/18 was published on 13. 9. 2018 and entered into force on the eighth day after (čl. 134). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o policijskim službenicima Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26"
    article := article }

/-- A row 'za radni staž od … do … godina - N radnih dana' (čl. 97 st. 2): for a governed person whose service is
between the two ends, the leave is `days` working days. The conduct is the number of working days determined. -/
def row (point : String) (lo hi days : Nat) : Norm Leave Nat :=
  { source := src ("čl. 97 st. 2 tač. " ++ point)
    enacted := 20180921
    scope := fun l => l.person.Governed ∧ l.service.From lo ∧ l.service.UpTo hi
    deontic := .duty fun _ n => n = days }

/-- 'a) za radni staž od šest mjeseci do tri godine - 20 radnih dana' -/
def a := row "a" 6 36 20
/-- 'b) za radni staž od tri do pet godina - 21 radni dan' -/
def b := row "b" 36 60 21
/-- 'c) za radni staž od pet do sedam godina - 22 radna dana' -/
def c := row "c" 60 84 22
/-- 'd) za radni staž od sedam do 10 godina - 23 radna dana' -/
def d := row "d" 84 120 23
/-- 'e) za radni staž od 10 do 12 godina - 24 radna dana' -/
def e := row "e" 120 144 24
/-- 'f) za radni staž od 12 do 15 godina - 25 radnih dana' -/
def f := row "f" 144 180 25
/-- 'g) za radni staž od 15 do 20 godina - 27 radnih dana' -/
def g := row "g" 180 240 27
/-- 'h) za radni staž od 20 do 25 godina - 29 radnih dana' -/
def h := row "h" 240 300 29

/-- Two rows sharing the end `m`, with different lengths, are in genuine conflict at exactly `m` months: each row
also covers service the other does not, and nothing in the act orders them. -/
theorem shared_end (p q : String) {lo m hi x y : Nat} (hlo : lo < m) (hhi : m < hi) (hne : x ≠ y) :
    GenuineConflict (row p lo m x) (row q m hi y) := by
  refine ⟨⟨.officer, ⟨m, 0⟩⟩, ⟨?_, ?_, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨trivial, Nat.le_of_lt hlo, Or.inr ⟨rfl, rfl⟩⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨trivial, Nat.le_refl m, Or.inl hhi⟩
  · intro n hn
    exact hne (Eq.trans (Eq.symm hn.1) hn.2)
  · refine unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := ⟨.officer, ⟨lo, 0⟩⟩) ⟨trivial, Nat.le_refl lo, Or.inl hlo⟩ ?_)
      (not_moreSpecific_of (t := ⟨.officer, ⟨hi, 0⟩⟩)
        ⟨trivial, Nat.le_of_lt hhi, Or.inr ⟨rfl, rfl⟩⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    · intro hs
      exact Nat.not_le_of_lt hlo hs.2.1
    · intro hs
      cases hs.2.2 with
      | inl h => exact Nat.lt_asymm h hhi
      | inr h => exact Nat.ne_of_gt hhi h.1

/-- **Witness**: an officer of the Uprava policije whose service is exactly five years (60 months, no further day)
when the leave is determined. 'Od tri do pet godina' gives 21 working days and 'od pet do sedam godina' gives 22;
no single length is both. -/
theorem conflict : GenuineConflict b c := shared_end "b" "c" (by decide) (by decide) (by decide)

/-- The other shared years: 3, 7, 10, 12, 15 and 20. -/
theorem other_shared_years :
    GenuineConflict a b ∧ GenuineConflict c d ∧ GenuineConflict d e ∧ GenuineConflict e f ∧
      GenuineConflict f g ∧ GenuineConflict g h :=
  ⟨shared_end _ _ (by decide) (by decide) (by decide), shared_end _ _ (by decide) (by decide) (by decide),
    shared_end _ _ (by decide) (by decide) (by decide), shared_end _ _ (by decide) (by decide) (by decide),
    shared_end _ _ (by decide) (by decide) (by decide), shared_end _ _ (by decide) (by decide) (by decide)⟩

/-- Control: rows b and c collide at exactly five years and nowhere else. -/
theorem only_at_five_years {l : Leave} (hc : Collide b c l) : l.service = ⟨60, 0⟩ := by
  have h₁ : l.service.UpTo 60 := hc.1.1.2.2
  have h₂ : l.service.From 60 := hc.2.1.1.2.1
  cases h₁ with
  | inl h => exact absurd h (Nat.not_lt_of_le h₂)
  | inr h =>
    cases hs : l.service with
    | mk m x =>
      rw [hs] at h
      cases h.1; cases h.2; rfl

end BihLaw.Findings.Bih0853CrossCheck
