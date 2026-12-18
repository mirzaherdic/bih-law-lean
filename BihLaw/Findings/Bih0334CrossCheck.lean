import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0334, cross-check (MH-572)

Second formalization, written without reading `BihLaw.Findings.Bih0334` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09):

* čl. 33 st. 1: "Period na koji se bira akademsko osoblje na univerzitetu je: … docent na period od pet
  godina s mogućnošću ponovnog izbora; vanredni profesor na period od šest godina s mogućnošću ponovnog
  izbora; …".
* čl. 33 st. 3: "Period na koji se bira akademsko osoblje na visokoj školi je: … predavač visoke škole na
  period od pet godina s mogućnošću ponovnog izbora; …".
* čl. 65 st. 1: not for theological faculties, schools and academies.

*Reading.* As in the cross-check of BIH-0325: "s mogućnošću ponovnog izbora" names no number, the same
paragraph writes its limits for other titles ("bez mogućnosti reizbora", "isključivo ako …"), and every new
election is again for a period "s mogućnošću ponovnog izbora": a permission to re-elect whatever the number of
earlier re-elections (the claim's "unlimited").

**Brčko law.** Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko
distrikta BiH 21/24 (prečišćeni tekst), 4/26):

* čl. 120 st. 1: "Akademsko osoblje na univerzitetu bira se na određeni izborni period i to: … d) docent na
  period od pet godina s mogućnošću jednog ponovnog izbora; e) vanredni profesor na period od šest godina s
  mogućnošću jednog ponovnog izbora; …".
* čl. 120 st. 3: "Period na koji se bira akademsko osoblje na visokoj školi je: … b) predavač visoke škole na
  period od pet godina s mogućnošću jednog ponovnog izbora; …".
* čl. 135 st. 1: "Kada član akademskog osoblja nakon isteka izbornog perioda iz člana 129 stava 2 ne bude
  izabran u isto ili više zvanje, visokoškolska ustanova ne može sa njim zaključiti ugovor o radu i obavezna je
  odmah raspisati javni konkurs u skladu sa zakonom."
* čl. 158: "Na pitanja koja nisu propisana ovim zakonom primjenjuje se Okvirni zakon, …": the Okvirni zakon
  applies subsidiarily to what the Brčko law does not regulate. The Brčko law regulates the number of
  re-elections, so čl. 158 does not bring in the state rule here; neither does it make the state norm yield
  (the clause is the District's, and a District law cannot make a state law give way).
* čl. 163 st. 1: not for theological faculties, schools and academies.

*Reading.* "jednog ponovnog izbora" is a cap: a docent, vanredni profesor or predavač visoke škole already
re-elected once may not be re-elected to the same title; then (čl. 135 st. 1) no new contract may be
concluded. Written as a duty.

**Statut Brčko distrikta BiH** (Službeni glasnik Brčko distrikta BiH 17/08, 39/09), čl. 1 st. 4: "Ustav Bosne
i Hercegovine, kao i važeći zakoni i odluke institucija Bosne i Hercegovine, direktno su primjenljivi na cijeloj
teritoriji Distrikta. Zakoni i odluke svih vlasti Distrikta moraju biti u skladu s važećim zakonima i odlukama
institucija Bosne i Hercegovine." Encoded as `outranks` on the state norm over Brčko norms: *lex superior*
decides which is applied (`prevails`), but it does not reconcile, so the conflict stays genuine.

**Conduct.** Whether the person is re-elected to the same title.
-/

namespace BihLaw.Findings.Bih0334CrossCheck

open BihLaw

inductive Title where
  | docent
  | vanredniProfesor
  | predavacVisokeSkole
  | other
  deriving Repr, DecidableEq

/-- A decision on re-electing a member of the academic staff to the same title at the end of the election
period. -/
structure Situation where
  /-- a higher-education institution in BiH -/
  higherEducationInstitution : Bool
  /-- a university -/
  university : Bool
  /-- a visoka škola -/
  visokaSkola : Bool
  /-- an institution under the Brčko law (čl. 1) -/
  inBrcko : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, Brčko čl. 163) -/
  theological : Bool
  /-- the title held -/
  title : Title
  /-- re-elections to this title the person has already had -/
  priorReelections : Nat
  /-- the decision is on re-election to the same title -/
  reelectionDecision : Bool
  deriving Repr, DecidableEq

