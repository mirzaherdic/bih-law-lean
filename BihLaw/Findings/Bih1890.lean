import BihLaw.Defeasible

/-!
# BIH-1890: stateless person's travel document while proceedings run and the body conducting them consents: a right (state Zakon o putnim ispravama čl. 3 st. 2, Zakon o strancima čl. 44 st. 1 tač. a) vs refused (rulebook 65/16 čl. 7 st. 1 tač. c)

Formalized in MH-1390. The application type and the law's right defined here are used by BIH-1891 and BIH-1892 too.

Zakon o putnim ispravama Bosne i Hercegovine ("travel law", 4/97 with its amendments applied; paragraphs counted by position).
* Čl. 3 st. 2 (inserted by 33/08): 'lice bez državljanstva koje ima odobren boravak u Bosni i Hercegovini ima pravo na putnu ispravu za lica
  bez državljanstva, … u skladu s ovim Zakonom i Zakonom o kretanju i boravku stranaca i azilu.' The law it names was replaced by the Zakon o
  strancima (88/15). The right is given within the two **laws**, so the grounds of refusal of both are its exceptions.
* Čl. 21 st. 1: refusal 1. of an application without the documents, 2. 'u skladu sa zakonom o krivičnom postupku', 3. on a claim with an
  enforceable title, 'na zahtjev nadležnog suda'. St. 2: it may be refused on a well-founded suspicion of drug, customs or trade offences.
* Čl. 22 speaks of a refusal 'u smislu člana 21. ovog zakona ili iz drugih razloga'. It gives an appeal; it names no further ground and gives
  no body the power to make one.
* Čl. 25a st. 2: a protective measure may ban the issue for up to two years.

Zakon o strancima ("aliens law", 88/15, 34/21, 63/23).
* Čl. 44 st. 1: 'Putna isprava za stranca neće se izdati strancu: a) protiv kojeg se vodi krivični ili prekršajni postupak, osim ako postoji
  saglasnost organa koji vodi postupak; b) koji je osuđen … dok kaznu ne izdrži …; ili c) ako to zahtijevaju razlozi zaštite javnog poretka,
  sigurnosti ili javnog zdravlja BiH.' Čl. 41: the document for a stateless person is such a document.
* Čl. 42 st. 1: these documents are issued 'pod uslovima utvrđenim međunarodnim konvencijama'. The convention of 1954 is not in the corpus; that
  its conditions are met is a condition of the right (`conventionConditions`), so the theorem speaks only of a case in which they are.

Pravilnik o putnoj ispravi za lice bez državljanstva (65/16).
* Čl. 7 st. 1: 'Zahtjev za izdavanje putne isprave odbit će se podnosiocu zahtjeva u sljedećim slučajevima: … c) ako se protiv podnosioca
  zahtjeva vodi krivični ili prekršajni postupak, osim ako nema saglasnosti organa koji vodi postupak;'

**The reading.** The rulebook is read as printed: refusal while proceedings run, except where there is **no** consent. That is the reverse of the
law, and 'nema' is probably a slip for 'ima'. The printed text is the one in force; no correction of it was found in the gazette's act lists
(`meta.json` of the act). On the corrected words nothing collides (`no_collision_if_corrected`).
-/

namespace BihLaw.Findings.Bih1890

/-- How much of the approved residence is left on the day of the application (BIH-1892). -/
inductive TimeLeft where
  /-- permanent residence: 'u neograničenom trajanju' (aliens law čl. 47 st. 5) -/
  | unlimited
  | overThreeMonths
  | exactlyThreeMonths
  | underThreeMonths
  deriving DecidableEq, Repr

