import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0051, cross-check (MH-284)

Second formalization, written without reading `BihLaw.Findings.Bih0051` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/fbih/`.

**The law.** Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda
FBiH), 44/22, 39/24; not an official consolidated text, amendments applied in `corpus/`):

* čl. 96 st. 1 tač. a: the employer may dismiss with notice if "takav otkaz opravdan iz ekonomskih,
  tehničkih ili organizacijskih razloga".
* čl. 96 st. 3: "Ako u periodu od jedne godine od otkazivanja ugovora o radu u smislu stava 1. tačka
  a. ovog člana, poslodavac namjerava da zaposli radnika sa istim kvalifikacijama i stepenom stručne
  spreme ili na istom radnom mjestu, prije zapošljavanja drugih lica dužan je ponuditi zaposlenje onim
  radnicima čiji su ugovori o radu otkazani."
* čl. 110 st. 3: the same duty after dismissals "u smislu člana 109." (a redundancy programme of an
  employer with more than 30 workers dismissing at least five within three months).
* čl. 1: the law governs "ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno".
* čl. 20a st. 3: the Government of FBiH prescribes the hiring procedure of st. 2 for the federal
  public sector (the Uredba below).

**The bylaw.** Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i
Hercegovine (Službene novine Federacije BiH 13/19, 9/21, 53/21; FUZIP's consolidated copy):

* čl. 1 st. 1: it governs hiring in federal institutes, agencies, directorates and administrative
  organisations, legal persons with public authority under federal law, public institutions and
  public enterprises founded by the Federation and companies in which the Federation holds more than
  50% of the capital ("poslodavac"), "osim ako posebnim propisom nije drugačije određeno"; st. 2:
  not where the civil-service rules govern hiring.
* čl. 4 st. 1: "Kod poslodavaca iz člana 1. stav (1) ove uredbe, prijem u radni odnos vrši se nakon
  provedene procedure obaveznog javnog oglašavanja."
* čl. 5: the only cases without public advertisement: a) dismissal with an offer of an amended
  contract; b) fixed term up to six months, once a year; c) fixed term under employment-service
  programmes; d) fixed term up to 12 months in a declared disaster, epidemic or state of emergency;
  e) a redundancy programme taking over a permanent worker of another company of the same concern.
* čl. 12 st. 4: "Poslodavac je dužan … donijeti odluku o prijemu u radni odnos jednog ili više
  kandidata sa liste" of successful candidates.

**The collision.** A public enterprise founded by the Federation dismissed a worker for
organisational reasons (čl. 96 st. 1 tač. a). Eight months later it decides to fill, for an
indefinite term, the same job. The law requires it to offer the job to the dismissed worker before
employing anyone else; she accepts. The Uredba allows the hiring only after a public advertisement
and from the list of successful candidates, and none of the čl. 5 cases applies. One way of filling
the job cannot be both (`conflict`; `conflict_110` for čl. 110 st. 3). A bylaw against the law, the
bylaw not yielding to it: no reconciling rule decides; *lex superior* makes the law prevail
(`law_prevails`).

**Readings.**

* "ponuditi zaposlenje" is an offer the worker can take by accepting it. Letting her apply to a public
  competition, where the result depends on the other candidates and the commission's scores, is not
  offering her the job, and employing her once she accepts is a "prijem u radni odnos" without the
  procedure of čl. 4. So the witness has her accepting the offer, and the conduct is how the job is
  filled.
* None of čl. 5's exceptions covers re-employment under čl. 96 st. 3: tač. a concerns a dismissal with
  an offer of an amended contract (the worker is still employed), tač. e a worker currently employed
  in another company of the concern. A fixed-term re-employment of up to six months (tač. b) would
  escape the Uredba; the witness's job is for an indefinite term.
* "osim ako posebnim propisom nije drugačije određeno" is read as a `yields` to special regulations
  other than the Zakon o radu, the parent law whose čl. 20a st. 3 the Uredba implements; the general
  labour law is not a "poseban propis" against its own implementing bylaw. Were the Zakon o radu such
  a special regulation, the Uredba would yield to čl. 96 st. 3 and the collision would be settled
  (the Uredba displaced for re-employment).
* Within the law itself, čl. 20a st. 2 also requires public advertisement in the public sector; that
  intra-act tension with čl. 96 st. 3 is outside this finding and is not modelled.
-/

namespace BihLaw.Findings.Bih0051CrossCheck

open BihLaw

/-- Why the earlier contract was terminated. -/
inductive Dismissal where
  | none
  /-- čl. 96 st. 1 tač. a: economic, technical or organisational reasons -/
  | economic
  /-- within a redundancy programme of čl. 109 -/
  | programme109
  | other
  deriving Repr, DecidableEq

/-- An employer that wants to fill a job, and the worker it dismissed earlier. -/
structure Situation where
  /-- one of the employers of Uredba čl. 1 st. 1 -/
  federalPublicEmployer : Bool
  /-- civil-service rules govern its hiring (Uredba čl. 1 st. 2) -/
  civilServiceRules : Bool
  /-- one of the cases of Uredba čl. 5 tač. a–e applies to this hiring -/
  art5Case : Bool
  /-- the earlier dismissal -/
  dismissal : Dismissal
  /-- the job is filled within one year of that dismissal -/
  withinYear : Bool
  /-- the employer intends to employ a worker with the same qualifications and level of education
  or on the same job -/
  intendsSameJob : Bool
  /-- the dismissed worker accepts an offer of the job -/
  dismissedAccepts : Bool
  /-- another law or international treaty provides otherwise (Zakon o radu čl. 1) -/
  otherLawOtherwise : Bool
  deriving Repr, DecidableEq

/-- How the job is filled. -/
inductive Filling where
  /-- offered to the dismissed worker, who is employed on accepting -/
  | offerToDismissed
  /-- public advertisement, selection, decision on a candidate from the list -/
  | fromListAfterAd
  /-- someone else employed directly -/
  | otherDirect
  deriving Repr, DecidableEq

def lawAct : String := "Zakon o radu"

def uredbaAct : String :=
  "Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i Hercegovine"

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := lawAct,
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article }

def uredbaSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := uredbaAct,
    gazette := "Službene novine Federacije BiH 13/19, 9/21, 53/21",
    article }

/-- Zakon o radu čl. 1. -/
def otherLaw : Exception Situation :=
  { source := lawSrc "čl. 1", holds := fun s => s.otherLawOtherwise = true }

/-- The law's own `yields`: "ako drugim zakonom … nije drugačije određeno". -/
def lawYields (src : Source) : Prop := src.rank = .law ∧ src.act ≠ lawAct

/-- The offer the dismissed worker accepts: the duty is met by employing her. -/
def reemployDuty (s : Situation) (c : Filling) : Prop :=
  s.dismissedAccepts = true → c = .offerToDismissed

/-- Zakon o radu čl. 96 st. 3. Conditions: a dismissal "u smislu stava 1. tačka a." (economic,
technical or organisational reasons), within one year, the employer intending to employ "radnika sa
istim kvalifikacijama i stepenom stručne spreme ili na istom radnom mjestu". Duty: "prije
zapošljavanja drugih lica dužan je ponuditi zaposlenje" to the dismissed worker. -/
def offerFirst : Norm Situation Filling :=
  { source := lawSrc "čl. 96 st. 3",
    scope := fun s => s.dismissal = .economic ∧ s.withinYear = true ∧ s.intendsSameJob = true,
    exceptions := [otherLaw],
    yields := lawYields,
    deontic := .duty reemployDuty }

/-- Zakon o radu čl. 110 st. 3: the same after dismissals "u smislu člana 109.". -/
def offerFirst110 : Norm Situation Filling :=
  { source := lawSrc "čl. 110 st. 3",
    scope := fun s => s.dismissal = .programme109 ∧ s.withinYear = true ∧ s.intendsSameJob = true,
    exceptions := [otherLaw],
    yields := lawYields,
    deontic := .duty reemployDuty }

/-- Uredba čl. 1 st. 2. -/
def civilService : Exception Situation :=
  { source := uredbaSrc "čl. 1 st. 2", holds := fun s => s.civilServiceRules = true }

/-- Uredba čl. 5. -/
def art5 : Exception Situation :=
  { source := uredbaSrc "čl. 5", holds := fun s => s.art5Case = true }

/-- Uredba čl. 4 st. 1 and čl. 12 st. 4. Conditions: an employer of čl. 1 st. 1 that employs someone
("prijem u radni odnos") for the job; not where civil-service rules govern (čl. 1 st. 2) or a case of
čl. 5 applies. Duty: hire "nakon provedene procedure obaveznog javnog oglašavanja", a candidate "sa
liste". Yields to special regulations ("posebnim propisom") other than its parent law. -/
def advertiseFirst : Norm Situation Filling :=
  { source := uredbaSrc "čl. 4 st. 1, čl. 12 st. 4",
    scope := fun s => s.federalPublicEmployer = true ∧ s.intendsSameJob = true,
    exceptions := [civilService, art5],
    yields := fun src => src.act ≠ lawAct ∧ src.act ≠ uredbaAct,
    deontic := .duty fun _ c => c = .fromListAfterAd }

/-- The witness: a public enterprise founded by the Federation, eight months after dismissing a
worker for organisational reasons, fills the same job for an indefinite term; the dismissed worker
accepts the offer. -/
def witness : Situation :=
  { federalPublicEmployer := true, civilServiceRules := false, art5Case := false,
    dismissal := .economic, withinYear := true, intendsSameJob := true, dismissedAccepts := true,
    otherLawOtherwise := false }

/-- The same after a redundancy programme of čl. 109. -/
def witness110 : Situation := { witness with dismissal := .programme109 }

theorem exc_uredba (s : Situation) (h1 : s.civilServiceRules = false) (h2 : s.art5Case = false) :
    ∀ e ∈ advertiseFirst.exceptions, ¬ e.holds s := by
  intro e he
  simp [advertiseFirst] at he
  rcases he with he | he <;> subst he <;> simp [civilService, art5, h1, h2]

theorem clash (s : Situation) (ha : s.dismissedAccepts = true) :
    ∀ c, ¬ (reemployDuty s c ∧ c = .fromListAfterAd) := by
  intro c ⟨h1, h2⟩
  have := h1 ha
  rw [h2] at this
  cases this

theorem collide : Collide offerFirst advertiseFirst witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, exc_uredba witness rfl rfl⟩, clash witness rfl⟩
  intro e he
  simp [offerFirst] at he
  subst he
  simp [otherLaw, witness]

theorem collide110 : Collide offerFirst110 advertiseFirst witness110 := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl⟩, exc_uredba witness110 rfl rfl⟩, clash witness110 rfl⟩
  intro e he
  simp [offerFirst110] at he
  subst he
  simp [otherLaw, witness110, witness]

theorem uredba_not_yield (a : String) : ¬ advertiseFirst.yields (lawSrc a) := fun h => h.1 rfl

theorem law_not_yield (a : String) (n : Norm Situation Filling) (hy : n.yields = lawYields) :
    ¬ n.yields (uredbaSrc a) := by
  rw [hy]
  intro h
  cases (h.1 : Rank.bylaw = Rank.law)

/-- A law and a bylaw, neither yielding to the other: not settled either way. -/
theorem unsettled : ¬ Settled offerFirst advertiseFirst ∧ ¬ Settled advertiseFirst offerFirst :=
  unsettled_of_rank_ne (by decide) (law_not_yield _ offerFirst rfl) (uredba_not_yield _)

theorem unsettled110 :
    ¬ Settled offerFirst110 advertiseFirst ∧ ¬ Settled advertiseFirst offerFirst110 :=
  unsettled_of_rank_ne (by decide) (law_not_yield _ offerFirst110 rfl) (uredba_not_yield _)

/-- The law is the one to apply where they collide (*lex superior*). -/
theorem law_prevails : Prevails offerFirst advertiseFirst witness :=
  (superior_beats_posterior (a := offerFirst) (b := advertiseFirst) rfl (by decide)
    (law_not_yield _ offerFirst rfl) (fun h => h) collide.1 collide.2.1).2

/-- A public enterprise founded by the Federation fills, within a year, the job of a worker it
dismissed for organisational reasons, and she accepts the offer of it: the Zakon o radu (čl. 96
st. 3) requires her to be employed before anyone else, the Uredba (čl. 4 st. 1, čl. 12 st. 4) allows
employing only a candidate from the list after a public advertisement. A bylaw against its law:
no reconciling rule decides. -/
theorem conflict : GenuineConflict offerFirst advertiseFirst :=
  ⟨witness, collide, unsettled⟩

/-- The same after dismissals in a redundancy programme (čl. 110 st. 3). -/
theorem conflict_110 : GenuineConflict offerFirst110 advertiseFirst :=
  ⟨witness110, collide110, unsettled110⟩

end BihLaw.Findings.Bih0051CrossCheck
