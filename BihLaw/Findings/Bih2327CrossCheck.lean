import BihLaw.Defeasible

/-!
# BIH-2327, cross-check (MH-2155)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A citizen of the Federation asks for release without having fulfilled military obligations. The FBiH citizenship law has no
condition on them (čl. 20); the BiH law asks that the person 'je ispunio svoje vojne obaveze' (čl. 21 tač. e).

**Readings**

* One decision: the entity authorities decide on release from the citizenship of BiH under čl. 21 of the BiH law (its čl. 31
  st. 2), in the Federation the Federal Ministry of the Interior (FBiH law čl. 33 tač. d). Release from the citizenship of the
  Federation ends that of BiH too (FBiH law čl. 2 st. 2, BiH law čl. 27).
* FBiH law čl. 20, 'može biti odobren … i koji ispunjava sljedeće uvjete', allows the release of whoever meets its list. BiH law
  čl. 21, 'može biti odobren … koje ispunjava slijedeće uslove', forbids the release of whoever fails its own.
* The FBiH law does not give way in čl. 20. That the Ministry of Civil Affairs may send the ruling back (FBiH law čl. 36 st. 2,
  BiH law čl. 32 st. 2) is how the clash is put right in a single case; it does not make the permission narrower. The rulebook has
  the ministry apply the BiH law alongside (85/16 čl. 3 st. 2), but a bylaw cannot add a condition to čl. 20 of the law.
* The FBiH list is closed: 'ispunjava sljedeće uvjete: a) … d)'. The evidence the rulebook asks for (85/16 čl. 35) has nothing on
  military obligations either.
* 'Svoje vojne obaveze' are those the person has. The laws on defence and on service in the armed forces are not in `corpus/`, so
  whether any general duty to serve remains was not checked, and the witness does not rest on one. It is a soldier or reservist who
  still owes service: the BiH criminal code knows both ('profesionalno vojno lice i lice u rezervnom sastavu', čl. 1 st. 11) and
  punishes leaving the country to avoid 'službe u Oružanim snagama' (čl. 246o st. 4). Without a person who still owes something,
  the condition is met by everyone and tač. e) collides with nothing (`no_collision_if_none_owed`).

**After the comparison** (the first module was opened once this one was committed): added `conflict_open`, the theorem the finding
names. The first module treats 'vojne obaveze' as an open term, and that is right: no act in `corpus/` says which obligations are
meant, so a field `outstanding` hides a determination someone has to make. `conflict` stays as the version with the fact given.
-/

namespace BihLaw.Findings.Bih2327CrossCheck

/-- The code an offence is charged under. -/
inductive Code where
  | fbih
  | bih
  | rs
  | brcko
  deriving DecidableEq

/-- Criminal proceedings that are running. -/
structure Proceedings where
  code : Code
  /-- 'krivičnog djela koje se goni po službenoj dužnosti'. -/
  exOfficio : Bool

/-- Military obligations of the applicant. -/
inductive Military where
  | none
  | fulfilled
  | outstanding
  deriving DecidableEq

/-- An application of an adult for release. A child has its own articles (FBiH čl. 21, BiH čl. 22). -/
structure Application where
  citizenOfFederation : Bool
  /-- 'živi na teritoriji Federacije', and so of BiH. -/
  livesInFederation : Bool
  /-- 'živi na teritoriji Bosne i Hercegovine'. -/
  livesInBiH : Bool
  requested : Bool
  age : Nat
  proceedings : List Proceedings
  /-- Sentenced to prison by a court of the Federation. -/
  prisonInFederation : Bool
  /-- Sentenced to prison anywhere in BiH. -/
  prisonInBiH : Bool
  sentenceServed : Bool
  /-- Contributions, taxes and other dues set by final decisions are paid. -/
  duesPaid : Bool
  /-- 'steklo ili mu je garantirano' another citizenship. -/
  foreignCitizenship : Bool
  military : Military
  /-- The release would leave the person without any citizenship. -/
  wouldBeStateless : Bool

inductive Decision where
  | release
  | refuse
  deriving DecidableEq

def fbihSrc (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o državljanstvu Federacije Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 34/16"
  article := article

def stateSrc (article : String) : Source where
  jurisdiction := .state
  rank := .law
  act := "Zakon o državljanstvu Bosne i Hercegovine"
  gazette := "Službeni glasnik BiH 22/16 (službeni prečišćeni tekst: 4/97, 13/99, 41/02, 6/03, 14/03, 82/05, 43/09, 76/09, 87/13)"
  article := article

/-- FBiH law čl. 20 tač. b): 'da protiv tog lica nije pokrenut krivični postupak zbog učinjenog krivičnog djela u skladu s Krivičnim
zakonom Federacije i Krivičnim zakonom Bosne i Hercegovine ili da je osuđeno na kaznu zatvora u Federaciji i da je tu kaznu
izdržalo'. -/
def FbihB (a : Application) : Prop :=
  (∀ p ∈ a.proceedings, p.code ≠ .fbih ∧ p.code ≠ .bih) ∨ (a.prisonInFederation = true ∧ a.sentenceServed = true)

