import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0460: dismissal of the director when the management board fails to dismiss within 30 days: decided by the Vlada Županije Posavske (or the city or municipal council) on the minister's proposal (ŽP Zakon o zdravstvenoj zaštiti čl. 44 st. 3, as amended by 7/26) vs by the competent minister of health by rješenje (FBiH Zakon o zdravstvenoj zaštiti čl. 69 st. 3)

Županija Posavska: Zakon o zdravstvenoj zaštiti (Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26; 6/03 with the
three amending laws applied in `corpus/`, not an official consolidation). Federation: Zakon o zdravstvenoj zaštiti
(Službene novine Federacije BiH 46/10, 75/13; 75/13 replaces only čl. 53). Formalized in MH-614.

Dates and wording.
* Cantonal čl. 44 st. 3 is in the 6/03 text (in force on the eighth day after the issue of 3 December 2003, čl. 136):
  '… odluku o razrješenju ravnatelja donosi Vlada Županije Posavske, odnosno Općinsko vijeće, na prijedlog Županijskog
  ministra zdravstva.' 7/26 čl. 17 (issue of 5 June 2026, in force on the eighth day after publication, 7/26 čl. 29:
  13 June 2026) inserted 'Gradsko vijeće ili,' and replaced 'Županijskog ministra zdravstva' by 'ministra'; 'ministar'
  is the 'ministar zdravstva i socijalne politike Županije' (čl. 23 st. 4, 7/26). The body that decides for the
  Županija's own institutions, the Vlada Županije, is the same in both wordings. St. 2 (the grounds) is unamended.
* Federal čl. 69 st. 2–4 are the text of 46/10 (in force on the eighth day after its publication of 2 August 2010,
  čl. 249); 75/13 does not touch them. No transitional article of the federal law (čl. 235–249) orders the cantons to
  align their laws or keeps cantonal rules in force.
* The witness is of later in 2026, when both wordings govern.

Why both texts govern the case.
* The federal law governs health care in the whole Federation (čl. 1) and the management of every health institution
  it regulates, the canton's own included: čl. 64 st. 4 and st. 7 name the board of an institution 'u svojini kantona',
  appointed by the cantonal government, and čl. 69 st. 2 obliges 'Upravni odbor' of any institution to dismiss the
  director on the grounds listed; st. 3 then gives the dismissal to 'nadležni ministar zdravstva' and st. 4 says that
  against that rješenje 'nije dopuštena žalba, ali se može pokrenuti upravni spor'.
