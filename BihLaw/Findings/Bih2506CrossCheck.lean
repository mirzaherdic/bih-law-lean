import BihLaw.Defeasible

/-!
# BIH-2506, cross-check (MH-2706): a request to the court, or a misdemeanour order

Written from the articles, before the first module was opened.

* Zakon o materijalnoj podršci porodicama s djecom (52/22, 58/24) čl. 41 st. 1: 'Ako nadležni federalni ili kantonalni inspektori posumnjaju da je povredom propisa
  učinjen prekršaj ili krivično djelo obavezni su, uz rješenje za čije su donošenje nadležni, bez odgađanja, a najkasnije u roku od 15 dana od dana završetka
  inspekcijskog nadzora, … podnijeti zahtjev za pokretanje prekršajnog, odnosno prijavu za pokretanje krivičnoa postupka.' The inspectors are those of čl. 38 st. 2.
* Zakon o prekršajima (63/14, 19/25) čl. 53 st. 2: 'Zahtjev za pokretanje prekršajnog postupka podnijet će se samo u slučajevima kada ne postoje uvjeti za izdavanje
  prekršajnog naloga određeni u članu 54. ovog zakona.' Čl. 53 st. 1 keeps the order and the request apart as two ways to start proceedings.
* Čl. 54 st. 1: the authorised body 'izdat će prekršajni nalog ukoliko ustanovi da je prekršaj iz njegove nadležnosti utvrđen' in one of four ways (among them
  inspection). St. 2: 'samo u slučajevima kada odgovarajući zakon … određuje fiksnu novčanu kaznu, kada novčana kazna može biti izračunata korištenjem matematičke
  formule, ili kada ovlašteni organ odluči izreći minimalnu novčanu kaznu, odnosno zaštitnu mjeru u najkraćem trajanju ili zaštitnu mjeru oduzimanja predmeta'.
* Čl. 3 st. 1 tač. 1 b: 'nadležni inspekcijski organi' are authorised bodies. The inspections law (73/14) čl. 62 st. 1 item 16 gives inspectors both the order and the
  request; čl. 39 st. 1 of the family law keeps their tasks under that law.

**Priority.** Čl. 41 is later (52/22; 58/24 did not touch it). Čl. 53 and 54 are of 63/14 (19/25 changed čl. 18, 56, 75 and 97 only), and čl. 113 st. 2 says: 'U slučaju
da su drugi zakoni u Federaciji u suprotnosti sa ovim zakonom primjenjivat će se ovaj zakon.' The two point opposite ways. The family law has no clause of its own.

**Is the minimum fine the inspector's own choice?** Čl. 54 st. 2 names it as a case ('u slučajevima … kada ovlašteni organ odluči'), so it is a fact of the situation.
Whoever treats the choice as conduct finds that the inspector could keep both duties by never choosing the minimum. Then čl. 41 takes away the choice that čl. 54
gives: `conflict_as_power` proves that this is a conflict too.
-/

namespace BihLaw.Findings.Bih2506CrossCheck

/-- A finding of an authorised body in supervision. -/
structure Case where
  /-- A federal or cantonal inspector of social and child protection supervises this Law (čl. 38). -/
  socialInspector : Bool
  /-- An authorised body of čl. 3 st. 1 tač. 1 other than those inspectors. -/
  otherAuthorisedBody : Bool
  /-- It suspects that a misdemeanour was committed (čl. 41). -/
  misdemeanourSuspected : Bool
  /-- The misdemeanour is within its competence and established in a way of čl. 54 st. 1. -/
  established : Bool
  /-- The regulation lays down a fixed fine. -/
  fixedFine : Bool
  /-- The fine can be computed by a formula. -/
  formulaFine : Bool
  /-- The body has decided to impose the minimum fine (or the least protective measure, or confiscation). -/
  minimumDecided : Bool

/-- What the body does. -/
structure Conduct where
  request : Bool
  order : Bool
  /-- Days from the end of the supervision to the request. -/
  days : Nat

/-- Čl. 3 st. 1 tač. 1: inspection bodies are authorised bodies. -/
def Case.Authorised (s : Case) : Prop := s.socialInspector = true ∨ s.otherAuthorisedBody = true

/-- The conditions of čl. 54 st. 1 and 2. -/
def Case.OrderConditions (s : Case) : Prop :=
  s.established = true ∧ (s.fixedFine = true ∨ s.formulaFine = true ∨ s.minimumDecided = true)

def familySource : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o materijalnoj podršci porodicama s djecom u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 52/22, 58/24", article := "čl. 41 st. 1" }

def misdemeanourSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima"
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- Čl. 41 st. 1, as to misdemeanours (the report of a crime is another duty). -/
def mustRequest : Norm Case Conduct :=
  { source := familySource
    enacted := 20220709
    scope := fun s => s.socialInspector = true ∧ s.misdemeanourSuspected = true
    deontic := .duty fun _ c => c.request = true ∧ c.days ≤ 15 }

