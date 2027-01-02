import BihLaw.Defects

/-!
# BIH-4266: the statement that no property is being acquired, after leaving office (Posavina law on officials' property čl. 11 st. 2)

`impossible_duty`. Formalized in MH-3692. Text: Narodne novine Županije Posavske 10/26 as published, in force since 12. 9. 2026, applied from 1. 1. 2027 (čl. 27); no amendment found.

* čl. 11 st. 1: 'Nositelj javne funkcije obvezan je podnijeti prijavu imovine iz članka 8. ovog Zakona, najkasnije 30 dana nakon završetka javne funkcije, po bilo kojem osnovu.'
* čl. 11 st. 2: 'Pored obveze iz stavka (1) ovog članka, nositelj javne funkcije dužan je dati izjavu da nisu pokrenute nikakve aktivnosti stjecanja imovine iz članka 8. ovog Zakona, po završetku javne funkcije po bilo kojem osnovu.'
* čl. 8 st. 1 tač. a: 'pravo vlasništva na nepokretnim stvarima …'
* čl. 17 st. 1 tač. j: 'osobnu izjavu kojom se pod punom moralnom, materijalnom i kaznenom odgovornošću potvrđuje istinitost podataka u prijavi'

No provision forbids a former official to acquire property. The law's form (Prilog) has no line for this statement, and the decree on the Register (15/26) does not mention it.

**The reading** (`Reading.fixed`): the duty falls on everyone whose office has ended, the statement has the one content st. 2 prints, and only a true statement complies. The last point is taken from the purpose of the data (čl. 3) and the
responsibility for truth in čl. 17 st. 1 tač. j, which speaks of the declaration and not of this statement: an inference.

**Controls.** Nothing is impossible if the statement is owed only by those of whom it is true (`possible_if_owed_only_when_true`), if it is to say whether anything was started (`possible_if_whether`, the words of the Tuzla and Zenica-Doboj
laws), if it speaks only of property not declared (`possible_if_undeclared_only`), or if the printed words suffice, true or not (`possible_if_words_suffice`). No words of this law choose one of them. An official who has started nothing by
the time of the statement can give it (`possible_when_nothing_started`).
-/

namespace BihLaw.Findings.Bih4266

open BihLaw

/-- A person who held a public office, at the time the statement is given. -/
structure Former where
  /-- 'nositelj javne funkcije' (čl. 4 tač. l), until the office ended -/
  nositelj : Bool
  /-- the day the office ended, on any ground (YYYYMMDD) -/
  prestanak : Nat
  /-- activities of acquiring property of čl. 8 have been started since that day -/
  pokrenute : Bool
  deriving DecidableEq, Repr

/-- What the statement says. -/
inductive Sadrzaj where
  /-- no statement is given -/
  | nema
  /-- 'nisu pokrenute nikakve aktivnosti stjecanja imovine' -/
  | nisuPokrenute
  /-- none were started beside those of the property declared -/
  | nisuOsimPrijavljenih
  /-- activities were started, and which -/
  | jesuPokrenute
  deriving DecidableEq, Repr

structure Conduct where
  izjava : Sadrzaj
  /-- the property acquired since is declared to the Office -/
  prijavljena : Bool
  deriving DecidableEq, Repr

/-- The statement is true. -/
def Istinita (s : Former) (c : Conduct) : Prop :=
  match c.izjava with
  | .nema => False
  | .nisuPokrenute => s.pokrenute = false
  | .nisuOsimPrijavljenih => s.pokrenute = true → c.prijavljena = true
  | .jesuPokrenute => s.pokrenute = true

