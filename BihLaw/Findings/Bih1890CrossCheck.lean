import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1890, cross-check (MH-1724)

Second formalization, written without reading `BihLaw.Findings.Bih1890` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1724 and the texts in `corpus/state/`.

**Readings**

* Čl. 7 st. 1 tač. c of the rulebook is taken as printed: 'osim ako **nema** saglasnosti'. The refusal falls away when there is
  no consent, so it stands when there is consent. The words are probably a slip for the law's 'osim ako postoji
  saglasnost'; `intended_no_conflict` shows that the conflict rests on the printed negation.
* The rulebook was made under Zakon o strancima čl. 46 st. 2, on the form and contents of the document, the papers enclosed,
  the handling and 'druga tehnička pitanja'. No clause of the two laws leaves further grounds of refusal to it, so the
  law's norm yields to nothing. The days of entry into force play no part between ranks; the law's is not given.
* The conventions of čl. 42 st. 1 are not in the corpus: that their conditions are met is a fact of the situation.
-/

namespace BihLaw.Findings.Bih1890CrossCheck

open BihLaw

/-- Proceedings the Služba has started against the person and not finished. -/
inductive Proceedings where
  /-- cancellation of the residence (Zakon o strancima čl. 96 to 99) -/
  | cancellation
  /-- expulsion (čl. 105, 106) -/
  | expulsion
  deriving Repr, DecidableEq

/-- An application for the travel document for a stateless person, on the day it is decided. -/
structure Situation where
  /-- 'lice bez državljanstva' (Zakon o strancima čl. 6 tač. b) -/
  stateless : Bool
  /-- an approval of residence was given and its period runs (čl. 6 tač. g) -/
  approvalRuns : Bool
  /-- the residence was cancelled by a final decision, or has ceased (čl. 93, 99) -/
  residenceEnded : Bool
  /-- the application is complete (travel documents law čl. 21 st. 1 tač. 1, rulebook čl. 6) -/
  complete : Bool
  /-- the conditions 'utvrđeni međunarodnim konvencijama' are met (Zakon o strancima čl. 42 st. 1) -/
  conventionConditions : Bool
  /-- 'vodi se krivični ili prekršajni postupak' against the applicant -/
  penalProceedings : Bool
  /-- the body conducting those proceedings has given its consent -/
  consent : Bool
  /-- a sentence, fine, confiscation or damages not yet served or paid (čl. 44 st. 1 tač. b) -/
  sentenceOutstanding : Bool
  /-- the Služba has established reasons of public order, security or public health (čl. 44 st. 1 tač. c, st. 2) -/
  publicOrderReason : Bool
  /-- refusal follows from the law on criminal procedure (travel documents law čl. 21 st. 1 tač. 2) -/
  criminalProcedureBar : Bool
  /-- evasion of an enforceable claim, at the court's request (čl. 21 st. 1 tač. 3) -/
  claimEvasion : Bool
  /-- founded suspicion of drug, customs or foreign-trade offences (čl. 21 st. 2) -/
  traffickingSuspicion : Bool
  /-- unfinished proceedings on the residence or expulsion -/
  pending : Option Proceedings
  /-- the person agreed to leave BiH voluntarily (čl. 98 st. 5, čl. 105 st. 11) -/
  agreedToLeave : Bool
  /-- on the day of the application: full calendar months to the end of the approved period, and days over them;
  `none` for permanent residence, which has no end (čl. 47 st. 5) -/
  left : Option (Nat × Nat)
  deriving Repr, DecidableEq

/-- What the Služba does with the application. -/
inductive Decision where
  | issue
  | refuse
  deriving Repr, DecidableEq

def travelLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13"
    article }

def foreignersLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima"
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za lice bez državljanstva"
    gazette := "Službeni glasnik BiH 65/16", article }

/-- A stateless person with approved residence: the person of čl. 3 st. 2 of the law and of čl. 5 st. 1 of the
rulebook ('kojem je odobren boravak u Bosni i Hercegovini'). -/
def entitled (s : Situation) : Prop :=
  s.stateless = true ∧ s.approvalRuns = true ∧ s.residenceEnded = false

/-- Travel documents law čl. 3 st. 2: "… lice bez državljanstva koje ima odobren boravak u Bosni i Hercegovini ima pravo na
putnu ispravu za lica bez državljanstva, … u skladu s ovim Zakonom i Zakonom o kretanju i boravku stranaca i azilu" (now
the Zakon o strancima, čl. 145). The document may be issued, unless one of the bars of the two laws holds; each is an
exception:

* čl. 21 st. 1 tač. 1 to 3 and st. 2 of the travel documents law (st. 2 only allows a refusal; it is taken as a bar);
* Zakon o strancima čl. 42 st. 1: "izdaju se pod uslovima utvrđenim međunarodnim konvencijama";
* čl. 44 st. 1: "neće se izdati strancu: a) protiv kojeg se vodi krivični ili prekršajni postupak, osim ako postoji
  saglasnost organa koji vodi postupak; b) koji je osuđen …; ili c) ako to zahtijevaju razlozi zaštite javnog poretka,
  sigurnosti ili javnog zdravlja BiH";
