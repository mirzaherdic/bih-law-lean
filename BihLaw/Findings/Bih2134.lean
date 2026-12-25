import BihLaw.Defects

/-!
# BIH-2134: recovery by action of 'novčana primanja iz stava 2.', a paragraph that names no payments (Kanton Sarajevo social protection law čl. 13a st. 4)

Formalized in MH-1576. Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (38/14 consolidated, amendments to 13/25
applied in `corpus/`), čl. 13a (inserted by 38/16, amended by 28/18 and 52/21). 52/21 čl. 5: 'iza stava 1. dodaje se novi stav 2. … Dosadašnji st. 2. i 3.
postaju st. 3. i 4.' The reference inside the new st. 4 was not changed. It named the payments of what is now st. 3.

The paragraphs are quoted at `NamesPayments`. The module proves the literal reading dead and the repaired reference ('iz stava 3.') live.
-/

namespace BihLaw.Findings.Bih2134

open BihLaw

/-- The paragraphs of čl. 13a a claim to money could be based on. -/
inductive Paragraph where
  | st1 | st2 | st3
  deriving DecidableEq

/-- Whether the paragraph names cash benefits:
* st. 1: the beneficiary, guardian or proxy 'dužni su obavijestiti nadležni prvostepeni organ o svakoj promjeni …': a duty to report, no payments;
* st. 2: 'O obavezi iz stava 1. ovog člana, korisnika prava upoznaje nadležni prvostepeni organ u dispozitivu prvostepenog rješenja.': a duty of the
  authority to inform, no payments;
* st. 3: 'Osobe iz stava 1. ovog člana, odnosno osoba koja je preuzimala isplatu novčanih primanja u ime korisnika, a na koje korisnik nije imao pravo,
  dužne su vratiti primljeni iznos, o čemu prvostepeni organ odlučuje rješenjem u kojem određuje način i rok povrata sredstava.': payments. -/
def NamesPayments : Paragraph → Prop
  | .st1 => False
  | .st2 => False
  | .st3 => True

/-- Cash benefits to be returned, identified by the paragraph of čl. 13a that names them. -/
structure Debt where
  basis : Paragraph
  named : NamesPayments basis
  /-- not returned within the time the first-instance body set -/
  overdue : Bool

def src : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := "čl. 13a st. 4" }

/-- Čl. 13a st. 4: 'Ukoliko se novčana primanja iz stava 2. ovog člana ne vrate u roku koji odredi prvostepeni organ, povrat tog iznosa ostvariće se
tužbom kod nadležnog suda, a putem Pravobranilaštva Kantona Sarajevo.' Conditions, both of the same money: cash benefits of st. 2, and not returned in
the time set. Conduct: whether the Pravobranilaštvo sues. -/
def recovery : Norm Debt Bool :=
  { source := src
    scope := fun d => d.basis = .st2 ∧ d.overdue = true
    deontic := .duty fun _ sues => sues = true }

/-- St. 2 names no cash benefits, so no debt meets the condition of st. 4. -/
theorem defect : DeadRule recovery := by
  intro ⟨b, h, _⟩ ⟨hb, _⟩
  simp only at hb
  subst hb
  exact h

/-- Control: with 'iz stava 3.' (the paragraph meant before 52/21, then st. 2) the rule has cases. -/
theorem repaired_live : ¬ DeadRule { recovery with scope := fun d => d.basis = .st3 ∧ d.overdue = true } :=
  not_deadRule_of_scope (s := ⟨.st3, trivial, true⟩) ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2134