/-- Čl. 113 st. 2: 'drugi zakoni u Federaciji'. -/
def clause (src : Source) : Prop := src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o prekršajima"

/-- Čl. 53 st. 2 with 54 st. 1 and 2: where the conditions for an order are met, no request is filed. -/
def noRequest : Norm Case Conduct :=
  { source := misdemeanourSource "čl. 53 st. 2"
    enacted := 20140814
    scope := fun s => s.Authorised ∧ s.OrderConditions
    overrides := clause
    deontic := .duty fun _ c => c.request = false }

theorem clause_reaches : clause familySource := ⟨rfl, rfl, by decide⟩

/-- An inspector finds in the files of a centre for social work that it kept no records (čl. 43 st. 1 item d), a range of 2.000 to 15.000 KM, and decides that the
least fine is enough. Whoever has established a misdemeanour also suspects one. -/
def witness : Case := ⟨true, false, true, true, false, false, true⟩

/-- The later law points to čl. 41, the clause of čl. 113 st. 2 to čl. 53: nothing settles a pair of these two sources and dates. -/
theorem unsettled {a b : Norm Case Conduct} (ha : a.source = familySource) (hb : b.source.act = "Zakon o prekršajima")
    (hj : b.source.jurisdiction = .fbih) (hr : b.source.rank = .law) (hda : a.enacted = 20220709) (hdb : b.enacted = 20140814)
    (ho : b.overrides = clause) : ¬ Settled a b ∧ ¬ Settled b a := by
  constructor
  · intro h
    refine h.2 .express (Or.inr ⟨?_, ?_, ?_⟩)
    · rw [ho, ha]; exact clause_reaches
    · unfold SameOrder; rw [hj, ha]; rfl
    · unfold SameRank; rw [hr, ha]; rfl
  · intro h
    refine h.2 .posterior ⟨?_, ?_, ?_, ?_, ?_⟩
    · unfold SameOrder; rw [hj, ha]; rfl
    · unfold SameRank; rw [hr, ha]; rfl
    · rw [ha, hb]; decide
    · rw [hdb]; decide
    · rw [hda, hdb]; decide

/-- **BIH-2506.** In `witness` čl. 41 orders the request, and čl. 53 st. 2 excludes it because an order can be issued. -/
theorem conflict : GenuineConflict mustRequest noRequest := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, Or.inr (Or.inr rfl)⟩, ?_⟩, unsettled rfl rfl rfl rfl rfl rfl rfl⟩
  intro c h
  exact absurd (h.1.1.symm.trans h.2) (by decide)

/-- The same rules with the choice of the minimum fine left to the body: once a misdemeanour is established it may proceed by order, without a request (čl. 54 st. 1, 2;
inspections law čl. 62 st. 1 item 16). -/
def orderPower : Norm Case Conduct :=
  { source := misdemeanourSource "čl. 54 st. 2"
    enacted := 20140814
    scope := fun s => s.Authorised ∧ s.established = true
    overrides := clause
    deontic := .permission fun _ c => c.order = true ∧ c.request = false }

/-- The conflict does not hang on reading the choice as a fact: čl. 41 forbids what čl. 54 allows. -/
theorem conflict_as_power : GenuineConflict orderPower mustRequest := by
  refine ⟨{ witness with minimumDecided := false }, ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨false, true, 0⟩, ⟨rfl, rfl⟩, fun h => absurd h.1 (by decide)⟩, ?_⟩
  exact (unsettled rfl rfl rfl rfl rfl rfl rfl).symm

/-- Control: without the conditions for an order, only čl. 41 speaks. -/
theorem no_collision_without_order_conditions (s : Case) (h : ¬ s.OrderConditions) : ¬ Collide mustRequest noRequest s :=
  fun hc => h hc.2.1.1.2

/-- Control: if čl. 113 st. 2 did not reach later laws, the later čl. 41 would prevail. -/
theorem settled_without_clause : Settled mustRequest { noRequest with overrides := fun _ => False } := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd (hp.2.2.1 ⟨false, true, false, true, true, false, false⟩ ⟨Or.inr rfl, rfl, Or.inl rfl⟩).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | express => exact hp.elim id fun h => h.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact absurd h.1 (by decide)
    · exact h

/-- Reading not taken: čl. 41 only reminds the inspector to start proceedings, by a request where the misdemeanour law asks for one. Its words name the request alone. -/
def requestWhereNeeded : Norm Case Conduct :=
  { mustRequest with scope := fun s => s.socialInspector = true ∧ s.misdemeanourSuspected = true ∧ ¬ s.OrderConditions }

theorem no_collision_if_only_where_needed (s : Case) : ¬ Collide requestWhereNeeded noRequest s :=
  fun hc => hc.1.1.2.2 hc.2.1.1.2

end BihLaw.Findings.Bih2506CrossCheck