/-- BiH law čl. 21 tač. b): 'da se protiv njega ne vodi krivični postupak zbog učinjenog krivičnog djela koje se goni po službenoj
dužnosti, ili ako je osuđen na kaznu zatvora u Bosni i Hercegovini, da tu kaznu izdržava' (read as: has served it). -/
def StateB (a : Application) : Prop :=
  (∀ p ∈ a.proceedings, p.exOfficio = false) ∧ (a.prisonInBiH = true → a.sentenceServed = true)

/-- FBiH law čl. 20: 'Državljaninu Federacije koji živi na teritoriji Federacije može biti odobren otpust iz državljanstva Federacije
na osnovu zahtjeva za otpust i koji ispunjava sljedeće uvjete: a) da ima 18 godina; b) …; c) da je izmirilo sve doprinose, poreze …;
d) da je steklo ili mu je garantirano sticanje državljanstva druge države.' Exception, čl. 17: not if the person would be left
without citizenship. The list has no condition on military obligations. -/
def fbihAllows : Norm Application Decision where
  source := fbihSrc "čl. 20"
  scope a := a.citizenOfFederation = true ∧ a.livesInFederation = true ∧ a.requested = true ∧ 18 ≤ a.age ∧ FbihB a ∧
    a.duesPaid = true ∧ a.foreignCitizenship = true
  exceptions := [{ source := fbihSrc "čl. 17", holds := fun a => a.wouldBeStateless = true }]
  deontic := .permission fun _ _ => True

/-- BiH law čl. 21: 'Otpust iz državljanstva BiH može biti odobren na osnovu zahtjeva lica koje živi na teritoriji Bosne i
Hercegovine, koje ispunjava slijedeće uslove: a) da ima 18 godina; b) …; c) da je izmirio sve nužne doprinose, poreze …; d) da je
stekao ili mu je garantirano državljanstvo druge države; e) da je ispunio svoje vojne obaveze.' Who has no military obligations
meets e). -/
def stateRequires : Norm Application Decision where
  source := stateSrc "čl. 21 tač. e"
  scope a := a.livesInBiH = true ∧ a.requested = true
  deontic := .duty fun a c => c = .release →
    18 ≤ a.age ∧ StateB a ∧ a.duesPaid = true ∧ a.foreignCitizenship = true ∧ a.military ≠ .outstanding

/-- A resident of the Federation, serving in the armed forces, who still owes service; no proceedings. -/
def witness : Application where
  citizenOfFederation := true
  livesInFederation := true
  livesInBiH := true
  requested := true
  age := 30
  proceedings := []
  prisonInFederation := false
  prisonInBiH := false
  sentenceServed := false
  duesPaid := true
  foreignCitizenship := true
  military := .outstanding
  wouldBeStateless := false

/-- An adult citizen lives in the Federation, has paid all dues, has another citizenship and is not prosecuted, but is in the armed
forces and has not served what they owe. They ask for release. The FBiH law allows it; the BiH law forbids it. -/
theorem conflict : GenuineConflict fbihAllows stateRequires := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, by decide, Or.inl ?_, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .release, trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [witness]
  · intro e he
    simp [fbihAllows] at he
    subst he
    simp [witness]
  · intro h
    exact (h rfl).2.2.2.2 rfl

/-- Control: for an applicant who owes no military service and meets tač. b) of the BiH law, nothing collides. The clash rests on
tač. e) alone. -/
theorem no_collision_if_none_owed (a : Application) (hm : a.military ≠ .outstanding) (hb : StateB a) :
    ¬ Collide fbihAllows stateRequires a := by
  rintro ⟨⟨⟨_, _, _, h18, _, hd, hf⟩, _⟩, _, c, _, hn⟩
  exact hn fun _ => ⟨h18, hb, hd, hf, hm⟩

/-- BiH law čl. 21 tač. e), as a condition a body has to determine. -/
def militaryObligations : OpenTerm Application where
  term := "da je ispunio svoje vojne obaveze"
  source := stateSrc "čl. 21 tač. e"
  decidedBy := "the entity authority deciding on the release and the Ministry of Civil Affairs reviewing it, under the legislation on defence"
  why := "the law does not say which obligations are meant or who has them; the law on defence is not in the corpus"

/-- `stateRequires` with tač. e) as the open term. -/
def stateRequiresOpen : Norm Application Decision :=
  { stateRequires with
    deontic := .duty fun a c => c = .release →
      18 ≤ a.age ∧ StateB a ∧ a.duesPaid = true ∧ a.foreignCitizenship = true ∧ militaryObligations.Holds a }

/-- If the soldier of `conflict` is found not to have fulfilled their military obligations, the FBiH law allows the release and the BiH
law forbids it. -/
theorem conflict_open (h : ¬ militaryObligations.Holds witness) : GenuineConflict fbihAllows stateRequiresOpen := by
  refine ⟨witness, ⟨⟨⟨rfl, rfl, rfl, by decide, Or.inl ?_, rfl, rfl⟩, ?_⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, .release, trivial, fun hs => h (hs rfl).2.2.2.2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  · simp [witness]
  · intro e he
    simp [fbihAllows] at he
    subst he
    simp [witness]

end BihLaw.Findings.Bih2327CrossCheck
