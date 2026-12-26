import BihLaw.Defeasible

/-!
# BIH-1918, cross-check (MH-1741)

Second formalization, written without reading `BihLaw.Findings.Bih1918` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1741 and the text in `corpus/`.

**The canton's rulebook** (Pravilnik o uredskom poslovanju ŽZH). Čl. 43 st. 1: "Ako je pošiljka naslovljena na drugog
obveznika vođenja uredskog poslovanja ili ako se nakon pregleda sadržaja koverte ustanovi da je pismeno upućeno drugoj
pravnoj ili fizičkoj osobi, stavit će se na njega zabilješka: 'Pogrešno dostavljeno' i vratiti će se pošiljatelju ili ako to
ne iziskuje značajne troškove, uz naznaku kome se pismeno dostavlja, na prikladan način, dostavit će se onome kome je
upućeno." Čl. 5 c) and d): 'pismeno' includes a party's submission. Čl. 1: the canton's, cities' and municipalities' bodies and
persons with public powers. **The article has two ways**: return to the sender, always open; delivery to the *addressee*, only if
that takes no significant cost. So the title's 'returned to the sender' is not the whole rule, and where delivery is cheap
and the addressee is the competent body, one conduct honours both norms (`no_clash_if_cheap`).

**The federal law** (Zakon o upravnom postupku). Čl. 65 st. 4: "Kad organ poštom dobije podnesak za čiji prijem nije
nadležan, a poznato mu je koji je organ nadležan za prijem, poslat će podnesak bez odgađanja nadležnom organu, odnosno sudu
i o tome će obavijestiti stranku." No condition of cost. If the body cannot find out who is competent, it dismisses the submission by a
conclusion (second sentence; outside the situation). Čl. 1 st. 1 and 3: the bodies bound, in administrative matters; st. 2 and čl. 2:
a canton's rules must agree with this law, only a special federal law may depart. Neither act has a clause giving way.

**The two collisions.** (1) The addressee is the competent body and delivery takes significant cost: the rulebook leaves
only the return (`conflict`; the cost is an open term). (2) The addressee is not the competent body, a sender having named the
wrong one: the rulebook knows only the sender and the addressee, the law only the competent body (`conflict_other_addressee`,
which needs no open term).
-/

namespace BihLaw.Findings.Bih1918CrossCheck

open BihLaw

/-- Who is concerned with the letter, besides the body it reached. -/
inductive Organ where
  | ministryA
  | ministryB
  deriving DecidableEq, Repr

/-- A letter that reached a body in Zapadnohercegovački kanton. -/
structure Situation where
  /-- the body it reached is bound by both acts (rulebook čl. 1, law čl. 1 st. 1 and 3) -/
  boundBody : Bool
  /-- the letter is a party's submission in an administrative matter -/
  submission : Bool
  /-- it came by post (law čl. 65 st. 4) -/
  byPost : Bool
  /-- the other body it is addressed to, by its cover or its content; none: addressed to the body it reached -/
  addressedTo : Option Organ
  /-- the body it reached is competent to receive it -/
  receiverCompetent : Bool
  /-- the body known to the receiver as competent to receive it; none: not known -/
  knownCompetent : Option Organ
  deriving DecidableEq, Repr

/-- Where the original goes. A copy sent elsewhere is not 'podnesak' sent on, nor the 'pismeno' returned. -/
inductive Conduct where
  | returnToSender
  | sendTo (o : Organ)
  /-- kept, or dismissed by a conclusion -/
  | keep
  deriving DecidableEq, Repr

def rulebookSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj"
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21"
    article := "čl. 43 st. 1" }

/-- Significant cost of delivery to the addressee. -/
def znacajniTroskovi : OpenTerm Situation where
  term := "značajne troškove"
  source := rulebookSource
  decidedBy := "the body the letter reached"
  why := "the rulebook sets no amount; whether the cost of delivery is significant is judged in the single case"

/-- Čl. 43 st. 1: a letter addressed to another is returned to the sender, or, if that takes no significant cost, delivered
to the addressee. By post or otherwise, a submission or an act. -/
def rulebook : Duty Situation Conduct where
  source := rulebookSource
  applies s := s.boundBody = true ∧ s.addressedTo ≠ none
  compliant s c := c = .returnToSender ∨
    (¬ znacajniTroskovi.Holds s ∧ ∃ o, s.addressedTo = some o ∧ c = .sendTo o)

/-- Čl. 65 st. 4, first sentence, with čl. 1: a submission that came by post, which the body is not competent to receive while it
knows who is, is sent to the competent body. -/
def procedureLaw : Duty Situation Conduct where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o upravnom postupku"
      gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22"
      article := "čl. 65 st. 4" }
  applies s := s.boundBody = true ∧ s.submission = true ∧ s.byPost = true ∧ s.receiverCompetent = false ∧
    s.knownCompetent ≠ none
  compliant s c := ∃ o, s.knownCompetent = some o ∧ c = .sendTo o

def witness : Situation :=
  { boundBody := true, submission := true, byPost := true, addressedTo := some .ministryA
    receiverCompetent := false, knownCompetent := some .ministryA }

/-- A party's request to ministry A of the canton comes by post to another ministry, which is not competent and knows that A
is. If delivery to A takes significant cost, the rulebook leaves only the return to the sender; the federal law requires the
request to be sent to A. Two legal orders, no clause giving way: no reconciling rule applies. -/
theorem conflict (h : Determined [znacajniTroskovi] witness) :
    GenuineConflict rulebook.toNorm procedureLaw.toNorm := by
  have hc : znacajniTroskovi.Holds witness := h _ (by simp)
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, rulebook, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, procedureLaw, witness])
  · intro c ⟨hr, o, _, ho⟩
    rcases hr with hr | ⟨hn, _⟩
    · rw [hr] at ho; cases ho
    · exact hn hc

def witnessOther : Situation := { witness with addressedTo := some .ministryB }

/-- The request is addressed to ministry B, but A is competent and the body it reached knows it. The rulebook sends it back
or to B, the law to A, whatever the cost. -/
theorem conflict_other_addressee : GenuineConflict rulebook.toNorm procedureLaw.toNorm := by
  refine ⟨witnessOther, ⟨?_, ?_, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, rulebook, witnessOther, witness])
  · exact Norm.applies_of_no_exceptions rfl (by simp [Duty.toNorm, procedureLaw, witnessOther, witness])
  · intro c ⟨hr, o, hk, ho⟩
    have hA : o = .ministryA := by
      have : some Organ.ministryA = some o := hk
      cases this; rfl
    subst hA
    rcases hr with hr | ⟨_, o', ha, ho'⟩
    · rw [hr] at ho; cases ho
    · have hB : o' = .ministryB := by
        have : some Organ.ministryB = some o' := ha
        cases this; rfl
      subst hB
      rw [ho] at ho'; cases ho'

/-- Control: where the addressee is the competent body and delivery takes no significant cost, sending it there honours
both norms. -/
theorem no_clash_if_cheap (s : Situation) (o : Organ) (ha : s.addressedTo = some o)
    (hk : s.knownCompetent = some o) (hc : ¬ znacajniTroskovi.Holds s) :
    ¬ Collide rulebook.toNorm procedureLaw.toNorm s :=
  fun h => h.2.2 (.sendTo o) ⟨Or.inr ⟨hc, o, ha, rfl⟩, o, hk, rfl⟩

end BihLaw.Findings.Bih1918CrossCheck