* The cantonal law governs health care on the territory of the Županija (čl. 1) and its čl. 44 every health institution
  with an Upravno vijeće (čl. 40 st. 1); st. 3 distributes the decision by owner ('Vlada Županije Posavske, odnosno
  Gradsko vijeće ili, Općinsko vijeće': read as the Vlada for the Županija's institutions, the council for the city's or
  the municipality's, as čl. 34 and čl. 40 st. 3 distribute the founder and the board).
* Both are triggered by the same event: the board does not dismiss the director within 30 days of learning of a ground of
  dismissal 'propisan u stavku 2.' (cantonal) or 'u stavu 2.' (federal). The grounds overlap (cantonal st. 2 has five,
  the federal st. 2 eight; the director's own request, the first of each, is in both).

The reading of 'nadležni ministar zdravstva' (`Reading`). For an institution of a canton the federal law elsewhere
gives the competent ministry by founder (čl. 57 st. 1 'nadležno ministarstvo zdravstva' with st. 2–3: the federal
minister for the Federation's and joint institutions, 'nadležni kantonalni ministar' for the canton's; čl. 64 st. 6–7),
so the competent minister for the Županijska bolnica is the cantonal minister (`Reading.cantonalMinister`, the reading
taken). Whoever it is, it is a minister deciding by rješenje, not the cantonal government on a minister's proposal, so
the collision holds on both readings (`conflict_federalMinisterReading`).

Why no reconciling rule decides.
* The norms belong to two legal orders, so *lex specialis* and *lex posterior* do not order them
  (`unsettled_of_order_ne`). Neither text defers: cantonal čl. 44 has no clause on federal law (čl. 41 st. 1 'sukladno
  zakonu' is the public call for the appointment), and federal čl. 69 no proviso for cantonal law. `yields` stays unset.
* Health is a competence shared by the Federation and the cantons (FBiH Constitution čl. III.2 tač. b); no priority
  clause of the Constitution is encoded (`outranks` unset), as in BIH-0458 and BIH-0461. That a canton may organise its
  own bodies is a doubt on competence, stated in `explanation`; it does not make the two texts agree.

Modelling choices.
* Situation: the owner of the institution, whether a ground of dismissal of both texts exists, and whether the board
  failed to dismiss within 30 days of learning of it. Conduct: the body whose act dismisses the director.
* Each text names one body for that act ('odluku … donosi Vlada …', 'rješenje … donosi nadležni ministar zdravstva'),
  so each is a duty on the conduct: the dismissal is decided by the body it names. The minister's proposal under the
  cantonal law is a step before the government's decision, not the dismissing act. The kind is `duty_conflict` (it was
  recorded as a `permission_conflict`; as in BIH-0461 the duty reading is the narrower one the texts give).
* Grounds that only one law lists (e.g. federal 'neopravdani gubitak') are left out: the model has one flag for a
  ground both list, in both norms alike.
-/

namespace BihLaw.Findings.Bih0460

open BihLaw

/-- Who owns (and founded) the health institution (cantonal law čl. 34; federal law čl. 54). -/
inductive Owner where
  | canton
  | city
  | municipality
  | federation
  | cantonAndFederation
  deriving DecidableEq, Repr

/-- A health institution whose director the board has not dismissed. -/
structure Case where
  owner : Owner
  /-- A ground of dismissal listed in both cantonal čl. 44 st. 2 and federal čl. 69 st. 2 has arisen (e.g. 'ako
  ravnatelj to osobno zahtijeva' / 'direktor to lično zahtijeva'). -/
  groundOfBoth : Bool
  /-- The board did not dismiss the director within 30 days of learning of the ground. -/
  boardFailed30Days : Bool
  deriving Repr

/-- The bodies whose act could dismiss the director. -/
inductive Body where
  | board
  /-- Vlada Županije Posavske. -/
  | cantonGovernment
  | cityCouncil
  | municipalCouncil
  /-- The ministar zdravstva i socijalne politike Županije (cantonal law čl. 23 st. 4). -/
  | cantonalMinister
  | federalMinister
  deriving DecidableEq, Repr

/-- Who dismisses. -/
structure Dismissal where
  decidedBy : Body
  deriving DecidableEq, Repr

/-- Two readings of 'nadležni ministar zdravstva' (federal čl. 69 st. 3) for an institution of a canton. -/
inductive Reading where
  /-- The cantonal minister, as federal čl. 57 st. 3 and čl. 64 st. 7 distribute competence by founder. -/
  | cantonalMinister
  /-- The federal minister. -/
  | federalMinister
  deriving DecidableEq, Repr

/-- The competent minister of health for an institution, on a reading. -/
def Reading.minister : Reading → Owner → Body
  | _, .federation => .federalMinister
  | _, .cantonAndFederation => .federalMinister
  | .cantonalMinister, _ => .cantonalMinister
  | .federalMinister, _ => .federalMinister

/-- The body cantonal čl. 44 st. 3 names for each owner ('Vlada Županije Posavske, odnosno Gradsko vijeće ili,
Općinsko vijeće'). -/
def cantonalBody : Owner → Body
  | .canton => .cantonGovernment
  | .city => .cityCouncil
  | .municipality => .municipalCouncil
  | .federation => .board
  | .cantonAndFederation => .board

def cantonSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Narodne novine Županije Posavske 6/03, 1/13, 13/19, 7/26", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

/-- Cantonal law čl. 44 st. 3 (6/03, 7/26): "Ako Upravno vijeće ne razriješi ravnatelja, iz razloga propisanih u stavku
2. ovoga članka, u roku od 30 dana od dana saznanja za neki od ovih razloga odluku o razrješenju ravnatelja donosi Vlada
Županije Posavske, odnosno Gradsko vijeće ili, Općinsko vijeće, na prijedlog ministra."

Conditions encoded: an institution of the Županija, a city or a municipality; a ground of st. 2; the board has not
dismissed within 30 days of learning of it. Compliant: the body named for the owner decides the dismissal. -/
def cantonalDismissal : Norm Case Dismissal :=
  { source := cantonSrc "čl. 44 st. 3"
    scope := fun c => (c.owner = .canton ∨ c.owner = .city ∨ c.owner = .municipality) ∧
      c.groundOfBoth = true ∧ c.boardFailed30Days = true
    deontic := .duty fun c d => d.decidedBy = cantonalBody c.owner }

/-- Federal law čl. 69 st. 3: "Ako upravni odbor ne razriješi direktora iz razloga propisanih u stavu 2. ovoga člana u
roku od 30 dana od dana saznanja za neki od razloga, rješenje o razrješenju direktora donosi nadležni ministar
zdravstva."

Conditions encoded: any health institution with a board; a ground of st. 2; the board has not dismissed within 30 days.
Compliant: the competent minister of health (on reading `r`) dismisses by rješenje. -/
def federalDismissal (r : Reading) : Norm Case Dismissal :=
  { source := fbihSrc "čl. 69 st. 3"
    scope := fun c => c.groundOfBoth = true ∧ c.boardFailed30Days = true
    deontic := .duty fun c d => d.decidedBy = r.minister c.owner }

/-- Witness: the director of the Županijska bolnica Orašje, an institution of the Županija, asks to be relieved; the
board does not dismiss him within 30 days. -/
def witness : Case := { owner := .canton, groundOfBoth := true, boardFailed30Days := true }

theorem collide_of (r : Reading) (c : Case) (ho : c.owner = .canton ∨ c.owner = .city ∨ c.owner = .municipality)
    (hg : c.groundOfBoth = true) (hf : c.boardFailed30Days = true) :
    Collide cantonalDismissal (federalDismissal r) c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨ho, hg, hf⟩, Norm.applies_of_no_exceptions rfl ⟨hg, hf⟩,
    fun d ⟨h1, h2⟩ => by
      have h1' : d.decidedBy = cantonalBody c.owner := h1
      have h2' : d.decidedBy = r.minister c.owner := h2
      rw [h1'] at h2'
      rcases ho with h | h | h <;> rw [h] at h2' <;> cases r <;> exact Body.noConfusion h2'⟩

theorem collide : Collide cantonalDismissal (federalDismissal .cantonalMinister) witness :=
  collide_of .cantonalMinister witness (Or.inl rfl) rfl rfl

/-- The witness in words: in the autumn of 2026 the director of the Županijska bolnica Orašje, a health institution
founded and owned by the Županija, asks to be relieved of his post, a ground of dismissal under both cantonal čl. 44
st. 2 and federal čl. 69 st. 2. The board does not dismiss him within 30 days. Under cantonal čl. 44 st. 3 the Vlada
Županije Posavske decides the dismissal on the cantonal minister's proposal; under federal čl. 69 st. 3 the competent
minister of health, for the Županija's institution the cantonal minister, issues the rješenje himself (against which
only an administrative dispute lies, st. 4). One dismissal cannot be the act of both bodies. The norms are of two legal
orders and neither yields, so no reconciling rule decides. -/
theorem conflict : GenuineConflict cantonalDismissal (federalDismissal .cantonalMinister) :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the other reading of 'nadležni ministar zdravstva' (the federal minister) the collision stands. -/
theorem conflict_federalMinisterReading : GenuineConflict cantonalDismissal (federalDismissal .federalMinister) :=
  ⟨witness, collide_of .federalMinister witness (Or.inl rfl) rfl rfl,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for an institution of a municipality (the municipal council against the minister). -/
theorem collide_municipality (r : Reading) :
    Collide cantonalDismissal (federalDismissal r) { witness with owner := .municipality } :=
  collide_of r _ (Or.inr (Or.inr rfl)) rfl rfl

/-- Control: while the board can still act (the 30 days have not run, or it dismissed), neither norm governs. -/
theorem no_collision_board_in_time (r : Reading) (c : Case) (h : c.boardFailed30Days = false) :
    ¬ Collide cantonalDismissal (federalDismissal r) c := by
  intro ⟨_, ⟨⟨_, hf⟩, _⟩, _⟩
  rw [h] at hf
  exact Bool.noConfusion hf

/-- Control: an institution of the Federation (alone or jointly with cantons) is outside cantonal čl. 44 st. 3. -/
theorem no_collision_federal (r : Reading) (c : Case)
    (h : c.owner = .federation ∨ c.owner = .cantonAndFederation) :
    ¬ Collide cantonalDismissal (federalDismissal r) c := by
  intro ⟨⟨⟨ho, _⟩, _⟩, _, _⟩
  rcases h with h | h <;> rw [h] at ho <;> rcases ho with ho | ho | ho <;> exact Owner.noConfusion ho

end BihLaw.Findings.Bih0460
