import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2028: informing the Government about a requested guarantee when an outside adviser assesses the risk: the 90 days are extended (FBiH Zakon o dugu čl. 45 st. 9) vs at most 90 days (guarantee rulebook čl. 7 st. 1)

Formalized in MH-1449; the condition `aidNeeded` added in the cross-check (MH-1796).

Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 45/25), čl. 45:
* st. 8: the Ministry informs the Government 'u roku ne kraćem od 30 dana i ne dužem od 90 dana od dana prijema potpunog zahtjeva';
* st. 9: 'U slučaju angažovanja profesionalnog vanjskog savjetnika za procjenu rizika, rok iz stava (8) ovog člana bit će produžen za period
  potreban za procjenu rizika određen ugovorom sa profesionalnim vanjskim savjetnikom.'
Čl. 49 applies čl. 45 to cantons, cities and municipalities too.

Pravilnik o postupku izdavanja garancija (Službene novine Federacije BiH 98/25):
* čl. 6 st. 4: 'U slučaju potrebe, nadležni organ izdavaoca garancije može angažovati nezavisne stručnjake, revizore ili druge vanjske savjetnike
  radi dodatne procjene rizika, … u skladu sa članom 45. stav (5) Zakona.';
* čl. 7 st. 1: the ministry or service 'dužni su, u roku ne kraćem od 30 dana i ne dužem od 90 dana od dana prijema propisno podnesenog zahtjeva i
  potpune dokumentacije, dostaviti nadležnoj vladi … informaciju o traženoj garanciji, izuzev u slučaju kada nije zaprimljena odluka odnosno
  mišljenje organa nadležnog za dodjelu državne pomoći'.

**The rulebook's silence.** Čl. 7 st. 1 repeats the time of st. 8, writes one exception of its own and not the one of st. 9, although čl. 6 st. 4
has just provided for the adviser. As written it therefore binds with an adviser too. Čl. 6 st. 4 refers to st. 5 of the law (engaging the
adviser), not to st. 9 (the time). If it were read as taking over st. 9 as well, nothing would collide (`no_conflict_if_taken_over`); that
reading corrects the rulebook by the law, which is what *lex superior* does with an unlawful bylaw, and does not show that the texts agree.

**Priority.** A law and a bylaw, no clause that yields. Both could be met by informing the Government within 90 days; the conflict is that the
rulebook makes unlawful what the law allows.
-/

namespace BihLaw.Findings.Bih2028

/-- A request for a guarantee. -/
structure Request where
  /-- Every document of čl. 5 of the rulebook is filed, in the proper form. -/
  documentsFiled : Bool
  /-- The state aid body must decide on the guarantee ('ako je primjenjivo', rulebook čl. 6 st. 1 tač. i). -/
  aidNeeded : Bool
  /-- The decision or opinion of the state aid body has been received. -/
  aidDecision : Bool
  /-- An outside adviser is engaged for the risk assessment, with this many days in the contract. -/
  adviserDays : Option Nat
  deriving Repr

/-- The day on which the Ministry informs the Government, counted from the receipt of the complete request. -/
abbrev Day := Nat

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o dugu, zaduživanju i garancijama u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/25", article := article }

def rulebook (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o postupku izdavanja garancija",
    gazette := "Službene novine Federacije BiH 98/25", article := article }

/-- Čl. 45 st. 9 with st. 8. Conditions encoded: the request is complete and an outside adviser is engaged for the risk assessment. Allowed: any
day from the 30th to the 90th plus the days of the contract. -/
def extended : Norm Request Day :=
  { source := law "čl. 45 st. 9"
    enacted := 20250626
    scope := fun q => q.documentsFiled = true ∧ q.adviserDays.isSome = true
    deontic := .permission fun q d => 30 ≤ d ∧ d ≤ 90 + q.adviserDays.getD 0 }

/-- Čl. 7 st. 1, 'izuzev': a state aid decision or opinion is needed and has not been received. -/
def noAidDecision : Exception Request :=
  { source := rulebook "čl. 7 st. 1", holds := fun q => q.aidNeeded = true ∧ q.aidDecision = false }

/-- Čl. 7 st. 1. Conditions encoded: the request is proper and the documents complete; its own exception. Compliant: day 30 to 90. -/
def atMost90 : Norm Request Day :=
  { source := rulebook "čl. 7 st. 1"
    enacted := 20251225
    scope := fun q => q.documentsFiled = true
    exceptions := [noAidDecision]
    deontic := .duty fun _ d => 30 ≤ d ∧ d ≤ 90 }

/-- Every document and the state aid decision are in the file; the adviser's contract gives 60 days. -/
def witness : Request := { documentsFiled := true, aidNeeded := true, aidDecision := true, adviserDays := some 60 }

/-- The Ministry informs the Government on day 120. The law allows it up to day 150; the rulebook's 90 days are over and its one exception does
not apply. A law and a bylaw, no yielding clause: genuine. -/
theorem conflict : GenuineConflict extended atMost90 :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨rfl, fun e he h => by
      cases List.mem_singleton.1 he
      exact Bool.noConfusion (show true = false from h.2)⟩,
    ⟨120, show (30 : Nat) ≤ 120 ∧ (120 : Nat) ≤ 90 + 60 by decide, show ¬ ((30 : Nat) ≤ 120 ∧ (120 : Nat) ≤ 90) by decide⟩⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 45 st. 9 read into čl. 7 st. 1 as a second exception. -/
def takenOver : Exception Request :=
  { source := law "čl. 45 st. 9", holds := fun q => q.adviserDays.isSome = true }

/-- Control: with that exception the rulebook's 90 days do not govern where the law extends them. -/
theorem no_conflict_if_taken_over : ¬ GenuineConflict extended { atMost90 with exceptions := [noAidDecision, takenOver] } :=
  fun ⟨_, ⟨ha, hb, _⟩, _⟩ => hb.2 takenOver (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) ha.1.2

end BihLaw.Findings.Bih2028
