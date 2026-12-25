import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1533, cross-check (MH-1411)

Second formalization, written without reading `BihLaw.Findings.Bih1533` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the articles in `corpus/canton-10/zakon-o-radu/articles.jsonl` and
`corpus/fbih/zakon-o-reprezentativnosti-sindikata-i-udruzenja-poslodavaca/articles.jsonl`.

**Kanton 10**, Zakon o radu čl. 129 st. 5: "Ako poslodavac u roku iz stavka 4. ovoga članka [15 dana od dana podnošenja zahtjeva]
ne utvrdi reprezentativnost sindikata ili ukoliko sindikat smatra da mu reprezentativnost nije utvrđena sukladno ovom zakonu, o
reprezentativnosti sindikata kod poslodavca može, na zahtjev sindikata, odlučivati županijsko ministarstvo mjerodavno za rad."
Čl. 5: the employer is "fizička ili pravna osoba koja radniku daje posao na temelju ugovora o radu", whoever founded it. Čl. 123:
the procedure is open where several unions act at the employer and have not agreed in writing which are representative.

**Federation**, Zakon o reprezentativnosti čl. 20 st. 5: the same, after 30 days (st. 4), "može, na zahtjev tog sindikata, da
odlučuje federalno odnosno kantonalno ministarstvo nadležno za rad". St. 6: "U slučajevima iz stava (5) ovog člana federalno
ministarstvo nadležno za rad odlučuje kada se radi o utvrđivanju reprezentativnosti kod poslodavaca u kojima Vlada Federacije Bosne
i Hercegovine vrši ovlaštenja na osnovu državnog kapitala iz nadležnosti Federacije, u federalnim organima uprave, upravnim
organizacijama, pravnim licima s javnim ovlaštenjima na teritoriji Federacije, kao i javnim ustanovama i javnim preduzećima čiji je
osnivač Federacija." St. 7: the cantonal ministry decides "kod svih drugih poslodavaca prema mjestu sjedišta poslodavca".

**Readings.**

* St. 6 and 7 divide the cases of st. 5 without a remainder. At an employer of st. 6 the cantonal ministry may not decide: a duty.
  Neither ministry has to act without a request ("može, na zahtjev"), so not deciding is no breach in this model.
* The canton's st. 5 lets the cantonal ministry decide, at every employer of čl. 5: a permission. It has no limit for federal
  bodies or companies, and no other article of the law takes them out.
* The two time limits differ (15 and 30 days). The norms collide where both have run out, or where the union contests how its
  representativeness was established, whatever the day.
* The federal law asks for no failed agreement between unions; the canton's čl. 123 st. 4 does. It is a condition of the cantonal
  norm.

**The cantonal chapter is in force.** Čl. 171 st. 2: čl. 122-136 "prestat će važiti donošenjem posebnog propisa o reprezentativnosti
sindikata i udruge poslodavaca". The federal law (in force since 30. 12. 2021) is older than the canton's (21. 9. 2022); "prestat će"
speaks of an adoption still to come, and čl. 175 gives the unions six months from the entry into force for requests under čl. 129,
which a chapter already ended could not receive. The clause is an exception, for a special regulation adopted later. If the federal
law of 2021 were that regulation, nothing would collide (`no_conflict_if_chapter_ended`).

**Čl. 1 of both laws** ("ako drugim zakonom … nije drukčije [drugačije] određeno"). The federal law does not give way to the canton's;
whether the canton's gives way to the federal one is open (see the correction below). For its standing beside the federal law: the
canton's čl. 122-136, 171 st. 2 and 175 would otherwise have had no effect from the first day. The federal law itself divides the
decisions between the ministries. A law on another matter that provides otherwise is an exception to both. If both clauses reached
the other law they would settle nothing (`conflict_if_both_yield`); only if the cantonal clause alone did would the pair be settled,
for the federal law (`settled_if_only_canton_yields`).

