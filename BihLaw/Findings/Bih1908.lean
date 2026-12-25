import BihLaw.Defects

/-!
# BIH-1908 (rejected): extract from the register of births enclosed with the application to enter a birth that is in no register (state instruction 30/16 čl. 2 st. 2 with čl. 1 st. 1)

Formalized in MH-1393, after the state citizenship law came into the corpus (MH-1405). Instruction 30/16 (Službeni glasnik BiH 30/16); Zakon o državljanstvu BiH
(official consolidated text, 22/16); FBiH Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14).

* Instruction čl. 2 st. 2: 'Uz zahtjev za naknadni upis, lice koje je steklo državljanstvo BiH rođenjem na teritoriji BiH prilaže dokaz o identitetu, izvod iz matične knjige
  rođenih i dokaze da su oba njegova roditelja nepoznata ili su nepoznatog državljanstva ili su bez državljanstva.'
* Čl. 1 st. 1: the later entry of birth and citizenship of persons 'koja nisu upisana u matične knjige u Bosni i Hercegovini'. Čl. 3 st. 4: it also takes 'Lica koja su već
  upisana u matične knjige rođenih na teritoriji BiH' and lack only the entry of citizenship.
* Registers law čl. 65 st. 1: extracts are issued 'na osnovu podataka sadržanih u pisanom izvorniku odgovarajuće matične knjige'. Without an entry there is none.

**Why it is no impossible duty.** The law under which the instruction was issued says what happens when such a paper cannot be had. Čl. 39 st. 4: 'Kada su dokumentovani podaci
koji se odnose na državljanstvo nedostupni ili ih državljani Bosne i Hercegovine ne mogu pribaviti u razumnom vremenskom periodu, nadležni organi pomenuti u prethodnom
stavu dozvoliće takvim licima da pribave ove podatke na drugi način, uključujući i izjave date od strane tih lica ili za njih.'

* The authorities are those of st. 3 and 1: the bodies that keep the registers of births, the entity ministry and the state Ministry. The bodies of
  čl. 3 of the instruction are among them.
* The data are data on citizenship: this person is a citizen because they were born in BiH, so the birth and its place are what must be shown.
* The persons are citizens (čl. 41), as the instruction itself says (čl. 2 st. 7).

A law stands above the instruction, so its rule takes the case out of the duty: whoever has no entry, and so no extract, shows the data otherwise. Where an entry
exists the extract can be enclosed. So the duty can be met wherever it governs (`not_impossible`). The FBiH registers law points the same way (čl. 42 st. 3 and 4: other
evidence under the procedure law).

**What the rejection rests on.** Without čl. 39 st. 4 the duty would be impossible for a person in no register (`impossible_without_art39`), and the instruction
does not mention that rule. Čl. 2 st. 6 names other evidence only for residence in 1992. An authority that refused an application for want of the extract would break the law.
-/

namespace BihLaw.Findings.Bih1908

open BihLaw

/-- A person who applies for the later entry of the birth, the citizenship or both. -/
structure Applicant where
  /-- citizen by birth in BiH: parents unknown, of unknown citizenship or stateless -/
  citizenByBirthInBih : Bool
  /-- the birth is entered in some register of births -/
  birthEntered : Bool
  deriving DecidableEq, Repr

/-- Whether the extract is enclosed. -/
structure Enclosure where
  extract : Bool
  deriving DecidableEq, Repr

def instruction : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Uputstvo o naknadnom upisu činjenice rođenja i činjenice državljanstva u matične knjige lica koja su državljanstvo Bosne i Hercegovine stekla po propisima Republike Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 30/16", article := "čl. 2 st. 2" }

def citizenshipLaw : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državljanstvu Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)",
    article := "čl. 39 st. 4" }

/-- Citizenship law čl. 39 st. 4 (quoted above): the documented data are not to be had. Here: no entry, so no extract (registers law čl. 65 st. 1). -/
def otherMeans : Exception Applicant :=
  { source := citizenshipLaw, holds := fun a => a.birthEntered = false }

/-- Instruction čl. 2 st. 2 (quoted above) with the exceptions `es`. Compliant: an extract is enclosed, which can be done only if an entry exists. -/
def encloseExtract (es : List (Exception Applicant)) : Norm Applicant Enclosure :=
  { source := instruction
    enacted := 20160504
    scope := fun a => a.citizenByBirthInBih = true
    exceptions := es
    deontic := .duty fun a c => c.extract = true ∧ a.birthEntered = true }

/-- **The rejection**: wherever the duty governs, it can be met. -/
theorem not_impossible : ¬ ImpossibleDuty (encloseExtract [otherMeans]) := by
  refine not_impossibleDuty_of_meetable rfl fun a ha => ⟨⟨true⟩, rfl, ?_⟩
  have h : ¬ a.birthEntered = false := ha.2 otherMeans (List.mem_singleton.2 rfl)
  simpa using h

/-- The duty is not emptied: it governs a person whose birth is entered and whose citizenship is not (čl. 3 st. 4). -/
theorem governs_entered : (encloseExtract [otherMeans]).applies ⟨true, true⟩ := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [encloseExtract, List.mem_singleton] at he
  subst he
  simp [otherMeans]

/-- Without čl. 39 st. 4 a person in no register could not comply. -/
theorem impossible_without_art39 : ImpossibleDuty (encloseExtract []) :=
  (impossibleDuty_iff rfl).2 ⟨⟨true, false⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Bool.noConfusion h.2⟩

end BihLaw.Findings.Bih1908
