import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0051: re-employment offer to a worker dismissed for economic, technical or organisational reasons (FBiH Zakon o radu čl. 96 st. 3) vs public-sector hiring only after public advertisement and from the list of successful candidates (Uredba o postupku prijema čl. 4 st. 1, čl. 12 st. 4)

Zakon o radu of the Federation of BiH (Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka
Ustavnog suda FBiH), 44/22, 39/24; the corpus's consolidation, not an official consolidated text) and
the Government's Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i
Hercegovine (Službene novine Federacije BiH 13/19, 9/21, 53/21; the Federal Administration for
Inspection Affairs' consolidation), adopted under čl. 20a st. 3 of the law. Formalized in MH-282.

A federal public institution dismissed X for organisational reasons five months ago and now fills the
same post with a permanent hire. The law obliges it to offer X the job before hiring anyone else; X
accepts. The Uredba lets it hire only after a public advertisement and obliges it to hire from the
committee's list of successful candidates; X is not on that list (X did not apply, or did not pass the
selection). Hiring X breaks the Uredba; hiring from the list breaks the law. The law outranks the
Uredba, which decides which applies but does not reconcile them.

Modelling choices.
* Situation: one post filled by an employer of the Uredba (čl. 1 st. 1, not under the civil-service
  rules, st. 2), in a case none of the Uredba's čl. 5 exceptions covers (an `Exception`), with the
  facts čl. 96 st. 3 names (an earlier dismissal under st. 1 tač. a, months since, same qualifications
  or post), whether X accepts the offer, and whether X is on the list of successful candidates.
* Conduct: whether the hiring followed the advertisement, and who is hired: X, a candidate from the
  list, or someone else.
* Law čl. 96 st. 3 is read as binding the employer to employ X when X accepts the offer: an offer the
  employer may refuse to honour once accepted would not be an offer of employment ('ponuditi
  zaposlenje'). Čl. 110 st. 3 says the same for collective redundancies (čl. 109) and collides the same
  way; it is not modelled. Inviting X to apply to the advertisement is not read as the offer (the
  employer could not employ X on acceptance); on that reading the law is met and nothing collides.
* Uredba čl. 4 st. 1 and čl. 12 st. 4 are one duty: hire after the advertisement, and hire a candidate
  from the list.
* Priority clauses, each quoted on its norm, as in BIH-0050 (`BihLaw.Findings.Bih0050`): the law gives
  way to another law or a treaty (čl. 1), not to a bylaw; the Uredba gives way to a 'poseban propis'
  (čl. 1 st. 1), read as a provision other than the Zakon o radu, the general law it implements
  (čl. 20a st. 3). `settled_if_law_is_special_regulation` shows that the opposite reading (čl. 96 st. 3
  as a 'poseban propis') settles the collision for the law.
-/

namespace BihLaw.Findings.Bih0051

open BihLaw

/-- One post filled by an employer of the Uredba (čl. 1 st. 1). -/
structure Filling where
  /-- Hiring at the employer follows the rules on civil servants and employees in civil service
  bodies (Uredba čl. 1 st. 2). -/
  civilServiceRules : Bool
  /-- The hiring is a case of Uredba čl. 5 tač. a–e (an amended contract offered with a dismissal, a
  fixed term of up to six months once a year, an employment-service programme, a declared disaster,
  epidemic or emergency, a transfer within a group). -/
  article5Case : Bool
  /-- X's contract was terminated under čl. 96 st. 1 tač. a ('iz ekonomskih, tehničkih ili
  organizacijskih razloga'). -/
  dismissedForEto : Bool
  /-- Whole months since that termination. -/
  monthsSinceDismissal : Nat
  /-- 'radnika sa istim kvalifikacijama i stepenom stručne spreme ili na istom radnom mjestu'. -/
  sameQualificationsOrPost : Bool
  /-- X accepts the offer of employment. -/
  dismissedAccepts : Bool
  /-- X is on the committee's list of successful candidates (Uredba čl. 12 st. 1, 3). -/
  dismissedOnList : Bool
  deriving Repr

/-- Who is hired to the post. -/
inductive Hiree where
  /-- X, the worker dismissed earlier. -/
  | dismissed
  /-- A candidate from the list of successful candidates (other than X). -/
  | listCandidate
  /-- Anyone else. -/
  | other
  deriving Repr, DecidableEq

structure Conduct where
  /-- The hiring followed the mandatory public advertisement (Uredba čl. 4). -/
  advertised : Bool
  hired : Hiree
  deriving Repr

def lawSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24",
    article }

def uredbaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 13/19, 9/21, 53/21", article }

/-- Law čl. 96 st. 3: "Ako u periodu od jedne godine od otkazivanja ugovora o radu u smislu stava 1.
tačka a. ovog člana, poslodavac namjerava da zaposli radnika sa istim kvalifikacijama i stepenom
stručne spreme ili na istom radnom mjestu, prije zapošljavanja drugih lica dužan je ponuditi
zaposlenje onim radnicima čiji su ugovori o radu otkazani."

Priority: čl. 1, "Ovim zakonom uređuje se … ako drugim zakonom ili međunarodnim ugovorom nije
drugačije određeno": the law yields to another law or a treaty (rank `law` in this framework).