/-- An application for the travel document for stateless persons. -/
structure Application where
  /-- aliens law čl. 6 tač. b -/
  stateless : Bool
  /-- 'ima odobren boravak u Bosni i Hercegovini' (travel law čl. 3 st. 2). -/
  residenceApproved : Bool
  timeLeft : TimeLeft
  /-- The conditions of the international conventions are met (aliens law čl. 42 st. 1). -/
  conventionConditions : Bool
  /-- The form is filled in and the documents are enclosed (travel law čl. 21 st. 1 item 1). -/
  complete : Bool
  /-- Criminal or misdemeanour proceedings run against the applicant. -/
  proceedings : Bool
  /-- The body conducting them has consented. -/
  consent : Bool
  /-- A bar under the law on criminal procedure (travel law čl. 21 st. 1 item 2). -/
  procedureCodeBar : Bool
  /-- A penalty not served, a fine, gain or damage not paid (aliens law čl. 44 st. 1 tač. b). -/
  unservedPenalty : Bool
  /-- A court has asked for the refusal over an enforceable claim (travel law čl. 21 st. 1 item 3). -/
  courtRequest : Bool
  /-- A protective measure bans the issue (travel law čl. 25a st. 2). -/
  issueBanned : Bool
  /-- The Service has started proceedings to cancel the residence or expel the applicant and has not decided (BIH-1891). -/
  cancellationStarted : Bool
  deriving DecidableEq, Repr

/-- What the Service does with the application. -/
inductive Decision where
  | issue
  | refuse
  deriving DecidableEq, Repr

def travelLawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article }

def aliensLawSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o putnoj ispravi za lice bez državljanstva",
    gazette := "Službeni glasnik BiH 65/16", article }

/-- Aliens law čl. 44 st. 1 tač. c. -/
def publicOrder : OpenTerm Application :=
  { term := "ako to zahtijevaju razlozi zaštite javnog poretka, sigurnosti ili javnog zdravlja BiH"
    source := aliensLawSrc "čl. 44 st. 1 tač. c"
    decidedBy := "the Service for foreigners' affairs, under appeal and court review"
    why := "the law gives no measure of when public order, security or public health require a refusal" }

/-- Travel law čl. 21 st. 2. -/
def smugglingSuspicion : OpenTerm Application :=
  { term := "ako se osnovano sumnja da će podnosilac zahtjeva djelovati protivno propisima"
    source := travelLawSrc "čl. 21 st. 2"
    decidedBy := "the Service for foreigners' affairs, under appeal and court review"
    why := "whether a suspicion is well founded is an assessment of the evidence" }

/-- The grounds on which the two laws refuse the document (quoted above), each an exception of the right. -/
def grounds : List (Exception Application) :=
  [ { source := travelLawSrc "čl. 21 st. 1", holds := fun a => a.complete = false },
    { source := travelLawSrc "čl. 21 st. 1", holds := fun a => a.procedureCodeBar = true },
    { source := travelLawSrc "čl. 21 st. 1", holds := fun a => a.courtRequest = true },
    { source := travelLawSrc "čl. 21 st. 2", holds := smugglingSuspicion.Holds },
    { source := travelLawSrc "čl. 25a st. 2", holds := fun a => a.issueBanned = true },
    { source := aliensLawSrc "čl. 44 st. 1 tač. a", holds := fun a => a.proceedings = true ∧ a.consent = false },
    { source := aliensLawSrc "čl. 44 st. 1 tač. b", holds := fun a => a.unservedPenalty = true },
    { source := aliensLawSrc "čl. 44 st. 1 tač. c", holds := publicOrder.Holds } ]

/-- Travel law čl. 3 st. 2 with aliens law čl. 42 st. 1 (quoted above). Conditions encoded: a stateless person, approved residence, the
conditions of the conventions. Exceptions: every ground of refusal of the two laws. Allows: the issue of the document. `enacted`: 33/08, which
inserted the paragraph. -/
def right : Norm Application Decision :=
  { source := travelLawSrc "čl. 3 st. 2"
    enacted := 20080430
    scope := fun a => a.stateless = true ∧ a.residenceApproved = true ∧ a.conventionConditions = true
    exceptions := grounds
    deontic := .permission fun _ d => d = .issue }

