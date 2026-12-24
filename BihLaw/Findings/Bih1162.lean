import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1162: how long a former namještenik of the HNK Ministry of Internal Affairs keeps official secrets (HNK Zakon o unutrašnjim poslovima čl. 60 st. 2 vs FBiH Zakon o namještenicima čl. 11 st. 1)

Rejected candidate, proved here (MH-937).

HNK Zakon o unutrašnjim poslovima:
* čl. 60 st. 1: 'Službenik i namještenik Ministarstva dužan je da službene dokumente i radnje drži u tajnosti.' St. 2: 'Obaveza
  držanja u tajnosti traje i po prestanku radnog odnosa.' St. 3 calls its object 'službena tajna'.
* čl. 79 st. 4: 'Pitanja koja nisu regulisana ovim Zakonom regulisaju se odgovarajućim odredbama važećih federalnih ili kantonalnih
  zakona, koji se odnose na ta područja rada.'

FBiH Zakon o namještenicima (ZN) čl. 11 st. 1: 'Namještenik je dužan čuvati službenu tajnu predviđenu zakonom ili drugim propisima
i ta obaveza važi najduže jednu godinu po prestanku radnog odnosa, ako ga rukovodilac organa državne službe te obaveze ne oslobodi
ranije.'

Čl. 60 st. 2 says that the duty does not end with the employment. It does not say when it ends: no 'trajno', no period. How long it
goes on is a question the HNK law does not regulate, and čl. 79 st. 4 sends such questions to the federal law on the matter. That is
čl. 11 st. 1, whose maximum is written for a secret 'predviđenu zakonom ili drugim propisima', so also for one the HNK law sets. The
two are then one rule: the duty goes on after the employment, for one year at most.

So: read literally as without end, čl. 60 st. 2 collides with čl. 11 st. 1 two years after the employment (`literal_collides`), but
the HNK law itself gives way on that question (`settled`).

Modelling choices.
* Čl. 11 st. 1 is read as leaving the former employee free after a year (a permission), the reading that favours a conflict.
* Data classified under the state law on classified information are bound by that law and lie outside the situation type; so are
  secrets other rules protect (personal data, criminal procedure).
* The clause of čl. 79 st. 4 is encoded as `yields` of the duty *as to its duration after the first year*, the only question the
  norm `cantonal` answers in the situations where the two meet. It would not carry over to what čl. 60 does regulate.
-/

namespace BihLaw.Findings.Bih1162

open BihLaw

/-- A person who works or worked in the HNK Ministry of Internal Affairs as a namještenik, and a matter they know from the work. -/
structure Case where
  /-- The employment has ended. -/
  employmentEnded : Bool
  /-- Full months since it ended (0 while it lasts). -/
  monthsSince : Nat
  /-- The matter is an official secret set by law or other rules ('službena tajna predviđena zakonom ili drugim propisima'). -/
  officialSecret : Bool
  /-- It is one of the Ministry's 'službeni dokumenti i radnje'. -/
  ministryMatter : Bool
  deriving DecidableEq, Repr

/-- Whether the person discloses the matter. -/
structure Conduct where
  discloses : Bool
  deriving DecidableEq, Repr

/-- ZN čl. 11 st. 1, second half (quoted above), as the freedom it leaves once the maximum has run.

Conditions encoded: an official secret; employment ended more than one year ago. Allows: disclosing it. -/
def federal : Norm Case Conduct :=
  { source :=
      { jurisdiction := .fbih, rank := .law,
        act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
        gazette := "Službene novine Federacije BiH 49/05, 103/21", article := "čl. 11 st. 1" }
    enacted := 20050816
    scope := fun c => c.employmentEnded = true ∧ c.officialSecret = true ∧ 12 < c.monthsSince
    deontic := .permission fun _ x => x.discloses = true }

/-- HNK čl. 60 st. 1 and 2 (quoted above), literally without end.

Conditions encoded: a namještenik or former namještenik of the Ministry (the situation type); one of its official documents or
actions. Compliant: no disclosure. `yields`: čl. 79 st. 4 (quoted above), to the federal law on what the HNK law leaves
unregulated, here how long the duty goes on. -/
def cantonal : Norm Case Conduct :=
  { source :=
      { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law,
        act := "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona",
        gazette := "Službene novine Hercegovačko-neretvanskog kantona 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25",
        article := "čl. 60 st. 1, 2" }
    scope := fun c => c.ministryMatter = true
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law
    deontic := .duty fun _ x => x.discloses = false }

/-- An administrative employee who left two years ago, and a document that is an official secret under the Ministry's rules. -/
def witness : Case := { employmentEnded := true, monthsSince := 24, officialSecret := true, ministryMatter := true }

/-- Read without end, čl. 60 st. 2 forbids what čl. 11 st. 1 leaves free: the candidate's reading. -/
theorem literal_collides : Collide federal cantonal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

/-- The HNK law leaves the length of the duty to the federal law (čl. 79 st. 4), and nothing points the other way: the maximum of
one year applies. The rejection of BIH-1162, proved. -/
theorem settled : Settled federal cantonal := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by unfold SameOrder; decide)
  | posterior => exact absurd hp.1 (by unfold SameOrder; decide)
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1
  | superior =>
    rcases hp.1 with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h (by unfold SameOrder; decide)
    · exact absurd h (by decide)
    · exact h

theorem no_genuine : ¬ GenuineConflict federal cantonal :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inl settled) h

/-- In the first year both laws bind the former employee and nothing collides. -/
theorem no_collision_first_year (c : Case) (h : c.monthsSince ≤ 12) : ¬ Collide federal cantonal c :=
  fun ⟨hf, _, _⟩ => absurd hf.1.2.2 (Nat.not_lt.mpr h)

end BihLaw.Findings.Bih1162
