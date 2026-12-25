import BihLaw.Defeasible

/-!
# BIH-1668, cross-check (MH-1501)

FBiH Zakon o plaćama i naknadama u organima vlasti čl. 37 (one-off aid 'u slučaju povrede na radu, teške bolesti ili
invalidnosti') against the Uredba o naknadama koje nemaju karakter plaće čl. 4 st. 3 (on the ground of 'teška
invalidnost' only from 60 %). Written from the claim and the corpus text, before the first module was opened.

**The text leaves a reading open.** In 'teške bolesti ili invalidnosti' the adjective agrees with both nouns.

* `Reading.any`: 'teške' belongs to 'bolesti' alone, and any disability gives the aid. This is the claim's reading.
* `Reading.severe`: 'teške' belongs to both. For it: the decree restates the aid as one for 'teške invalidnosti ili teške
  bolesti … u visini određenoj zakonom' (čl. 4 st. 1); the FBiH law on the pay of police officers says 'teške invalidnosti
  ili teške bolesti' (čl. 15); and the law of Bosansko-podrinjski kanton, with the very words of čl. 37 in its čl. 33
  st. 1, calls that same ground 'teška invalidnost' in st. 6 and asks for 60 %.

On the first reading the conflict needs nothing more (`conflict`). On the second the law gives no degree, and the two
collide only if the deciding body holds a disability below 60 % to be severe (`conflict_if_severe`); if severe means at
least 60 %, they never do (`no_conflict_if_sixty`).
-/

namespace BihLaw.Findings.Bih1668CrossCheck

open BihLaw

/-- One request for the aid. -/
structure Claim where
  /-- the applicant is a civil servant or an employee of a federal body of the civil service (law čl. 1, 2 tač. 4;
  decree čl. 1) -/
  civilServantOrEmployee : Bool
  /-- the disabled person is the applicant or a member of the 'uža porodica' -/
  selfOrCloseFamily : Bool
  /-- 'utvrđeni stepen invalidnosti', in percent; 0 for none -/
  degree : Nat
  /-- there is also an injury at work or a serious illness, each a ground of its own -/
  otherGround : Bool
  /-- the budget has funds (law čl. 3 tač. 3) -/
  fundsPlanned : Bool
  /-- the income census of the law's čl. 42 bars the aid -/
  censusBars : Bool
  deriving DecidableEq, Repr

inductive Decision where
  | aidPaid
  | aidRefused
  deriving DecidableEq, Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17"
    article := article }

def decreeSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Uredba o naknadama koje nemaju karakter plaće"
    gazette := "Službene novine Federacije BiH 29/25, 48/25"
    article := article }

/-- What 'teške' in čl. 37 belongs to. -/
inductive Reading where
  | any
  | severe
  deriving DecidableEq, Repr

/-- The disability is severe, on the reading that čl. 37 asks for it. -/
def severeDisability : OpenTerm Claim :=
  { term := "teške bolesti ili invalidnosti"
    source := lawSrc "čl. 37"
    decidedBy := "the head of the federal body (decree čl. 6), and the court in an administrative dispute"
    why := "the law names no degree from which a disability is severe" }

/-- The disability čl. 37 asks for, on each reading. -/
def Disabled : Reading → Claim → Prop
  | .any, s => 0 < s.degree
  | .severe, s => 0 < s.degree ∧ severeDisability.Holds s

/-- Čl. 42 st. 1: 'oporezive naknade, osim plaće, uvjetovane su prihodovnim cenzusom'. -/
def census : Exception Claim :=
  { source := lawSrc "čl. 42 st. 1", holds := fun s => s.censusBars = true }

/-- Law čl. 37: 'U slučaju povrede na radu, teške bolesti ili invalidnosti državnog službenika ili namještenika ili člana
njegove uže porodice isplaćuje se jednokratna novčana pomoć u visini od dvije prosječne neto plaće …'. Only the ground of
disability is written here. Čl. 43 leaves the Government 'postupak ostvarivanja prava na naknade i visinu tih naknada, u
skladu sa tim zakonskim odredbama': procedure and amount, not the ground. -/
def aid (r : Reading) : Norm Claim Decision :=
  { source := lawSrc "čl. 37"
    enacted := 20100730
    scope := fun s => s.civilServantOrEmployee = true ∧ s.selfOrCloseFamily = true ∧ Disabled r s ∧
      s.fundsPlanned = true
    exceptions := [census]
    deontic := .duty fun _ c => c = .aidPaid }

/-- Decree čl. 4 st. 3: 'Pravo na jednokratnu novčanu pomoć iz stava (1) ovog člana, na osnovu teške invalidnosti ostvaruje
se za utvrđeni stepen invalidnosti od najmanje 60%.' Below 60 % the disability gives no aid. Where an injury at work or
a serious illness is a ground too, the paragraph does not speak ('na osnovu teške invalidnosti'). -/
def onlyFromSixty : Norm Claim Decision :=
  { source := decreeSrc "čl. 4 st. 3"
    enacted := 20250419
    scope := fun s => s.civilServantOrEmployee = true ∧ s.selfOrCloseFamily = true ∧ s.otherGround = false ∧
      0 < s.degree ∧ s.degree < 60
    deontic := .duty fun _ c => c = .aidRefused }

/-- A civil servant with an established disability of 50 %, from no injury at work and no serious illness. -/
def witness : Claim := ⟨true, true, 50, false, true, false⟩

theorem not_barred {s : Claim} (h : s.censusBars = false) : ∀ e ∈ [census], ¬ e.holds s := by
  intro e he hh
  simp only [List.mem_singleton] at he
  subst he
  exact Bool.noConfusion (h.symm.trans hh)

theorem genuine_of_disabled (r : Reading) (h : Disabled r witness) : GenuineConflict (aid r) onlyFromSixty :=
  ⟨witness,
    ⟨⟨⟨rfl, rfl, h, rfl⟩, not_barred rfl⟩,
      Norm.applies_of_no_exceptions rfl (by simp [onlyFromSixty, witness]),
      fun _ hc => Decision.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_rank_ne (by simp [aid, onlyFromSixty, lawSrc, decreeSrc]) (fun h => h) (fun h => h)⟩

/-- **The conflict, on the claim's reading.** A civil servant has an established disability of 50 %. If čl. 37 asks for any
disability, the aid is due; the decree gives it only from 60 %. -/
theorem conflict : GenuineConflict (aid .any) onlyFromSixty :=
  genuine_of_disabled .any (by simp [Disabled, witness])

/-- On the other reading the same case collides only if the disability of 50 % is held to be severe. -/
theorem conflict_if_severe (h : Determined [severeDisability] witness) :
    GenuineConflict (aid .severe) onlyFromSixty :=
  genuine_of_disabled .severe ⟨by simp [witness], h _ (by simp)⟩

/-- And if only a disability of at least 60 % is severe, the law and the decree agree. -/
theorem no_conflict_if_sixty (h : ∀ s, severeDisability.Holds s → 60 ≤ s.degree) :
    ¬ GenuineConflict (aid .severe) onlyFromSixty := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : 60 ≤ s.degree := h s ha.1.2.2.1.2
  have h2 : s.degree < 60 := hb.1.2.2.2.2
  omega

end BihLaw.Findings.Bih1668CrossCheck