Conditions encoded: X dismissed under st. 1 tač. a, less than twelve months ago ('u periodu od jedne
godine'), the employer hiring for the same qualifications or post (every `Filling` is a hiring the
employer intends). Compliant: if X accepts the offer, X is the one hired. -/
def reemploymentOffer : Norm Filling Conduct :=
  { source := lawSource "čl. 96 st. 3"
    scope := fun s => s.dismissedForEto = true ∧ s.monthsSinceDismissal < 12 ∧
      s.sameQualificationsOrPost = true
    yields := fun src => src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun s c => s.dismissedAccepts = true → c.hired = .dismissed }

/-- Uredba čl. 5: "Izuzetno od odredbe člana 4. ove uredbe, kod poslodavaca iz člana 1. stav (1) ove
uredbe prijem u radni odnos vrši se bez provedene procedure obaveznog javnog oglašavanja u slučaju:
a) … e) …" (none concerns re-employment). -/
def article5 : Exception Filling :=
  { source := uredbaSource "čl. 5", holds := fun s => s.article5Case = true }

/-- Uredba čl. 4 st. 1: "Kod poslodavaca iz člana 1. stav (1) ove uredbe, prijem u radni odnos vrši se
nakon provedene procedure obaveznog javnog oglašavanja." Čl. 12 st. 4: "Poslodavac je dužan najkasnije
u roku od osam dana od dana dostavljanja izvještaja i liste iz stava (3) ovog člana, donijeti odluku o
prijemu u radni odnos jednog ili više kandidata sa liste, …".

Employers (čl. 1 st. 1): federal institutes, agencies, legal persons with federal public powers,
public institutions and enterprises founded by the Federation, companies with more than 50% federal
capital, "osim ako posebnim propisom nije drugačije određeno"; st. 2: not where the civil-service
rules govern hiring. Every `Filling` is at such an employer; `civilServiceRules` is the st. 2 case.

Priority: 'osim ako posebnim propisom nije drugačije određeno' (čl. 1 st. 1): the Uredba yields to a
special regulation of the Federation, read as any provision other than the Zakon o radu, the general
law it implements (as in BIH-0050).

Conditions encoded: hiring not governed by the civil-service rules; čl. 5 cases excepted. Compliant:
the hiring followed the advertisement and the person hired is on the list (a list candidate, or X
when X is on it). -/
def advertisedFromList : Norm Filling Conduct :=
  { source := uredbaSource "čl. 4 st. 1, čl. 12 st. 4"
    scope := fun s => s.civilServiceRules = false
    exceptions := [article5]
    yields := fun src => src.jurisdiction = .fbih ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun s c => c.advertised = true ∧
      (c.hired = .listCandidate ∨ (c.hired = .dismissed ∧ s.dismissedOnList = true)) }

/-- Witness: a federal public institution, outside the civil-service rules, fills X's former post with
a permanent hire (no čl. 5 case) five months after dismissing X for organisational reasons. X accepts
the offer but is not on the list of successful candidates. -/
def witness : Filling :=
  { civilServiceRules := false, article5Case := false, dismissedForEto := true,
    monthsSinceDismissal := 5, sameQualificationsOrPost := true, dismissedAccepts := true,
    dismissedOnList := false }

theorem collide : Collide reemploymentOffer advertisedFromList witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, rfl⟩, ⟨rfl, ?_⟩, ?_⟩
  · intro e he
    simp [advertisedFromList] at he
    subst he
    simp [article5, witness]
  · intro c ⟨hl, _, hu⟩
    have hx : c.hired = .dismissed := hl rfl
    rw [hx] at hu
    rcases hu with h | ⟨_, h⟩
    · cases h
    · cases h

/-- The witness in words: X, dismissed five months ago for organisational reasons from a federal
public institution, accepts the offer of the old post, but is not on the list of successful
candidates of the advertisement the Uredba requires. The law requires X to be hired; the Uredba
requires a candidate from the list. Different ranks, and neither yields to the other: no rule
reconciles them. -/
theorem conflict : GenuineConflict reemploymentOffer advertisedFromList :=
  ⟨witness, collide,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h)
      (fun h => Rank.noConfusion h.1)
      (fun h => h.2 rfl)⟩

/-- *Lex superior* decides for the law wherever both govern; it does not reconcile them. -/
theorem law_prevails (s : Filling) (ha : reemploymentOffer.applies s)
    (hb : advertisedFromList.applies s) : Prevails reemploymentOffer advertisedFromList s :=
  (superior_beats_posterior (a := reemploymentOffer) (b := advertisedFromList) rfl (by decide)
    (fun h => Rank.noConfusion h.1) (fun h => h) ha hb).2

/-- The Uredba with 'poseban propis' read to include the Zakon o radu's own re-employment rule. -/
def advertisedFromListYieldingToLaw : Norm Filling Conduct :=
  { advertisedFromList with yields := fun src => src.jurisdiction = .fbih }

/-- On that reading the Uredba yields expressly and the collision is settled for the law (the finding
would be rejected). -/
theorem settled_if_law_is_special_regulation :
    Settled reemploymentOffer advertisedFromListYieldingToLaw := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact Rank.noConfusion hp.2.1
  | posterior => exact Rank.noConfusion hp.2.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact Rank.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih0051