/-- The right governs an application that meets its conditions and none of the laws' grounds of refusal. -/
theorem right_applies {a : Application} (h1 : a.stateless = true) (h2 : a.residenceApproved = true) (h3 : a.conventionConditions = true)
    (hc : a.complete = true) (hb : a.procedureCodeBar = false) (hr : a.courtRequest = false) (hi : a.issueBanned = false)
    (hp : a.proceedings = false ∨ a.consent = true) (hu : a.unservedPenalty = false)
    (hs : ¬ smugglingSuspicion.Holds a) (ho : ¬ publicOrder.Holds a) : right.applies a := by
  refine ⟨⟨h1, h2, h3⟩, ?_⟩
  intro e he
  simp only [right, grounds, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl | rfl | rfl | rfl | rfl
  · simp [hc]
  · simp [hb]
  · simp [hr]
  · exact hs
  · simp [hi]
  · rcases hp with hp | hp <;> simp [hp]
  · simp [hu]
  · exact ho

/-- A rulebook duty to refuse on a ground `g`: čl. 7 st. 1 with čl. 5 st. 1 (a stateless person with approved residence applies). -/
def refusal (article : String) (g : Application → Prop) : Norm Application Decision :=
  { source := rulebookSrc article
    enacted := 20160910
    scope := fun a => a.stateless = true ∧ a.residenceApproved = true ∧ g a
    deontic := .duty fun _ d => d = .refuse }

/-- A bylaw against a law, and neither gives way to the other by its words: never settled. -/
theorem unsettled (n : Norm Application Decision) (hr : n.source.rank = .bylaw) (hy : ∀ src, ¬ n.yields src) :
    ¬ Settled right n ∧ ¬ Settled n right :=
  unsettled_of_rank_ne (by rw [hr]; decide) (fun h => h) (hy _)

/-- Rulebook čl. 7 st. 1 tač. c as printed (quoted above). Conditions encoded: proceedings run. Exception, in the same item: there is no
consent. Compliant: refusal. -/
def refuseDespiteConsent : Norm Application Decision :=
  { refusal "čl. 7 st. 1 tač. c" (fun a => a.proceedings = true) with
    exceptions := [{ source := rulebookSrc "čl. 7 st. 1 tač. c", holds := fun a => a.consent = false }] }

/-- Witness: a stateless person with permanent residence is the defendant in misdemeanour proceedings, and the court has consented. -/
def witness : Application :=
  { stateless := true, residenceApproved := true, timeLeft := .unlimited, conventionConditions := true, complete := true,
    proceedings := true, consent := true, procedureCodeBar := false, unservedPenalty := false, courtRequest := false,
    issueBanned := false, cancellationStarted := false }

/-- A stateless person with permanent residence is a defendant in misdemeanour proceedings and the court has consented to the travel document.
The consent lifts the bar of aliens law čl. 44 st. 1 tač. a and no other ground of the laws is present, so the person has the right to the
document. Proceedings run and it is not so that there is no consent, so the rulebook orders a refusal. The Service has not found that public
order requires a refusal, nor a well-founded suspicion under travel law čl. 21 st. 2 (hypotheses). -/
theorem conflict (ho : ¬ publicOrder.Holds witness) (hs : ¬ smugglingSuspicion.Holds witness) :
    GenuineConflict right refuseDespiteConsent :=
  ⟨witness,
    ⟨right_applies rfl rfl rfl rfl rfl rfl rfl (Or.inr rfl) rfl hs ho,
      ⟨⟨rfl, rfl, rfl⟩, by simp [refuseDespiteConsent, witness]⟩, .issue, rfl, Decision.noConfusion⟩,
    unsettled _ rfl (fun _ h => h)⟩

/-- Without the consent the law gives no right, and the rulebook's item as printed orders no refusal: the two are exact opposites. -/
theorem reversed_without_consent (a : Application) (hp : a.proceedings = true) (hc : a.consent = false) :
    ¬ right.applies a ∧ ¬ refuseDespiteConsent.applies a := by
  constructor
  · intro h
    exact h.2 { source := aliensLawSrc "čl. 44 st. 1 tač. a", holds := fun a => a.proceedings = true ∧ a.consent = false }
      (by simp [right, grounds]) ⟨hp, hc⟩
  · intro h
    exact h.2 _ (List.mem_cons_self _ _) hc

/-- The item with 'nema' corrected to 'ima'. -/
def refuseWithoutConsent : Norm Application Decision :=
  { refuseDespiteConsent with
    exceptions := [{ source := rulebookSrc "čl. 7 st. 1 tač. c", holds := fun a => a.consent = true }] }

/-- Control: on the corrected words the rulebook repeats the law and nothing collides. -/
theorem no_collision_if_corrected (a : Application) : ¬ Collide right refuseWithoutConsent a := by
  intro ⟨hr, hb, _⟩
  have hp : a.proceedings = true := hb.1.2.2
  have hc : ¬ a.consent = true := hb.2 _ (List.mem_cons_self _ _)
  exact (reversed_without_consent a hp (by simpa using hc)).1 hr

end BihLaw.Findings.Bih1890
