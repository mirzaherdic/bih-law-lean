import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-1950, cross-check (MH-1752)

Second formalization, written without reading `BihLaw.Findings.Bih1950` or the finding's explanation (`docs/method/cross-check.md`), from the
claim in MH-1752 and the text in `corpus/fbih/zakon-o-drzavljanstvu-federacije-bosne-i-hercegovine/` (34/16).

**The text.** Čl. 8 st. 1: 'Stranac koji je podnio zahtjev za sticanje državljanstva Federacije može steći državljanstvo Federacije
naturalizacijom ako ispunjava sljedeće uvjete: a) … l) …'. Tač. d: 'da mu nije izrečena mjera sigurnosti protjerivanja stranca iz Bosne i
Hercegovine, odnosno Federacije ili zaštitna mjera udaljavanja stranca sa teritorije Bosne i Hercegovine, odnosno Federacije od nadležnog
organa uspostavljenog Ustavom Bosne i Hercegovine ili Ustavom Federacije Bosne i Hercegovine i da je ova odluka još na snazi'.

**Readings.**

* *The items are cumulative* ('ako ispunjava sljedeće uvjete', 'i' before the last). Items a to c and e to l, some of them open terms ('dovoljno
  poznaje', 'ne predstavlja prijetnju'), play no part: `others` stands for all of them and the theorem holds whatever they say.
* *Tač. d is two joined clauses*, each with its own 'da': 'da mu nije izrečena … **i** da je ova odluka još na snazi'. 'Nije' stands in the
  first only. 'Ova odluka' can only be the decision that imposed the measure: the item names no other.
* *'Ili'* joins the two measures under one negation: neither was imposed. The body's competence qualifies both.
* *What was meant* is another matter: no measure that is still in force. The rulebook on entering citizenship (85/16) čl. 24 st. 3 tač. b asks for
  proof 'da mu nije izrečena mjera … koja je još na snazi'. A bylaw cannot change the item, and so worded the condition is live
  (`live_as_the_rulebook_words_it`). The defect is of the text as written.
* *Čl. 11 st. 1 and 13* waive other items of čl. 8 st. 1, never tač. d, so the item reaches those grounds too.
-/

namespace BihLaw.Findings.Bih1950CrossCheck

open BihLaw

inductive Kind where
  /-- 'mjera sigurnosti protjerivanja' -/
  | expulsion
  /-- 'zaštitna mjera udaljavanja' -/
  | removal

/-- A decision that imposed one of the measures on the applicant. -/
structure Decision where
  kind : Kind
  /-- 'od nadležnog organa uspostavljenog Ustavom …' -/
  byCompetentBody : Bool
  /-- 'još na snazi' -/
  inForce : Bool

/-- A foreigner who has applied: the decisions imposed on the applicant, and the facts (`F`) the other items ask about. -/
structure Applicant (F : Type) where
  imposed : List Decision
  facts : F

variable {F : Type}

/-- First clause: no such measure was imposed. -/
def NotImposed (a : Applicant F) : Prop := ∀ d ∈ a.imposed, d.byCompetentBody = false

/-- Second clause: the decision that imposed it is still in force. -/
def DecisionInForce (a : Applicant F) : Prop := ∃ d ∈ a.imposed, d.byCompetentBody = true ∧ d.inForce = true

/-- čl. 8 st. 1 with a given content of tač. d. -/
def naturalisation (others : F → Prop) (itemD : Applicant F → Prop) : Norm (Applicant F) Unit :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 34/16", article := "čl. 8 st. 1 tač. d" }
    scope := fun a => others a.facts ∧ itemD a
    deontic := .permission fun _ _ => True }

/-- Tač. d as written. -/
def AsWritten (a : Applicant F) : Prop := NotImposed a ∧ DecisionInForce a

/-- Tač. d as the rulebook words it: no measure that is still in force. -/
def AsRulebook (a : Applicant F) : Prop := ¬ DecisionInForce a

/-- No applicant meets tač. d: if a decision is in force, a measure was imposed. This holds whatever the other items require. -/
theorem defect (others : F → Prop) : DeadRule (naturalisation others AsWritten) := by
  intro a ⟨_, hn, d, hd, hc, _⟩
  have h := hn d hd
  rw [hc] at h
  cases h

/-- Control: worded as in the rulebook, the rule is live for anyone who meets the other items. -/
theorem live_as_the_rulebook_words_it (others : F → Prop) (f : F) (h : others f) :
    ¬ DeadRule (naturalisation others AsRulebook) :=
  not_deadRule_of_scope (s := { imposed := [], facts := f }) ⟨h, by intro ⟨_, hd, _⟩; cases hd⟩

/-- Control: each clause alone can be met, so it is the 'i' that kills the item. -/
theorem each_clause_alone (f : F) :
    (∃ a : Applicant F, NotImposed a) ∧ ∃ a : Applicant F, DecisionInForce a :=
  ⟨⟨⟨[], f⟩, by intro _ hd; cases hd⟩, ⟨⟨[⟨.expulsion, true, true⟩], f⟩, _, List.mem_singleton.mpr rfl, rfl, rfl⟩⟩

end BihLaw.Findings.Bih1950CrossCheck
