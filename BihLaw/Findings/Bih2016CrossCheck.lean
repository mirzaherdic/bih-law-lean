import BihLaw.Defeasible

/-!
# BIH-2016, cross-check (MH-1785)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

An authorised organisation never reported a change of its staff, equipment or organisation, and still meets every
condition. The rulebook orders the minister to withdraw the licence; the law gives it for four years and does not list
this ground.
-/

namespace BihLaw.Findings.Bih2016CrossCheck

/-- Whether a change was reported to the Ministry. One reported on a later day is not modelled: 'odmah' (rulebook čl. 19
st. 3) has no number of days, and the finding does not need it. -/
inductive Report where
  | sameDay
  | never
  deriving DecidableEq

/-- A licence and what the minister knows of its holder. -/
structure Licence where
  /-- full months since the licence was issued -/
  monthsHeld : Nat
  /-- a) the conditions for the licence are still met -/
  meetsConditions : Bool
  /-- b) 'izdata na osnovu neistinitih podataka' -/
  untrueData : Bool
  /-- c) the Ministry's supervision under čl. 68 found the tasks not done under the law and its bylaws -/
  supervisionFoundBreach : Bool
  /-- d) the labour inspectorate found so and proposed the withdrawal -/
  inspectorateProposes : Bool
  /-- e) the documentation and report due by 15 January were not sent -/
  yearlyDocumentsMissed : Bool
  /-- a change 'u pogledu organizacijskih, kadrovskih, tehničkih i drugih uvjeta', and when it was reported -/
  change : Option Report
  /-- a case in which the law on administrative procedure or another law lets the decision be undone -/
  otherLawGround : Bool

/-- What the minister does. -/
structure Conduct where
  withdraws : Bool

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti na radu",
    gazette := "Službene novine Federacije BiH 79/20", article }

def procedureArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o upravnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

def rulebookArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article }

/-- čl. 19 st. 3: 'dužna je Ministarstvu odmah prijaviti svaku promjenu'. A change never reported breaks it whatever
'odmah' means. -/
def NotReportedAtOnce (s : Licence) : Prop :=
  match s.change with
  | none | some .sameDay => False
  | some .never => True

/-- čl. 21 st. 1 tač. e: 'Dozvolu iz člana 4. ovog pravilnika federalni ministar će oduzeti: … ako ne postupi u skladu
sa obavezama propisanim u članu 19. st. (3) i (4)'; here st. 3 (st. 4 repeats čl. 64 st. 3 of the law). -/
def withdrawForUnreportedChange : Norm Licence Conduct :=
  { source := rulebookArt "čl. 21 st. 1 tač. e"
    enacted := 20210325
    scope := fun s => s.monthsHeld < 48 ∧ NotReportedAtOnce s
    deontic := .duty fun _ c => c.withdraws = true }

/-- čl. 64 st. 4: the five grounds on which 'federalni ministar će oduzeti' the licence. e) names only 'obavezama
propisanim u stavu (3) ovog člana', the yearly documentation. -/
def listedGrounds : Exception Licence :=
  { source := lawArt "čl. 64 st. 4"
    holds := fun s => s.meetsConditions = false ∨ s.untrueData = true ∨ s.supervisionFoundBreach = true ∨
      s.inspectorateProposes = true ∨ s.yearlyDocumentsMissed = true }

/-- Zakon o upravnom postupku čl. 12: a decision that is final in the administrative procedure 'a kojim je stranka stekla
neko pravo … može se poništiti, ukinuti ili izmijeniti samo u slučajevima koji su ovim ili drugim zakonom predviđeni'
(čl. 13 says the same of a 'pravomoćno rješenje'). -/
def otherStatutoryCases : Exception Licence :=
  { source := procedureArt "čl. 12", holds := fun s => s.otherLawGround = true }

/-- čl. 64 st. 2: 'Dozvola iz stava (1) ovog člana se izdaje na određeno vrijeme u trajanju od četiri godine.' No appeal
lies against the licence (čl. 65 st. 1), so it is final when issued, and only a law can say when it is taken away
(čl. 12 above). The list of st. 4 is therefore closed against a bylaw, though it does not say 'samo'. -/
def licenceLastsFourYears : Norm Licence Conduct :=
  { source := lawArt "čl. 64 st. 2"
    enacted := 20201107
    scope := fun s => s.monthsHeld < 48
    exceptions := [listedGrounds, otherStatutoryCases]
    deontic := .duty fun _ c => c.withdraws = false }

/-- A year into its licence an organisation replaced one engineer by another with the same qualifications and did not
report it; the Ministry heard of it from a client. The yearly documentation is not yet due. -/
def silentReplacement : Licence :=
  { monthsHeld := 12, meetsConditions := true, untrueData := false, supervisionFoundBreach := false,
    inspectorateProposes := false, yearlyDocumentsMissed := false, change := some .never, otherLawGround := false }

/-- The rulebook orders the withdrawal; the law keeps the licence in force. Different ranks: not settled. -/
theorem conflict : GenuineConflict withdrawForUnreportedChange licenceLastsFourYears := by
  refine ⟨silentReplacement, ⟨?_, ⟨show (12:Nat) < 48 by decide, ?_⟩, ?_⟩, ?_⟩
  · exact Norm.applies_of_no_exceptions rfl ⟨by decide, trivial⟩
  · intro e he
    simp only [licenceLastsFourYears, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl <;> simp [listedGrounds, otherStatutoryCases, silentReplacement]
  · intro c h
    have h1 : c.withdraws = true := h.1
    have h2 : c.withdraws = false := h.2
    rw [h1] at h2
    cases h2
  · exact unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-! ## Control -/

/-- Where a ground of the law is present as well (as a proposal of the inspectorate), nothing collides. -/
theorem no_collision_on_listed_ground (s : Licence) (h : listedGrounds.holds s) :
    ¬ Collide withdrawForUnreportedChange licenceLastsFourYears s :=
  not_collide_of_defeated_right ⟨listedGrounds, by simp [licenceLastsFourYears], h⟩

end BihLaw.Findings.Bih2016CrossCheck
