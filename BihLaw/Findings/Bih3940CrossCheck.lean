import BihLaw.Defeasible

/-!
# BIH-3940, second formalization (MH-2637)

Written from the claim and the articles alone. The RS law on the execution of sanctions lets the director of a prison order
the control of prisoners' letters and telephone calls (čl. 96 st. 2) and allows such control for prisoners serving life
(čl. 198 st. 2). The Constitution lets a law depart from the secrecy of correspondence and other communication only on the
basis of a court decision (čl. 22 st. 2).

Two readings on which nothing collides are proved as controls: that the judgment imposing the prison sentence is itself the
court decision, and that čl. 49 st. 5 and 6 of the Constitution let a limit that meets the European Convention suffice.
The norms are of different rank, so dates decide nothing and `enacted` is left out.
-/

namespace BihLaw.Findings.Bih3940CrossCheck

/-- A prisoner ('zatvorenik', čl. 11 st. 1 tač. 3: a person serving a prison sentence in an institution under a final court
decision) who writes letters or telephones. -/
structure Situation where
  /-- 'U Ustanovama zatvorenog tipa i zatvorenim odjeljenjima Ustanove' -/
  closedInstitutionOrWard : Bool
  /-- The sentence is imprisonment for life (čl. 198 st. 2). -/
  servesLifeSentence : Bool
  /-- A court has decided that this prisoner's communication may be controlled. -/
  courtDecisionOnControl : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- The institution reads the letters and listens to the calls. -/
  controls : Bool
  /-- The director has decided on it. -/
  directorDecided : Bool
  /-- 'o čemu obavještava zatvorenika', 'sa čim mora biti upoznat zatvorenik' -/
  prisonerInformed : Bool
  deriving Repr, DecidableEq

def lawSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26"
    article := article }

def constitutionSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05"
    article := article }

/-- 'ako to nalažu razlozi bezbjednosti' (čl. 96 st. 2). -/
def securityReasons : OpenTerm Situation :=
  { term := "ako to nalažu razlozi bezbjednosti"
    source := lawSource "čl. 96 st. 2"
    decidedBy := "direktor Ustanove"
    why := "The law does not say which reasons of security call for control; the director judges them in each case." }

/-- 'ako je to neophodno radi provođenja krivičnog postupka ili radi bezbjednosti Republike' (Constitution čl. 22 st. 2). -/
def constitutionalNecessity : OpenTerm Situation :=
  { term := "ako je to neophodno radi provođenja krivičnog postupka ili radi bezbjednosti Republike"
    source := constitutionSource "čl. 22 st. 2"
    decidedBy := "sud koji odlučuje o odstupanju"
    why := "Necessity is judged by the court in each case." }

/-- Čl. 96 st. 2: "U Ustanovama zatvorenog tipa i zatvorenim odjeljenjima Ustanove, ako to nalažu razlozi bezbjednosti,
direktor Ustanove može donijeti odluku da se pisma i telefonski razgovori kontrolišu, o čemu obavještava zatvorenika."
No court takes part. St. 1 (correspondence with the family 'bez ograničenja') is not taken as an exception: st. 4, on the
same persons, allows even more. -/
def directorMayOrderControl : Norm Situation Conduct :=
  { source := lawSource "čl. 96 st. 2"
    scope := fun s => s.closedInstitutionOrWard = true ∧ securityReasons.Holds s
    deontic := .permission fun _ c => c.controls = true ∧ c.directorDecided = true ∧ c.prisonerInformed = true }

/-- Čl. 198 st. 2: "Zatvorenicima koji izdržavaju kaznu doživotnog zatvora može se vršiti kontrola pisama i telefonskih
razgovora, sa čim mora biti upoznat zatvorenik." It asks for no reason and names no court. -/
def lifePrisonersMayBeControlled : Norm Situation Conduct :=
  { source := lawSource "čl. 198 st. 2"
    scope := fun s => s.servesLifeSentence = true
    deontic := .permission fun _ c => c.controls = true ∧ c.prisonerInformed = true }

