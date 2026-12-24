import BihLaw.Patterns.Numeric

/-!
# BIH-1308, cross-check (MH-1279)

Second formalization, written without reading `BihLaw.Findings.Bih1308` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1279 and the text in
`corpus/canton-zapadnohercegovacki/zakon-o-drzavnim-sluzbenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj/`.

**The text** (čl. 78, 'Otpremnina u reviziji').

* St. 1: "Službenik u tijelu državne službe kojem, u smislu članka 75. ovog Zakona, prestane radni odnos ima pravo na otpremninu
  u visini njegove neto mjesečne plaće isplaćene u tijelu državne službe u mjesecu koji je prethodio mjesecu u kom je državni
  službenik primio konačnu odluku o prestanku radnog odnosa."
* St. 2: "Otpremnina iz stavka 1. ovog članka, isplaćuje se državnom službeniku za ukupan radni staž osiguranja, a utvrđuje se
  tako da se prosječna plaća iz stavka 1. ovog članka, pomnoži sa koeficijentom, i to za: Radni staž osiguranja Koeficijent
  a) do 5 godina 1,33 b) od 5 do 10 godina 2,00 c) od 10 do 20 godina 2,66 d) preko 20 godina 3,00".
* Čl. 75 st. 1: the revision covers civil servants at the posts of čl. 6 st. 1 employed on the day the law entered into force,
  "ukoliko za iste nije završen postupak revizije"; st. 2: the Agency ends the employment of those "uposleni suprotno Zakonu iz
  stavka 1. ovog članka, ili koji ne ispunjavaju uvjete iz članka 28. ovog Zakona i posebne uvjete"; st. 5: those employed
  contrary to the law keep it until the competition ends and lose it only "ako ne budu primljeni u službu po tom natječaju".
* Čl. 1 st. 1 (bodies of the canton, a city, a municipality), čl. 5 (who is not a civil servant; the police).

**Reading.** 'od 5' and 'od 10' take the figure in. So does 'do': the scale itself shows it, because the last class begins
'preko 20', so exactly twenty years are in 'od 10 do 20' or in no class at all. The same word cannot leave five and ten out.

**What was looked for and not found.** No provision of the law tells which class a boundary belongs to or gives the servant the
more favourable one. Čl. 52 (surplus) fixes another severance on other grounds. Čl. 77 ends the revision within one year of the
law's entry into force: it bounds when the case arises, not which class applies.

**Units.** Insurance service is counted in full months and the days beyond them, so 'exactly five years' is 60 months and no day.
The coefficient is counted in hundredths.
-/

namespace BihLaw.Findings.Bih1308CrossCheck

open BihLaw BihLaw.Patterns

/-- Why the Agency ended the employment (čl. 75 st. 2). -/
inductive Ground where
  /-- 'ne ispunjavaju uvjete iz članka 28. ovog Zakona i posebne uvjete' (st. 2, 4) -/
  | conditionsNotMet
  /-- 'uposleni suprotno Zakonu iz stavka 1.' (st. 2, 5); whether the person was taken on in the competition of st. 3 -/
  | unlawfullyEmployed (hiredInCompetition : Bool)
  deriving DecidableEq, Repr

structure Situation where
  /-- a civil servant at a post of čl. 6 st. 1 in a body of the canton, a city or a municipality (čl. 1), not a person čl. 5 leaves
  out -/
  civilServant : Bool
  /-- in employment there on the day the law entered into force (čl. 75 st. 1) -/
  employedAtEntry : Bool
  /-- the revision had already been completed for the servant (čl. 75 st. 1, 'ukoliko … nije završen') -/
  revisionAlreadyCompleted : Bool
  /-- the ground of a final decision ending the employment under čl. 75; `none` when there is no such decision -/
  ended : Option Ground
  /-- 'ukupan radni staž osiguranja': full months -/
  months : Nat
  /-- and days beyond the full months -/
  extraDays : Nat
  deriving DecidableEq, Repr

/-- The employment ends 'u smislu članka 75.'. -/
def EndedUnder75 (s : Situation) : Prop :=
  s.ended = some .conditionsNotMet ∨ s.ended = some (.unlawfullyEmployed false)