* čl. 98 st. 5 and čl. 105 st. 11: the person's travel documents are temporarily taken away, "osim ako pristane
  dobrovoljno napustiti BiH". They speak of documents already held. With `seizureBars := true` they are read as widely as
  possible, as a bar to a new document from the start of either kind of proceedings; with `false`, as no such bar. -/
def right (seizureBars : Bool) : Norm Situation Decision where
  source := travelLaw "čl. 3 st. 2"
  scope := entitled
  exceptions :=
    [ { source := travelLaw "čl. 21 st. 1 tač. 1", holds := fun s => s.complete = false },
      { source := travelLaw "čl. 21 st. 1 tač. 2", holds := fun s => s.criminalProcedureBar = true },
      { source := travelLaw "čl. 21 st. 1 tač. 3", holds := fun s => s.claimEvasion = true },
      { source := travelLaw "čl. 21 st. 2", holds := fun s => s.traffickingSuspicion = true },
      { source := foreignersLaw "čl. 42 st. 1", holds := fun s => s.conventionConditions = false },
      { source := foreignersLaw "čl. 44 st. 1 tač. a", holds := fun s => s.penalProceedings = true ∧ s.consent = false },
      { source := foreignersLaw "čl. 44 st. 1 tač. b", holds := fun s => s.sentenceOutstanding = true },
      { source := foreignersLaw "čl. 44 st. 1 tač. c", holds := fun s => s.publicOrderReason = true },
      { source := foreignersLaw "čl. 98 st. 5, čl. 105 st. 11"
        holds := fun s => seizureBars = true ∧ s.pending ≠ none ∧ s.agreedToLeave = false } ]
  deontic := .permission fun _ c => c = .issue

/-- An application with none of the bars: a stateless person with a year's residence, ten months of it left. -/
def plain : Situation :=
  { stateless := true, approvalRuns := true, residenceEnded := false, complete := true, conventionConditions := true
    penalProceedings := false, consent := false, sentenceOutstanding := false, publicOrderReason := false
    criminalProcedureBar := false, claimEvasion := false, traffickingSuspicion := false, pending := none
    agreedToLeave := false, left := some (10, 0) }

/-- Rulebook čl. 7 st. 1: "Zahtjev za izdavanje putne isprave odbit će se podnosiocu zahtjeva u sljedećim slučajevima: …
c) ako se protiv podnosioca zahtjeva vodi krivični ili prekršajni postupak, osim ako nema saglasnosti organa koji vodi
postupak". -/
def refusal : Norm Situation Decision where
  source := rulebook "čl. 7 st. 1 tač. c"
  enacted := 20160910
  scope s := entitled s ∧ s.penalProceedings = true
  exceptions := [{ source := rulebook "čl. 7 st. 1 tač. c", holds := fun s => s.consent = false }]
  deontic := .duty fun _ c => c = .refuse

/-- Misdemeanour proceedings run, and the court conducting them has consented to the document. -/
def witness : Situation := { plain with penalProceedings := true, consent := true }

/-- **Witness:** a stateless person with approved residence is a party charged in misdemeanour proceedings, and the court
consents to the document. Čl. 44 st. 1 tač. a lifts the law's bar, so the right of čl. 3 st. 2 stands and the document may
be issued. The rulebook orders a refusal while the proceedings run, and its exception (no consent) does not hold. -/
theorem conflict : GenuineConflict (right true) refusal := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨⟨rfl, rfl, rfl⟩, rfl⟩, ?_⟩, .issue, rfl, ?_⟩,
    unsettled_of_rank_ne (by decide) id id⟩
  · intro e he
    simp only [right, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with h | h | h | h | h | h | h | h | h <;> subst h <;> simp [witness, plain]
  · intro e he
    simp only [refusal, List.mem_singleton] at he
    subst he
    simp [witness]
  · intro h; cases h

/-- The rulebook as its author probably meant it, with the law's exception: 'osim ako postoji saglasnost'. -/
def intended : Norm Situation Decision :=
  { refusal with exceptions := [{ source := rulebook "čl. 7 st. 1 tač. c", holds := fun s => s.consent = true }] }

/-- Control: with that exception nothing collides, whichever way the seizure provisions are read. -/
theorem intended_no_conflict (r : Bool) : ¬ GenuineConflict (right r) intended := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 := ha.2 { source := foreignersLaw "čl. 44 st. 1 tač. a"
                    holds := fun s => s.penalProceedings = true ∧ s.consent = false } (by simp [right])
  have h2 := hb.2 _ (List.mem_singleton.2 rfl)
  have h3 : s.penalProceedings = true := hb.1.2
  cases hc : s.consent
  · exact h1 ⟨h3, hc⟩
  · exact h2 hc

end BihLaw.Findings.Bih1890CrossCheck