structure Conduct where
  reelect : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoBD (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law,
    act := "Zakon o visokom obrazovanju u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 4/26", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65 st. 1", holds := fun s => s.theological = true }

def bdTheological : Exception Situation :=
  { source := zvoBD "čl. 163 st. 1", holds := fun s => s.theological = true }

/-- Okvirni zakon čl. 33 st. 1 and 3: docent and vanredni profesor at a university, predavač visoke škole at a
visoka škola, each "s mogućnošću ponovnog izbora". Exception: čl. 65 st. 1. Statut Brčko distrikta čl. 1
st. 4 ("Zakoni … Distrikta moraju biti u skladu s važećim zakonima … institucija Bosne i Hercegovine") gives
it priority over Brčko norms (`outranks`). -/
def stateReelection : Norm Situation Conduct :=
  { source := ozvo "čl. 33 st. 1, 3",
    scope := fun s => s.higherEducationInstitution = true ∧ s.reelectionDecision = true ∧
      ((s.university = true ∧ (s.title = .docent ∨ s.title = .vanredniProfesor)) ∨
        (s.visokaSkola = true ∧ s.title = .predavacVisokeSkole)),
    exceptions := [stateTheological],
    outranks := fun src => src.jurisdiction = .brcko,
    deontic := .permission fun _ c => c.reelect = true }

/-- Brčko čl. 120 st. 1 tač. d, e and st. 3 tač. b ("s mogućnošću jednog ponovnog izbora") with čl. 135
st. 1: once re-elected, the docent, vanredni profesor (university) or predavač visoke škole (visoka škola) is
not re-elected to the same title. Exception: čl. 163 st. 1. -/
def bdCap : Norm Situation Conduct :=
  { source := zvoBD "čl. 120 st. 1 tač. d, e; čl. 120 st. 3 tač. b; čl. 135 st. 1",
    scope := fun s => s.inBrcko = true ∧ s.higherEducationInstitution = true ∧
      s.reelectionDecision = true ∧
      ((s.university = true ∧ (s.title = .docent ∨ s.title = .vanredniProfesor)) ∨
        (s.visokaSkola = true ∧ s.title = .predavacVisokeSkole)) ∧
      1 ≤ s.priorReelections,
    exceptions := [bdTheological],
    deontic := .duty fun _ c => c.reelect = false }

/-- A docent of a (non-theological) university in Brčko District, re-elected once, whose second period
ends. -/
def witness : Situation :=
  { higherEducationInstitution := true, university := true, visokaSkola := false, inBrcko := true,
    theological := false, title := .docent, priorReelections := 1, reelectionDecision := true }

/-- A predavač visoke škole of a visoka škola in Brčko District, re-elected once. -/
def witnessLecturer : Situation :=
  { higherEducationInstitution := true, university := false, visokaSkola := true, inBrcko := true,
    theological := false, title := .predavacVisokeSkole, priorReelections := 1,
    reelectionDecision := true }

theorem state_applies (s : Situation) (h : stateReelection.scope s) (ht : s.theological = false) :
    stateReelection.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [stateReelection, List.mem_singleton] at he
  subst he
  simp [stateTheological, ht]

theorem bd_applies (s : Situation) (h : bdCap.scope s) (ht : s.theological = false) :
    bdCap.applies s := by
  refine ⟨h, ?_⟩
  intro e he
  simp only [bdCap, List.mem_singleton] at he
  subst he
  simp [bdTheological, ht]

theorem clash (s : Situation) : Deontic.Clash stateReelection.deontic bdCap.deontic s :=
  ⟨⟨true⟩, rfl, fun h => Bool.noConfusion h⟩

theorem unsettled : ¬ Settled stateReelection bdCap ∧ ¬ Settled bdCap stateReelection :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- The witness: a docent of a Brčko university who has had one re-election. The Okvirni zakon allows a
further re-election; the Brčko law (čl. 120 st. 1 tač. d, čl. 135 st. 1) forbids it. Different legal orders,
neither yielding: genuine. -/
theorem conflict : GenuineConflict stateReelection bdCap :=
  ⟨witness,
    ⟨state_applies witness ⟨rfl, rfl, Or.inl ⟨rfl, Or.inl rfl⟩⟩ rfl,
      bd_applies witness ⟨rfl, rfl, rfl, Or.inl ⟨rfl, Or.inl rfl⟩, by decide⟩ rfl, clash witness⟩,
    unsettled⟩

/-- The same for a predavač visoke škole re-elected once (Okvirni zakon čl. 33 st. 3, Brčko čl. 120 st. 3
tač. b). -/
theorem conflict_lecturer : GenuineConflictAt stateReelection bdCap witnessLecturer :=
  ⟨⟨state_applies _ ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩ rfl,
      bd_applies _ ⟨rfl, rfl, rfl, Or.inr ⟨rfl, rfl⟩, by decide⟩ rfl, clash _⟩,
    unsettled⟩

/-- *Lex superior* (Statut čl. 1 st. 4) tells which norm to apply in the witness: the state permission. It
does not settle the conflict. -/
theorem prevails : Prevails stateReelection bdCap witness := by
  have hord : ¬ SameOrder bdCap stateReelection := fun h => Jurisdiction.noConfusion h
  refine ⟨state_applies witness ⟨rfl, rfl, Or.inl ⟨rfl, Or.inl rfl⟩⟩ rfl,
    bd_applies witness ⟨rfl, rfl, rfl, Or.inl ⟨rfl, Or.inl rfl⟩, by decide⟩ rfl,
    ⟨.superior, Or.inr (Or.inr rfl), fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact hord hp.1
  | posterior => exact hord hp.1
  | express =>
    rcases hp with h | h
    · exact h
    · exact hord h.2.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact hord h
    · exact Jurisdiction.noConfusion h
    · exact h

/-- Control: a docent not yet re-elected is outside the Brčko cap. -/
theorem no_collision_first_reelection :
    ¬ Collide stateReelection bdCap { witness with priorReelections := 0 } := by
  intro ⟨_, ⟨⟨_, _, _, _, h⟩, _⟩, _⟩
  exact absurd h (by decide)

end BihLaw.Findings.Bih0334CrossCheck