inductive Reading where
  /-- owed by all, with the printed content, and true (the finding's reading) -/
  | fixed
  /-- owed only where nothing was started -/
  | onlyWhenTrue
  /-- a true statement whether anything was started -/
  | whether
  /-- only property not declared counts -/
  | undeclaredOnly
  /-- the printed words suffice, true or not -/
  | wordsSuffice
  deriving DecidableEq, Repr

def Asked : Reading → Former → Conduct → Prop
  | .fixed, s, c => c.izjava = .nisuPokrenute ∧ Istinita s c
  | .onlyWhenTrue, s, c => c.izjava = .nisuPokrenute ∧ Istinita s c
  | .whether, s, c => (c.izjava = .nisuPokrenute ∨ c.izjava = .jesuPokrenute) ∧ Istinita s c
  | .undeclaredOnly, s, c => (c.izjava = .nisuPokrenute ∨ c.izjava = .nisuOsimPrijavljenih) ∧ Istinita s c
  | .wordsSuffice, _, c => c.izjava = .nisuPokrenute

/-- čl. 11 st. 2 (quoted above). Conditions: a holder of public office; the office has ended, on any ground; the law applies (čl. 27: from 1. 1. 2027). On the reading `onlyWhenTrue` also that nothing was started. -/
def izjava (r : Reading) : Norm Former Conduct :=
  { source := { jurisdiction := .canton "Posavski", rank := .law,
                act := "Zakon o prijavi i postupku provjere podataka o imovini nositelja javnih funkcija u Županiji Posavskoj",
                gazette := "Narodne novine Županije Posavske 10/26", article := "čl. 11 st. 2" }
    enacted := 20260912
    scope := fun s => s.nositelj = true ∧ 20270101 ≤ s.prestanak ∧ (r = .onlyWhenTrue → s.pokrenute = false)
    deontic := .duty fun s c => Asked r s c }

/-- A municipal councillor's term ends on 1 March 2027. Ten days later the councillor signs, lawfully and with declared savings, a contract for a flat (čl. 8 st. 1 tač. a), and on the twentieth day files the declaration of čl. 11 st. 1, with
which the statement of st. 2 is still owed. -/
def kupac : Former := { nositelj := true, prestanak := 20270301, pokrenute := true }

/-- **The defect.** The duty governs the former councillor, and no true statement has the content it asks for. -/
theorem defect : ImpossibleDuty (izjava .fixed) := by
  refine ⟨kupac, Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, fun h => by cases h⟩, ?_⟩
  rintro ⟨i, p⟩ ⟨h, ht⟩
  cases h
  exact Bool.noConfusion ht

/-! ## Controls -/

/-- Whoever has started nothing by then can give the statement. -/
theorem possible_when_nothing_started (s : Former) (h : s.pokrenute = false) : ¬ ImpossibleDutyAt (izjava .fixed) s :=
  fun hi => hi.2 ⟨.nisuPokrenute, false⟩ ⟨rfl, h⟩

theorem possible_if_owed_only_when_true : ¬ ImpossibleDuty (izjava .onlyWhenTrue) :=
  not_impossibleDuty_of_meetable (n := izjava .onlyWhenTrue) rfl fun _ ha =>
    ⟨⟨.nisuPokrenute, false⟩, rfl, ha.1.2.2 rfl⟩

theorem possible_if_whether : ¬ ImpossibleDuty (izjava .whether) :=
  not_impossibleDuty_of_meetable (n := izjava .whether) rfl fun s _ =>
    match h : s.pokrenute with
    | true => ⟨⟨.jesuPokrenute, false⟩, Or.inr rfl, h⟩
    | false => ⟨⟨.nisuPokrenute, false⟩, Or.inl rfl, h⟩

theorem possible_if_undeclared_only : ¬ ImpossibleDuty (izjava .undeclaredOnly) :=
  not_impossibleDuty_of_meetable (n := izjava .undeclaredOnly) rfl fun _ _ =>
    ⟨⟨.nisuOsimPrijavljenih, true⟩, Or.inr rfl, fun _ => rfl⟩

theorem possible_if_words_suffice : ¬ ImpossibleDuty (izjava .wordsSuffice) :=
  not_impossibleDuty_of_meetable (n := izjava .wordsSuffice) rfl fun _ _ => ⟨⟨.nisuPokrenute, false⟩, rfl⟩

end BihLaw.Findings.Bih4266