*Corrected after the comparison (MH-1411):* the version committed before the first module was opened ("MH-1411: blind second
formalizations of BIH-1532 and BIH-1533") decided that the canton's čl. 1 does not reach the federal law, because čl. 122-136, 171 st. 2
and 175 would otherwise have had no effect from the first day. That is a strong argument, but the words "drugim zakonom" have no limit
and the federal law is a special law on this very subject: the text does not decide it, and the conflict depends on it
(`settled_if_only_canton_yields` showed that already). The first module is right to leave it open, so it is now an `OpenTerm`
(`federalLawIsNoOtherLaw`) in the cantonal norm. The norms, the witness and the collision are otherwise as committed blind.

**Priority.** Two legal orders: neither specialis nor posterior reaches across them.
-/

namespace BihLaw.Findings.Bih1533CrossCheck

open BihLaw

/-- The employer, by the classes of FBiH čl. 20 st. 6 and 7. -/
inductive EmployerClass where
  /-- the Government of the Federation exercises powers based on state capital -/
  | federalStateCapital
  /-- "federalni organi uprave, upravne organizacije" -/
  | federalAdministration
  /-- "pravna lica s javnim ovlaštenjima na teritoriji Federacije" -/
  | publicAuthorityInFederation
  /-- "javne ustanove i javna preduzeća čiji je osnivač Federacija" -/
  | foundedByFederation
  /-- "svi drugi poslodavci" (st. 7) -/
  | other
  deriving Repr, DecidableEq

/-- A union that asked its employer to establish its representativeness, and now asks a ministry. -/
structure Situation where
  /-- the employer is in Kanton 10 -/
  inCanton10 : Bool
  employerClass : EmployerClass
  /-- it gives work on a contract of employment (K10 čl. 5) -/
  employsByContract : Bool
  /-- several unions act at the employer (K10 čl. 123 st. 2, 4) -/
  severalUnions : Bool
  /-- the unions have agreed in writing which are representative (K10 čl. 123 st. 2) -/
  unionsAgreed : Bool
  /-- the union asked the employer (K10 čl. 129 st. 1, FBiH čl. 20 st. 1) -/
  askedEmployer : Bool
  daysSinceRequest : Nat
  /-- the day after the request on which the employer established the representativeness, if it did -/
  establishedOnDay : Option Nat
  /-- the union considers that its representativeness was not established in accordance with the law -/
  unionContests : Bool
  /-- the union asks a ministry to decide ("na zahtjev [tog] sindikata") -/
  asksMinistry : Bool
  /-- a special regulation on representativeness was adopted after the canton's law (K10 čl. 171 st. 2) -/
  chapterEnded : Bool
  /-- a law on another matter, or a treaty, provides otherwise (čl. 1) -/
  otherLaw : Bool
  deriving Repr, DecidableEq

/-- Which ministry of labour decides on the union's representativeness. -/
inductive Decision where
  | federalMinistry
  | cantonalMinistry
  | nobody
  deriving Repr, DecidableEq

/-- "Ako poslodavac u roku … ne utvrdi reprezentativnost": the time limit has run out without a decision establishing it. -/
def notEstablishedWithin (limit : Nat) (s : Situation) : Prop :=
  limit < s.daysSinceRequest ∧ ∀ d, s.establishedOnDay = some d → limit < d

/-- The case of K10 čl. 129 st. 5 and FBiH čl. 20 st. 5, worded alike but for the time limit. -/
def mayGoToMinistry (limit : Nat) (s : Situation) : Prop :=
  s.askedEmployer = true ∧ (notEstablishedWithin limit s ∨ s.unionContests = true) ∧ s.asksMinistry = true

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

/-- K10 čl. 129 st. 5 with st. 1 and 4, čl. 5 and čl. 123 st. 4: "može, na zahtjev sindikata, odlučivati županijsko ministarstvo
mjerodavno za rad". Čl. 1 is an open term. Exceptions: čl. 171 st. 2 and čl. 1. -/
def cantonDecides : Norm Situation Decision :=
  { source := cantonSource "čl. 129 st. 5",
    enacted := 20220921,
    scope := fun s => federalLawIsNoOtherLaw.Holds s ∧ s.inCanton10 = true ∧ s.employsByContract = true ∧ s.severalUnions = true ∧ s.unionsAgreed = false ∧
      mayGoToMinistry 15 s,
    exceptions :=
      [ { source := cantonSource "čl. 171 st. 2", holds := fun s => s.chapterEnded = true },
        { source := cantonSource "čl. 1", holds := fun s => s.otherLaw = true } ],
    deontic := .permission fun _ c => c = .cantonalMinistry }

/-- FBiH čl. 20 st. 6 with st. 4, 5 and 7: at the employers it lists "federalno ministarstvo nadležno za rad odlučuje", so not
the cantonal one. Exception: čl. 1. -/
def fbihDecides : Norm Situation Decision :=
  { source := fbihSource "čl. 20 st. 6",
    enacted := 20211230,
    scope := fun s => s.employerClass ≠ .other ∧ mayGoToMinistry 30 s,
    exceptions := [{ source := fbihSource "čl. 1", holds := fun s => s.otherLaw = true }],
    deontic := .duty fun _ c => c ≠ .cantonalMinistry }

/-- A public company founded by the Federation, in Kanton 10, with two unions that have not agreed. One asked the company to
establish its representativeness; 40 days later there is no decision, and it turns to a ministry. No special regulation has
been adopted since the canton's law. -/
def witness : Situation :=
  { inCanton10 := true, employerClass := .foundedByFederation, employsByContract := true, severalUnions := true,
    unionsAgreed := false, askedEmployer := true, daysSinceRequest := 40, establishedOnDay := none, unionContests := false,
    asksMinistry := true, chapterEnded := false, otherLaw := false }

theorem canton_applies (h : Determined [federalLawIsNoOtherLaw] witness) : cantonDecides.applies witness := by
  refine ⟨⟨h _ (List.mem_singleton.2 rfl), rfl, rfl, rfl, rfl, rfl, Or.inl ⟨by decide, fun d h => by cases h⟩, rfl⟩, ?_⟩
  simp [cantonDecides, witness]

theorem fbih_applies : fbihDecides.applies witness := by
  refine ⟨⟨by decide, rfl, Or.inl ⟨by decide, fun d h => by cases h⟩, rfl⟩, ?_⟩
  simp [fbihDecides, witness]

theorem collide (h : Determined [federalLawIsNoOtherLaw] witness) : Collide cantonDecides fbihDecides witness :=
  ⟨canton_applies h, fbih_applies, .cantonalMinistry, rfl, fun h => h rfl⟩

/-- The canton's law lets the cantonal ministry decide on the union at the company of the Federation; the federal law gives that
decision to the federal ministry. **If** the federal law is no "drugi zakon" in čl. 1 of the canton's, both govern. Two legal orders, and neither law gives way to the other. -/
theorem conflict (h : Determined [federalLawIsNoOtherLaw] witness) :
    GenuineConflict cantonDecides fbihDecides :=
  ⟨witness, collide h, unsettled_of_order_ne (fun h => by cases h) (fun h => h) (fun h => h)⟩

/-- The same if čl. 1 of each law reached the other: the clauses then point both ways. -/
theorem conflict_if_both_yield (h : Determined [federalLawIsNoOtherLaw] witness) :
    GenuineConflict { cantonDecides with yields := fun src => src.jurisdiction = .fbih }
      { fbihDecides with yields := fun src => src.jurisdiction = .canton "10" } :=
  ⟨witness, collide h, fun h => h.2 .express (Or.inl rfl), fun h => h.2 .express (Or.inl rfl)⟩

/-- The same question put as a priority clause: if only the canton's law gave way, the federal article would be settled over it. -/
theorem settled_if_only_canton_yields :
    Settled fbihDecides { cantonDecides with yields := fun src => src.jurisdiction = .fbih } := by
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
    ¬ GenuineConflictAt cantonDecides fbihDecides s :=
  fun hg => h hg.1.1.1.1

/-- What the reading of čl. 171 st. 2 excludes: once the special regulation it means is adopted, nothing collides. -/
theorem no_conflict_if_chapter_ended (s : Situation) (h : s.chapterEnded = true) :
    ¬ GenuineConflictAt cantonDecides fbihDecides s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.mem_cons_self _ _, h⟩)

/-- At every other employer the federal law too leaves the decision to the cantonal ministry (st. 7): nothing collides. -/
theorem no_collision_at_other_employers (s : Situation) (h : s.employerClass = .other) :
    ¬ Collide cantonDecides fbihDecides s :=
  fun hc => hc.2.1.1.1 h

end BihLaw.Findings.Bih1533CrossCheck
