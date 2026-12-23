import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0778 (rejected): an engineer with the professional exam but under three years of experience supervises the building of his own house (HNK Zakon o gradnji čl. 20 st. 4) and the duty to entrust supervision to a registered person (čl. 17 st. 2, čl. 82 st. 3)

Zakon o gradnji (Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25; the Croatian edition, 16/25 applied in
MH-208, changing only čl. 30):

* čl. 17 st. 2: "Projektiranje, kontrolu i nostrifikaciju projekata, gradnju i stručni nadzor nad gradnjom investitor
  mora povjeriti pravnim ili fizičkim osobama registriranim za obavljanje tih djelatnosti."
* čl. 17 st. 4: "Izuzetno, fizička osoba koja je investitor individualnog stambenog ili stambeno-poslovnog objekta čija
  je građevna (bruto) površina do 300 m2 i katnosti do P+2, ili poljoprivredne građevine čija je građevna (bruto)
  površina do 600 m2, može sama projektirati i obavljati stručni nadzor gradnje u okviru svoje struke, ako je
  diplomirani inženjer ili inženjer odgovarajuće struke, ima najmanje 3 (tri) godine iskustva u struci i položen stručni
  ispit, i ako gradi za svoje potrebe."
* čl. 20 st. 4: "Fizička osoba koja je investitor stambene ili stambeno- poslovne zgrade čija je građevna (bruto)
  površina do 300 m2 i katnosti do P+2, za svoje potrebe može sama projektirati i obavljati stručni nadzor gradnje ako
  je diplomirani inženjer odgovarajuće struke ili inženjer odgovarajuće struke I ima položen stručni ispit."
* čl. 82 st. 3: "Novčanom kaznom … kaznit će se za prekršaj investitor kao fizička osoba ako nadzor ne povjeri drugoj
  osobi registriranoj za obavljanje nadzora u skladu sa odredbama ovoga Zakona (članak 17. stavak 3. i članak. 19 stavak
  7.), osim za slučajeve iz članka 17. stavak 4. ovoga Zakona."

Formalized in MH-790.

**The collision.** An engineer with two years of experience and the exam builds a house of 180 m² for himself. Čl. 20
st. 4 lets him supervise the works; he is outside the exception of čl. 17 st. 4 (three years), so čl. 17 st. 2 and
čl. 82 st. 3 ask that he entrust the supervision (`collide_duty`, `collide_penal`).

**Why it is settled.** The duty is the general rule for every investor, the penal provision the one for every investor
who is a natural person. Čl. 20 st. 4 governs one kind of natural-person investor, building and purpose: its conditions
are strictly narrower than both. One act, rank and legal order, no clause on priority: *lex specialis* settles both pairs
for the permission (`settled_duty`, `settled_penal`; `not_genuine`, `not_genuine_penal`).

**What the rejection depends on.** Čl. 17 st. 4 is itself only a permission ('Izuzetno … može'); it is written here as
what it is, an exception of the duty. An investor who misses its three years falls back under the general duty, which
another special rule may lift. One could instead read st. 4 a contrario, as a rule of its own that an engineer with less
than three years may *not* supervise; that rule and čl. 20 st. 4 cross and would be a genuine conflict
(`a_contrario_genuine`). The text does not carry that reading:

1. St. 4 forbids nothing and does not say 'samo'; the only 'mora' is that of st. 2.
2. Čl. 20 is the act's article on supervision ('Nadzor nad gradnjom') and st. 4 states the conditions of
   self-supervision in full, for every residential building up to 300 m² and P+2, not only an 'individualni' one.
   Reading the three years into it would delete the difference in its words.
3. Čl. 82 st. 3 fines supervision not entrusted 'u skladu sa odredbama ovoga Zakona', and čl. 20 st. 4 is one of them.
   That it names only čl. 17 st. 4 as an exception is a drafting slip; a fine is not read to reach what the act allows.

Designing the house oneself (čl. 17 st. 2 against čl. 20 st. 4) has the same conditions and the same answer.
-/

namespace BihLaw.Findings.Bih0778

open BihLaw

inductive Building where
  /-- 'individualnog stambenog ili stambeno-poslovnog objekta' (čl. 17 st. 4), also one of čl. 20 st. 4 -/
  | individualResidential
  /-- another 'stambena ili stambeno-poslovna zgrada' (čl. 20 st. 4) -/
  | otherResidential
  /-- 'poljoprivredne građevine' -/
  | agricultural
  | other
  deriving DecidableEq

/-- An investor (čl. 17 st. 1) and the building. -/
structure Project where
  /-- 'fizička osoba' -/
  naturalPerson : Bool
  building : Building
  /-- 'građevna (bruto) površina', m² -/
  grossArea : Nat
  /-- storeys above the ground floor: 'P+2' is 2 -/
  upperStoreys : Nat
  /-- 'za svoje potrebe' -/
  ownNeeds : Bool
  /-- 'diplomirani inženjer … ili inženjer odgovarajuće struke' -/
  engineer : Bool
  /-- 'položen stručni ispit' -/
  examPassed : Bool
  /-- 'godine iskustva u struci', whole years -/
  years : Nat

/-- Who supervises the building. -/
inductive Supervision where
  /-- entrusted to a person registered for supervision -/
  | entrusted
  /-- the investor alone, who is not registered for it -/
  | self
  | none
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o gradnji",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 4/13, 16/25", article }

