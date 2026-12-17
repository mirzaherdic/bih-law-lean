import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0167, cross-check (MH-450)

Second formalization, written without reading `BihLaw.Findings.Bih0167`, the finding's explanation or
its `FINDINGS.md` entry (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/fbih/zakon-o-zdravstvenoj-zastiti/` (čl. 205–213 read in full).

**The act.** Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13; the
Zakon o dopuni 75/13 makes one edit elsewhere, čl. 208 and 209 are as published in 46/10).

* čl. 208 st. 1: "Radi utvrđivanja uzroka smrti provodi se obdukcija tijela umrlog lica."
* čl. 208 st. 2: "Obdukcija se provodi: … 2) kada je to potrebno radi zaštite zdravlja ljudi,
  odnosno kada to zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi; …"
* čl. 209 st. 1: "Ako je lice umrlo u zdravstvenoj ustanovi direktor na zahtjev člana uže porodice
  umrlog lica, i to: bračni ili vanbračni drug, punoljetno dijete, roditelj, punoljetni brat ili
  sestra umrlog lica, odnosno staratelja umrlog lica može odlučiti da se obdukcija ne provodi."
* čl. 209 st. 2: "Izuzetno od stava 1. ovoga člana, obdukcija se mora provesti: 1) ako se radi o
  neprirodnoj smrti ili smrti nepoznatog uzroka; 2) ako smrt nastupi tokom dijagnostičkog ili
  terapijskog zahvata; 3) ako smrt nastupi u roku od 24 časa od prijema lica u zdravstvenu ustanovu;
  4) ako je lice učestvovalo u kliničkom ispitivanju lijeka ili medicinskog proizvoda, odnosno drugom
  naučnom ispitivanju u zdravstvenoj ustanovi, 5) ako je lice umrlo u zavodu za izvršenje krivičnih
  sankcija u pritvorskim jedinicama i drugim ustanovama u kojima je umrlo lice prisilno smješteno."

**The collision.** A patient dies in a hospital three days after admission, of a known infectious
disease (a natural death of known cause), not during a procedure, not in a clinical trial and not
held in any institution by force. The spouse asks that no autopsy be performed. The competent
physicians find that epidemiological reasons require one. Čl. 208 st. 2 tač. 2: the autopsy "se
provodi". Čl. 209 st. 1: the director "može odlučiti da se obdukcija ne provodi", and none of the
five cases of st. 2, the only cases in which the director's power gives way, is met. Waiving the
autopsy is allowed by čl. 209 st. 1 and unlawful under čl. 208 st. 2 tač. 2. Both are provisions of
one act; their conditions cross (a death outside an institution with epidemiological reasons falls
only under čl. 208; a routine in-hospital death with a family request only under čl. 209), and
neither has a clause on priority: genuine (`conflict`).

**Readings.**

* "provodi se" in čl. 208 st. 2 is a duty (the autopsy is carried out), as "mora se provesti" in
  čl. 209 st. 2 confirms for the cases listed there; the duty binds whoever is to have the autopsy
  carried out, in a health institution the institution its director runs.
* Čl. 209 st. 1 "može odlučiti da se obdukcija ne provodi" is a permission to waive. St. 2 opens with
  "Izuzetno od stava 1.", so its five cases are `Exception`s of the permission (not part of its
  scope). Čl. 208 st. 2 tač. 2 is not among them: that is the claim.
* "kada je to potrebno radi zaštite zdravlja ljudi, odnosno kada to zahtijevaju epidemiološki,
  sanitarni i drugi stručni medicinski razlozi" is a professional judgment the law leaves to the
  physicians (it names no criteria and no body): an `OpenTerm`. It concerns the cause of death and the
  body (`Medical`), not where the person died or who asked what, so it is written over the medical
  facts. The conflict theorem takes it as determined in the witness's medical facts, and as **not**
  met in some ordinary death (`routine`): `Holds` being opaque, without that second hypothesis Lean
  could not exclude that the term holds in every death, which would make čl. 209 st. 1 the narrower
  norm. Both hypotheses are what the physicians actually find in such cases.
* "u roku od 24 časa od prijema" is read as at most 24 whole hours after admission.
* Čl. 209 st. 1 needs the request of a member of the close family (spouse or extramarital partner,
  adult child, parent, adult brother or sister) or of the guardian (`Requester`).
* Čl. 208 st. 2 tač. 1 (a crime) and tač. 3 (the family asks for an autopsy) and čl. 208 st. 4 (deaths
  outside an institution on request and at the cost of others) do not touch the witness.
-/

namespace BihLaw.Findings.Bih0167CrossCheck

open BihLaw

/-- The medical facts of the death on which the physicians judge whether epidemiological, sanitary
or other professional medical reasons require an autopsy. -/
structure Medical where
  /-- the death was caused by an infectious disease (čl. 206 st. 3 'smrt je nastupila od zarazne
  bolesti') -/
  infectiousDisease : Bool
  deriving Repr, DecidableEq

/-- Who asked that no autopsy be performed (čl. 209 st. 1). -/
inductive Requester where
  | nobody
  | spouse
  | extramaritalPartner
  | adultChild
  | parent
  | adultSibling
  | guardian
  | someoneElse
  deriving Repr, DecidableEq

/-- čl. 209 st. 1: "člana uže porodice umrlog lica, i to: bračni ili vanbračni drug, punoljetno
dijete, roditelj, punoljetni brat ili sestra umrlog lica, odnosno staratelja umrlog lica". -/
def Requester.entitled : Requester → Bool
  | .spouse | .extramaritalPartner | .adultChild | .parent | .adultSibling | .guardian => true
  | .nobody | .someoneElse => false

/-- A death. -/
structure Death where
  /-- the person died in a health institution (čl. 209 st. 1) -/
  inHealthInstitution : Bool
  /-- who asked that no autopsy be performed -/
  requestNoAutopsy : Requester
  /-- unnatural death or death of unknown cause (čl. 209 st. 2 tač. 1) -/
  unnaturalOrUnknownCause : Bool
  /-- death during a diagnostic or therapeutic procedure (tač. 2) -/
  duringProcedure : Bool
  /-- whole hours from admission to the institution to death (tač. 3) -/
  hoursSinceAdmission : Nat
  /-- the person took part in a clinical trial of a medicine or medical device or other research in
  the institution (tač. 4) -/
  clinicalTrial : Bool
  /-- the person died in a prison, a detention unit or another institution of forced placement
  (tač. 5) -/
  forciblyPlaced : Bool
  /-- the medical facts -/
  medical : Medical
  deriving Repr, DecidableEq

/-- Whether the autopsy is carried out or waived. -/
inductive Autopsy where
  | performed
  | waived
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- čl. 208 st. 2 tač. 2. -/
def epidemiological : OpenTerm Medical :=
  { term := "kada je to potrebno radi zaštite zdravlja ljudi, odnosno kada to zahtijevaju epidemiološki, sanitarni i drugi stručni medicinski razlozi",
    source := src "čl. 208 st. 2 tač. 2",
    decidedBy := "the physicians determining the cause of death (čl. 205) and the competent epidemiological service; the law names no body",
    why := "the law gives no criteria for when protecting health or epidemiological, sanitary or other professional medical reasons require an autopsy" }

/-- čl. 208 st. 2 tač. 2. Condition: "kada to zahtijevaju epidemiološki, sanitarni i drugi stručni
medicinski razlozi" (any death; no place or request condition). Duty: "Obdukcija se provodi". -/
def mustPerform : Norm Death Autopsy :=
  { source := src "čl. 208 st. 2 tač. 2",
    scope := fun d => epidemiological.Holds d.medical,
    deontic := .duty fun _ a => a = .performed }

/-- čl. 209 st. 2: "Izuzetno od stava 1. ovoga člana, obdukcija se mora provesti: …". -/
def mandatoryCases : Exception Death :=
  { source := src "čl. 209 st. 2",
    holds := fun d => d.unnaturalOrUnknownCause = true ∨ d.duringProcedure = true ∨
      d.hoursSinceAdmission ≤ 24 ∨ d.clinicalTrial = true ∨ d.forciblyPlaced = true }

/-- čl. 209 st. 1. Conditions: "Ako je lice umrlo u zdravstvenoj ustanovi", "na zahtjev člana uže
porodice … odnosno staratelja". Permission: the director "može odlučiti da se obdukcija ne
provodi". Exceptions: the five cases of st. 2. -/
def mayWaive : Norm Death Autopsy :=
  { source := src "čl. 209 st. 1",
    scope := fun d => d.inHealthInstitution = true ∧ d.requestNoAutopsy.entitled = true,
    exceptions := [mandatoryCases],
    deontic := .permission fun _ a => a = .waived }

/-- Death of a known infectious disease. -/
def infectious : Medical := { infectiousDisease := true }

/-- An ordinary natural death. -/
def ordinary : Medical := { infectiousDisease := false }

/-- The witness: in hospital, 72 hours after admission, of a known infectious disease, natural, no
procedure, no trial, not forcibly placed; the spouse asks that no autopsy be performed. -/
def witness : Death :=
  { inHealthInstitution := true, requestNoAutopsy := .spouse, unnaturalOrUnknownCause := false,
    duringProcedure := false, hoursSinceAdmission := 72, clinicalTrial := false,
    forciblyPlaced := false, medical := infectious }

/-- The same medical facts, death at home, no request: only čl. 208 st. 2 tač. 2. -/
def atHome : Death :=
  { witness with inHealthInstitution := false, requestNoAutopsy := .nobody }

/-- A routine in-hospital death with the spouse's request: only čl. 209 st. 1 (if the physicians
find no epidemiological reason). -/
def routine : Death := { witness with medical := ordinary }

theorem collide (h : Determined [epidemiological] witness.medical) :
    Collide mayWaive mustPerform witness := by
  have he : epidemiological.Holds witness.medical := h epidemiological (List.Mem.head _)
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨he, fun e he' => by cases he'⟩, .waived, rfl, ?_⟩
  · intro e he'
    simp only [mayWaive, List.mem_singleton] at he'
    subst he'
    simp [mandatoryCases, witness]
  · show ¬ (Autopsy.waived = Autopsy.performed)
    decide

/-- One act, conditions crossing, no priority clause: neither norm is settled over the other. -/
theorem unsettled (h : Determined [epidemiological] witness.medical)
    (hr : ¬ epidemiological.Holds ordinary) :
    ¬ Settled mayWaive mustPerform ∧ ¬ Settled mustPerform mayWaive := by
  have he : epidemiological.Holds witness.medical := h epidemiological (List.Mem.head _)
  refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h)
    (fun _ h => h) (fun _ h => h)
  · intro ⟨hsub, _⟩
    exact hr (hsub routine ⟨rfl, rfl⟩)
  · intro ⟨hsub, _⟩
    have := (hsub atHome he).1
    simp [atHome, witness] at this

/-- A patient dies in hospital 72 hours after admission of a known infectious disease, a natural
death of known cause, outside any procedure, trial or forced placement; the spouse asks that no
autopsy be performed, and the physicians find that epidemiological reasons require one (while they
find none in an ordinary death). Čl. 208 st. 2 tač. 2 requires the autopsy; čl. 209 st. 1 lets the
director waive it, none of the cases of čl. 209 st. 2 being met. -/
theorem conflict (h : Determined [epidemiological] witness.medical)
    (hr : ¬ epidemiological.Holds ordinary) : GenuineConflict mayWaive mustPerform :=
  ⟨witness, collide h, unsettled h hr⟩

end BihLaw.Findings.Bih0167CrossCheck