/-- Who has the severance of čl. 78 st. 1. -/
def Entitled (s : Situation) : Prop :=
  s.civilServant = true ∧ s.employedAtEntry = true ∧ s.revisionAlreadyCompleted = false ∧ EndedUnder75 s

/-- 'od n godina': at least `n` full years. -/
def FromYears (n : Nat) (s : Situation) : Prop := n * 12 ≤ s.months

/-- 'do n godina', the figure included: not a day more than `n` years. -/
def UpToYears (n : Nat) (s : Situation) : Prop := s.months < n * 12 ∨ (s.months = n * 12 ∧ s.extraDays = 0)

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13"
    article }

/-- A row of the table of čl. 78 st. 2: the conduct is the coefficient applied to the salary, in hundredths. -/
def row (article : String) (cls : Situation → Prop) (coefficient : Nat) : Norm Situation Nat where
  source := src article
  enacted := 20081118
  scope s := Entitled s ∧ cls s
  deontic := .duty fun _ c => c = coefficient

/-- Čl. 78 st. 2 tač. a: 'do 5 godina 1,33'. -/
def upTo5 : Norm Situation Nat := row "čl. 78 st. 2 tač. a" (UpToYears 5) 133

/-- Čl. 78 st. 2 tač. b: 'od 5 do 10 godina 2,00'. -/
def from5to10 : Norm Situation Nat := row "čl. 78 st. 2 tač. b" (fun s => FromYears 5 s ∧ UpToYears 10 s) 200

/-- Čl. 78 st. 2 tač. c: 'od 10 do 20 godina 2,66'. -/
def from10to20 : Norm Situation Nat := row "čl. 78 st. 2 tač. c" (fun s => FromYears 10 s ∧ UpToYears 20 s) 266

/-- A servant who does not meet the conditions of čl. 28, dismissed in the revision, with this insurance service. -/
def servant (months : Nat) : Situation := ⟨true, true, false, some .conditionsNotMet, months, 0⟩

theorem entitled (m : Nat) : Entitled (servant m) := ⟨rfl, rfl, rfl, Or.inl rfl⟩

/-- A civil servant whom the Agency dismisses in the revision because the conditions of čl. 28 are not met, with exactly five years
of insurance service, is in 'do 5 godina' (1,33) and in 'od 5 do 10 godina' (2,00). The classes cross (two years are only in the
first, seven only in the second), both stand in one paragraph, and no clause orders them. -/
theorem conflict : GenuineConflict upTo5 from5to10 :=
  genuine_of_one_act (s := servant 60) (t₁ := servant 24) (t₂ := servant 84)
    ⟨⟨⟨entitled _, Or.inr ⟨rfl, rfl⟩⟩, fun _ he => by cases he⟩,
      ⟨⟨entitled _, Nat.le_refl _, Or.inl (by decide)⟩, fun _ he => by cases he⟩,
      fun c h => absurd (h.1.symm.trans h.2) (by decide)⟩
    rfl
    ⟨entitled _, Or.inl (by decide)⟩ (fun h => absurd h.2.1 (by unfold FromYears; decide))
    ⟨entitled _, by unfold FromYears; decide, Or.inl (by decide)⟩
    (fun h => absurd h.2 (by unfold UpToYears; decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The same at exactly ten years: 'od 5 do 10 godina' (2,00) and 'od 10 do 20 godina' (2,66). -/
theorem conflict_at_ten : GenuineConflict from5to10 from10to20 :=
  genuine_of_one_act (s := servant 120) (t₁ := servant 84) (t₂ := servant 180)
    ⟨⟨⟨entitled _, by unfold FromYears; decide, Or.inr ⟨rfl, rfl⟩⟩, fun _ he => by cases he⟩,
      ⟨⟨entitled _, Nat.le_refl _, Or.inl (by decide)⟩, fun _ he => by cases he⟩,
      fun c h => absurd (h.1.symm.trans h.2) (by decide)⟩
    rfl
    ⟨entitled _, by unfold FromYears; decide, Or.inl (by decide)⟩
    (fun h => absurd h.2.1 (by unfold FromYears; decide))
    ⟨entitled _, by unfold FromYears; decide, Or.inl (by decide)⟩
    (fun h => absurd h.2.2 (by unfold UpToYears; decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih1308CrossCheck
