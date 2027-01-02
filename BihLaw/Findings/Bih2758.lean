import BihLaw.Defeasible

/-!
# BIH-2758 (rejected): a lawyer who takes a public office: temporary cessation (FBiH Zakon o advokaturi čl. 45 st. 3) vs end of the right and deletion (čl. 42 st. 1 tač. k, st. 3, čl. 25 st. 1)

Formalized in MH-1979 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

**The text.**
* Čl. 2 st. 1 tač. a: 'advokat je osoba koja je upisana u Imenik advokata …, koja je položila svečanu izjavu i obavlja advokaturu'.
* Čl. 25 st. 1: 'Advokat ne može … vršiti javnu dužnost koja je nespojiva s advokatskom djelatnošću.'
* Čl. 42 st. 1 tač. k: the right ends 'u slučaju obavljanja djelatnosti predviđene članom 25. ovog zakona'; st. 3: deletion within 15 days of the ground.
* Čl. 45 st. 3: 'Advokatu privremeno prestaje pravo na obavljanje advokature u slučaju izbora, imenovanja ili postavljenja na javnu funkciju u organu Bosne i Hercegovine, Federacije, kantona ili jedinice lokalne samouprave.'
* Čl. 45 st. 4: the request is filed 'prije početka obavljanja javne funkcije'. St. 6: without a request to go on within 30 days after the office the lawyer is deleted 'danom prestanka javne funkcije', so not before.

**The reading taken** (`not_genuine`). Čl. 25 speaks to an 'advokat', by čl. 2 one who practises. The right ceases for the time already with the election or appointment, before the office is performed; who then stops practising
does not perform a public duty beside legal practice, and čl. 25 and čl. 42 st. 1 tač. k do not reach them. They keep their cases: who performs the office and goes on practising, and the posts in companies and banks. For
that lawyer čl. 42 gives a ground of its own, and čl. 45 st. 3 protects from no ground of čl. 42 (it is the office alone that only suspends). An inference from the definition and from čl. 45 st. 4 and 6; no clause says it.
Otherwise čl. 45 st. 3 to 6 would be left only for offices compatible with legal practice, for which a cessation has little sense.

**The reading not taken** (`conflict_by_words_alone`): čl. 42 st. 1 tač. k by its own words, whether or not the person still practises. Which public duties are incompatible is for the body applying the Statute (čl. 25 st. 2), an open term.
-/

namespace BihLaw.Findings.Bih2758

open BihLaw

/-- A lawyer entered in the register. -/
structure Lawyer where
  /-- Elected or appointed to a public office in a body of BiH, the Federation, a canton or a local unit, and performs it. -/
  publicOffice : Bool
  /-- Still practises law. -/
  practises : Bool
  /-- Holds a post of čl. 25 st. 1 in a company, a public institution or a bank. -/
  companyPost : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | keepInRegister
  | delete
  deriving DecidableEq, Repr

inductive Addressee where
  /-- Čl. 25 reaches an 'advokat' of čl. 2 st. 1 tač. a, who practises. -/
  | practising
  /-- Čl. 42 st. 1 tač. k reaches everyone in the register. -/
  | everyone
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- Čl. 25 st. 1. -/
def incompatible : OpenTerm Lawyer :=
  { term := "javnu dužnost koja je nespojiva s advokatskom djelatnošću"
    source := src "čl. 25 st. 1"
    decidedBy := "the bar association under its Statute and Code (čl. 25 st. 2), under court review"
    why := "the law does not list the incompatible public duties" }

/-- Čl. 42 st. 1 tač. k and st. 3 with čl. 25 st. 1 (quoted above). -/
def deletion (a : Addressee) : Norm Lawyer Conduct :=
  { source := src "čl. 42 st. 1 tač. k, st. 3"
    scope := fun s => (s.companyPost = true ∨ (s.publicOffice = true ∧ incompatible.Holds s)) ∧ (a = .practising → s.practises = true)
    deontic := .duty fun _ c => c = .delete }

/-- Čl. 45 st. 3 with st. 6 (quoted above): the office alone leaves the lawyer in the register. Exceptions: the other grounds of čl. 42 st. 1, here practice beside the office or a company post. -/
def suspension : Norm Lawyer Conduct :=
  { source := src "čl. 45 st. 3"
    scope := fun s => s.publicOffice = true
    exceptions := [{ source := src "čl. 42 st. 1 tač. k with čl. 25 st. 1 and čl. 2 st. 1 tač. a", holds := fun s => s.practises = true ∨ s.companyPost = true }]
    deontic := .duty fun _ c => c = .keepInRegister }

/-- The rejection: in no situation do both govern. Who stopped practising is outside čl. 25; who did not has given a ground of čl. 42. -/
theorem not_genuine : ¬ GenuineConflict suspension (deletion .practising) := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, Or.inl (hg.1.2.1.1.2 rfl)⟩) hg

/-! ## The reading not taken -/

/-- A lawyer appointed minister in a cantonal government, who has stopped practising. -/
def minister : Lawyer := { publicOffice := true, practises := false, companyPost := false }

/-- A director of a public company who still practises, without a public office. -/
def director : Lawyer := { publicOffice := false, practises := true, companyPost := true }

/-- By the words of čl. 42 st. 1 tač. k alone both rules govern the minister, if the office is incompatible. They cross if some office is compatible. -/
theorem conflict_by_words_alone (h : incompatible.Holds minister) (hc : ∃ s : Lawyer, s.publicOffice = true ∧ s.companyPost = false ∧ ¬ incompatible.Holds s) :
    GenuineConflict suspension (deletion .everyone) := by
  refine ⟨minister, ⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, h⟩, fun h => Addressee.noConfusion h⟩, ?_⟩, ?_⟩
  · intro e he h
    simp only [suspension, List.mem_singleton] at he
    subst he
    exact h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)
  · intro c ⟨h1, h2⟩
    exact Conduct.noConfusion (h1.symm.trans h2)
  · obtain ⟨t, h1, h2, h3⟩ := hc
    exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := t) h1 (fun h => h.1.elim (fun h => Bool.noConfusion (h2.symm.trans h)) (fun h => h3 h.2)))
      (not_moreSpecific_of (t := director) ⟨Or.inl rfl, fun h => Addressee.noConfusion h⟩ (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Even by the words alone, if every public office is incompatible, čl. 45 st. 3 is the narrower rule and prevails. -/
theorem settled_if_every_office_incompatible (h : ∀ s : Lawyer, s.publicOffice = true → incompatible.Holds s) :
    Settled suspension (deletion .everyone) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun t ht => ⟨Or.inr ⟨ht, h t ht⟩, fun h => Addressee.noConfusion h⟩,
      director, ⟨Or.inl rfl, fun h => Addressee.noConfusion h⟩, fun h => Bool.noConfusion h⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2758