/-- Čl. 22 st. 1: "Sloboda i tajnost dopisivanja i drugih oblika opštenja su nepovredivi."; st. 2: "Zakonom se može propisati
da se samo na osnovu odluke suda može odstupiti od načela nepovredivosti slobode i tajnosti dopisivanja i drugih oblika
opštenja, ako je to neophodno radi provođenja krivičnog postupka ili radi bezbjednosti Republike." The guarantee has no
condition of person: it holds for prisoners too (the law itself, čl. 3 st. 2, leaves them every right the judgment has not
taken). Control needs both the court decision and the necessity. -/
def secrecyOfCommunication : Norm Situation Conduct :=
  { source := constitutionSource "čl. 22 st. 1, 2"
    scope := fun _ => True
    deontic := .duty fun s c =>
      c.controls = true → s.courtDecisionOnControl = true ∧ constitutionalNecessity.Holds s }

/-- A prisoner in a closed prison, serving a term of years; no court has decided on the control of their letters. -/
def witness : Situation :=
  { closedInstitutionOrWard := true, servesLifeSentence := false, courtDecisionOnControl := false }

def control : Conduct := { controls := true, directorDecided := true, prisonerInformed := true }

/-- The norms collide whenever the director may order control and no court has decided on it. -/
theorem collide_without_court (s : Situation) (hc : s.closedInstitutionOrWard = true) (hr : securityReasons.Holds s)
    (hn : s.courtDecisionOnControl = false) : Collide directorMayOrderControl secrecyOfCommunication s :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨hc, hr⟩, Norm.applies_of_no_exceptions rfl trivial, control, ⟨rfl, rfl, rfl⟩,
    fun h => by have := (h rfl).1; rw [hn] at this; cases this⟩

/-- **BIH-3940.** In a closed prison the director finds that reasons of security call for it and orders a prisoner's letters
read and calls listened to, and tells the prisoner. The law allows this; the Constitution forbids it, as no court has decided.
The result depends on the director's finding (`securityReasons`), not on whether the control was necessary in the sense of the
Constitution. The law ranks below the Constitution, so no rule settles the collision. -/
theorem conflict (h : Determined [securityReasons] witness) :
    GenuineConflict directorMayOrderControl secrecyOfCommunication :=
  ⟨witness, collide_without_court witness rfl (h _ (List.Mem.head _)) rfl,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

def lifePrisoner : Situation :=
  { closedInstitutionOrWard := true, servesLifeSentence := true, courtDecisionOnControl := false }

/-- The same conflict for a prisoner serving life (čl. 198 st. 2); no open term is needed. -/
theorem conflict_life_sentence : GenuineConflict lifePrisonersMayBeControlled secrecyOfCommunication :=
  ⟨lifePrisoner,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, control, ⟨rfl, rfl⟩,
      fun h => absurd (h rfl).1 (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_prevails (h : Determined [securityReasons] witness) :
    Prevails secrecyOfCommunication directorMayOrderControl witness :=
  have hc := collide_without_court witness rfl (h _ (List.Mem.head _)) rfl
  (superior_beats_posterior (a := secrecyOfCommunication) (b := directorMayOrderControl) rfl (by decide) (fun h => h)
    (fun h => h) hc.2.1 hc.1).2

/-- Other reading: the judgment under which the prisoner serves the sentence is the 'odluka suda', and what follows from
imprisonment needs no other. -/
def secrecyJudgmentSuffices : Norm Situation Conduct :=
  { secrecyOfCommunication with
    exceptions := [{ source := constitutionSource "čl. 22 st. 2", holds := fun _ => True }] }

/-- Control: on that reading nothing collides, as every prisoner serves under a final court decision (čl. 11 st. 1 tač. 3).
The reading is not taken: st. 2 wants a decision on the departure from secrecy, and a judgment says nothing of it. -/
theorem no_conflict_if_judgment_suffices : ¬ GenuineConflict directorMayOrderControl secrecyJudgmentSuffices :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, trivial⟩) h

/-- Control: if a control that meets čl. 8 st. 2 of the European Convention (`ok`) were by čl. 49 st. 5 and 6 of the
Constitution outside čl. 22, nothing would collide where it does. That clause does not say so. -/
theorem no_genuine_conflict_if_convention_suffices (ok : Situation → Prop) (s : Situation) (h : ok s) :
    ¬ GenuineConflictAt directorMayOrderControl
      { secrecyOfCommunication with exceptions := [{ source := constitutionSource "čl. 49 st. 5, 6", holds := ok }] } s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih3940CrossCheck