/-- Čl. 20 st. 4. Conditions encoded: natural person; residential or residential-business building; up to 300 m² and
P+2 ('do' inclusive); own needs; engineer of the appropriate profession; exam passed. No experience is asked. Allows:
supervising alone. -/
def selfSupervision : Norm Project Supervision :=
  { source := src "čl. 20 st. 4"
    scope := fun p => p.naturalPerson = true ∧
      (p.building = .individualResidential ∨ p.building = .otherResidential) ∧
      p.grossArea ≤ 300 ∧ p.upperStoreys ≤ 2 ∧ p.ownNeeds = true ∧ p.engineer = true ∧ p.examPassed = true
    deontic := .permission fun _ c => c = .self }

/-- The buildings, investor and purpose of čl. 17 st. 4, without the three years. -/
def ownSmallBuilding (p : Project) : Prop :=
  p.naturalPerson = true ∧
    ((p.building = .individualResidential ∧ p.grossArea ≤ 300 ∧ p.upperStoreys ≤ 2) ∨
      (p.building = .agricultural ∧ p.grossArea ≤ 600)) ∧
    p.ownNeeds = true ∧ p.engineer = true ∧ p.examPassed = true

/-- Čl. 17 st. 4, 'Izuzetno': all its conditions, 'najmanje 3 (tri) godine iskustva u struci' among them. -/
def threeYears : Exception Project :=
  { source := src "čl. 17 st. 4", holds := fun p => ownSmallBuilding p ∧ 3 ≤ p.years }

/-- Čl. 17 st. 2: every investor 'mora povjeriti' the professional supervision to a registered person; exception,
čl. 17 st. 4. -/
def entrust : Norm Project Supervision :=
  { source := src "čl. 17 st. 2"
    scope := fun _ => True
    exceptions := [threeYears]
    deontic := .duty fun _ c => c = .entrusted }

/-- Čl. 82 st. 3, as the conduct it requires on pain of a fine: the investor who is a natural person entrusts the
supervision to a registered person, 'osim za slučajeve iz članka 17. stavak 4.'. -/
def penal : Norm Project Supervision :=
  { source := src "čl. 82 st. 3"
    scope := fun p => p.naturalPerson = true
    exceptions := [threeYears]
    deontic := .duty fun _ c => c = .entrusted }

/-- An engineer with the exam and two years of experience, his own house of 180 m², ground floor and one storey. -/
def house : Project :=
  { naturalPerson := true, building := .individualResidential, grossArea := 180, upperStoreys := 1, ownNeeds := true,
    engineer := true, examPassed := true, years := 2 }

theorem house_permitted : selfSupervision.applies house :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, by decide, by decide, rfl, rfl, rfl⟩

theorem house_not_excepted : ∀ e ∈ [threeYears], ¬ e.holds house := by
  intro e he
  cases he with
  | head => exact fun h => absurd h.2 (by decide)
  | tail _ h => cases h

/-- The raw collision with the general duty. -/
theorem collide_duty : Collide selfSupervision entrust house :=
  ⟨house_permitted, ⟨trivial, house_not_excepted⟩, .self, rfl, fun h => Supervision.noConfusion h⟩

/-- The raw collision with the penal provision. -/
theorem collide_penal : Collide selfSupervision penal house :=
  ⟨house_permitted, ⟨rfl, house_not_excepted⟩, .self, rfl, fun h => Supervision.noConfusion h⟩

/-- An investor who is no engineer: under both duties, not under čl. 20 st. 4. -/
def lay : Project := { house with engineer := false }

theorem lay_not_permitted : ¬ selfSupervision.scope lay :=
  fun h => Bool.noConfusion h.2.2.2.2.2.1

/-- *Lex specialis*: čl. 20 st. 4 over the general duty of čl. 17 st. 2. -/
theorem settled_duty : Settled selfSupervision entrust :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ _ => trivial, lay, trivial, lay_not_permitted⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- *Lex specialis*: čl. 20 st. 4 over čl. 82 st. 3. -/
theorem settled_penal : Settled selfSupervision penal :=
  settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.1, lay, rfl, lay_not_permitted⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection: no genuine conflict with the duty to entrust supervision. -/
theorem not_genuine : ¬ GenuineConflict selfSupervision entrust :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_duty) h

/-- Nor with the penal provision. -/
theorem not_genuine_penal : ¬ GenuineConflict selfSupervision penal :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled_penal) h

/-- Čl. 17 st. 4 read a contrario, the reading **not** taken: a rule of its own that the investor it describes, with
less than three years of experience, must entrust the supervision. -/
def aContrario : Norm Project Supervision :=
  { source := src "čl. 17 st. 4"
    scope := fun p => ownSmallBuilding p ∧ p.years < 3
    deontic := .duty fun _ c => c = .entrusted }

/-- What the rejection depends on: against that rule the permission crosses (it also takes engineers with three years;
the rule also takes agricultural buildings), and the collision would be genuine. -/
theorem a_contrario_genuine : GenuineConflict selfSupervision aContrario := by
  refine ⟨house,
    ⟨house_permitted,
      Norm.applies_of_no_exceptions rfl
        ⟨⟨rfl, Or.inl ⟨rfl, by decide, by decide⟩, rfl, rfl, rfl⟩, by decide⟩,
      .self, rfl, fun h => Supervision.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { house with years := 3 })
        ⟨rfl, Or.inl rfl, by decide, by decide, rfl, rfl, rfl⟩ (fun h => absurd h.2 (by decide)))
      (not_moreSpecific_of (t := { house with building := .agricultural })
        ⟨⟨rfl, Or.inr ⟨rfl, by decide⟩, rfl, rfl, rfl⟩, by decide⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  rintro ⟨_, h | h, _⟩ <;> cases h

end BihLaw.Findings.Bih0778
