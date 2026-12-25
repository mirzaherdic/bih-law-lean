import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1532, cross-check (MH-1411)

Second formalization, written without reading `BihLaw.Findings.Bih1532` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/canton-10/zakon-o-radu/articles.jsonl` and
`corpus/fbih/zakon-o-reprezentativnosti-sindikata-i-udruzenja-poslodavaca/articles.jsonl`.

**Kanton 10**, Zakon o radu čl. 132: "Sindikat i poslodavci, odnosno njihove udruge, mogu podnijeti zahtjev za
preispitivanje utvrđene reprezentativnosti, ukoliko smatraju da su promijenjene činjenice na temelju kojih je utvrđena
reprezentativnost po isteku roka od jedne godine od dostave rješenja o utvrđivanju reprezentativnosti."

**Federation**, Zakon o reprezentativnosti čl. 23: the same sentence with "po isteku roka od 30 dana od dostave rješenja o
utvrđivanju reprezentativnosti".

**Readings.**

* Both articles attach the time limit to the request, not to the change of the facts (the federal text sets it off by a
  comma). The canton's "mogu … po isteku roka od jedne godine" would say nothing if a request before that day were also
  allowed, so it forbids the earlier request: a duty. The federal article allows the request from the 31st day: a
  permission.
* *Who may ask.* Čl. 23 names unions, employers and their associations; čl. 24 st. 1 gives the request about a union at an
  employer to "zainteresovani sindikat", čl. 25 st. 1 the one about a canton to a union or an association "istog nivoa
  organizovanja, istog područja ili oblasti djelatnosti". The federal permission is encoded with those limits; the
  cantonal rule binds every person čl. 132 names.
* *Which representativeness.* In the canton's law, of a union at an employer (čl. 129) and of a union or an employers'
  association for the canton (čl. 130). The federal law has both levels (čl. 20, 21 st. 2, 24, 25). Without a decision
  (one union only, or an agreement of the unions, čl. 123, 125) there is no service from which to count: a condition.

**The cantonal chapter is in force.** Čl. 171 st. 2: "Odredbe čl. 122. - 136. ovoga zakona prestat će važiti donošenjem posebnog
propisa o reprezentativnosti sindikata i udruge poslodavaca." The federal law was published on 22. 12. 2021 and has been in
force since 30. 12. 2021; the canton's law since 21. 9. 2022. "Prestat će" speaks of an adoption still to come, and čl. 175
gives the unions six months from the entry into force to ask for representativeness under čl. 129 and 130: a chapter that the
earlier federal law had already ended would have had no such first requests. The clause is an exception here, for a
special regulation adopted after the canton's law. On the other reading, that the federal law of 2021 is that regulation,
the exception holds and nothing collides (`no_conflict_if_chapter_ended`). The federal čl. 34 ends čl. 122-136 of the federal
Zakon o radu and names no cantonal law.

**Čl. 1 of both laws** ("ako drugim zakonom … nije drukčije [drugačije] određeno"). The federal law does not give way to the canton's;
whether the canton's gives way to the federal one is open (see the correction below). For its standing beside the
federal law: it regulates representativeness itself and says in čl. 171 st. 2 by what the chapter ends; if čl. 1
already gave way to the federal law then in force, čl. 122-136, 171 st. 2 and 175 would have had no effect from the first
day. The federal law regulates the level of the canton itself (čl. 7, 8, 14, 15, 21, 25) and leaves nothing of it to cantonal
law. A law on some other matter that provides otherwise is an exception to both. If both clauses reached the other law
they would point both ways and settle nothing (`conflict_if_both_yield`); only if the cantonal clause reached the federal law
and the federal one not the cantonal would the pair be settled, for the federal law (`settled_if_only_canton_yields`).

*Corrected after the comparison (MH-1411):* the version committed before the first module was opened ("MH-1411: blind second
formalizations of BIH-1532 and BIH-1533") decided that the canton's čl. 1 does not reach the federal law, because čl. 122-136, 171 st. 2
and 175 would otherwise have had no effect from the first day. That is a strong argument, but the words "drugim zakonom" have no limit
and the federal law is a special law on this very subject: the text does not decide it, and the conflict depends on it
(`settled_if_only_canton_yields` showed that already). The first module is right to leave it open, so it is now an `OpenTerm`
(`federalLawIsNoOtherLaw`) in the cantonal norm. The norms, the witness and the collision are otherwise as committed blind.

**Priority.** Two legal orders: neither specialis nor posterior reaches across them.
-/

namespace BihLaw.Findings.Bih1532CrossCheck

open BihLaw

/-- Whose established representativeness is to be reviewed. -/
inductive Subject where
  /-- a union at an employer (K10 čl. 129, FBiH čl. 20) -/
  | unionAtEmployer
  /-- a union for the canton or a branch in it (K10 čl. 125, 130, FBiH čl. 21 st. 2) -/
  | unionInCanton
  /-- an employers' association for the canton (K10 čl. 130, FBiH čl. 21 st. 2) -/
  | associationInCanton
  deriving Repr, DecidableEq

/-- Who asks: "Sindikat i poslodavci, odnosno njihove udruge". -/
inductive Requester where
  | union
  | employer
  | employersAssociation
  deriving Repr, DecidableEq

/-- A day on which somebody thinks of asking for a review. -/
structure Situation where
  /-- the employer, or the area of the representativeness, is in Kanton 10 -/
  inCanton10 : Bool
  subject : Subject
  requester : Requester
  /-- an interested union (FBiH čl. 24 st. 1), or one of the same level and area or activity (čl. 25 st. 1) -/
  interestedOrSameLevel : Bool
  /-- "ukoliko smatraju da su promijenjene činjenice" -/
  believesFactsChanged : Bool
  /-- the representativeness was established by a decision, and the decision was served -/
  decisionServed : Bool
  /-- days since the service of the decision -/
  daysSinceService : Nat
  /-- a 29 February falls in the year that began with the service -/
  leapYear : Bool
  /-- a special regulation on representativeness was adopted after the canton's law (K10 čl. 171 st. 2) -/
  chapterEnded : Bool
  /-- a law on another matter, or a treaty, provides otherwise (čl. 1) -/
  otherLaw : Bool
  deriving Repr, DecidableEq

/-- Whether the request for review is submitted on that day. -/
inductive Conduct where
  | submits
  | waits
  deriving Repr, DecidableEq

/-- The length in days of the year counted from the service. -/
def oneYear (s : Situation) : Nat := if s.leapYear then 366 else 365

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o radu",
    gazette := "Narodne novine Hercegbosanske županije 10/22", article := article }

def fbihSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o reprezentativnosti sindikata i udruženja poslodavaca",
    gazette := "Službene novine Federacije BiH 103/21", article := article }

/-- K10 čl. 1: the law governs its matters "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno". Held to be met when the
federal special law 103/21 is not such another law, so that the canton's own rules apply beside it. Added after the comparison. -/
def federalLawIsNoOtherLaw : OpenTerm Situation :=
  { term := "ako drugim zakonom ili međunarodnim ugovorom nije drukčije određeno"
    source := cantonSource "čl. 1"
    decidedBy := "the body applying the cantonal law (the cantonal ministry of labour, the employer), under court review"
    why := "the law does not say whether the special federal law on representativeness, older than it, is such another law" }

/-- Who may ask under FBiH čl. 24 st. 1 ("podnosi zainteresovani sindikat") and čl. 25 st. 1 ("može podnijeti sindikat odnosno
udruženje poslodavaca istog nivoa organizovanja, istog područja ili oblasti djelatnosti"). -/
def mayAskFbih (s : Situation) : Prop :=
  s.interestedOrSameLevel = true ∧
    match s.subject with
    | .unionAtEmployer => s.requester = .union
    | .unionInCanton => s.requester = .union
    | .associationInCanton => s.requester = .employersAssociation

/-- FBiH čl. 23 with čl. 24 st. 1 and 25 st. 1: "mogu podnijeti zahtjev …, ukoliko smatraju da su promijenjene činjenice …, po
isteku roka od 30 dana od dostave rješenja". Exception: čl. 1. -/
def fbihReview : Norm Situation Conduct :=
  { source := fbihSource "čl. 23",
    enacted := 20211230,
    scope := fun s => mayAskFbih s ∧ s.believesFactsChanged = true ∧ s.decisionServed = true ∧ 30 < s.daysSinceService,
    exceptions := [{ source := fbihSource "čl. 1", holds := fun s => s.otherLaw = true }],
    deontic := .permission fun _ c => c = .submits }

/-- K10 čl. 132: "mogu podnijeti zahtjev … po isteku roka od jedne godine od dostave rješenja": a union, an employer or an
association may not submit it earlier. It binds all three requesters, so the scope names none. Čl. 1 is an
open term. Exceptions: čl. 171 st. 2
and čl. 1. -/
def cantonWait : Norm Situation Conduct :=
  { source := cantonSource "čl. 132",
    enacted := 20220921,
    scope := fun s => federalLawIsNoOtherLaw.Holds s ∧ s.inCanton10 = true ∧ s.decisionServed = true,
    exceptions :=
      [ { source := cantonSource "čl. 171 st. 2", holds := fun s => s.chapterEnded = true },
        { source := cantonSource "čl. 1", holds := fun s => s.otherLaw = true } ],
    deontic := .duty fun s c => c = .submits → oneYear s < s.daysSinceService }

/-- Two unions at an employer in Livno; one was found representative, and 60 days after the decision was served the other,
to which many members have gone over, wants a review. No special regulation has been adopted since the canton's law. -/
def witness : Situation :=
  { inCanton10 := true, subject := .unionAtEmployer, requester := .union, interestedOrSameLevel := true,
    believesFactsChanged := true, decisionServed := true, daysSinceService := 60, leapYear := false,
    chapterEnded := false, otherLaw := false }

theorem fbih_applies : fbihReview.applies witness := by
  refine ⟨⟨⟨rfl, rfl⟩, rfl, rfl, by decide⟩, ?_⟩
  simp [fbihReview, witness]

theorem canton_applies (h : Determined [federalLawIsNoOtherLaw] witness) : cantonWait.applies witness := by
  refine ⟨⟨h _ (List.mem_singleton.2 rfl), rfl, rfl⟩, ?_⟩
  simp [cantonWait, witness]

theorem collide (h : Determined [federalLawIsNoOtherLaw] witness) : Collide fbihReview cantonWait witness :=
  ⟨fbih_applies, canton_applies h, .submits, rfl, fun h => absurd (h rfl) (by decide)⟩

/-- On the 60th day the interested union may submit its request under the federal law, and may not under the canton's, which
makes it wait for a year, **if** the federal law is no "drugi zakon" in čl. 1 of the canton's. Two legal orders, and neither law gives way to the other. -/
theorem conflict (h : Determined [federalLawIsNoOtherLaw] witness) :
    GenuineConflict fbihReview cantonWait :=
  ⟨witness, collide h, unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-- The same if čl. 1 of each law reached the other: the clauses then point both ways. -/
theorem conflict_if_both_yield (h : Determined [federalLawIsNoOtherLaw] witness) :
    GenuineConflict { fbihReview with yields := fun src => src.jurisdiction = .canton "10" }
      { cantonWait with yields := fun src => src.jurisdiction = .fbih } :=
  ⟨witness, collide h, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- The same question put as a priority clause: if only the canton's law gave way, the federal article would be settled over it. -/
theorem settled_if_only_canton_yields :
    Settled fbihReview { cantonWait with yields := fun src => src.jurisdiction = .fbih } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (fun h => by cases h)
  | posterior => exact absurd hp.1 (fun h => by cases h)
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · cases h
    · cases h
    · exact h

/-- The other reading of the canton's čl. 1: where the federal law is a "drugi zakon", the cantonal rule gives way and nothing collides. -/
theorem no_conflict_if_other_law (s : Situation) (h : ¬ federalLawIsNoOtherLaw.Holds s) :
    ¬ GenuineConflictAt fbihReview cantonWait s :=
  fun hg => h hg.1.2.1.1.1

/-- What the reading of čl. 171 st. 2 excludes: once the special regulation it means is adopted, nothing collides. -/
theorem no_conflict_if_chapter_ended (s : Situation) (h : s.chapterEnded = true) :
    ¬ GenuineConflictAt fbihReview cantonWait s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.mem_cons_self _ _, h⟩)

/-- After a year both laws allow the request. -/
theorem no_collision_after_a_year (s : Situation) (h : oneYear s < s.daysSinceService) :
    ¬ Collide fbihReview cantonWait s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih1532CrossCheck
